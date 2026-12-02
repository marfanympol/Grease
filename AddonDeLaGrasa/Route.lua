-- Addon de la grasa - delivery route planner
--
-- Orders the selected deliveries starting from where the player stands,
-- using the flight points the character has already discovered and the boats
-- and zeppelins the character's faction can board. It is an
-- estimate built from straight-line distances: it only suggests an order and
-- draws it, it never moves the character or takes a flight.
local ADDON, ns = ...

local Route = {}
ns.Route = Route

local pcall, type, ipairs, pairs, sqrt, huge = pcall, type, ipairs, pairs, math.sqrt, math.huge

-- Travel model (yards and seconds)
local GROUND_SPEED = 10 -- average on foot / mounted, roads are never straight
local GROUND_DETOUR = 1.25
local FLIGHT_SPEED = 30
local FLIGHT_DETOUR = 1.15
local FLIGHT_OVERHEAD = 20 -- talking to the flight master, take-off and landing
local TRANSPORT_TIME = 240 -- average wait at the dock plus the crossing
local NO_ROUTE = 1800 -- no known connection: a flat penalty so the order still makes sense
local NEAREST_HUBS = 8 -- hubs tried at each end of a leg
local EXACT_LIMIT = 8 -- up to this many stops the best order is found exactly

------------------------------------------------------------------------
-- Coordinates
------------------------------------------------------------------------

