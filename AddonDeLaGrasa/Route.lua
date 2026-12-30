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

-- before (optional): before[j] = { i, ... }, the points that must be visited before j. Both orders
-- return nil when that cannot be met. limit (optional): only an order cheaper than this counts.
local function Ready(before, candidate, used)
    local needed = before and before[candidate]
    if not needed then return true end
    for _, index in ipairs(needed) do
        if not used[index] then return false end
    end
    return true
end

local function Allowed(order, before)
    if not before then return true end
    local used = {}
    for _, index in ipairs(order) do
        if not Ready(before, index, used) then return false end
        used[index] = true
    end
    return true
end

local function ExactOrder(count, cost, before, limit)
    local best, bestCost = nil, limit or huge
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
            if not used[candidate] and Ready(before, candidate, used) then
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

local function HeuristicOrder(count, cost, before)
    -- nearest neighbour ...
    local order, used, previous = {}, {}, 0
    for position = 1, count do
        local pick, pickCost
        for candidate = 1, count do
            if not used[candidate] and (not pick or cost[previous][candidate] < pickCost)
                and Ready(before, candidate, used) then
                pick, pickCost = candidate, cost[previous][candidate]
            end
        end
        if not pick then return nil end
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
                if candidateCost < bestCost - 0.001 and Allowed(order, before) then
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
    local network = Route.Network()
    local result = { stops = {}, byWrit = {}, seconds = 0, flights = network.flights, flightCount = network.flightCount,
        ports = network.ports }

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

------------------------------------------------------------------------
-- Travel helpers for other planners (the professions route)
------------------------------------------------------------------------
--- A point on a zone map (x, y 0-1), with its continent position for the map; nil when unknown.
function Route.Point(mapID, x, y)
    local point = NewPoint(mapID, x, y)
    if not point then return nil end
    point.continent = ns.Map.ContinentOf(mapID)
    if point.continent then
        point.cx, point.cy = ns.Map.Translate({ mapID = mapID, x = x, y = y }, point.continent)
    end
    return point
end

Route.PlayerPoint = PlayerPoint

