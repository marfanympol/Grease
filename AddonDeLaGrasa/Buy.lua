-- Addon de la grasa - buying from the Auction House, one confirmed click at a time
--
-- What this file does and does not do:
--   * It only works while the player has the Auction House window open.
--   * A purchase always takes two clicks by the player: the first asks the
--     Auction House for the real current price of ONE item, the second confirms
--     that exact price. Nothing is ever queued, repeated or bought on a timer.
--   * The purchase calls (StartCommoditiesPurchase, PlaceBid) are restricted by
--     the game to hardware events, so they can only run from those clicks.
--   * A commodity is only completed automatically when the server price is the
--     same or lower than the one the player just approved; if it went up, a new
--     click is required.
--   * No scanning: one item is looked up per click, nothing in the background.
local ADDON, ns = ...
local L = ns.L

local Buy = {}
ns.Buy = Buy

local pcall, type, ipairs, format = pcall, type, ipairs, string.format

local AH = C_AuctionHouse
local QUOTE_TIMEOUT = 10
local BUY_TIMEOUT = 10
local WARN_RATIO = 1.10 -- flag real prices more than 10% above the TSM estimate
local LOG_SIZE = 40

local ahOpen = false
local target -- { title = string, lines = { line, ... } }
-- active = { line, itemID, qty, phase, kind, itemKey, unit, total, auctionID, token }
-- phase: browsing -> searching -> quoted -> (starting -> repriced) -> buying
local active
local pendingSend -- function waiting for the Auction House throttle to clear