--- World position (instance id, x, y in yards) of a point on any map.
local function WorldPos(mapID, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local ok, instance, pos = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok or instance == nil or type(pos) ~= "table" then return nil end
    local wx, wy = pos.x, pos.y
    if type(wx) ~= "number" or type(wy) ~= "number" then return nil end
    return instance, wx, wy
end

local function NewPoint(mapID, x, y)
    local instance, wx, wy = WorldPos(mapID, x, y)
    if not instance then return nil end
    return { instance = instance, wx = wx, wy = wy }
end

local function Distance(a, b)
    local dx, dy = a.wx - b.wx, a.wy - b.wy
    return sqrt(dx * dx + dy * dy)
end

--- Where the player is: point plus the continent map and coordinates on it.
local function PlayerPoint()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok or not mapID then return nil end
    local ok2, pos = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
    if not ok2 or type(pos) ~= "table" then return nil end
    local okXY, x, y = pcall(function() return pos.x + 0, pos.y + 0 end)
    if not okXY or type(x) ~= "number" or type(y) ~= "number" then return nil end
    local point = NewPoint(mapID, x, y)
    if not point then return nil end
    local continentID = ns.Map.ContinentOf(mapID)
    if continentID then
        local cx, cy = ns.Map.Translate({ mapID = mapID, x = x, y = y }, continentID)
        point.continent, point.cx, point.cy = continentID, cx, cy
    end
    return point
end

------------------------------------------------------------------------
-- Discovered flight points
------------------------------------------------------------------------
local function PlayerFlightFaction()
    local enum = Enum and Enum.FlightPathFaction
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not enum then return nil, nil end
    return faction == "Horde" and enum.Horde or enum.Alliance, enum.Neutral
end

--- Flight points of one continent the character has discovered.
local function KnownFlights(continentID)
    local nodes = {}
    if not (C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap) then return nodes end
    local ok, list = pcall(C_TaxiMap.GetTaxiNodesForMap, continentID)
    if not ok or type(list) ~= "table" then return nodes end
    local own, neutral = PlayerFlightFaction()
    for _, node in ipairs(list) do
        local usable = not node.isUndiscovered
        if usable and own and node.faction ~= nil then
            usable = node.faction == own or node.faction == neutral
        end
        local pos = node.position
        if usable and type(pos) == "table" and type(pos.x) == "number" and type(pos.y) == "number" then
            local point = NewPoint(continentID, pos.x, pos.y)
            if point then
                point.continent, point.cx, point.cy = continentID, pos.x, pos.y
                point.name = node.name
                point.nodeID = node.nodeID
                nodes[#nodes + 1] = point
            end
        end
    end
    return nodes
end

--- All discovered flight points on the delivery continents: { [continentID] = { node, ... } }
function Route.GetFlights()
    local flights, total = {}, 0
    for _, continent in ipairs(ns.Map.GetContinents()) do
        local nodes = KnownFlights(continent.mapID)
        flights[continent.mapID] = nodes
        total = total + #nodes
    end
    return flights, total
end

------------------------------------------------------------------------
-- Boats and zeppelins the player's faction may board
------------------------------------------------------------------------
local function UsablePorts()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    faction = faction == "Horde" and "Horde" or "Alliance"
    local ports, links = {}, {}
    local function Port(key)
        if ports[key] ~= nil then return ports[key] or nil end
        ports[key] = false
        local data = ns.Ports[key]
        local mapID = data and ns.Map.ZoneMapID(data.zone)
        if not mapID then return nil end
        local point = NewPoint(mapID, data.x / 100, data.y / 100)
        if not point then return nil end
        point.continent = ns.Map.ContinentOf(mapID)
        if point.continent then
            point.cx, point.cy = ns.Map.Translate({ mapID = mapID, x = data.x / 100, y = data.y / 100 }, point.continent)
        end
        point.name, point.port, point.approx = data.name, key, data.approx
        ports[key] = point
        return point
    end
    for _, link in ipairs(ns.Transports) do
        if link.faction == "Neutral" or link.faction == faction then
            local from, to = Port(link.from), Port(link.to)
            if from and to then
                links[#links + 1] = { from = from, to = to, kind = link.kind }
                if not link.oneWay then links[#links + 1] = { from = to, to = from, kind = link.kind } end
            end
        end
    end
    local list = {}
    for _, point in pairs(ports) do
        if point then list[#list + 1] = point end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list, links
end

------------------------------------------------------------------------
-- Hub network: flight points and ports, with the fastest way between any two
------------------------------------------------------------------------
local function GroundTime(a, b)
    return Distance(a, b) * GROUND_DETOUR / GROUND_SPEED
end

local function BuildNetwork(flights, ports, links)
    local hubs = {}
    for _, nodes in pairs(flights) do
        for _, node in ipairs(nodes) do
            node.flight = true
            hubs[#hubs + 1] = node
        end
    end
    for _, port in ipairs(ports) do hubs[#hubs + 1] = port end
    local count = #hubs
    local time, mode, via = {}, {}, {}
    for i = 1, count do
        hubs[i].hub = i
        time[i], mode[i], via[i] = {}, {}, {}
        for j = 1, count do
            local a, b = hubs[i], hubs[j]
            if i == j then
                time[i][j] = 0
            elseif a.instance == b.instance then
                time[i][j], mode[i][j] = GroundTime(a, b), "ground"
                if a.flight and b.flight then
                    local flying = FLIGHT_OVERHEAD + Distance(a, b) * FLIGHT_DETOUR / FLIGHT_SPEED
                    if flying < time[i][j] then time[i][j], mode[i][j] = flying, "flight" end
                end
            else
                time[i][j] = huge
            end
            via[i][j] = j
        end
    end
    for _, link in ipairs(links) do
        local i, j = link.from.hub, link.to.hub
        if TRANSPORT_TIME < time[i][j] then time[i][j], mode[i][j] = TRANSPORT_TIME, link.kind end
    end
    -- Floyd-Warshall: a few dozen hubs, done once per route
    for k = 1, count do
        local timeK = time[k]
        for i = 1, count do
            local timeI, viaI = time[i], via[i]
            local first = timeI[k]
            if first < huge then
                for j = 1, count do
                    local total = first + timeK[j]
                    if total < timeI[j] then
                        timeI[j] = total
                        viaI[j] = viaI[k]
                    end
                end
            end
        end
    end
    return { hubs = hubs, time = time, mode = mode, via = via }
end

--- The few hubs nearest to a point (same landmass), with the ground time to each.
local function NearestHubs(point, network)
    local list = {}
    for index, hub in ipairs(network.hubs) do
        if hub.instance == point.instance then
            list[#list + 1] = { index = index, seconds = GroundTime(point, hub) }
        end
    end
    table.sort(list, function(a, b) return a.seconds < b.seconds end)
    for index = #list, NEAREST_HUBS + 1, -1 do list[index] = nil end
    return list
end

------------------------------------------------------------------------
-- Cost of going from one point to another
------------------------------------------------------------------------
-- A leg is a list of segments: { mode = ground | flight | boat | zeppelin, from, to, seconds }

local function Leg(from, to, network)
    local bestSeconds, bestA, bestB = huge, nil, nil
    if from.instance == to.instance then bestSeconds = GroundTime(from, to) end
    from.hubs = from.hubs or NearestHubs(from, network)
    to.hubs = to.hubs or NearestHubs(to, network)
    for _, a in ipairs(from.hubs) do
        if a.seconds < bestSeconds then
            local row = network.time[a.index]
            for _, b in ipairs(to.hubs) do
                local seconds = a.seconds + row[b.index] + b.seconds
                if seconds < bestSeconds then bestSeconds, bestA, bestB = seconds, a, b end
            end
        end
    end
    if bestSeconds == huge then
        return { mode = "travel", seconds = NO_ROUTE, segments = {} }
    end
    local leg = { mode = "ground", seconds = bestSeconds, segments = {} }
    local segments = leg.segments
    if not bestA then
        segments[1] = { mode = "ground", from = from, to = to, seconds = bestSeconds }
        return leg
    end
    local hubs = network.hubs
    if bestA.seconds > 1 then
        segments[#segments + 1] = { mode = "ground", from = from, to = hubs[bestA.index], seconds = bestA.seconds }
    end
    local current, guard = bestA.index, 0
    while current ~= bestB.index and guard < 100 do
        guard = guard + 1
        local nextHub = network.via[current][bestB.index]
        local hopMode = network.mode[current][nextHub] or "ground"
        segments[#segments + 1] = { mode = hopMode, from = hubs[current], to = hubs[nextHub],
            seconds = network.time[current][nextHub] }
        if hopMode == "boat" or hopMode == "zeppelin" then
            leg.mode = "transport"
            leg.transport = leg.transport or segments[#segments]
        elseif hopMode == "flight" then
            if leg.mode == "ground" then leg.mode = "flight" end
            leg.firstFlight = leg.firstFlight or segments[#segments]
            leg.lastFlight = segments[#segments]
        end
        current = nextHub
    end
    if bestB.seconds > 1 then
        segments[#segments + 1] = { mode = "ground", from = hubs[bestB.index], to = to, seconds = bestB.seconds }
    end
    return leg
end

------------------------------------------------------------------------
-- Ordering (open path that starts at the player)
------------------------------------------------------------------------
local function PathCost(order, cost)
    local total, previous = 0, 0
    for _, index in ipairs(order) do
        total = total + cost[previous][index]
        previous = index
    end
    return total
end

local function ExactOrder(count, cost)
    local best, bestCost = nil, huge
    local order, used = {}, {}
    local function Visit(previous, depth, running)
        if running >= bestCost then return end
        if depth > count then
            bestCost = running
            best = {}
            for index = 1, count do best[index] = order[index] end
            return
        end
        for candidate = 1, count do
            if not used[candidate] then
                used[candidate] = true
                order[depth] = candidate
                Visit(candidate, depth + 1, running + cost[previous][candidate])
                used[candidate] = false
            end
        end
    end
    Visit(0, 1, 0)
    return best
end

local function HeuristicOrder(count, cost)
    -- nearest neighbour ...
    local order, used, previous = {}, {}, 0
    for position = 1, count do
        local pick, pickCost
        for candidate = 1, count do
            if not used[candidate] and (not pick or cost[previous][candidate] < pickCost) then
                pick, pickCost = candidate, cost[previous][candidate]
            end
        end
        used[pick] = true
        order[position] = pick
        previous = pick
    end
    -- ... then 2-opt until no reversal helps
    local improved, guard = true, 0
    local bestCost = PathCost(order, cost)
    while improved and guard < 50 do
        improved, guard = false, guard + 1
        for i = 1, count - 1 do
            for j = i + 1, count do
                local low, high = i, j
                while low < high do
                    order[low], order[high] = order[high], order[low]
                    low, high = low + 1, high - 1
                end
                local candidateCost = PathCost(order, cost)
                if candidateCost < bestCost - 0.001 then
                    bestCost, improved = candidateCost, true
                else
                    low, high = i, j
                    while low < high do
                        order[low], order[high] = order[high], order[low]
                        low, high = low + 1, high - 1
                    end
                end
            end
        end
    end
    return order
end

------------------------------------------------------------------------
-- Public
------------------------------------------------------------------------
local current

--- Recomputes the route for the current selection.
-- Result: { stops = { { spot, order, leg, continent, cx, cy }, ... }, start, seconds,
--           flightCount, flights, ports, byWrit = { [writID] = stop } }
function Route.Compute()
    local flights, flightCount = Route.GetFlights()
    local result = { stops = {}, byWrit = {}, seconds = 0, flights = flights, flightCount = flightCount, ports = {} }

    local ports, links = UsablePorts()
    local network = BuildNetwork(flights, ports, links)
    result.ports = ports

    -- the camp where crates are handed in, shown on the map
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local hub = ns.Hubs[faction == "Horde" and "Horde" or "Alliance"]
    local hubMap = hub and ns.Map.ZoneMapID(hub.zone)
    if hubMap then
        local point = NewPoint(hubMap, hub.x / 100, hub.y / 100)
        if point then
            point.continent = ns.Map.ContinentOf(hubMap)
            if point.continent then
                point.cx, point.cy = ns.Map.Translate({ mapID = hubMap, x = hub.x / 100, y = hub.y / 100 }, point.continent)
            end
            point.name, point.npc = hub.name, hub.npc
            result.hub = point
        end
    end

    local points = {}
    for _, spot in ipairs(ns.Map.CollectSpots(true)) do
        local point = NewPoint(spot.mapID, spot.x, spot.y)
        if point then
            point.spot = spot
            point.continent = ns.Map.ContinentOf(spot.mapID)
            if point.continent then
                point.cx, point.cy = ns.Map.Translate(spot, point.continent)
            end
            points[#points + 1] = point
        end
    end

    local start = PlayerPoint()
    result.start = start
    local count = #points
    if count == 0 then
        current = result
        return result
    end

    -- cost matrix; index 0 is the player (free when the position is unknown)
    local cost, legs = {}, {}
    for i = 0, count do
        cost[i], legs[i] = {}, {}
        for j = 1, count do
            if i == j then
                cost[i][j] = 0
            elseif i == 0 and not start then
                cost[i][j] = 0
            else
                local leg = Leg(i == 0 and start or points[i], points[j], network)
                legs[i][j] = leg
                cost[i][j] = leg.seconds
            end
        end
    end

    local order = count <= EXACT_LIMIT and ExactOrder(count, cost) or HeuristicOrder(count, cost)

    local previous = 0
    for position, index in ipairs(order) do
        local point = points[index]
        local stop = {
            spot = point.spot, order = position, leg = legs[previous][index],
            continent = point.continent, cx = point.cx, cy = point.cy,
        }
        result.seconds = result.seconds + cost[previous][index]
        result.stops[position] = stop
        for _, writ in ipairs(point.spot.writs) do result.byWrit[writ.id] = stop end
        previous = index
    end
    current = result
    return result
end

function Route.Get()
    return current or Route.Compute()
end

--- Forget the cached route; the next Get() works it out again.
function Route.Invalidate()
    current = nil
end

--- "12 min", "1 h 05 min"
function Route.FormatTime(seconds)
    if not seconds then return "" end
    local minutes = math.floor(seconds / 60 + 0.5)
    if minutes < 1 then minutes = 1 end
    if minutes >= 60 then
        return string.format("%d h %02d min", math.floor(minutes / 60), minutes % 60)
    end
    return minutes .. " min"
end
