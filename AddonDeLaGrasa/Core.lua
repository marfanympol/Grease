-- Addon de la grasa - core: saved variables, TSM price access, cost analysis
--
-- Design rules (Blizzard UI add-on policy friendly):
--   * Prices in the lists come only from TradeSkillMaster's public TSM_API.
--   * The Auction House is only touched from Buy.lua, on an explicit click.
--   * Nothing is posted, crafted, used, moved, mailed or traded.
--   * No automation, no chat or add-on messages.
local ADDON, ns = ...
local L = ns.L

ns.version = "2.4.0"

local floor, format, pcall, type, ipairs, pairs = math.floor, string.format, pcall, type, ipairs, pairs

------------------------------------------------------------------------
-- Saved variables
------------------------------------------------------------------------
local defaults = {
    sourceListing = "dbminbuyout",
    sourceMaterial = "dbminbuyout",
    ownedFree = true,
    onlyAvailable = true,
    hideDone = false,
    mapPins = true,
    minimap = { hide = false, angle = 215 },
    planDays = 7,
    profKey = "Alchemy",
    profVendor = true,
    profDrop = true,
    profCharacter = true,
    profProfit = false, -- plan by materials minus what the crafted items sell for
    profDisenchant = true, -- Enchanting: disenchant bought gear for skill and materials
    profLock = false, -- keep the recipes of the plan shown when it was locked
    profCooldown = false, -- plan recipes with a cooldown (Mooncloth, transmutes) like any other
    -- profBudget: gold the cost - sale plan may ask for before selling (nil = no limit)
    planValueFavor = true,
    routeAutoUpdate = true,
    autoScan = true,
    priceHouse = "faction",
    language = "auto",
    learned = {}, -- [writ itemID] = { m = uiMapID, x = 0-1, y = 0-1 }
}

local charDefaults = {
    selected = {}, -- [writ itemID] = true
    profLocks = {}, -- [profession key] = { sig = settings it was made with, steps = Prof.LockOf(plan) }
    profLast = {}, -- [profession key] = the plan shown last time, same shape: kept unless clearly beaten
    profPrefer = {}, -- [profession key] = { { r = LockId, a = from, b = to }, ... } recipes the player picked
    profNeeds = {}, -- [profession key] = { to, items = { [itemID] = count }, done }: the last shopping list
    profAvoid = {}, -- [profession key] = { [tool itemID] = true }: leave out the recipes that need it
}

local function ApplyDefaults(target, source)
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then target[key] = {} end
            ApplyDefaults(target[key], value)
        elseif target[key] == nil or type(target[key]) ~= type(value) then
            target[key] = value
        end
    end
end

local function InitDB()
    if type(AddonDeLaGrasaDB) ~= "table" then AddonDeLaGrasaDB = {} end
    if type(AddonDeLaGrasaCharDB) ~= "table" then AddonDeLaGrasaCharDB = {} end
    ApplyDefaults(AddonDeLaGrasaDB, defaults)
    ApplyDefaults(AddonDeLaGrasaCharDB, charDefaults)
    ns.db = AddonDeLaGrasaDB
    -- the questions tab was removed in 2.3.0: drop what it kept
    ns.db.ask, ns.db.grasaOutbox = nil, nil
    ns.char = AddonDeLaGrasaCharDB
    -- drop selections that no longer exist in the data
    for writID in pairs(ns.char.selected) do
        if not ns.WritByID[writID] then ns.char.selected[writID] = nil end
    end
    ns.ApplyLocale(ns.db.language)
end

function ns.Print(message)
    local frame = DEFAULT_CHAT_FRAME
    if frame and frame.AddMessage then
        frame:AddMessage("|cfff2c14eAddon de la grasa|r: " .. tostring(message))
    end
end

------------------------------------------------------------------------
-- Item helpers (work on both the C_Item and the legacy global APIs)
------------------------------------------------------------------------
local GetItemInfoFn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCountFn = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetItemIconFn = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local RequestItemFn = C_Item and C_Item.RequestLoadItemDataByID

local QUESTION_MARK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

