-- Addon de la grasa - market: item search, price history and flip finder
--
-- Prices come from the add-on's own scans of each Auction House (Scan.lua) and,
-- for what a scan cannot know, from TradeSkillMaster when it is installed. TSM
-- does not hand out a price history, so for TSM values this file keeps one: once
-- a day it writes them down for the items the player follows or has looked at.
-- Buying still goes through the two-click Buy window.
local ADDON, ns = ...
local L = ns.L

local Market = {}
ns.Market = Market

local floor, min, ipairs, pairs, type, pcall, time = math.floor, math.min, ipairs, pairs, type, pcall, time
local lower, find, format = string.lower, string.find, string.format

local DAY = 86400
local HISTORY_DAYS = 400
local RECENT_LIMIT = 40
local SNAPSHOT_EVERY = 30 * 60
local SEARCH_LIMIT = 12
local INDEX_BATCH = 40 -- localised names requested per step
local INDEX_STEP = 0.25
local SCAN_BATCH = 250 -- items checked per frame by the flip finder

------------------------------------------------------------------------
-- TSM values
------------------------------------------------------------------------
local function Value(source, itemID)
    if not ns.HasTSM() then return nil end
    local ok, value = pcall(TSM_API.GetCustomPriceValue, source, "i:" .. itemID)
    if ok and type(value) == "number" then return value end
    return nil
end

--- Everything known about an item's price: the add-on's own scans first (the
-- house chosen in the settings), TSM for what scans cannot know (region data).
function Market.Stats(itemID)
    local stats = {
        minBuyout = ns.Price(itemID, "dbminbuyout"),
        recent = ns.Price(itemID, "dbrecent"),
        market = ns.Price(itemID, "dbmarket"),
        historical = ns.Price(itemID, "dbhistorical"),
        region = Value("dbregionmarketavg", itemID),
        regionSale = Value("dbregionsaleavg", itemID),
    }
    -- value sources are scaled up so the integer result keeps its decimals
    local rate = Value("dbregionsalerate * 1000", itemID)
    local sold = Value("dbregionsoldperday * 100", itemID)
    stats.saleRate = rate and rate / 1000 or nil
    stats.soldPerDay = sold and sold / 100 or nil
    for key, value in pairs(stats) do
        if key ~= "saleRate" and key ~= "soldPerDay" and value <= 0 then stats[key] = nil end
    end
    -- each house on its own
    local Scan = ns.Scan
    for _, kind in ipairs({ "faction", "neutral" }) do
        local entry, age = Scan.Entry(itemID, kind)
        if entry then
            stats[kind] = { min = entry.m, qty = entry.q, age = age, median = Scan.Median(itemID, kind, 14, 2) }
        end
    end
    return stats
end

------------------------------------------------------------------------
-- Search
------------------------------------------------------------------------
local index = ns.ItemIndex
local position = {} -- [itemID] = position in the index
for i, id in ipairs(index.ids) do position[id] = i end

local extraQuality = {} -- quality of the items learnt from the game

function Market.Quality(itemID)
    local i = position[itemID]
    if not i then return 1 end
    return tonumber(index.quality:sub(i, i)) or extraQuality[itemID] or 1
end

function Market.EnglishName(itemID)
    local i = position[itemID]
    return i and index.names[i] or nil
end

local function LocalNames()
    local locale = GetLocale and GetLocale() or "enUS"
    if locale == "enUS" or locale == "enGB" or not ns.db then return nil end
    ns.db.itemNames = ns.db.itemNames or {}
    ns.db.itemNames[locale] = ns.db.itemNames[locale] or {}
    return ns.db.itemNames[locale]
end

local lowerCache = {}
local function Lower(text)
    local cached = lowerCache[text]
    if not cached then
        cached = lower(text)
        lowerCache[text] = cached
    end
    return cached
end

