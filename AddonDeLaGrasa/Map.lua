-- Addon de la grasa - delivery locations, world map pins and waypoints
local ADDON, ns = ...
local L = ns.L

local Map = {}
ns.Map = Map

local pcall, type, ipairs, pairs, format = pcall, type, ipairs, pairs, string.format

local MAX_MAP_ID = 3000
local ZONE_TYPE = (Enum and Enum.UIMapType and Enum.UIMapType.Zone) or 3
local PIN_SIZE = 22
local CONTINENT_TYPE = (Enum and Enum.UIMapType and Enum.UIMapType.Continent) or 2
local PIN_TEXTURE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\circle"
local PIN_TEXTURE_APPROX = "Interface\\AddOns\\" .. ADDON .. "\\Media\\ring"
Map.PIN_TEXTURE, Map.PIN_TEXTURE_APPROX = PIN_TEXTURE, PIN_TEXTURE_APPROX

------------------------------------------------------------------------
-- Zone resolution
------------------------------------------------------------------------
local zoneIndex -- [map name] = uiMapID, zone-type maps only
local zoneMaps -- array of zone uiMapIDs
local resolved = {} -- [zoneKey] = { mapID = n or false, name = string }

local function GetMapInfo(mapID)
    if not (C_Map and C_Map.GetMapInfo) or type(mapID) ~= "number" then return nil end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    if ok and type(info) == "table" then return info end
    return nil
end