function ns.ItemName(itemID, fallback)
    local name = GetItemInfoFn and GetItemInfoFn(itemID)
    return name or fallback or ("item:" .. itemID)
end

function ns.ItemIcon(itemID)
    local icon = GetItemIconFn and GetItemIconFn(itemID)
    return icon or QUESTION_MARK_ICON
end

--- How many the character has: what is in the bags, plus what was bought at the Auction House
-- and waits in the mailbox (so it is not bought twice). The bank and other mail do not count.
function ns.ItemCount(itemID)
    local pending = ns.Inventory and ns.Inventory.Pending(itemID) or 0
    if not GetItemCountFn then return pending end
    local ok, count = pcall(GetItemCountFn, itemID)
    if ok and type(count) == "number" then return count + pending end
    return pending
end

--- Asks the client to cache every item we display so names appear localised.
local requested = false
function ns.RequestItemData()
    if requested or not RequestItemFn then return end
    requested = true
    for _, crate in ipairs(ns.Crates) do
        pcall(RequestItemFn, crate.id)
        for _, mat in ipairs(crate.mats) do pcall(RequestItemFn, mat[1]) end
    end
    for _, writ in ipairs(ns.Writs) do
        pcall(RequestItemFn, writ.id)
        pcall(RequestItemFn, writ.item)
    end
end

------------------------------------------------------------------------
-- TSM price access (read-only)
------------------------------------------------------------------------
local priceCache = {}

function ns.HasTSM()
    return type(TSM_API) == "table" and type(TSM_API.GetCustomPriceValue) == "function"
end

--- Returns the price in copper for an item, or nil when TSM has none.
-- TSM source names the add-on's own scans can answer. Anything else (region
-- values, custom price strings) only TSM can.
local OWN = { dbminbuyout = "min", dbrecent = "min", dbmarket = "market", dbhistorical = "historical" }

--- A price in copper: from the add-on's own Auction House scans when there is a
-- fresh one, otherwise from TSM if it is installed.
function ns.Price(itemID, source)
    local key = source .. "\031" .. itemID
    local cached = priceCache[key]
    if cached == nil then
        cached = false
        local what = OWN[source]
        if what and ns.Scan then
            local value = ns.Scan.Value(itemID, what)
            if value and value > 0 then cached = value end
        end
        if not cached and ns.HasTSM() then
            local ok, value = pcall(TSM_API.GetCustomPriceValue, source, "i:" .. itemID)
            if ok and type(value) == "number" and value > 0 then cached = value end
        end
        priceCache[key] = cached
    end
    return cached or nil
end

--- True when there is any price at all: an own scan or TSM.
function ns.HasPrices()
    return ns.HasTSM() or (ns.Scan and ns.Scan.HasData()) or false
end

function ns.WipePrices()
    for key in pairs(priceCache) do priceCache[key] = nil end
end

--- Validates a TSM price source / custom string. Returns ok, errorText.
function ns.ValidateSource(source)
    if type(source) ~= "string" or source:gsub("%s", "") == "" then
        return false, ""
    end
    if type(TSM_API) == "table" and type(TSM_API.IsCustomPriceValid) == "function" then
        local ok, valid, err = pcall(TSM_API.IsCustomPriceValid, source)
        if not ok then return false, tostring(valid) end
        if not valid then return false, tostring(err or "") end
    end
    return true
end

------------------------------------------------------------------------
-- Formatting
------------------------------------------------------------------------
local DASH = "|cff5d6470-|r"
local GOLD = "|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:1:0|t"
local SILVER = "|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:1:0|t"
local COPPER = "|TInterface\\MoneyFrame\\UI-CopperIcon:12:12:1:0|t"

--- Coin string: gold and silver for large amounts, silver and copper for small ones.
function ns.Money(copper)
    if not copper then return DASH end
    copper = floor(copper + 0.5)
    if copper <= 0 then return "0" .. COPPER end
    local gold = floor(copper / 10000)
    local silver = floor((copper % 10000) / 100)
    local rest = copper % 100
    if gold > 0 then
        local text = tostring(gold)
        if gold >= 1000 then text = format("%d,%03d", floor(gold / 1000), gold % 1000) end
        return format("%s%s %02d%s", text, GOLD, silver, SILVER)
    elseif silver > 0 then
        return format("%d%s %02d%s", silver, SILVER, rest, COPPER)
    end
    return format("%d%s", rest, COPPER)