--- Items whose name contains `text` (English or the client's language), an
-- item link, or a numeric ID. Returns up to SEARCH_LIMIT item IDs, best first.
function Market.Search(text)
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local results = {}
    if text == "" then return results end
    local linked = text:match("item:(%d+)")
    local numeric = text:match("^%d+$")
    if linked or numeric then
        results[1] = tonumber(linked or numeric)
        return results
    end
    local needle = lower(text)
    local localNames = LocalNames()
    local starts, contains, seen = {}, {}, {}
    local function Consider(id, name)
        if seen[id] or not name then return end
        local at = find(Lower(name), needle, 1, true)
        if at then
            seen[id] = true
            if at == 1 then starts[#starts + 1] = id else contains[#contains + 1] = id end
        end
    end
    if localNames then
        for id, name in pairs(localNames) do
            Consider(id, name)
            if #starts >= SEARCH_LIMIT then break end
        end
    end
    for i, name in ipairs(index.names) do
        Consider(index.ids[i], name)
        if #starts >= SEARCH_LIMIT then break end
    end
    for _, id in ipairs(starts) do results[#results + 1] = id end
    for _, id in ipairs(contains) do
        if #results >= SEARCH_LIMIT then break end
        results[#results + 1] = id
    end
    while #results > SEARCH_LIMIT do results[#results] = nil end
    return results
end

function Market.Name(itemID)
    local localNames = LocalNames()
    return ns.ItemName(itemID, (localNames and localNames[itemID]) or Market.EnglishName(itemID))
end

------------------------------------------------------------------------
-- Items the index lacks (most of them new in Forever), learnt from the game:
-- every item seen in an auction house scan, and a one-off walk of the item IDs
-- the client knows. It all happens on your PC with the game's normal item calls,
-- and the names the client does not have yet are asked for at a gentle pace.
------------------------------------------------------------------------
local VENDOR_NEAR = 0.25 -- scans keep the listings up to 25% over the vendor price
Market.VENDOR_NEAR = VENDOR_NEAR
local DISCOVER_RANGES = { { 1, 40000 }, { 180000, 280000 } }
local DISCOVER_CHECKS = 1000 -- local lookups per step (kept small: each step runs in one frame)
local DISCOVER_ASKS = 10 -- names the client has to fetch, per step
local DISCOVER_STEP = 0.5

local function IsEnglish()
    local locale = GetLocale and GetLocale() or "enUS"
    return locale == "enUS" or locale == "enGB"
end

local function Learned()
    if not ns.db then return nil end
    ns.db.items = ns.db.items or {}
    return ns.db.items
end

local function AddToIndex(id, name, quality)
    if type(id) ~= "number" or not name or name == "" or position[id] then return false end
    local i = #index.ids + 1
    index.ids[i], index.names[i] = id, name
    position[id] = i
    extraQuality[id] = quality
    return true
end

function Market.Known(itemID) return position[itemID] ~= nil end

--- Keeps what the game says about an item: name and quality for items the index
-- lacks, and the vendor price (copper the vendor pays, 0 when it buys nothing).
function Market.Learn(id, name, quality, vendor)
    local items = Learned()
    if not items or type(id) ~= "number" then return end
    local known = position[id] ~= nil
    local entry = items[id]
    if not entry then
        if known and vendor == nil then return end
        entry = {}
        items[id] = entry
    end
    if name and name ~= "" and (not known or entry.n) then
        entry.n, entry.q = name, quality
        if AddToIndex(id, name, quality) then Market.learnedCount = (Market.learnedCount or 0) + 1 end
        if not IsEnglish() then
            local names = LocalNames()
            if names then names[id] = name end
        end
    end
    if vendor then entry.v = vendor end
end

local GetInfo = function(id)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not fn then return nil end
    local ok, name, _, quality, _, _, _, _, _, _, _, sellPrice = pcall(fn, id)
    if ok and name then return name, quality, sellPrice or 0 end
    return nil
end

local requested = {} -- [itemID] = true while the client fetches it
local REQUESTS_PER_SECOND = 20 -- items the client may be asked to fetch, at most
local budget, budgetAt = REQUESTS_PER_SECOND, 0

local function Request(id)
    if requested[id] then return true end
    local now = GetTime and GetTime() or time()
    if now - budgetAt >= 1 then budget, budgetAt = REQUESTS_PER_SECOND, now end
    if budget <= 0 then return false end -- asked again later
    budget = budget - 1
    requested[id] = true
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    return true
end

--- Copper the vendor pays for one, or nil while the game has not said yet.
function Market.Vendor(itemID)
    local items = Learned()
    local entry = items and items[itemID]
    if entry and entry.v then return entry.v end
    local name, quality, sellPrice = GetInfo(itemID)
    if name then
        Market.Learn(itemID, name, quality, sellPrice)
        return sellPrice
    end
    Request(itemID)
    return nil
end

--- Puts the learnt items into the index; vendor prices are forgotten when the game updates.
function Market.LoadLearned()
    local items = Learned()
    if not items then return end
    local build = GetBuildInfo and select(2, GetBuildInfo()) or "?"
    local resetVendor = ns.db.itemsBuild ~= build
    ns.db.itemsBuild = build
    local count = 0
    for id, entry in pairs(items) do
        if type(id) == "number" and type(entry) == "table" then
            if resetVendor then entry.v = nil end
            if entry.n and AddToIndex(id, entry.n, entry.q) then count = count + 1 end
            if entry.n and not IsEnglish() then
                local names = LocalNames()
                if names and not names[id] then names[id] = entry.n end
            end
            if not entry.n and not entry.v then items[id] = nil end
        end
    end
    Market.learnedCount = count
end

local discover = { running = false }

-- the client also holds items nobody can get: NPC weapons, tests, old entries
local function Unobtainable(name)
    local lowered = lower(name)
    return lowered:find("^monster %- ") or lowered:find("^zz") or lowered:find("^test ") or lowered:find("%f[%w]test%f[%W]")
        or lowered:find("^qa ") or lowered:find("deprecated") or lowered:find("^old ") or lowered:find("unused")
        or lowered:find("^%[ph%]") or lowered:find("placeholder")
end

local function Exists(id)
    if C_Item and C_Item.DoesItemExistByID then
        local ok, exists = pcall(C_Item.DoesItemExistByID, id)
        if ok then return exists end
    end
    local Instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    return Instant and Instant(id) ~= nil
end

local function DiscoverStep()
    if InCombatLockdown and InCombatLockdown() then
        C_Timer.After(5, DiscoverStep)
        return
    end
    local asked, checks = 0, 0
    while discover.range <= #DISCOVER_RANGES do
        local range = DISCOVER_RANGES[discover.range]
        if discover.cursor > range[2] then
            discover.range = discover.range + 1
            discover.cursor = DISCOVER_RANGES[discover.range] and DISCOVER_RANGES[discover.range][1] or 0
        else
            local id = discover.cursor
            if not position[id] and Exists(id) then
                local name, quality, sellPrice = GetInfo(id)
                if name then
                    if not Unobtainable(name) then
                        Market.Learn(id, name, quality, sellPrice)
                        discover.found = discover.found + 1
                    end
                else
                    -- the client fetches it; GET_ITEM_INFO_RECEIVED brings it back
                    if asked >= DISCOVER_ASKS then break end
                    Request(id)
                    discover.waiting[id] = true
                    asked = asked + 1
                end
            end
            discover.cursor = id + 1
            checks = checks + 1
            if checks >= DISCOVER_CHECKS then break end
        end
    end
    if discover.range > #DISCOVER_RANGES then
        discover.running = false
        ns.db.itemScan = { build = discover.build, t = time(), found = discover.found }
        if discover.found > 0 and ns.Print and L.ITEMS_LEARNED then ns.Print(format(L.ITEMS_LEARNED, discover.found)) end
        return
    end
    C_Timer.After(asked > 0 and DISCOVER_STEP or 0.05, DiscoverStep)
end

--- Walks the item IDs the client knows, once per game version, and learns the ones the index lacks.
function Market.Discover(force)
    if discover.running or not ns.db or not C_Timer then return end
    local build = GetBuildInfo and select(2, GetBuildInfo()) or "?"
    local done = ns.db.itemScan
    if not force and done and done.build == build then return end
    discover.running, discover.build, discover.found = true, build, 0
    discover.range, discover.cursor, discover.waiting = 1, DISCOVER_RANGES[1][1], {}
    DiscoverStep()
end

function Market.DiscoverState() return discover end

------------------------------------------------------------------------
-- Localised names: learnt once, in the background, at a gentle pace
------------------------------------------------------------------------
local indexer = { running = false, cursor = 1, done = 0 }

-- Counting the names walks the whole table: done at most every COUNT_EVERY seconds.
local COUNT_EVERY = 5
local counted = { at = nil, n = 0, of = nil }
local function CountNames(names)
    local now = GetTime and GetTime() or 0
    if counted.of ~= names or not counted.at or now - counted.at >= COUNT_EVERY then
        local count = 0
        for _ in pairs(names) do count = count + 1 end
        counted.at, counted.n, counted.of = now, count, names
    end
    return counted.n
end

--- Share of the index that already has a name in the client's language (0-1), or nil on English clients.
function Market.IndexProgress()
    local names = LocalNames()
    if not names then return nil end
    indexer.done = CountNames(names)
    return min(1, indexer.done / #index.ids)
end

local function IndexStep()
    local names = LocalNames()
    if not names then
        indexer.running = false
        return
    end
    local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local Request = C_Item and C_Item.RequestLoadItemDataByID
    local requested = 0
    while indexer.cursor <= #index.ids and requested < INDEX_BATCH do
        local id = index.ids[indexer.cursor]
        if not names[id] then
            local name = GetInfo and GetInfo(id)
            if name then
                names[id] = name
            elseif Request then
                pcall(Request, id)
                requested = requested + 1
            end
        end
        indexer.cursor = indexer.cursor + 1
    end
    indexer.done = CountNames(names)
    if indexer.cursor > #index.ids then
        -- second pass picks up the names that arrived after being requested
        if indexer.pass == 2 or indexer.done >= #index.ids then
            indexer.running = false
            return
        end
        indexer.pass, indexer.cursor = 2, 1
    end
    C_Timer.After(INDEX_STEP, IndexStep)
end

function Market.StartIndexer()
    if indexer.running or not LocalNames() then return end
    indexer.running, indexer.cursor, indexer.pass = true, 1, 1
    IndexStep()
end

local nameEvents = CreateFrame("Frame")
pcall(nameEvents.RegisterEvent, nameEvents, "GET_ITEM_INFO_RECEIVED")
pcall(nameEvents.RegisterEvent, nameEvents, "PLAYER_LOGIN")
nameEvents:SetScript("OnEvent", function(_, event, itemID, success)
    if event == "PLAYER_LOGIN" then
        Market.LoadLearned()
        if C_Timer then C_Timer.After(20, function() Market.Discover() end) end
        return
    end
    if itemID and requested[itemID] then
        requested[itemID] = nil
        if success then
            local name, quality, sellPrice = GetInfo(itemID)
            if name then
                local fromWalk = discover.waiting and discover.waiting[itemID]
                if fromWalk then discover.waiting[itemID] = nil end
                if not (fromWalk and Unobtainable(name)) then
                    Market.Learn(itemID, name, quality, sellPrice)
                    if fromWalk then discover.found = discover.found + 1 end
                end
            end
        end
    end
    if not success or not itemID or not position[itemID] then return end
    local names = LocalNames()
    if names and not names[itemID] then
        local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
        local name = GetInfo and GetInfo(itemID)
        if name then names[itemID] = name end
    end
end)

------------------------------------------------------------------------
-- Under the vendor price: listings you could buy and sell to a vendor
------------------------------------------------------------------------
Market.VENDOR_NEARS = { 0.05, 0.10, 0.25 }

--- Items on sale at, under or near (within `near`, a share) their vendor price.
-- kinds: { "faction", "neutral" }. Each row: id, name, kind, min, vendor, ratio,
-- below (units under the vendor price), at (units at it), close (units over it but
-- within `near`), cost (of the ones under), profit (selling those to a vendor),
-- partial (when the scan kept too few listings to count them all), age.
function Market.VendorDeals(kinds, near)
    local rows = {}
    for _, kind in ipairs(kinds) do
        local items, age = ns.Scan.Items(kind)
        if items then
            for itemID, entry in pairs(items) do
                local vendor = entry.v
                if not vendor and entry.m then
                    -- the vendor price arrived after the scan: use the kept listings
                    local known = Market.Vendor(itemID)
                    if known and known > 0 and entry.m <= known * (1 + near) then vendor = known end
                end
                if vendor and vendor > 0 and entry.m and entry.m <= vendor * (1 + near) then
                    local row = { id = itemID, name = Market.Name(itemID), kind = kind, min = entry.m, vendor = vendor,
                        ratio = entry.m / vendor, below = 0, at = 0, close = 0, cost = 0, profit = 0, age = age,
                        quantity = entry.q }
                    local list = entry.vl or entry.l or (entry.m .. ":" .. (entry.q or 1))
                    local counted, last = 0, 0
                    for price, qty in list:gmatch("(%d+):(%d+)") do
                        price, qty = tonumber(price), tonumber(qty)
                        last = price
                        counted = counted + qty
                        if price < vendor then
                            row.below = row.below + qty
                            row.cost = row.cost + price * qty
                            row.profit = row.profit + (vendor - price) * qty
                        elseif price == vendor then
                            row.at = row.at + qty
                        elseif price <= vendor * (1 + near) then
                            row.close = row.close + qty
                        end
                    end
                    -- the kept listings stop before the limit: there may be more
                    row.partial = not entry.vl and counted < (entry.q or 0) and last <= vendor * (1 + near)
                    row.units = row.below + row.at + row.close
                    rows[#rows + 1] = row
                end
            end
        end
    end
    return rows
end

------------------------------------------------------------------------
-- Watchlist, recently viewed and daily history
------------------------------------------------------------------------
local function DB()
    local db = ns.db
    db.watch = db.watch or {}
    db.recent = db.recent or {}
    db.history = db.history or {}
    return db
end

function Market.IsWatched(itemID)
    return DB().watch[itemID] and true or false
end

function Market.ToggleWatch(itemID)
    local db = DB()
    db.watch[itemID] = (not db.watch[itemID]) and true or nil
    if db.watch[itemID] then Market.Record(itemID) end
end

function Market.Viewed(itemID)
    local recent = DB().recent
    for i = #recent, 1, -1 do
        if recent[i] == itemID then table.remove(recent, i) end
    end
    table.insert(recent, 1, itemID)
    while #recent > RECENT_LIMIT do recent[#recent] = nil end
    Market.Record(itemID)
end

--- Followed items first, then recently viewed ones.
function Market.Tracked()
    local db = DB()
    local list, seen = {}, {}
    local watched = {}
    for id in pairs(db.watch) do watched[#watched + 1] = id end
    table.sort(watched, function(a, b) return Market.Name(a) < Market.Name(b) end)
    for _, id in ipairs(watched) do
        list[#list + 1] = { id = id, watched = true }
        seen[id] = true
    end
    for _, id in ipairs(db.recent) do
        if not seen[id] then list[#list + 1] = { id = id, watched = false } end
    end
    return list
end

--- Writes today's TSM values for an item (one entry per day, the latest wins).
function Market.Record(itemID)
    if not ns.HasTSM() then return end
    local stats = Market.Stats(itemID)
    if not stats.minBuyout and not stats.market then return end
    local history = DB().history
    local series = history[itemID] or {}
    history[itemID] = series
    local day = floor(time() / DAY)
    local last = series[#series]
    local entry = { d = day, m = stats.minBuyout, v = stats.market, r = stats.recent }
    if last and last.d == day then
        series[#series] = entry
    else
        series[#series + 1] = entry
    end
    local oldest = day - HISTORY_DAYS
    while series[1] and series[1].d < oldest do table.remove(series, 1) end
end

--- Daily prices of an item, oldest first: TSM's recorded values (m = cheapest, v =
-- market) merged with the add-on's own scans (f = your faction's house, n = neutral).
function Market.History(itemID)
    local byDay, list = {}, {}
    local function At(day)
        local entry = byDay[day]
        if not entry then
            entry = { d = day }
            byDay[day] = entry
            list[#list + 1] = entry
        end
        return entry
    end
    for _, entry in ipairs(DB().history[itemID] or {}) do
        local merged = At(entry.d)
        merged.m, merged.v, merged.r = entry.m, entry.v, entry.r
    end
    for _, point in ipairs(ns.Scan.History(itemID, "faction")) do At(point[1]).f = point[2] end
    for _, point in ipairs(ns.Scan.History(itemID, "neutral")) do At(point[1]).n = point[2] end
    table.sort(list, function(a, b) return a.d < b.d end)
    return list
end

function Market.Snapshot()
    if not ns.db or not ns.HasTSM() then return end
    for _, entry in ipairs(Market.Tracked()) do Market.Record(entry.id) end
end

local ticker = CreateFrame("Frame")
ticker:RegisterEvent("PLAYER_LOGIN")
ticker:SetScript("OnEvent", function()
    C_Timer.After(15, Market.Snapshot)
    if C_Timer.NewTicker then C_Timer.NewTicker(SNAPSHOT_EVERY, Market.Snapshot) end
end)

------------------------------------------------------------------------
-- Flip finder: between the neutral house and your faction's house
------------------------------------------------------------------------
-- The neutral houses (Gadgetzan, Booty Bay, Everlook) are a separate market
-- from your faction's capitals, with fewer sellers and a 15% cut instead of 5%.
-- A flip here is: buy at one house, carry it, sell at the other.
--   net per unit = price at the other house x (1 - that house's cut)
--   profit       = net - what you pay
-- Both prices come from the add-on's own scans of each house, so both houses
-- need a recent scan. Every listing cheap enough to leave a profit is counted,
-- not only the cheapest one.
local scan = { running = false, results = {}, time = nil }
local CROSS_PAIRS = { { "neutral", "faction" }, { "faction", "neutral" } } -- buy at one house, sell at the other
Market.FLIP_PROFITS = { 1000, 5000, 20000 }
Market.FLIP_ROIS = { 0.1, 0.25, 0.5 }
Market.FLIP_AGES = { 3, 12, 48 } -- hours
Market.DIRECTIONS = { "both", "tofaction", "toneutral" }

function Market.FlipState()
    return scan
end

-- Deposit for a 24-hour listing: 60% of the vendor price at a faction house, five
-- times that at a neutral one (Classic rule; guides say it is not verified for Forever).
local DEPOSIT_24H = 0.6
local function Deposit(itemID, kind)
    local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local sellPrice = GetInfo and select(11, GetInfo(itemID))
    if not sellPrice or sellPrice <= 0 then return 0 end
    return sellPrice * DEPOSIT_24H * (ns.Scan.DEPOSIT_FACTOR[kind] or 1)
end
Market.Deposit = Deposit

local function CheckCross(itemID, from, to, options)
    local Scan = ns.Scan
    local buyEntry, buyAge = Scan.Entry(itemID, from)
    local sellEntry, sellAge = Scan.Entry(itemID, to)
    if not buyEntry or not sellEntry or not buyEntry.m or not sellEntry.m then return nil end
    local maxAge = options.maxAge * 3600
    if buyAge > maxAge or sellAge > maxAge then return nil end

    -- what it can be sold for at the other house: its cheapest listing there, unless that is a
    -- spike well above what the item has cost there in the last two weeks
    local sell = sellEntry.m
    local median = Scan.Median(itemID, to, 14, 3)
    local spike = false
    if median and sell > median * 1.5 then sell, spike = floor(median * 1.25), true end
    local cap = ns.Community and ns.Community.Cap(itemID)
    local vendorCapped = false
    if cap and sell > cap then sell, vendorCapped = cap, true end

    local cut = Scan.CUT[to == "neutral" and "neutral" or "faction"]
    local net = sell * (1 - cut)
    local first = net - buyEntry.m
    if first < options.minProfit or first / buyEntry.m < options.minRoi then return nil end

    -- every unit cheap enough to clear the thresholds
    local units, spent, total = 0, 0, 0
    for _, level in ipairs(Scan.Levels(itemID, from)) do
        local price, qty = level[1], level[2]
        local profit = net - price
        if profit < options.minProfit or profit / price < options.minRoi then break end
        units, spent, total = units + qty, spent + price * qty, total + profit * qty
    end
    if units == 0 then return nil end

    local rate = Value("dbregionsalerate * 1000", itemID)
    local flip = {
        id = itemID, name = Market.Name(itemID), from = from, to = to,
        buy = buyEntry.m, sell = sell, net = net, cut = cut, profit = first, roi = first / buyEntry.m,
        units = units, spent = spent, totalProfit = total, avgBuy = spent / units,
        destQty = sellEntry.q, destCheapest = sellEntry.m, destMedian = median, spike = spike,
        buyMedian = Scan.Median(itemID, from, 14, 3),
        buyAge = buyAge, sellAge = sellAge, deposit = Deposit(itemID, to),
        vendorCap = vendorCapped and cap or nil, avoid = ns.Community and ns.Community.Avoid(itemID) or nil,
        saleRate = rate and rate / 1000 or nil,
    }
    flip.score = total * ((flip.avoid and 0.4) or 1) * (spike and 0.5 or 1)
    return flip
end
Market.CheckCross = CheckCross

-- Until both houses have been scanned there is nothing to compare between them.
-- With TSM installed the page still offers something: flips inside your own
-- house from TSM's data (buy below market value, list again), as before.
local function CheckTSM(itemID, options)
    local cheapest = Value("dbminbuyout", itemID)
    if not cheapest or cheapest <= 0 then return nil end
    local marketValue = Value("dbmarket", itemID)
    if not marketValue or marketValue <= cheapest then return nil end
    local sell = marketValue
    local historical = Value("dbhistorical", itemID)
    if historical and historical > 0 then
        if marketValue > historical * 2 then return nil end -- recent spike: unlikely to hold
        sell = min(marketValue, historical * 1.25)
    end
    local cap = ns.Community and ns.Community.Cap(itemID)
    local vendorCapped = false
    if cap then
        if cheapest >= cap then return nil end
        if sell > cap then sell, vendorCapped = cap, true end
    end
    local cut = ns.Scan.CUT.faction
    local net = sell * (1 - cut)
    local profit = net - cheapest
    if profit < options.minProfit or profit / cheapest < options.minRoi then return nil end
    local sold = Value("dbregionsoldperday * 100", itemID)
    local rate = Value("dbregionsalerate * 1000", itemID)
    sold = sold and sold / 100 or nil
    rate = rate and rate / 1000 or nil
    local avoid = ns.Community and ns.Community.Avoid(itemID) or nil
    return {
        mode = "tsm", id = itemID, name = Market.Name(itemID), from = "faction", to = "faction",
        buy = cheapest, sell = sell, net = net, cut = cut, profit = profit, roi = profit / cheapest,
        units = 1, spent = cheapest, avgBuy = cheapest, totalProfit = profit,
        marketValue = marketValue, historical = historical, soldPerDay = sold, saleRate = rate,
        capped = not vendorCapped and marketValue > sell + 0.5, vendorCap = vendorCapped and cap or nil, avoid = avoid,
        score = profit * min(5, sold or 1) * (rate and (0.5 + rate) or 1) * (avoid and 0.4 or 1),
    }
end
Market.CheckTSM = CheckTSM

--- "cross" when both houses have a scan, "tsm" when only TSM can help, or nil.
function Market.FlipMode()
    local Scan = ns.Scan
    if Scan.HasData("faction") and Scan.HasData("neutral") then return "cross" end
    if ns.HasTSM() then return "tsm" end
    return nil
end

--- Compares every item both houses have (or, without both scans, checks TSM's data),
-- a slice per frame; onDone(results) is called back. options: minProfit, minRoi (per unit), maxAge (hours).
function Market.ScanFlips(options, onProgress, onDone)
    if scan.running then return false end
    local Scan = ns.Scan
    local mode = Market.FlipMode()
    if not mode then return false end
    local ids = {}
    if mode == "cross" then
        local neutral = ns.db.scans[Scan.Key("neutral")].items
        local faction = ns.db.scans[Scan.Key("faction")].items
        for itemID in pairs(neutral) do
            if faction[itemID] then ids[#ids + 1] = itemID end
        end
    else
        ids = index.ids
    end
    scan.running, scan.results, scan.options, scan.mode = true, {}, options, mode
    local cursor = 1
    -- one frame for every scan: frames are never freed
    scan.driver = scan.driver or CreateFrame("Frame")
    scan.driver:SetScript("OnUpdate", function(self)
        local stop = min(#ids, cursor + SCAN_BATCH - 1)
        for i = cursor, stop do
            if mode == "cross" then
                for _, pair in ipairs(CROSS_PAIRS) do
                    local ok, flip = pcall(CheckCross, ids[i], pair[1], pair[2], options)
                    if ok and flip then scan.results[#scan.results + 1] = flip end
                end
            else
                local ok, flip = pcall(CheckTSM, ids[i], options)
                if ok and flip then scan.results[#scan.results + 1] = flip end
            end
        end
        cursor = stop + 1
        if onProgress then onProgress(#ids > 0 and min(1, cursor / #ids) or 1) end
        if cursor > #ids then
            self:SetScript("OnUpdate", nil)
            table.sort(scan.results, function(a, b) return a.score > b.score end)
            scan.running, scan.time, scan.compared = false, time(), #ids
            if onDone then onDone(scan.results) end
        end
    end)
    return true
end
