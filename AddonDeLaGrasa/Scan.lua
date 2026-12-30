-- Addon de la grasa - the add-on's own Auction House scans
--
-- Prices are read from the game itself, at the Auction House the player is
-- standing at, in the way Blizzard documents for it:
--   * one full list of the house through C_AuctionHouse.ReplicateItems(), asked
--     for when the house is opened (if the setting is on) or with the Scan
--     button, and never more than once every 15 minutes, which is also what the
--     game allows;
--   * whatever the player's own searches show in Blizzard's window (no extra
--     requests are sent for it).
-- Nothing is bought, posted or cancelled here. Each house is kept apart (your
-- faction's and the neutral one in Gadgetzan, Booty Bay and Everlook), which is
-- what the cross-house flips compare.
local ADDON, ns = ...
local L = ns.L

local Scan = {}
ns.Scan = Scan

local floor, max, min, ipairs, pairs, type, pcall, time, sort, tonumber, format, concat =
    math.floor, math.max, math.min, ipairs, pairs, type, pcall, time, table.sort, tonumber, string.format, table.concat

local AH = C_AuctionHouse
local COOLDOWN = 15 * 60 -- the game allows one full list every 15 minutes
local CHUNK = 1500 -- auctions read per frame, at most
local FRAME_BUDGET = 6 -- milliseconds of reading per frame, so the game keeps its frame rate
local LEVELS = 6 -- cheapest price levels kept per item
local VENDOR_LEVELS = 40 -- price levels kept per item when it sells near its vendor price
local DAY = 86400
local HISTORY_DAYS = 60
local FRESH = 24 * 3600 -- older than this, a scanned price is not used

-- Zones whose only Auction House is a neutral one (Blackwater Auction House)
local NEUTRAL_ZONES = {
    [1446] = "Gadgetzan", -- Tanaris
    [1434] = "Booty Bay", -- Stranglethorn Vale
    [1452] = "Everlook", -- Winterspring
}
Scan.NEUTRAL_ZONES = NEUTRAL_ZONES
Scan.CUT = { faction = 0.05, neutral = 0.15 }
Scan.DEPOSIT_FACTOR = { faction = 1, neutral = 5 } -- neutral houses ask five times the deposit
Scan.COOLDOWN = COOLDOWN

local state = {
    open = false,       -- the Auction House window is open
    house = nil,        -- key of the open house
    kind = nil,         -- "faction" | "neutral" | "other"
    pending = false,    -- waiting for the full list
    reading = false,    -- reading the full list
    progress = 0,
    total = 0,
}
Scan.state = state

------------------------------------------------------------------------
-- Which house
------------------------------------------------------------------------
local function ZoneMap()
    if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok then return nil end
    -- climb to the zone (Booty Bay or a building can be its own small map)
    for _ = 1, 4 do
        if not mapID or NEUTRAL_ZONES[mapID] then return mapID end
        local okInfo, info = pcall(C_Map.GetMapInfo, mapID)
        if not okInfo or not info then return mapID end
        if info.mapType == 3 or not info.parentMapID or info.parentMapID == 0 then return mapID end
        mapID = info.parentMapID
    end
    return mapID
end

local function Realm()
    return (GetRealmName and GetRealmName()) or "?"
end

local function PlayerFaction()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    return (faction == "Horde" or faction == "Alliance") and faction or "Alliance"
end
Scan.PlayerFaction = PlayerFaction

--- Key of a house: "<realm>|Alliance", "<realm>|Horde", "<realm>|Neutral" or "<realm>|Other".
function Scan.Key(kind, faction)
    if kind == "neutral" then return Realm() .. "|Neutral" end
    if kind == "other" then return Realm() .. "|Other" end
    return Realm() .. "|" .. (faction or PlayerFaction())
end

--- The house the player has open now: key, kind.
local function Detect()
    if NEUTRAL_ZONES[ZoneMap() or 0] then return Scan.Key("neutral"), "neutral" end
    local npc = UnitFactionGroup and UnitFactionGroup("npc")
    if npc == "Alliance" or npc == "Horde" then
        -- your own side's house (an auctioneer of the other side would not talk to you)
        return Scan.Key("faction", npc), "faction"
    end
    if npc == nil then
        -- a house friendly to both sides outside the three goblin towns (e.g. Valanaar): kept apart
        return Scan.Key("other"), "other"
    end
    return Scan.Key("faction"), "faction"
end

------------------------------------------------------------------------
-- Storage
------------------------------------------------------------------------
-- db.scans[key] = { t = last full list, items = { [itemID] = { m = min per unit,
--   q = units listed, l = "price:qty,..." cheapest levels, s = time seen,
--   c / r / k = quality, required level, "w" weapon / "a" armour: disenchantable gear only } } }
-- db.history[key][itemID] = { [day] = cheapest price that day }
local function Store()
    ns.db.scans = ns.db.scans or {}
    ns.db.ahHistory = ns.db.ahHistory or {}
    return ns.db.scans, ns.db.ahHistory
end

local function House(key)
    local scans = Store()
    scans[key] = scans[key] or { t = 0, items = {} }
    return scans[key]
end

function Scan.Today()
    return floor(time() / DAY)
end

-- Which items keep a daily history: the ones the add-on uses, and anything seen in
-- more than one house (the cross-house flip candidates).
Scan.interest = {}
function Scan.AddInterest(itemID) if itemID then Scan.interest[itemID] = true end end

local function KeepHistory(itemID, key)
    if Scan.interest[itemID] then return true end
    local db = ns.db
    if db.watch and db.watch[itemID] then return true end
    for _, id in ipairs(db.recent or {}) do if id == itemID then return true end end
    local scans = Store()
    for otherKey, house in pairs(scans) do
        if otherKey ~= key and house.items[itemID] then return true end
    end
    return false
end

local function Record(key, itemID, price)
    local _, history = Store()
    history[key] = history[key] or {}
    local days = history[key][itemID]
    if not days then
        if not KeepHistory(itemID, key) then return end
        days = {}
        history[key][itemID] = days
    end
    local today = Scan.Today()
    if not days[today] or price < days[today] then days[today] = price end
end

local function Prune()
    local _, history = Store()
    local oldest = Scan.Today() - HISTORY_DAYS
    for _, items in pairs(history) do
        for itemID, days in pairs(items) do
            local any = false
            for day in pairs(days) do
                if day < oldest then days[day] = nil else any = true end
            end
            if not any then items[itemID] = nil end
        end
    end
end

--- Register what was seen of an item in the open house (from a search or a purchase window).
function Scan.Observe(itemID, unitPrice, quantity)
    if not (state.house and itemID and unitPrice and unitPrice > 0) then return end
    local house = House(state.house)
    local entry = house.items[itemID] or {}
    entry.m, entry.q, entry.s = unitPrice, quantity or entry.q, time()
    house.items[itemID] = entry
    Record(state.house, itemID, unitPrice)
end

------------------------------------------------------------------------
-- The full list
------------------------------------------------------------------------
local reader -- frame that reads the list a chunk per frame

-- Equipment the game lets an enchanter disenchant: weapons and armour that can be worn
-- (not shirts or tabards).
local GetItemInfoInstantFn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local NOT_DISENCHANTABLE = { INVTYPE_BODY = true, INVTYPE_TABARD = true, INVTYPE_NON_EQUIP_IGNORE = true, [""] = true }
local function Disenchantable(itemID)
    if not GetItemInfoInstantFn then return nil end
    local ok, _, _, _, equipLoc, _, classID = pcall(GetItemInfoInstantFn, itemID)
    if not ok or (classID ~= 2 and classID ~= 4) or NOT_DISENCHANTABLE[equipLoc or ""] then return nil end
    return classID == 2 and "w" or "a"
end
Scan.Disenchantable = Disenchantable

local function Finish(collected, meta)
    local house = House(state.house)
    local now = time()
    local items = {}
    local count = 0
    for itemID, levels in pairs(collected) do
        local prices = {}
        for price in pairs(levels) do prices[#prices + 1] = price end
        sort(prices)
        local total, parts = 0, {}
        for index, price in ipairs(prices) do
            total = total + levels[price]
            if index <= LEVELS then parts[#parts + 1] = price .. ":" .. levels[price] end
        end
        local entry = { m = prices[1], q = total, l = concat(parts, ","), s = now }
        -- green, blue or purple equipment: quality, required level and weapon/armour, which
        -- decide what it disenchants into (Professions.lua)
        local info = meta and meta[itemID]
        if info then
            local kind = Disenchantable(itemID)
            if kind then entry.c, entry.r, entry.k = info[1], info[2], kind end
        end
        -- listings up to a bit over the vendor price, all of them, for the vendor tab
        local vendor = ns.Market and ns.Market.Vendor and ns.Market.Vendor(itemID)
        if vendor and vendor > 0 then
            local limit = vendor * (1 + (ns.Market.VENDOR_NEAR or 0.25))
            if prices[1] <= limit then
                local near = {}
                for index, price in ipairs(prices) do
                    if price > limit or index > VENDOR_LEVELS then break end
                    near[#near + 1] = price .. ":" .. levels[price]
                end
                entry.v, entry.vl = vendor, concat(near, ",")
            end
        end
        items[itemID] = entry
        count = count + 1
    end
    house.items, house.t, house.count = items, now, count
    for itemID, entry in pairs(items) do Record(state.house, itemID, entry.m) end
    Prune()
    state.reading, state.pending = false, false
    ns.Print(format(L.SCAN_DONE, Scan.HouseName(state.kind), count))
    if ns.QueueRefresh then ns.QueueRefresh() end
    if Scan.onFinish then Scan.onFinish() end
end

local function StartReading()
    if state.reading or not (AH and AH.GetNumReplicateItems and AH.GetReplicateItemInfo) then return end
    local okCount, total = pcall(AH.GetNumReplicateItems)
    if not okCount or type(total) ~= "number" or total <= 0 then return end
    state.reading, state.total, state.progress = true, total, 0
    local collected, meta, index = {}, {}, 0
    reader = reader or CreateFrame("Frame")
    reader:SetScript("OnUpdate", function(self)
        if not state.open then
            -- the house was closed mid-way: the list is gone, keep what was there before
            self:SetScript("OnUpdate", nil)
            state.reading, state.pending = false, false
            return
        end
        local last = min(total - 1, index + CHUNK - 1)
        local started = debugprofilestop and debugprofilestop()
        for i = index, last do
            -- out of time for this frame: the rest waits for the next one
            if started and i > index and (i - index) % 100 == 0 and debugprofilestop() - started > FRAME_BUDGET then
                last = i - 1
                break
            end
            local ok, name, _, count, quality, _, level, _, _, _, buyout, _, _, _, _, _, _, itemID =
                pcall(AH.GetReplicateItemInfo, i)
            if ok and itemID and count and count > 0 and buyout and buyout > 0 then
                if quality and quality >= 2 and quality <= 4 and not meta[itemID] then
                    meta[itemID] = { quality, type(level) == "number" and level or 0 }
                end
                local unit = floor(buyout / count + 0.5)
                local levels = collected[itemID]
                if not levels then
                    levels = {}
                    collected[itemID] = levels
                    -- every item on sale teaches the index its name, new Forever items included
                    if name and name ~= "" and ns.Market and ns.Market.Learn and not ns.Market.Known(itemID) then
                        ns.Market.Learn(itemID, name, quality)
                    end
                end
                levels[unit] = (levels[unit] or 0) + count
            end
        end
        index = last + 1
        state.progress = index
        if index >= total then
            self:SetScript("OnUpdate", nil)
            Finish(collected, meta)
        end
    end)
end

--- Seconds until another full list may be asked for (0 when it can be).
function Scan.Cooldown()
    local last = ns.db and ns.db.lastReplicate or 0
    return max(0, COOLDOWN - (time() - last))
end

--- Ask the game for the whole list of the open house. Refuses inside the cooldown.
function Scan.Request()
    if not state.open or state.pending or state.reading then return false end
    if Scan.Cooldown() > 0 then return false end
    if not (AH and AH.ReplicateItems) then return false end
    local ok = pcall(AH.ReplicateItems)
    if not ok then return false end
    ns.db.lastReplicate = time()
    state.pending = true
    local asked = ns.db.lastReplicate
    -- if the list never arrives (another add-on asked first, or the game refused), stop waiting
    C_Timer.After(120, function()
        if state.pending and not state.reading and ns.db.lastReplicate == asked then state.pending = false end
    end)
    ns.Print(format(L.SCAN_STARTED, Scan.HouseName(state.kind)))
    return true
end

------------------------------------------------------------------------
-- Reading prices
------------------------------------------------------------------------
--- Display name of a house kind.
function Scan.HouseName(kind, faction)
    if kind == "neutral" then return L.HOUSE_NEUTRAL end
    if kind == "other" then return L.HOUSE_OTHER end
    local side = faction or PlayerFaction()
    return side == "Horde" and L.HOUSE_HORDE or L.HOUSE_ALLIANCE
end

--- Latest entry for an item at a house kind ("faction" / "neutral"): entry, age in seconds.
--- Every item of the last scan of a house, and how old that scan is (seconds).
function Scan.Items(kind)
    local house = Store()[Scan.Key(kind)]
    if not house or not house.items or (house.t or 0) == 0 then return nil end
    return house.items, time() - house.t
end

function Scan.Entry(itemID, kind)
    if not ns.db or not ns.db.scans then return nil end
    local house = ns.db.scans[Scan.Key(kind or "faction")]
    local entry = house and house.items[itemID]
    if not entry then return nil end
    return entry, time() - (entry.s or house.t or 0)
end

--- Age in seconds of a house's last full list, or nil if it was never scanned.
function Scan.Age(kind)
    local house = ns.db and ns.db.scans and ns.db.scans[Scan.Key(kind or "faction")]
    if not house or not house.t or house.t == 0 then return nil end
    return time() - house.t
end

function Scan.HasData(kind)
    if kind then return Scan.Age(kind) ~= nil end
    return Scan.Age("faction") ~= nil or Scan.Age("neutral") ~= nil
end

--- Cheapest price levels of an item at a house: { { price, qty }, ... } cheapest first.
function Scan.Levels(itemID, kind)
    local entry = Scan.Entry(itemID, kind)
    local levels = {}
    if not entry then return levels end
    if entry.l then
        for price, qty in entry.l:gmatch("(%d+):(%d+)") do
            levels[#levels + 1] = { tonumber(price), tonumber(qty) }
        end
    elseif entry.m then
        levels[1] = { entry.m, entry.q or 1 }
    end
    return levels
end

--- Daily cheapest prices of an item at a house: { { day, price }, ... } oldest first.
function Scan.History(itemID, kind)
    local list = {}
    local history = ns.db and ns.db.ahHistory and ns.db.ahHistory[Scan.Key(kind or "faction")]
    local days = history and history[itemID]
    if not days then return list end
    for day, price in pairs(days) do list[#list + 1] = { day, price } end
    sort(list, function(a, b) return a[1] < b[1] end)
    return list
end

local function Median(values)
    if #values == 0 then return nil end
    sort(values)
    local middle = floor((#values + 1) / 2)
    if #values % 2 == 1 then return values[middle] end
    return floor((values[middle] + values[middle + 1]) / 2 + 0.5)
end

--- Median of the daily cheapest prices over the last `days` days (needs `need` days of data).
function Scan.Median(itemID, kind, days, need)
    local since = Scan.Today() - days
    local values = {}
    for _, point in ipairs(Scan.History(itemID, kind)) do
        if point[1] > since then values[#values + 1] = point[2] end
    end
    if #values < (need or 1) then return nil end
    return Median(values)
end

--- A price from the add-on's own scans. what: "min" | "market" | "historical".
-- kind: "faction" | "neutral" | nil (the house chosen in the settings).
function Scan.Value(itemID, what, kind)
    kind = kind or (ns.db and ns.db.priceHouse) or "faction"
    if kind == "best" then
        local a = Scan.Value(itemID, what, "faction")
        local b = Scan.Value(itemID, what, "neutral")
        if a and b then return min(a, b) end
        return a or b
    end
    if what == "min" then
        local entry, age = Scan.Entry(itemID, kind)
        if entry and age <= FRESH then return entry.m end
        return nil
    elseif what == "market" then
        local median = Scan.Median(itemID, kind, 14, 2)
        if median then return median end
        local entry, age = Scan.Entry(itemID, kind)
        if entry and age <= FRESH then return entry.m end
        return nil
    elseif what == "historical" then
        return Scan.Median(itemID, kind, HISTORY_DAYS, 5)
    end
    return nil
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local events = CreateFrame("Frame")
local function SafeRegister(event) pcall(events.RegisterEvent, events, event) end

local function OnShow()
    state.open = true
    if not state.reading then state.pending = false end
    state.house, state.kind = Detect()
    if ns.db and ns.db.autoScan then
        -- a short wait so the house window is ready
        C_Timer.After(1, function()
            if state.open then Scan.Request() end
        end)
    end
    if ns.QueueRefresh then ns.QueueRefresh() end
end

local function OnBrowse()
    if not (AH and AH.GetBrowseResults and state.house) then return end
    local ok, results = pcall(AH.GetBrowseResults)
    if not ok or type(results) ~= "table" then return end
    for _, result in ipairs(results) do
        local itemID = result.itemKey and result.itemKey.itemID
        if itemID and result.minPrice and result.minPrice > 0 then
            Scan.Observe(itemID, result.minPrice, result.totalQuantity)
        end
    end
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        SafeRegister("AUCTION_HOUSE_SHOW")
        SafeRegister("AUCTION_HOUSE_CLOSED")
        SafeRegister("REPLICATE_ITEM_LIST_UPDATE")
        SafeRegister("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
        SafeRegister("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
    elseif event == "AUCTION_HOUSE_SHOW" then
        OnShow()
    elseif event == "AUCTION_HOUSE_CLOSED" then
        state.open = false
        if not state.reading then state.pending = false end
        if ns.QueueRefresh then ns.QueueRefresh() end
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
        if state.pending and not state.reading then StartReading() end
    elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then
        OnBrowse()
    end
end)