end

function ns.FactionName()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    return faction == "Horde" and L.FACTION_HORDE or L.FACTION_ALLIANCE
end

------------------------------------------------------------------------
-- Quest state helpers
------------------------------------------------------------------------
function ns.IsOnQuest(questID)
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, result = pcall(C_QuestLog.IsOnQuest, questID)
        return ok and result and true or false
    end
    return false
end

function ns.IsDoneToday(questID)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, result = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        return ok and result and true or false
    end
    return false
end

------------------------------------------------------------------------
-- Analysis
------------------------------------------------------------------------

--- One row per crate with the cheapest bundle already picked.
function ns.AnalyzeCrates(includeAll)
    local db = ns.db
    local rows = {}
    for _, crate in ipairs(ns.Crates) do
        local owned = ns.ItemCount(crate.id)
        local ahPrice = ns.Price(crate.id, db.sourceListing)
        if includeAll or not db.onlyAvailable or ahPrice or owned > 0 then
            local row = {
                def = crate,
                id = crate.id,
                name = ns.ItemName(crate.id, crate.name),
                tier = crate.tier,
                quality = crate.quality,
                owned = owned,
                ahPrice = ahPrice,
                options = {},
            }
            for index, mat in ipairs(crate.mats) do
                local unit = ns.Price(mat[1], db.sourceMaterial)
                local option = {
                    itemID = mat[1],
                    qty = mat[2],
                    name = ns.ItemName(mat[1], mat[3]),
                    unit = unit,
                    cost = unit and unit * mat[2] or nil,
                }
                row.options[index] = option
                if option.cost and (not row.best or option.cost < row.best.cost) then
                    row.best = option
                end
            end
            row.bestName = row.best and row.best.name or nil
            row.fill = row.best and row.best.cost or nil
            if owned > 0 and db.ownedFree then
                row.cratePrice = 0
            else
                row.cratePrice = ahPrice
            end
            if row.fill and row.cratePrice then
                row.total = row.fill + row.cratePrice
            end
            local base = ns.CrateFavor[crate.tier]
            if not base and ns.CrateFavorExpected[crate.tier] then
                base, row.favorExpected = ns.CrateFavorExpected[crate.tier], true
            end
            row.favor = base and base * crate.quality or nil
            if row.total and row.favor then
                row.perFavor = row.total / row.favor
            end
            rows[#rows + 1] = row
        end
    end
    return rows
end

--- Prices of one writ order.
-- writValue / itemValue / value: market price of the writ, of every item it
--   asks for, and their sum (what the columns show).
-- toPay: what is still left to spend. With "leave what I own out" on, an
--   owned or accepted writ costs nothing and only the missing items are paid.
function ns.WritCost(writ, owned, onQuest, itemOwned, ahPrice, unit)
    local ownedFree = ns.db.ownedFree
    local cost = { writValue = ahPrice, itemValue = unit and unit * writ.qty or nil }
    if cost.writValue and cost.itemValue then cost.value = cost.writValue + cost.itemValue end

    local writToPay = ahPrice
    if ownedFree and (owned > 0 or onQuest) then writToPay = 0 end
    local missing = writ.qty
    if ownedFree then missing = math.max(0, writ.qty - itemOwned) end
    local itemToPay
    if missing == 0 then
        itemToPay = 0
    elseif unit then
        itemToPay = unit * missing
    end
    cost.writToPay, cost.itemToPay, cost.missing = writToPay, itemToPay, missing
    if writToPay and itemToPay then cost.toPay = writToPay + itemToPay end
    return cost
end

--- One row per writ. tierFilter: nil for all, or 2 / 3 / 4.
function ns.AnalyzeWrits(tierFilter, includeAll)
    local db = ns.db
    local rows = {}
    for _, writ in ipairs(ns.Writs) do
        if not tierFilter or writ.tier == tierFilter then
            local owned = ns.ItemCount(writ.id)
            local onQuest = ns.IsOnQuest(writ.quest)
            local done = ns.IsDoneToday(writ.quest)
            local ahPrice = ns.Price(writ.id, db.sourceListing)
            local available = ahPrice or owned > 0 or onQuest
            local selected = ns.char.selected[writ.id] and true or false
            local visible = includeAll or ((not db.onlyAvailable or available or selected)
                and (not db.hideDone or not done or selected))
            if visible then
                local unit = ns.Price(writ.item, db.sourceMaterial)
                local itemOwned = ns.ItemCount(writ.item)
                local row = {
                    def = writ,
                    id = writ.id,
                    name = ns.ItemName(writ.item, writ.itemName),
                    tier = writ.tier,
                    prof = writ.prof,
                    rep = writ.rep,
                    qty = writ.qty,
                    owned = owned,
                    onQuest = onQuest,
                    done = done,
                    ahPrice = ahPrice,
                    itemUnit = unit,
                    itemOwned = itemOwned,
                    selected = selected,
                }
                local cost = ns.WritCost(writ, owned, onQuest, itemOwned, ahPrice, unit)
                row.itemPrice = cost.itemValue -- market price of every item asked for
                row.value = cost.value -- writ + items at market price (the columns add up to this)
                row.total = cost.toPay -- what is still left to spend
                row.missing = cost.missing
                if row.total then row.perRep = row.total / writ.rep end
                local location = ns.Map.GetLocation(writ)
                row.zoneName = location.zoneName
                row.npc = location.npc
                row.hasCoords = location.x and true or false
                if location.npc and location.zoneName then
                    row.dest = location.npc .. ", " .. location.zoneName
                else
                    row.dest = location.npc or location.zoneName
                end
                rows[#rows + 1] = row
            end
        end
    end
    return rows
end

--- Rows for the route tab plus totals for the current selection.
function ns.AnalyzeRoute()
    local db = ns.db
    local rows, count, cost, rep, complete = {}, 0, 0, 0, true
    for writID in pairs(ns.char.selected) do
        local writ = ns.WritByID[writID]
        if writ then
            local location = ns.Map.GetLocation(writ)
            local owned = ns.ItemCount(writ.id)
            local onQuest = ns.IsOnQuest(writ.quest)
            local itemOwned = ns.ItemCount(writ.item)
            local writCost = ns.WritCost(writ, owned, onQuest, itemOwned, ns.Price(writ.id, db.sourceListing),
                ns.Price(writ.item, db.sourceMaterial))
            count = count + 1
            rep = rep + writ.rep
            if writCost.toPay then
                cost = cost + writCost.toPay
            else
                complete = false
            end
            rows[#rows + 1] = {
                def = writ,
                id = writ.id,
                name = ns.ItemName(writ.item, writ.itemName),
                qty = writ.qty,
                zoneName = location.zoneName or L.UNKNOWN_DEST,
                zoneKnown = location.zoneName and true or false,
                npc = location.npc,
                mapID = location.mapID,
                x = location.x,
                y = location.y,
                owned = owned,
                onQuest = onQuest,
                itemOwned = itemOwned,
            }
        end
    end
    return rows, { count = count, cost = cost, rep = rep, complete = complete }
end

function ns.ToggleSelected(writID)
    if not ns.WritByID[writID] then return end
    if ns.char.selected[writID] then
        ns.char.selected[writID] = nil
    else
        ns.char.selected[writID] = true
    end
end

function ns.ClearSelection()
    for writID in pairs(ns.char.selected) do ns.char.selected[writID] = nil end
end

--- A writ quest was turned in: take it off the route and work the rest out again
-- from where the player stands. Only reacts to the game's own quest event.
function ns.OnWritDelivered(writ)
    if not (ns.db and ns.db.routeAutoUpdate and ns.char and ns.char.selected[writ.id]) then return end
    ns.char.selected[writ.id] = nil
    ns.Route.Invalidate()
    ns.Map.Refresh()
    if ns.Map.TomTomActive() then ns.Map.SendToTomTom() end
    local name = ns.ItemName(writ.item, writ.itemName)
    local route = ns.Route.Compute()
    if #route.stops == 0 then
        ns.Print(format(L.ROUTE_DELIVERED_LAST, name))
    else
        local stop = route.stops[1]
        local where = stop.spot.npc and format("%s (%s)", stop.spot.npc, stop.spot.zoneName or "?")
            or (stop.spot.zoneName or "?")
        ns.Print(format(L.ROUTE_DELIVERED, name, #route.stops, ns.Route.FormatTime(route.seconds), where))
    end
    ns.QueueRefresh()
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local events = CreateFrame("Frame")
local refreshQueued = false
local refreshFull = false

--- Coalesces bursts of events into a single UI refresh.
-- kind: nil (anything may have changed), "names" (item names arrived: only redraw the lists),
-- "quest" (the quest log: only the writ pages depend on it). A full refresh wins over a redraw.
function ns.QueueRefresh(kind)
    -- bags or purchases changed: has a shopping list just been completed?
    if kind == nil and ns.Prof and ns.Prof.QueueBoughtCheck then ns.Prof.QueueBoughtCheck() end
    if not (ns.UI and ns.UI.IsShown and ns.UI.IsShown()) then return end
    if kind == nil or (kind == "quest" and ns.UI.UsesQuests and ns.UI.UsesQuests()) then refreshFull = true end
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0.4, function()
        refreshQueued = false
        local full = refreshFull
        refreshFull = false
        if ns.UI.IsShown() then ns.UI.Refresh(not full) end
    end)
end

local learnQueued = false
local function QueueLearn()
    if learnQueued then return end
    learnQueued = true
    C_Timer.After(2, function()
        learnQueued = false
        if ns.Map.LearnFromQuestLog() then
            ns.Map.Refresh()
            ns.QueueRefresh()
        end
    end)
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")

local function SafeRegister(event)
    pcall(events.RegisterEvent, events, event)
end

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            InitDB()
            events:UnregisterEvent("ADDON_LOADED")
        end
    elseif event == "PLAYER_LOGIN" then
        if not ns.db then InitDB() end
        SafeRegister("GET_ITEM_INFO_RECEIVED")
        SafeRegister("BAG_UPDATE_DELAYED")
        SafeRegister("QUEST_ACCEPTED")
        SafeRegister("QUEST_TURNED_IN")
        SafeRegister("QUEST_LOG_UPDATE")
        ns.Map.Init()
        ns.MinimapButton.Init()
        QueueLearn()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        -- arrives by the hundred while names load: the lists are only redrawn
        ns.QueueRefresh("names")
    elseif event == "BAG_UPDATE_DELAYED" then
        ns.QueueRefresh()
    elseif event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" or event == "QUEST_LOG_UPDATE" then
        if ns.db and event == "QUEST_TURNED_IN" and ns.WritByQuest[arg1] then
            ns.OnWritDelivered(ns.WritByQuest[arg1])
        end
        if ns.db then
            QueueLearn()
            ns.QueueRefresh(event == "QUEST_LOG_UPDATE" and "quest" or nil)
        end
    end
end)

------------------------------------------------------------------------
-- Slash command and add-on compartment entry
------------------------------------------------------------------------
SLASH_ADDONDELAGRASA1 = "/grasa"
SLASH_ADDONDELAGRASA2 = "/adlg"
SLASH_ADDONDELAGRASA3 = "/addondelagrasa"
SlashCmdList["ADDONDELAGRASA"] = function(message)
    message = (message or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if message == "help" or message == "?" then
        ns.Print(L.MSG_HELP)
        ns.Print(L.MSG_HELP2)
        return
    end
    if message == "debug" then
        ns.Buy.PrintLog()
        return
    end
    if not ns.db then return end
    ns.UI.Toggle()
end

function AddonDeLaGrasa_OnAddonCompartmentClick()
    if ns.db then ns.UI.Toggle() end
end