--- The travel network of the character: discovered flight points, boats and zeppelins.
-- Working out the fastest way between every pair of hubs is the costly part, so the network is
-- kept until the faction or the discovered flight points change.
local networkCache
function Route.Network()
    local flights, flightCount = Route.GetFlights()
    local parts = { UnitFactionGroup and UnitFactionGroup("player") or "?" }
    for continentID, nodes in pairs(flights) do
        for _, node in ipairs(nodes) do parts[#parts + 1] = continentID .. ":" .. (node.nodeID or node.name or "?") end
    end
    table.sort(parts)
    local sig = table.concat(parts, ",")
    if networkCache and networkCache.sig == sig then return networkCache end
    local ports, links = UsablePorts()
    local network = BuildNetwork(flights, ports, links)
    network.flightCount, network.flights, network.ports, network.sig = flightCount, flights, ports, sig
    networkCache = network
    return network
end

--- Fastest way from one point to another: { mode, seconds, segments, ... } (see Leg).
-- Travel time from the character to an NPC, kept while the character stays in the same zone
local TRAVEL_SECONDS = 180
local travel, travelStart, travelMap, travelAt = {}, nil, nil, 0

--- Seconds from the character to an NPC (Prof.NPC), or nil when either position is not known.
function Route.TravelTo(npc)
    local now = GetTime and GetTime() or 0
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok then mapID = nil end
    if mapID ~= travelMap or now - travelAt > TRAVEL_SECONDS then
        travel, travelStart, travelMap, travelAt = {}, PlayerPoint(), mapID, now
    end
    if not travelStart or not npc.x or npc.x <= 0 then return nil end
    local seconds = travel[npc.id]
    if seconds == nil then
        seconds = false
        local zoneMap = ns.Map.MapForArea(npc.zoneID, npc.zone)
        local point = zoneMap and Route.Point(zoneMap, npc.x / 100, npc.y / 100)
        if point then
            travelStart.hubs = nil -- they belong to the network of the moment
            seconds = Leg(travelStart, point, Route.Network()).seconds
        end
        travel[npc.id] = seconds
    end
    return seconds or nil
end

function Route.Leg(from, to, network)
    return Leg(from, to, network)
end

--- Best visiting order of `count` points; cost[i][j] for i = 0 (the start) .. count.
-- before, limit: see ExactOrder. Returns the order and its cost, or nil.
function Route.Order(count, cost, before, limit)
    if count == 0 then return {}, 0 end
    local order
    if count <= EXACT_LIMIT then
        order = ExactOrder(count, cost, before, limit)
    else
        order = HeuristicOrder(count, cost, before)
    end
    if not order then return nil end
    return order, PathCost(order, cost)
end

------------------------------------------------------------------------
-- Professions route: every errand of the professions being levelled, one trip at a time
------------------------------------------------------------------------
-- Errands: materials on the Auction House, materials from a trade supplies vendor, recipes
-- from a vendor, and the trainer (ranks and recipes). Purchases all go in the first trip.
-- A trainer only teaches a lesson once the skill reaches it. Instead of coming back for the next
-- one, the materials are bought first and the crafting in between is done next to the trainer, so
-- one visit gives every lesson. Another trip is only planned when a rank has to be earned
-- somewhere else in the middle (a quest) or no single trainer teaches everything.
-- Each errand can be done at several places (any trainer of the right rank, any capital);
-- the places are picked and ordered together, from where the character stands.
local ProfRoute = {}
ns.ProfRoute = ProfRoute

-- Auction House of each capital (zone map 0-100). Positions are approximate (the city, not
-- the auctioneer); a trade supplies vendor is always close by.
local CAPITALS = {
    Alliance = {
        { name = "Stormwind City", areaID = 1519, x = 61.0, y = 70.5 },
        { name = "Ironforge", areaID = 1537, x = 24.5, y = 74.5 },
        { name = "Darnassus", areaID = 1657, x = 56.2, y = 53.4 },
    },
    Horde = {
        { name = "Orgrimmar", areaID = 1637, x = 54.4, y = 64.6 },
        { name = "Undercity", areaID = 1497, x = 64.3, y = 48.6 },
        { name = "Thunder Bluff", areaID = 1638, x = 40.2, y = 51.4 },
    },
}

local routeCache

local function SitePoint(site)
    if site.point == nil then
        site.point = false
        local mapID = ns.Map.MapForArea(site.areaID, site.zone)
        if mapID then
            site.mapID = mapID
            site.point = Route.Point(mapID, site.x, site.y) or false
        end
    end
    return site.point or nil
end

--- The errands of one profession's plan: { kind, key, lo, hi, cap, items, ranks, recipes, cost, sites }.
-- lo / hi: the skill from which / by which the errand must be done (purchases: any time).
local function Errands(entry)
    local key, plan, list = entry.key, entry.plan, {}
    local ah = { kind = "ah", key = key, items = {}, cost = 0 }
    local supplies = { kind = "supplies", key = key, items = {}, cost = 0 }
    local vendorRecipes, usedAt = {}, {}
    for _, step in ipairs(plan.steps or {}) do
        if step.recipe and step.from then usedAt[step.recipe] = math.min(usedAt[step.recipe] or huge, step.from) end
    end
    local function Item(errand, id, count, cost, need, unit)
        errand.items[#errand.items + 1] = { id = id, n = count, cost = cost, need = need, unit = unit }
        errand.cost = errand.cost + (cost or 0)
    end
    for _, row in ipairs(plan.shopping or {}) do
        if row.kind ~= "craft" and not row.crossed and (row.toBuy or 0) > 0 then
            local count = math.ceil(row.toBuy - 0.001)
            if row.kind == "recipe" and row.how == "vendor" then
                vendorRecipes[#vendorRecipes + 1] = { recipe = row.recipe, id = row.id, cost = row.cost }
            elseif row.how == "vendor" then
                Item(supplies, row.id, count, row.cost, row.quantity, row.unit)
            else
                Item(ah, row.id, count, row.cost, row.quantity, row.unit) -- the Auction House, also for what has no price yet
            end
        end
    end
    local trainer = {}
    for _, step in ipairs(plan.steps or {}) do
        if step.kind == "tool" and not step.recipe and step.buyHow then
            Item(step.buyHow == "vendor" and supplies or ah, step.item, 1, step.each)
        elseif step.kind == "train" then
            trainer[#trainer + 1] = { lo = step.rank.skill or 1, hi = step.at, cap = step.rank.cap,
                rank = step.rank }
        end
        local recipe = step.recipe
        if recipe and (step.kind == "craft" and step.firstUse or step.kind == "tool" or step.kind == "prep")
            and recipe.source == "trainer" and not recipe.known then
            local learnAt = recipe.orange or 1
            trainer[#trainer + 1] = { lo = learnAt, hi = math.max(learnAt, step.from),
                cap = math.min(300, learnAt + 1), recipe = recipe, cost = recipe.trainerCost }
        end
    end
    if #ah.items > 0 then list[#list + 1] = ah end
    if #supplies.items > 0 then list[#list + 1] = supplies end
    for _, buy in ipairs(vendorRecipes) do
        list[#list + 1] = { kind = "recipe", key = key, items = { { id = buy.id, n = 1, cost = buy.cost } },
            cost = buy.cost or 0, recipe = buy.recipe, needAt = (usedAt[buy.recipe] or 0) + 1 }
    end
    -- trainer visits: as few as possible (each goes as late as the first lesson still waiting allows)
    table.sort(trainer, function(a, b) return a.hi < b.hi end)
    local visits, at = {}, nil
    local function Visit(skill)
        local visit = { kind = "train", key = key, at = skill, cap = 1, ranks = {}, recipes = {}, cost = 0 }
        visits[#visits + 1] = visit
        return visit
    end
    local first
    for _, lesson in ipairs(trainer) do
        if lesson.lo <= entry.from then
            first = first or Visit(entry.from)
            lesson.visit = first
        end
    end
    for _, lesson in ipairs(trainer) do
        if not lesson.visit then
            if not at or lesson.lo > at.at then at = Visit(lesson.hi) end
            lesson.visit = at
        end
    end
    for _, lesson in ipairs(trainer) do
        local visit = lesson.visit
        visit.cap = math.max(visit.cap, lesson.cap)
        if lesson.rank then visit.ranks[#visit.ranks + 1] = lesson.rank end
        if lesson.recipe then visit.recipes[#visit.recipes + 1] = lesson.recipe end
        visit.cost = visit.cost + (lesson.cost or 0)
    end
    return list, visits
end

--- A trainer visit as errands: ranks that come from a book or a quest go to their own NPC.
local function SplitVisit(visit)
    local list, ranks, cap = {}, {}, 1
    for _, rank in ipairs(visit.ranks) do
        local source = ns.Prof.RankSource(visit.key, rank.cap)
        if source then
            local items = {}
            for _, bring in ipairs(source.bring or {}) do items[#items + 1] = { id = bring[1], n = bring[2], bring = true } end
            list[#list + 1] = { kind = "rank", key = visit.key, rank = rank, cap = rank.cap, source = source, items = items,
                cost = source.cost or 0 }
        else
            ranks[#ranks + 1] = rank
            cap = math.max(cap, rank.cap)
        end
    end
    for _, recipe in ipairs(visit.recipes) do cap = math.max(cap, math.min(300, (recipe.orange or 1) + 1)) end
    if #ranks > 0 or #visit.recipes > 0 then
        visit.ranks, visit.cap = ranks, cap
        list[#list + 1] = visit
    end
    return list
end

--- Places where an errand can be done. Sites are shared between errands (same key).
local function SitesFor(errand, sites)
    local Prof = ns.Prof
    local found = {}
    local function Add(siteKey, make)
        local site = sites[siteKey]
        if not site then
            site = make()
            site.siteKey = siteKey
            sites[siteKey] = site
        end
        if SitePoint(site) then found[#found + 1] = site end
    end
    local function NPCSite(npc)
        if not npc or not npc.x or npc.x <= 0 then return end
        Add("npc:" .. npc.id, function()
            return { kind = "npc", name = npc.name, zone = npc.zone, areaID = npc.zoneID,
                x = npc.x / 100, y = npc.y / 100, npc = npc }
        end)
    end
    if errand.kind == "ah" or errand.kind == "supplies" then
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        for _, city in ipairs(CAPITALS[faction == "Horde" and "Horde" or "Alliance"]) do
            Add("city:" .. city.areaID, function()
                return { kind = "city", name = city.name, zone = city.name, areaID = city.areaID,
                    x = city.x / 100, y = city.y / 100, approx = true }
            end)
        end
    elseif errand.kind == "recipe" then
        for _, npc in ipairs(Prof.Vendors(errand.key, errand.recipe)) do NPCSite(npc) end
    elseif errand.kind == "train" then
        for _, npc in ipairs(Prof.Trainers(errand.key, errand.cap, #errand.ranks > 0)) do NPCSite(npc) end
    elseif errand.kind == "rank" then
        for _, npc in ipairs(Prof.Trainers(errand.key, errand.cap, true)) do NPCSite(npc) end
    end
    if errand.only then
        for index = #found, 1, -1 do
            if not errand.only[found[index]] then table.remove(found, index) end
        end
    end
    return found
end

--- One profession's errands trip by trip: { { errands, at, reach }, ... }.
-- at: the skill to craft up to before the trip (nil for the first); reach: the skill after it.
-- All its lessons are merged into one trainer visit ("stay") with the crafting in between done
-- there: stay.groups = { { ranks, recipes, craftTo }, ... }. errand.after lists the errands that
-- have to be done before it: what is crafted at the trainer has to be bought first.
local function Segments(entry, list, visits, sites)
    local trips = { { errands = list, reach = entry.from } }
    local trip, stay = trips[1], nil
    local goods = {} -- what crafting on may need: materials, recipes, books and quest ranks
    for _, errand in ipairs(list) do goods[#goods + 1] = errand end
    local function NewTrip(at)
        trip, stay = { errands = {}, at = at, reach = at }, nil
        trips[#trips + 1] = trip
    end
    local function Needs(errand, at)
        errand.after = errand.after or {}
        for _, good in ipairs(goods) do
            if good ~= errand and (good.needAt or 0) <= at then errand.after[good] = true end
        end
    end
    for _, visit in ipairs(visits) do
        local at = visit.at
        for _, piece in ipairs(SplitVisit(visit)) do
            if piece.kind == "rank" and piece.source.how == "book" then
                -- the book can be bought long before the skill to read it
                piece.needAt = at
                list[#list + 1] = piece
                goods[#goods + 1] = piece
            elseif piece.kind == "rank" then
                if stay then
                    -- the quest giver may also be a trainer: then everything happens there
                    local own, shared = {}, nil
                    for _, site in ipairs(SitesFor(stay, sites)) do own[site] = true end
                    for _, site in ipairs(SitesFor(piece, sites)) do
                        if own[site] then shared = shared or {}; shared[site] = true end
                    end
                    if shared then stay.only, piece.only = shared, shared else NewTrip(at) end
                end
                if at > trip.reach then piece.craftTo, trip.reach = at, at end
                if at > entry.from or piece.source.bring then Needs(piece, at) end
                piece.needAt = at
                trip.errands[#trip.errands + 1] = piece
                goods[#goods + 1] = piece
            else
                if stay then
                    local ranks = {}
                    for _, rank in ipairs(stay.ranks) do ranks[#ranks + 1] = rank end
                    for _, rank in ipairs(piece.ranks) do ranks[#ranks + 1] = rank end
                    local both = { kind = "train", key = entry.key, cap = math.max(stay.cap, piece.cap), ranks = ranks,
                        only = stay.only }
                    if #SitesFor(both, sites) > 0 or #SitesFor(stay, sites) == 0 then
                        stay.cap, stay.ranks, stay.cost = both.cap, ranks, stay.cost + piece.cost
                        for _, recipe in ipairs(piece.recipes) do stay.recipes[#stay.recipes + 1] = recipe end
                    else
                        NewTrip(at)
                    end
                end
                if not stay then
                    stay = { kind = "train", key = entry.key, cap = piece.cap, ranks = piece.ranks, recipes = {},
                        cost = piece.cost, groups = {} }
                    for _, recipe in ipairs(piece.recipes) do stay.recipes[#stay.recipes + 1] = recipe end
                    trip.errands[#trip.errands + 1] = stay
                end
                local group = { ranks = piece.ranks, recipes = piece.recipes }
                if at > trip.reach then group.craftTo, trip.reach = at, at end
                stay.groups[#stay.groups + 1] = group
                if at > entry.from then Needs(stay, at) end
            end
        end
    end
    return trips
end

--- Picks the places for a trip's errands and orders them, starting at `start` (may be nil).
local function PlanTrip(errands, start, network, sites)
    local legMemo = {}
    local function LegBetween(a, b)
        if a == b then return { mode = "ground", seconds = 0, segments = {} } end
        local row = legMemo[a]
        if not row then row = {}; legMemo[a] = row end
        local leg = row[b]
        if not leg then
            local from = a == "start" and start or SitePoint(a)
            if a == "start" and not start then
                leg = { mode = "ground", seconds = 0, segments = {} }
            else
                leg = Leg(from, SitePoint(b), network)
            end
            row[b] = leg
        end
        return leg
    end
    local function Cost(a, b) return LegBetween(a, b).seconds end

    local coverage, open, missing = {}, {}, {}
    for _, errand in ipairs(errands) do
        errand.sites = SitesFor(errand, sites)
        if #errand.sites == 0 then
            missing[#missing + 1] = errand
        else
            open[errand] = true
            for _, site in ipairs(errand.sites) do
                coverage[site] = coverage[site] or {}
                coverage[site][#coverage[site] + 1] = errand
            end
        end
    end

    -- greedy: the place that adds the least travel per errand it settles, inserted where it fits best
    local tour = {}
    local function Insertion(site)
        local best, bestAt = huge, 1
        for position = 1, #tour + 1 do
            local before = position == 1 and "start" or tour[position - 1]
            local after = tour[position]
            local added = Cost(before, site) + (after and (Cost(site, after) - Cost(before, after)) or 0)
            if added < best then best, bestAt = added, position end
        end
        return best, bestAt
    end
    while next(open) do
        local pick, pickAt, pickScore
        for site, list in pairs(coverage) do
            local settles = 0
            for _, errand in ipairs(list) do if open[errand] then settles = settles + 1 end end
            if settles > 0 then
                local added, position = Insertion(site)
                local score = (added + 1) / settles
                if not pickScore or score < pickScore then pick, pickAt, pickScore = site, position, score end
            end
        end
        if not pick then break end
        table.insert(tour, pickAt, pick)
        for _, errand in ipairs(coverage[pick]) do open[errand] = nil end
    end

    -- which place of a tour settles each errand (the first that can)
    local function Assign(places)
        local assigned = {}
        for _, errand in ipairs(errands) do
            for index, site in ipairs(places) do
                for _, candidate in ipairs(errand.sites) do
                    if candidate == site then assigned[errand] = index break end
                end
                if assigned[errand] then break end
            end
        end
        return assigned
    end
    -- best order of some places, minding what has to be done before what; nil when none is under limit
    local function Arrange(places, limit)
        local count, cost, before = #places, {}, {}
        for i = 0, count do
            cost[i] = {}
            for j = 1, count do
                cost[i][j] = i == j and 0 or Cost(i == 0 and "start" or places[i], places[j])
            end
        end
        local assigned = Assign(places)
        for errand, index in pairs(assigned) do
            for needed in pairs(errand.after or {}) do
                local earlier = assigned[needed]
                if earlier and earlier ~= index then
                    before[index] = before[index] or {}
                    before[index][#before[index] + 1] = earlier
                end
            end
        end
        local order, total = Route.Order(count, cost, before, limit)
        if not order and not limit then order, total = Route.Order(count, cost) end -- they need each other
        if not order or (limit and total >= limit) then return nil end
        local ordered = {}
        for position, index in ipairs(order) do ordered[position] = places[index] end
        return ordered, total
    end
    local tourSeconds
    local function Reorder() tour, tourSeconds = Arrange(tour) end
    Reorder()
    local function Settled(without)
        for _, errand in ipairs(errands) do
            if #errand.sites > 0 then
                local ok = false
                for _, site in ipairs(tour) do
                    if site ~= without then
                        for _, candidate in ipairs(errand.sites) do
                            if candidate == site then ok = true break end
                        end
                    end
                    if ok then break end
                end
                if not ok then return false end
            end
        end
        return true
    end
    local dropped, any = true, false
    while dropped do
        dropped = false
        for index = #tour, 1, -1 do
            if Settled(tour[index]) then
                table.remove(tour, index)
                dropped, any = true, true
                break
            end
        end
    end
    if any then Reorder() end

    -- the places were picked without minding the order: try the other places for each one
    if #tour <= EXACT_LIMIT then
        for index = 1, #tour do
            local assigned, own = Assign(tour), {}
            for errand, at in pairs(assigned) do if at == index then own[#own + 1] = errand end end
            local better, betterSeconds
            for _, site in ipairs(own[1] and own[1].sites or {}) do
                local fits = site ~= tour[index]
                for _, place in ipairs(tour) do if place == site then fits = false end end
                for _, errand in ipairs(own) do
                    local can = false
                    for _, candidate in ipairs(errand.sites) do if candidate == site then can = true break end end
                    fits = fits and can
                end
                if fits then
                    local places = {}
                    for position, place in ipairs(tour) do places[position] = position == index and site or place end
                    local ordered, seconds = Arrange(places, (betterSeconds or tourSeconds) - 1)
                    if ordered then better, betterSeconds = ordered, seconds end
                end
            end
            if better then tour, tourSeconds = better, betterSeconds end
        end
    end

    -- every errand at the place of the trip that settles it
    local stops = {}
    for position, site in ipairs(tour) do
        stops[position] = { site = site, errands = {}, order = position, cost = 0,
            leg = LegBetween(position == 1 and "start" or tour[position - 1], site) }
    end
    local assigned = Assign(tour)
    for _, errand in ipairs(errands) do
        local stop = stops[assigned[errand]]
        if stop then
            stop.errands[#stop.errands + 1] = errand
            stop.cost = stop.cost + (errand.cost or 0)
        end
    end
    local seconds = 0
    for _, stop in ipairs(stops) do
        seconds = seconds + stop.leg.seconds -- the first one is 0 when the start is not known
        local site = stop.site
        stop.continent, stop.cx, stop.cy = site.point.continent, site.point.cx, site.point.cy
    end
    if not start and stops[1] then stops[1].leg = nil end
    return stops, seconds, missing
end

--- Builds the route for the professions given: { { key, from, to, plan }, ... }.
-- Result: { trips = { { index, craft = { { key, from, to } }, stops, seconds, cost, missing } },
--           seconds, cost, stops, flightCount, professions, time }
function ProfRoute.Compute(entries)
    local network = Route.Network()
    local sites = {}
    local result = { trips = {}, seconds = 0, cost = 0, stops = 0, flightCount = network.flightCount,
        professions = entries, time = time and time() or 0 }
    -- trip 1 now; another one only for what the first cannot settle (see Segments)
    local start = PlayerPoint()
    local plans = { { errands = {}, craft = {}, reach = {} } }
    for _, entry in ipairs(entries) do
        local list, visits = Errands(entry)
        for index, trip in ipairs(Segments(entry, list, visits, sites)) do
            plans[index] = plans[index] or { errands = {}, craft = {}, reach = {} }
            local plan = plans[index]
            for _, errand in ipairs(trip.errands) do plan.errands[#plan.errands + 1] = errand end
            if trip.at then plan.craft[#plan.craft + 1] = { key = entry.key, to = trip.at } end
            plan.reach[entry.key] = trip.reach
        end
    end
    -- crafting what is left after the last trip
    local finish = {}
    for _, entry in ipairs(entries) do finish[#finish + 1] = { key = entry.key, to = entry.to } end
    result.finish = finish

    local skill = {}
    for _, entry in ipairs(entries) do skill[entry.key] = entry.from end
    for index, trip in ipairs(plans) do
        if #trip.errands > 0 then
            local stops, seconds, missing = PlanTrip(trip.errands, start, network, sites)
            for _, step in ipairs(trip.craft) do
                step.from = skill[step.key]
            end
            for key, reach in pairs(trip.reach) do skill[key] = reach end
            local cost = 0
            for _, stop in ipairs(stops) do cost = cost + stop.cost end
            local entry = { index = #result.trips + 1, craft = trip.craft, stops = stops, seconds = seconds,
                cost = cost, missing = missing, now = index == 1 }
            result.trips[#result.trips + 1] = entry
            result.seconds = result.seconds + seconds
            result.cost = result.cost + cost
            result.stops = result.stops + #stops
            if stops[#stops] then start = stops[#stops].site.point end
        end
    end
    for _, step in ipairs(finish) do step.from = skill[step.key] end
    routeCache = result
    return result
end

function ProfRoute.Get() return routeCache end
function ProfRoute.Invalidate() routeCache = nil end