local function BuildZoneIndex()
    if zoneIndex then return end
    zoneIndex, zoneMaps = {}, {}
    for mapID = 1, MAX_MAP_ID do
        local info = GetMapInfo(mapID)
        if info and info.mapType == ZONE_TYPE and info.name then
            zoneMaps[#zoneMaps + 1] = mapID
            if not zoneIndex[info.name] then zoneIndex[info.name] = mapID end
        end
    end
end

local function LocalizedAreaName(areaID)
    if areaID and C_Map and C_Map.GetAreaInfo then
        local ok, name = pcall(C_Map.GetAreaInfo, areaID)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    return nil
end

--- Resolves a zone key from Data.lua to a uiMapID valid on this client.
local function ResolveZone(zoneKey)
    local cached = resolved[zoneKey]
    if cached then return cached end
    local zone = ns.Zones[zoneKey]
    cached = { mapID = false, name = zone and zone.name or nil }
    resolved[zoneKey] = cached
    if not zone then return cached end

    local localized = LocalizedAreaName(zone.areaID)
    if localized then cached.name = localized end

    -- 1. the Classic uiMapID, trusted only when its name matches
    local info = GetMapInfo(zone.mapID)
    if info and info.name and (info.name == localized or info.name == zone.name) then
        cached.mapID = zone.mapID
        cached.name = info.name
        return cached
    end
    -- 2. search every zone map by name
    BuildZoneIndex()
    local found = (localized and zoneIndex[localized]) or zoneIndex[zone.name]
    if found then
        cached.mapID = found
        local foundInfo = GetMapInfo(found)
        if foundInfo and foundInfo.name then cached.name = foundInfo.name end
    end
    return cached
end

--- uiMapID of a zone key from Data.lua on this client, or nil.
function Map.ZoneMapID(zoneKey)
    return ResolveZone(zoneKey).mapID or nil
end

--- Returns { mapID, x, y (0-1), npc, zoneName } for a writ; fields may be nil.
function Map.GetLocation(writ)
    local location = { npc = writ.npc }
    if writ.zone then
        local zone = ResolveZone(writ.zone)
        location.zoneName = zone.name
        location.mapID = zone.mapID or nil
        if writ.x and location.mapID then
            location.x, location.y = writ.x / 100, writ.y / 100
        end
    end
    if not location.x then
        local learned = ns.db and ns.db.learned[writ.id]
        if learned and learned.m and learned.x and learned.y then
            local info = GetMapInfo(learned.m)
            if info then
                location.mapID, location.x, location.y = learned.m, learned.x, learned.y
                location.zoneName = info.name or location.zoneName
            end
        end
    end
    return location
end

------------------------------------------------------------------------
-- Learning delivery spots from the player's own quest log
------------------------------------------------------------------------
local function QuestSpotOnMap(mapID, questID)
    if not (C_QuestLog and C_QuestLog.GetQuestsOnMap) then return nil end
    local ok, quests = pcall(C_QuestLog.GetQuestsOnMap, mapID)
    if not ok or type(quests) ~= "table" then return nil end
    for _, quest in ipairs(quests) do
        if quest.questID == questID and type(quest.x) == "number" and type(quest.y) == "number"
            and quest.x > 0 and quest.y > 0 and quest.x <= 1 and quest.y <= 1 then
            return quest.x, quest.y
        end
    end
    return nil
end

--- Stores the map position the game shows for writ quests in the log whose
--- coordinates are not bundled. Returns true when something new was learned.
local lastAttempt = {} -- [writ itemID] = time of the last failed lookup
local RETRY_SECONDS = 30

function Map.LearnFromQuestLog()
    if not ns.db then return false end
    local learnedAny = false
    local now = GetTime and GetTime() or 0
    for _, writ in ipairs(ns.Writs) do
        if not writ.x and not ns.db.learned[writ.id]
            and (not lastAttempt[writ.id] or now - lastAttempt[writ.id] >= RETRY_SECONDS)
            and ns.IsOnQuest(writ.quest) then
            lastAttempt[writ.id] = now
            local mapID, x, y
            if writ.zone then
                local zone = ResolveZone(writ.zone)
                if zone.mapID then
                    x, y = QuestSpotOnMap(zone.mapID, writ.quest)
                    if x then mapID = zone.mapID end
                end
            end
            if not mapID then
                BuildZoneIndex()
                for _, candidate in ipairs(zoneMaps) do
                    x, y = QuestSpotOnMap(candidate, writ.quest)
                    if x then
                        mapID = candidate
                        break
                    end
                end
            end
            if mapID then
                ns.db.learned[writ.id] = { m = mapID, x = x, y = y }
                learnedAny = true
                local info = GetMapInfo(mapID)
                ns.Print(format(L.MSG_LEARNED, ns.ItemName(writ.item, writ.itemName),
                    info and info.name or "?", x * 100, y * 100))
            end
        end
    end
    return learnedAny
end

------------------------------------------------------------------------
-- Selected deliveries grouped by spot
------------------------------------------------------------------------
-- includeApprox adds one spot at the centre of the zone for deliveries whose
-- zone is known but whose exact coordinates are not.
local function CollectSpots(includeApprox)
    local spots, byKey = {}, {}
    if not ns.char then return spots end
    for writID in pairs(ns.char.selected) do
        local writ = ns.WritByID[writID]
        if writ then
            local location = Map.GetLocation(writ)
            if location.mapID and location.x then
                local key = format("%d:%.3f:%.3f", location.mapID, location.x, location.y)
                local spot = byKey[key]
                if not spot then
                    spot = { mapID = location.mapID, x = location.x, y = location.y,
                        npc = location.npc, zoneName = location.zoneName, writs = {} }
                    byKey[key] = spot
                    spots[#spots + 1] = spot
                end
                spot.writs[#spot.writs + 1] = writ
            elseif includeApprox and location.mapID then
                local key = location.mapID .. ":approx"
                local spot = byKey[key]
                if not spot then
                    spot = { mapID = location.mapID, x = 0.5, y = 0.5, approx = true,
                        zoneName = location.zoneName, writs = {} }
                    byKey[key] = spot
                    spots[#spots + 1] = spot
                end
                spot.writs[#spot.writs + 1] = writ
            end
        end
    end
    return spots
end
Map.CollectSpots = CollectSpots

--- Returns the continent map that contains mapID, plus its name.
function Map.ContinentOf(mapID)
    for _ = 1, 6 do
        local info = GetMapInfo(mapID)
        if not info then return nil end
        if info.mapType == CONTINENT_TYPE then return mapID, info.name end
        mapID = info.parentMapID
    end
    return nil
end

local continents
--- Continents that contain at least one delivery zone: { { mapID, name }, ... }
function Map.GetContinents()
    if continents then return continents end
    local found, seen, keys = {}, {}, {}
    for key in pairs(ns.Zones) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local zone = ResolveZone(key)
        if zone.mapID then
            local continentID, name = Map.ContinentOf(zone.mapID)
            if continentID and not seen[continentID] then
                seen[continentID] = true
                found[#found + 1] = { mapID = continentID, name = name or "?" }
            end
        end
    end
    table.sort(found, function(a, b) return a.name < b.name end)
    if #found > 0 then continents = found end
    return found
end

function Map.MapName(mapID)
    local info = GetMapInfo(mapID)
    return info and info.name or nil
end

------------------------------------------------------------------------
-- World map pins
------------------------------------------------------------------------
local pins = {}
local hooked = false

local function Translate(spot, targetMapID)
    if spot.mapID == targetMapID then return spot.x, spot.y end
    local targetInfo = GetMapInfo(targetMapID)
    -- only project a zone onto its own continent map, never onto a neighbouring
    -- zone or another continent (the conversion would return meaningless numbers)
    if not targetInfo or targetInfo.mapType ~= CONTINENT_TYPE then return nil end
    if Map.ContinentOf(spot.mapID) ~= targetMapID then return nil end
    if not (C_Map.GetWorldPosFromMapPos and C_Map.GetMapPosFromWorldPos and CreateVector2D) then return nil end
    local ok, continentID, worldPos = pcall(C_Map.GetWorldPosFromMapPos, spot.mapID, CreateVector2D(spot.x, spot.y))
    if not ok or not continentID or not worldPos then return nil end
    local ok2, _, mapPos = pcall(C_Map.GetMapPosFromWorldPos, continentID, worldPos, targetMapID)
    if not ok2 or not mapPos then return nil end
    local x, y = mapPos.x, mapPos.y
    if type(x) ~= "number" or type(y) ~= "number" then return nil end
    if x < 0 or x > 1 or y < 0 or y > 1 then return nil end
    return x, y
end

--- A waypoint at x, y (0-1) of a map: TomTom's when it is installed, else the game's own map
-- pin. Returns true when one was set.
local function PointTo(mapID, x, y, title)
    if TomTom and type(TomTom.AddWaypoint) == "function" then
        local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, x, y,
            { title = title, persistent = false, minimap = true, world = true, from = "Addon de la grasa" })
        return ok
    end
    if C_Map and C_Map.SetUserWaypoint and C_Map.CanSetUserWaypointOnMap and UiMapPoint
        and UiMapPoint.CreateFromCoordinates then
        local ok, allowed = pcall(C_Map.CanSetUserWaypointOnMap, mapID)
        if ok and allowed then
            local set = pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(mapID, x, y))
            if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
                pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
            end
            return set
        end
    end
    return false
end

local function SetWaypoint(spot)
    if spot.approx then return end
    PointTo(spot.mapID, spot.x, spot.y, spot.npc or ns.ItemName(spot.writs[1].item, spot.writs[1].itemName))
end

--- uiMapID of a zone given by its area ID (AreaTable, as in ProfSources.lua) and English name.
function Map.MapForArea(areaID, englishName)
    BuildZoneIndex()
    local localized = LocalizedAreaName(areaID)
    return (localized and zoneIndex[localized]) or (englishName and zoneIndex[englishName]) or nil
end

--- Waypoint to an NPC of the professions data (x, y 0-100). Returns true when one was set.
function Map.WaypointToNPC(npc)
    if not npc or not npc.x or npc.x <= 0 then return false end
    local mapID = Map.MapForArea(npc.zoneID, npc.zone)
    if not mapID then return false end
    return PointTo(mapID, npc.x / 100, npc.y / 100, npc.name)
end

local function PinOnEnter(self)
    local spot = self.spot
    if not spot or not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(spot.npc or spot.zoneName or L.COL_DEST, 0.95, 0.76, 0.31)
    if spot.approx then
        GameTooltip:AddLine(L.PIN_APPROX, 0.75, 0.78, 0.83, true)
    elseif spot.zoneName then
        GameTooltip:AddLine(format("%s  %.1f, %.1f", spot.zoneName, spot.x * 100, spot.y * 100), 0.75, 0.78, 0.83)
    end
    for _, writ in ipairs(spot.writs) do
        local name = ns.ItemName(writ.item, writ.itemName)
        if writ.qty > 1 then name = writ.qty .. " x " .. name end
        if spot.approx and writ.npc then name = name .. "  (" .. writ.npc .. ")" end
        GameTooltip:AddDoubleLine(name, "+" .. writ.rep, 1, 1, 1, 0.45, 0.85, 0.45)
    end
    if not spot.approx then GameTooltip:AddLine(L.TT_PIN_CLICK, 0.55, 0.58, 0.63) end
    GameTooltip:Show()
end

local function PinOnLeave()
    if GameTooltip then GameTooltip:Hide() end
end
Map.Translate, Map.SetWaypoint, Map.PinOnEnter, Map.PinOnLeave = Translate, SetWaypoint, PinOnEnter, PinOnLeave

local function AcquirePin(index, canvas)
    local pin = pins[index]
    if not pin then
        pin = CreateFrame("Button", nil, canvas)
        pin:SetSize(PIN_SIZE, PIN_SIZE)
        pin.backing = pin:CreateTexture(nil, "BACKGROUND")
        pin.backing:SetTexture(PIN_TEXTURE)
        pin.backing:SetVertexColor(0, 0, 0, 0.85)
        pin.backing:SetPoint("TOPLEFT", -2, 2)
        pin.backing:SetPoint("BOTTOMRIGHT", 2, -2)
        pin.icon = pin:CreateTexture(nil, "ARTWORK")
        pin.icon:SetAllPoints()
        pin.icon:SetTexture(PIN_TEXTURE)
        pin.icon:SetVertexColor(0.949, 0.757, 0.306, 1)
        pin.count = pin:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        pin.count:SetPoint("CENTER", 0, 0)
        pin.count:SetTextColor(0.1, 0.08, 0.02)
        pin.count:SetShadowColor(0, 0, 0, 0)
        pin:SetScript("OnEnter", PinOnEnter)
        pin:SetScript("OnLeave", PinOnLeave)
        pin:SetScript("OnClick", function(self) if self.spot then SetWaypoint(self.spot) end end)
        pins[index] = pin
    end
    if pin:GetParent() ~= canvas then pin:SetParent(canvas) end
    return pin
end

local function HideAllPins()
    for _, pin in ipairs(pins) do
        pin:Hide()
        pin.spot = nil
    end
end

--- Repositions the pins for the map the player is currently looking at.
function Map.Refresh()
    if not WorldMapFrame or not WorldMapFrame.GetCanvas then return end
    HideAllPins()
    if not ns.db or not ns.db.mapPins then return end
    if not WorldMapFrame:IsShown() then return end
    local mapID = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
    local canvas = WorldMapFrame:GetCanvas()
    if not mapID or not canvas then return end

    local width, height = canvas:GetWidth(), canvas:GetHeight()
    if not width or not height or width <= 0 or height <= 0 then return end
    local canvasScale = (WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale()) or 1
    if type(canvasScale) ~= "number" or canvasScale <= 0 then canvasScale = 1 end
    local pinScale = 1 / canvasScale
    local level = math.min((canvas:GetFrameLevel() or 0) + 2000, 9000)

    local used = 0
    for _, spot in ipairs(CollectSpots(true)) do
        local x, y = Translate(spot, mapID)
        if x then
            used = used + 1
            local pin = AcquirePin(used, canvas)
            pin.spot = spot
            pin.icon:SetTexture(spot.approx and PIN_TEXTURE_APPROX or PIN_TEXTURE)
            pin:SetAlpha(spot.approx and 0.75 or 1)
            pin:SetScale(pinScale)
            pin:SetFrameLevel(level)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", canvas, "TOPLEFT", (x * width) / pinScale, -(y * height) / pinScale)
            pin.count:SetText(tostring(#spot.writs))
            if spot.approx then pin.count:SetTextColor(0.949, 0.757, 0.306) else pin.count:SetTextColor(0.1, 0.08, 0.02) end
            pin:Show()
        end
    end
end

local function SafeRefresh()
    pcall(Map.Refresh)
end

function Map.Init()
    if hooked or not WorldMapFrame then return end
    hooked = true
    if WorldMapFrame.HookScript then
        WorldMapFrame:HookScript("OnShow", SafeRefresh)
        WorldMapFrame:HookScript("OnHide", HideAllPins)
    end
    if hooksecurefunc then
        if type(WorldMapFrame.OnMapChanged) == "function" then
            hooksecurefunc(WorldMapFrame, "OnMapChanged", SafeRefresh)
        end
        if type(WorldMapFrame.OnCanvasScaleChanged) == "function" then
            hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", SafeRefresh)
        end
    end
end

------------------------------------------------------------------------
-- Opening the map and TomTom export (both only on an explicit click)
------------------------------------------------------------------------
function Map.Open(mapID)
    if not mapID then
        ns.Print(L.MSG_NO_MAP)
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        ns.Print(L.MSG_COMBAT)
        return
    end
    if type(OpenWorldMap) == "function" then
        pcall(OpenWorldMap, mapID)
    elseif WorldMapFrame and WorldMapFrame.SetMapID then
        if not WorldMapFrame:IsShown() and type(ToggleWorldMap) == "function" then pcall(ToggleWorldMap) end
        pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
    end
    SafeRefresh()
end

local tomtomWaypoints = {}
local tomtomActive = false

--- True after the player sent the route to TomTom (until it is cleared).
function Map.TomTomActive()
    return tomtomActive and Map.HasTomTom()
end

function Map.HasTomTom()
    return TomTom and type(TomTom.AddWaypoint) == "function" and true or false
end

function Map.ClearTomTom()
    if TomTom and type(TomTom.RemoveWaypoint) == "function" then
        for _, uid in ipairs(tomtomWaypoints) do pcall(TomTom.RemoveWaypoint, TomTom, uid) end
    end
    for index = #tomtomWaypoints, 1, -1 do tomtomWaypoints[index] = nil end
end

--- Sends one TomTom waypoint per selected delivery spot. Returns the count.
function Map.SendToTomTom()
    if not Map.HasTomTom() then return nil end
    Map.ClearTomTom()
    tomtomActive = true
    local sent = 0
    for _, spot in ipairs(CollectSpots()) do
        local names = {}
        for _, writ in ipairs(spot.writs) do names[#names + 1] = ns.ItemName(writ.item, writ.itemName) end
        local title = (spot.npc and (spot.npc .. ": ") or "") .. table.concat(names, ", ")
        local ok, uid = pcall(TomTom.AddWaypoint, TomTom, spot.mapID, spot.x, spot.y,
            { title = title, persistent = false, minimap = true, world = true, from = "Addon de la grasa" })
        if ok then
            sent = sent + 1
            if uid then tomtomWaypoints[#tomtomWaypoints + 1] = uid end
        end
    end
    return sent
end

Map.PointTo = PointTo

--- Sends a list of points ({ mapID, x, y (0-1), title }) to TomTom, replacing the ones sent
-- before. Returns the count, or nil without TomTom.
function Map.SendPointsToTomTom(points)
    if not Map.HasTomTom() then return nil end
    Map.ClearTomTom()
    local sent = 0
    for _, point in ipairs(points) do
        local ok, uid = pcall(TomTom.AddWaypoint, TomTom, point.mapID, point.x, point.y,
            { title = point.title, persistent = false, minimap = true, world = true, from = "Addon de la grasa" })
        if ok then
            sent = sent + 1
            if uid then tomtomWaypoints[#tomtomWaypoints + 1] = uid end
        end
    end
    return sent
end