------------------------------------------------------------------------
-- Diagnostics: /grasa debug prints the last Auction House steps
------------------------------------------------------------------------
local log = {}
local function Log(text)
    log[#log + 1] = date and (date("%H:%M:%S") .. "  " .. text) or text
    if #log > LOG_SIZE then table.remove(log, 1) end
end

function Buy.PrintLog()
    if #log == 0 then
        ns.Print(L.DEBUG_EMPTY)
        return
    end
    for _, entry in ipairs(log) do ns.Print(entry) end
end

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------
function Buy.IsAvailable()
    return ahOpen and type(AH) == "table"
end

local function PlayerMoney()
    return (GetMoney and GetMoney()) or 0
end

local function SetMessage(line, text, tone)
    line.message, line.tone = text, tone
end

local function Finish(line, text, tone)
    Log("fin: " .. tostring(text))
    if active and active.line == line then active = nil end
    pendingSend = nil
    SetMessage(line, text, tone)
    Buy.Refresh()
end

--- Runs an Auction House call and reports a readable error if the client refuses it.
local function Call(name, ...)
    local fn = AH[name]
    if type(fn) ~= "function" then
        Log(name .. ": no existe en este cliente")
        return false, name .. " missing"
    end
    local ok, result = pcall(fn, ...)
    Log(name .. (ok and " ok" or (" ERROR " .. tostring(result))))
    return ok, result
end

local function Fail(line, err)
    local text = L.BUY_ERROR
    if err and err ~= "" then text = text .. " (" .. tostring(err) .. ")" end
    Finish(line, text, "bad")
end

local function StartTimeout(seconds, text, tone)
    local token = {}
    active.token = token
    C_Timer.After(seconds, function()
        if active and active.token == token then
            if active.phase == "starting" then
                -- the server never answered the purchase request: release it, nothing was bought
                Call("CancelCommoditiesPurchase")
                Finish(active.line, L.BUY_TIMEOUT, "bad")
            else
                Finish(active.line, text, tone)
            end
        end
    end)
end

--- Sends a throttled Auction House message now, or as soon as the throttle clears.
local function Send(fn)
    local ready = true
    if type(AH.IsThrottledMessageSystemReady) == "function" then
        local ok, result = pcall(AH.IsThrottledMessageSystemReady)
        ready = not ok or result
    end
    if not ready then
        pendingSend = fn
        Log("esperando al limitador de la subasta")
        return true
    end
    pendingSend = nil
    return fn()
end

local function Sorts()
    local order = Enum and Enum.AuctionHouseSortOrder
    if not order then return {} end
    return {
        { sortOrder = order.Price, reverseSort = false },
        { sortOrder = order.Buyout, reverseSort = false },
    }
end

local function SearchItemKey(itemKey)
    active.itemKey = itemKey
    active.phase = "searching"
    return Send(function() return Call("SendSearchQuery", itemKey, Sorts(), false) end)
end

--- Exact-name browse filters. Quality filters must be listed or nothing matches.
local function BrowseFilters()
    local filter = Enum and Enum.AuctionHouseFilter
    if not filter then return {} end
    local filters = {}
    for _, key in ipairs({ "ExactMatch", "PoorQuality", "CommonQuality", "UncommonQuality", "RareQuality",
        "EpicQuality", "LegendaryQuality", "ArtifactQuality" }) do
        if filter[key] then filters[#filters + 1] = filter[key] end
    end
    return filters
end

--- Cancels whatever is in progress (a started commodity purchase must be released).
function Buy.Cancel()
    if active then
        if (active.phase == "starting" or active.phase == "repriced") and type(AH) == "table" then
            Call("CancelCommoditiesPurchase")
        end
        if active.phase ~= "buying" then SetMessage(active.line, nil, nil) end
    end
    active, pendingSend = nil, nil
end

------------------------------------------------------------------------
-- Step 1 (click): ask the Auction House for the real price of one item
------------------------------------------------------------------------
function Buy.Quote(line)
    if not Buy.IsAvailable() then return end
    Buy.Cancel()
    active = { line = line, itemID = line.itemID, qty = line.buyQty, phase = "browsing" }
    SetMessage(line, nil, nil)
    Log(("precio: item %d x%d"):format(line.itemID, line.buyQty))

    -- Look the item up by its exact name first: that returns the item key the
    -- Auction House really uses (equipment keys carry an item level).
    local name = ns.ItemName(line.itemID, nil)
    local ok, err
    if name and not name:find("^item:") and type(AH.SendBrowseQuery) == "function" then
        local query = { searchString = name, sorts = Sorts(), filters = BrowseFilters() }
        ok, err = Send(function() return Call("SendBrowseQuery", query) end)
    else
        local made, itemKey = Call("MakeItemKey", line.itemID)
        if made and itemKey then
            ok, err = SearchItemKey(itemKey)
        else
            ok, err = false, itemKey
        end
    end
    if not ok then
        Fail(line, err)
        return
    end
    StartTimeout(QUOTE_TIMEOUT, L.BUY_TIMEOUT, "bad")
    Buy.Refresh()
end

------------------------------------------------------------------------
-- Step 2 (click): buy at the price that was shown
------------------------------------------------------------------------
function Buy.Confirm(line)
    if not Buy.IsAvailable() or not active or active.line ~= line then return end
    if active.phase ~= "quoted" and active.phase ~= "repriced" then return end
    if PlayerMoney() < active.total then
        Buy.Cancel()
        Finish(line, L.BUY_NO_MONEY, "bad")
        return
    end
    local ok, err
    if active.kind == "item" then
        ok, err = Call("PlaceBid", active.auctionID, active.total)
        if ok then active.phase = "buying" end
    elseif active.phase == "repriced" then
        ok, err = Call("ConfirmCommoditiesPurchase", active.itemID, active.qty)
        if ok then active.phase = "buying" end
    else
        -- the game answers with COMMODITY_PRICE_UPDATED; the purchase is completed there
        ok, err = Call("StartCommoditiesPurchase", active.itemID, active.qty)
        if ok then active.phase = "starting" end
    end
    if not ok then
        active = nil
        Fail(line, err)
        return
    end
    StartTimeout(BUY_TIMEOUT, L.BUY_DONE, "dim")
    Buy.Refresh()
end

------------------------------------------------------------------------
-- Auction House events
------------------------------------------------------------------------
local function CheapestBuyout(itemKey)
    local okCount, count = pcall(AH.GetNumItemSearchResults, itemKey)
    if not okCount or type(count) ~= "number" then return nil end
    local best
    for index = 1, count do
        local ok, info = pcall(AH.GetItemSearchResultInfo, itemKey, index)
        if ok and type(info) == "table" and type(info.buyoutAmount) == "number" and info.buyoutAmount > 0
            and info.auctionID and not info.containsOwnerItem and not info.containsAccountItem then
            if not best or info.buyoutAmount < best.buyoutAmount then best = info end
        end
    end
    if best and ns.Scan and itemKey and itemKey.itemID then
        ns.Scan.Observe(itemKey.itemID, best.buyoutAmount, count)
    end
    return best
end

--- Total price of the cheapest `quantity` units of a commodity, or nil plus the units available.
local function CommodityQuote(itemID, quantity)
    local okCount, count = pcall(AH.GetNumCommoditySearchResults, itemID)
    if not okCount or type(count) ~= "number" then return nil, 0 end
    local offers = {}
    for index = 1, count do
        local ok, info = pcall(AH.GetCommoditySearchResultInfo, itemID, index)
        if ok and type(info) == "table" and type(info.unitPrice) == "number" and type(info.quantity) == "number" then
            local available = info.quantity - (info.numOwnerItems or 0)
            if available > 0 then offers[#offers + 1] = { price = info.unitPrice, quantity = available } end
        end
    end
    table.sort(offers, function(a, b) return a.price < b.price end)
    -- what the purchase window shows is also a fresh price for the add-on's own data
    if offers[1] and ns.Scan then
        local units = 0
        for _, offer in ipairs(offers) do units = units + offer.quantity end
        ns.Scan.Observe(itemID, offers[1].price, units)
    end
    local needed, total, available = quantity, 0, 0
    for _, offer in ipairs(offers) do
        available = available + offer.quantity
        if needed > 0 then
            local take = math.min(needed, offer.quantity)
            total = total + take * offer.price
            needed = needed - take
        end
    end
    if needed > 0 then return nil, available end
    return total, available
end

local handlers = {}

function handlers.AUCTION_HOUSE_SHOW()
    ahOpen = true
    Buy.Refresh()
end

function handlers.AUCTION_HOUSE_CLOSED()
    ahOpen = false
    Buy.Cancel()
    Buy.Refresh()
end

function handlers.AUCTION_HOUSE_THROTTLED_SYSTEM_READY()
    if pendingSend and active then
        local fn = pendingSend
        pendingSend = nil
        local ok, err = fn()
        if not ok then Fail(active.line, err) end
    end
end

function handlers.AUCTION_HOUSE_BROWSE_RESULTS_UPDATED()
    if not active or active.phase ~= "browsing" then return end
    local ok, results = pcall(AH.GetBrowseResults)
    local best
    if ok and type(results) == "table" then
        for _, result in ipairs(results) do
            local key = result.itemKey
            if type(key) == "table" and key.itemID == active.itemID and (result.totalQuantity or 0) > 0 then
                if not best or (result.minPrice or 0) < (best.minPrice or 0) then best = result end
            end
        end
    end
    Log("resultados de búsqueda: " .. (best and "encontrado" or "nada"))
    if not best then
        Finish(active.line, L.BUY_NONE, "bad")
        return
    end
    local sent, err = SearchItemKey(best.itemKey)
    if not sent then Fail(active.line, err) end
end

function handlers.AUCTION_HOUSE_BROWSE_FAILURE()
    if active and active.phase == "browsing" then Fail(active.line, "browse") end
end

function handlers.COMMODITY_SEARCH_RESULTS_UPDATED(itemID)
    if not active or active.phase ~= "searching" or itemID ~= active.itemID then return end
    local total, available = CommodityQuote(itemID, active.qty)
    Log(("mercancía: %s disponibles, total %s"):format(tostring(available), tostring(total)))
    if not total then
        Finish(active.line, format(L.BUY_UNAVAILABLE, available, active.qty), "bad")
        return
    end
    active.kind, active.phase = "commodity", "quoted"
    active.total, active.unit = total, math.ceil(total / active.qty)
    active.token = nil
    Buy.Refresh()
end

function handlers.ITEM_SEARCH_RESULTS_UPDATED(itemKey)
    if not active or active.phase ~= "searching" then return end
    if type(itemKey) == "table" and itemKey.itemID and itemKey.itemID ~= active.itemID then return end
    local best = CheapestBuyout(active.itemKey)
    Log("objeto: " .. (best and ("compra directa " .. tostring(best.buyoutAmount)) or "sin compra directa"))
    if not best then
        Finish(active.line, L.BUY_NONE, "bad")
        return
    end
    active.kind, active.phase = "item", "quoted"
    active.total, active.unit, active.auctionID, active.qty = best.buyoutAmount, best.buyoutAmount, best.auctionID, 1
    active.token = nil
    Buy.Refresh()
end

function handlers.COMMODITY_PRICE_UPDATED(unitPrice, totalPrice)
    if not active or active.kind ~= "commodity" then return end
    if type(totalPrice) ~= "number" or totalPrice <= 0 then return end
    Log(("precio del servidor: %s (aprobado %s)"):format(tostring(totalPrice), tostring(active.total)))
    if active.phase == "starting" then
        if totalPrice <= active.total then
            -- same or lower than the price the player just approved: complete it
            active.total, active.unit = totalPrice, unitPrice
            local ok, err = Call("ConfirmCommoditiesPurchase", active.itemID, active.qty)
            if ok then
                active.phase = "buying"
                StartTimeout(BUY_TIMEOUT, L.BUY_DONE, "dim")
            else
                Call("CancelCommoditiesPurchase")
                Fail(active.line, err)
                return
            end
        else
            -- the price went up: never buy above what was approved without a new click
            active.total, active.unit, active.phase, active.token = totalPrice, unitPrice, "repriced", nil
        end
        Buy.Refresh()
    elseif active.phase == "repriced" then
        active.total, active.unit = totalPrice, unitPrice
        Buy.Refresh()
    end
end

function handlers.COMMODITY_PRICE_UNAVAILABLE()
    if active and active.kind == "commodity" and active.phase ~= "buying" then
        Finish(active.line, format(L.BUY_UNAVAILABLE, 0, active.qty), "bad")
    end
end

function handlers.COMMODITY_PURCHASE_SUCCEEDED()
    if active and active.kind == "commodity" then Finish(active.line, L.BUY_OK, "good") end
end

function handlers.COMMODITY_PURCHASE_FAILED()
    if active and active.kind == "commodity" then Finish(active.line, L.BUY_FAILED, "bad") end
end

function handlers.AUCTION_HOUSE_PURCHASE_COMPLETED(auctionID)
    if active and active.kind == "item" and active.phase == "buying"
        and (auctionID == nil or auctionID == active.auctionID) then
        Finish(active.line, L.BUY_OK, "good")
    end
end

function handlers.AUCTION_HOUSE_SHOW_ERROR(errorCode)
    Log("error de la subasta: " .. tostring(errorCode))
    if active and (active.phase == "buying" or active.phase == "starting") then
        Finish(active.line, L.BUY_FAILED, "bad")
    end
end

local events = CreateFrame("Frame")
for event in pairs(handlers) do
    pcall(events.RegisterEvent, events, event)
end
pcall(events.RegisterEvent, events, "PLAYER_MONEY")
events:SetScript("OnEvent", function(_, event, ...)
    local handler = handlers[event]
    if handler then
        if event ~= "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then Log("evento " .. event) end
        handler(...)
    else
        Buy.Refresh()
    end
end)

if AuctionHouseFrame and AuctionHouseFrame.IsShown and AuctionHouseFrame:IsShown() then ahOpen = true end

------------------------------------------------------------------------
-- Dialog
------------------------------------------------------------------------
local dialog, scrim
local LINE_HEIGHT = 50
local DIALOG_WIDTH = 560
local MAX_LINES = 6
local TONE = { good = "|cff73d973", bad = "|cfff06b66", dim = "|cff949ba8", warn = "|cfff2c14e" }

local function BuildDialog()
    local W = ns.Widgets
    local parent = ns.UI.GetFrame()
    -- dim the window behind the dialog; clicking outside closes it
    scrim = CreateFrame("Button", nil, parent)
    scrim:SetAllPoints()
    scrim:SetFrameStrata("DIALOG")
    local scrimBg = W.Rounded(scrim, "BACKGROUND", { 0, 0, 0, 0.55 })
    scrimBg:SetAllPoints()
    scrim:SetScript("OnClick", function() Buy.Close() end)
    scrim:Hide()

    dialog = CreateFrame("Frame", nil, scrim)
    dialog:SetFrameStrata("DIALOG")
    dialog:SetFrameLevel((scrim:GetFrameLevel() or 1) + 5)
    W.AddShadow(dialog)
    dialog:SetWidth(DIALOG_WIDTH)
    dialog:SetPoint("CENTER", parent, "CENTER", 0, 10)
    dialog:EnableMouse(true)
    dialog:Hide()
    local background = W.Rounded(dialog, "BACKGROUND", { 0.075, 0.082, 0.100, 0.99 })
    background:SetAllPoints()
    W.AddBorder(dialog, { 1, 1, 1, 0.12 })

    dialog.title = W.Text(dialog, "Strong")
    dialog.title:SetPoint("TOPLEFT", W.PAD, -12)
    dialog.title:SetWidth(DIALOG_WIDTH - 70)
    dialog.title:SetTextColor(W.COLOR.accent[1], W.COLOR.accent[2], W.COLOR.accent[3])

    local close = W.CreateIconButton(dialog, "close", 24, function() Buy.Close() end)
    close:SetPoint("TOPRIGHT", -8, -8)
    close.isClose = true

    dialog.banner = W.Text(dialog, "Body")
    dialog.banner:SetPoint("TOPLEFT", W.PAD, -34)
    dialog.banner:SetWidth(DIALOG_WIDTH - W.PAD * 2)

    dialog.lines = {}
    for index = 1, MAX_LINES do
        local row = CreateFrame("Frame", nil, dialog)
        row:SetSize(DIALOG_WIDTH - W.PAD * 2, LINE_HEIGHT)
        row:SetPoint("TOPLEFT", W.PAD, -56 - (index - 1) * LINE_HEIGHT)
        local rule = W.Fill(row, "ARTWORK", W.COLOR.line)
        rule:SetPoint("TOPLEFT")
        rule:SetPoint("TOPRIGHT")
        rule:SetHeight(1)
        row.name = W.Text(row, "Strong")
        row.name:SetPoint("TOPLEFT", 0, -9)
        row.name:SetWidth(DIALOG_WIDTH - W.PAD * 2 - 170)
        row.info = W.Text(row, "Small")
        row.info:SetPoint("TOPLEFT", 0, -29)
        row.info:SetWidth(DIALOG_WIDTH - W.PAD * 2 - 170)
        row.button = W.CreateButton(row, L.BUY_QUOTE, 156, function()
            local line = row.line
            if not line then return end
            if active and active.line == line and (active.phase == "quoted" or active.phase == "repriced") then
                Buy.Confirm(line)
            elseif not (active and active.line == line) then
                Buy.Quote(line)
            end
        end)
        row.button:SetHeight(28)
        row.button:SetPoint("RIGHT", 0, 0)
        dialog.lines[index] = row
    end

    dialog.note = W.Text(dialog, "Small")
    dialog.note:SetWidth(DIALOG_WIDTH - W.PAD * 2)
    dialog.note:SetWordWrap(true)
    dialog.note:SetJustifyV("TOP")
    dialog.note:SetText(L.BUY_NOTE)
    dialog.money = W.Text(dialog, "Body")

    -- long lists (a whole shopping list) are shown MAX_LINES at a time
    local function Turn(delta)
        if not target then return end
        local pages = math.max(1, math.ceil(#target.lines / MAX_LINES))
        target.page = math.max(1, math.min(pages, (target.page or 1) + delta))
        Buy.Refresh()
    end
    dialog.nextPage = W.CreateButton(dialog, ">", 28, function() Turn(1) end)
    dialog.nextPage:SetHeight(24)
    dialog.pageText = W.Text(dialog, "Small")
    dialog.pageText:SetPoint("RIGHT", dialog.nextPage, "LEFT", -8, 0)
    dialog.prevPage = W.CreateButton(dialog, "<", 28, function() Turn(-1) end)
    dialog.prevPage:SetHeight(24)
    dialog.prevPage:SetPoint("RIGHT", dialog.pageText, "LEFT", -8, 0)
    dialog:EnableMouseWheel(true)
    dialog:SetScript("OnMouseWheel", function(_, delta) Turn(-delta) end)
end

local function LineInfo(line)
    local isActive = active and active.line == line
    if isActive and (active.phase == "quoted" or active.phase == "repriced") then
        local text
        if active.qty > 1 and active.unit then
            text = format(L.BUY_REAL_EACH, ns.Money(active.total), ns.Money(active.unit))
        else
            text = format(L.BUY_REAL, ns.Money(active.total))
        end
        local estimate = line.estimate and line.estimate * active.qty
        if estimate and active.total > estimate * WARN_RATIO then
            text = text .. "  " .. TONE.warn .. L.BUY_HIGHER .. "|r"
        end
        if active.phase == "repriced" then
            text = text .. "  " .. TONE.warn .. L.BUY_REPRICED .. "|r"
        end
        if PlayerMoney() < active.total then
            text = text .. "  " .. TONE.bad .. L.BUY_NO_MONEY .. "|r"
        end
        return text
    end
    if line.message then
        return (TONE[line.tone] or "") .. line.message .. "|r"
    end
    if line.need and line.buyQty <= 0 then
        return TONE.good .. format(L.BUY_COVERED, line.owned) .. "|r"
    end
    local parts = {}
    parts[#parts + 1] = format(L.BUY_ESTIMATE, ns.Money(line.estimate and line.estimate * line.buyQty or nil))
    if line.owned > 0 then parts[#parts + 1] = TONE.good .. format(L.BUY_OWNED, line.owned) .. "|r" end
    return TONE.dim .. table.concat(parts, TONE.dim .. "   ") .. "|r"
end

local function LineButton(row, line)
    local button = row.button
    local isActive = active and active.line == line
    local label, enabled = L.BUY_QUOTE, Buy.IsAvailable()
    if isActive then
        if active.phase == "browsing" or active.phase == "searching" then
            label, enabled = L.BUY_QUOTING, false
        elseif active.phase == "quoted" or active.phase == "repriced" then
            label = active.phase == "repriced" and L.BUY_CONFIRM_NEW or L.BUY_CONFIRM
            enabled = enabled and PlayerMoney() >= active.total
        else
            label, enabled = L.BUY_BUYING, false
        end
    elseif line.need and line.buyQty <= 0 then
        enabled = false -- nothing left to buy for this line
    end
    button.label:SetText(label)
    button:SetEnabled(enabled)
    button:SetAlpha(enabled and 1 or 0.45)
    -- the confirm step is the only filled (primary) button in the dialog
    button:SetPrimary(isActive and (active.phase == "quoted" or active.phase == "repriced") and enabled)
end

--- Redraws the dialog; safe to call at any time.
function Buy.Refresh()
    if not dialog or not dialog:IsShown() or not target then return end
    dialog.title:SetText(format(L.BUY_TITLE, target.title))
    if Buy.IsAvailable() then
        dialog.banner:SetText("")
    else
        dialog.banner:SetText(TONE.bad .. L.BUY_NEED_AH .. "|r")
    end
    local pages = math.max(1, math.ceil(#target.lines / MAX_LINES))
    target.page = math.max(1, math.min(pages, target.page or 1))
    local first = (target.page - 1) * MAX_LINES
    local count = 0
    for index, row in ipairs(dialog.lines) do
        local line = target.lines[first + index]
        row.line = line
        if line then
            count = count + 1
            line.owned = line.ownedFn and line.ownedFn(line.itemID) or ns.ItemCount(line.itemID)
            if not (active and active.line == line) then
                if line.need then
                    -- qty is everything the list needs: buy only what is still missing
                    line.buyQty = math.max(0, line.qty - line.owned)
                else
                    line.buyQty = (line.owned < line.qty) and (line.qty - line.owned) or line.qty
                end
            end
            local quantity = (active and active.line == line and active.qty) or line.buyQty
            row.name:SetText(ns.Widgets.IconText(ns.ItemIcon(line.itemID),
                format("%d x %s", quantity, ns.ItemName(line.itemID, line.name))))
            row.info:SetText(LineInfo(line))
            LineButton(row, line)
            row:Show()
        else
            row:Hide()
        end
    end
    local bottom = 56 + count * LINE_HEIGHT
    dialog.note:ClearAllPoints()
    dialog.note:SetPoint("TOPLEFT", ns.Widgets.PAD, -(bottom + 10))
    dialog.money:ClearAllPoints()
    dialog.money:SetPoint("TOPLEFT", ns.Widgets.PAD, -(bottom + 44))
    dialog.money:SetText(format(L.BUY_MONEY, ns.Money(PlayerMoney())))
    local paged = pages > 1
    dialog.nextPage:ClearAllPoints()
    dialog.nextPage:SetPoint("TOPRIGHT", -ns.Widgets.PAD, -(bottom + 40))
    dialog.pageText:SetText(format(L.BUY_PAGE, target.page, pages, #target.lines))
    for _, widget in ipairs({ dialog.prevPage, dialog.nextPage, dialog.pageText }) do widget:SetShown(paged) end
    dialog.prevPage:SetEnabled(target.page > 1)
    dialog.prevPage:SetAlpha(target.page > 1 and 1 or 0.45)
    dialog.nextPage:SetEnabled(target.page < pages)
    dialog.nextPage:SetAlpha(target.page < pages and 1 or 0.45)
    dialog:SetHeight(bottom + 70)
end

local function Open(newTarget)
    if not ns.UI.GetFrame() then return end
    if not dialog then BuildDialog() end
    Buy.Cancel()
    target = newTarget
    scrim:Show()
    dialog:Show()
    Buy.Refresh()
end

function Buy.Close()
    Buy.Cancel()
    target = nil
    if dialog then
        dialog:Hide()
        scrim:Hide()
    end
end

local function NewLine(itemID, qty, name, estimate)
    return { itemID = itemID, qty = qty, name = name, estimate = estimate, owned = 0, buyQty = qty }
end

--- row: an entry from ns.AnalyzeCrates()
function Buy.OpenCrate(row)
    local lines = { NewLine(row.id, 1, row.name, row.ahPrice) }
    local options = {}
    for _, option in ipairs(row.options) do options[#options + 1] = option end
    table.sort(options, function(a, b)
        if a.cost and b.cost then return a.cost < b.cost end
        return a.cost ~= nil and b.cost == nil
    end)
    for _, option in ipairs(options) do
        if #lines < MAX_LINES then
            lines[#lines + 1] = NewLine(option.itemID, option.qty, option.name, option.unit)
        end
    end
    Open({ title = row.name, lines = lines })
end

--- items: { { itemID, qty, name, estimate (copper per unit), need, ownedFn }, ... }
--- With `need`, qty is the whole amount needed and only what `ownedFn(itemID)` (or the
--- bags plus purchases in the mail) does not cover is bought. Long lists are paged.
function Buy.OpenItems(title, items)
    local lines = {}
    for _, item in ipairs(items) do
        local line = NewLine(item.itemID, item.qty, item.name, item.estimate)
        line.need, line.ownedFn = item.need, item.ownedFn
        lines[#lines + 1] = line
    end
    Open({ title = title, lines = lines })
end

--- row: an entry from ns.AnalyzeWrits()
function Buy.OpenWrit(row)
    local writ = row.def
    Open({ title = row.name, lines = {
        NewLine(writ.id, 1, "Craftsman's Writ: " .. writ.itemName, row.ahPrice),
        NewLine(writ.item, writ.qty, row.name, row.itemUnit),
    } })
end
