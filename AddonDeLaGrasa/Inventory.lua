-- Addon de la grasa - what the character owns: bags, bank and mailbox
--
-- Bags are read live. The game only shows the bank and the mailbox while they
-- are open, so both are remembered (per character) from the last time the
-- player opened them, and refreshed whenever they are open again. Read-only:
-- nothing is moved, taken or sent.
local ADDON, ns = ...

local Inventory = {}
ns.Inventory = Inventory

local pcall, type, ipairs, pairs, time = pcall, type, ipairs, pairs, time

local GetItemCountFn = (C_Item and C_Item.GetItemCount) or GetItemCount
local Container = C_Container

local bankOpen, mailOpen = false, false
local mailSeenOpen = false -- the mailbox was already read since it opened (so a drop means a pickup)
local PENDING_ARRIVAL = 15 * 60 -- seconds a purchase gets to reach the mailbox
local bankSeenThisSession = false

local function Store()
    local char = ns.char
    if not char then return nil end
    if type(char.inventory) ~= "table" then char.inventory = {} end
    local store = char.inventory
    if type(store.bank) ~= "table" then store.bank = {} end
    if type(store.mail) ~= "table" then store.mail = {} end
    -- bought at the Auction House and not picked up from the mailbox yet: [itemID] = { n = count, t = time() }
    if type(store.pending) ~= "table" then store.pending = {} end
    return store
end

------------------------------------------------------------------------
-- Counting
------------------------------------------------------------------------
local function Call(fn, ...)
    if not fn then return 0 end
    local ok, count = pcall(fn, ...)
    if ok and type(count) == "number" then return count end
    return 0
end

local function BagCount(itemID)
    return Call(GetItemCountFn, itemID)
end

--- Bank count the client knows right now (modern clients keep it after login).
local function LiveBankCount(itemID)
    local total = Call(GetItemCountFn, itemID, true, false, true, true)
    local bags = BagCount(itemID)
    return total > bags and (total - bags) or 0
end

--- Returns total, bags, bank, mail.
function Inventory.Count(itemID)
    local bags = BagCount(itemID)
    local store = Store()
    local saved = store and store.bank[itemID] or 0
    local bank
    if bankSeenThisSession then
        bank = saved
    else
        local live = LiveBankCount(itemID)
        bank = live > saved and live or saved
    end
    local mail = store and store.mail[itemID] or 0
    return bags + bank + mail, bags, bank, mail
end

function Inventory.Total(itemID)
    return (Inventory.Count(itemID))
end

--- How many of an item were bought at the Auction House and still wait in the mailbox.
function Inventory.Pending(itemID)
    local store = Store()
    local entry = store and store.pending[itemID]
    return entry and entry.n or 0
end

--- Everything bought and not picked up yet: { { id, n }, ... }, most first.
function Inventory.PendingList()
    local list = {}
    local store = Store()
    if not store then return list end
    for itemID, entry in pairs(store.pending) do
        if entry.n and entry.n > 0 then list[#list + 1] = { id = itemID, n = entry.n } end
    end
    table.sort(list, function(a, b) return a.n > b.n end)
    return list
end

local function AddPending(itemID, count)
    local store = Store()
    if not store or not itemID or not count or count <= 0 then return end
    local entry = store.pending[itemID] or { n = 0 }
    entry.n, entry.t = entry.n + count, time()
    store.pending[itemID] = entry
    if ns.QueueRefresh then ns.QueueRefresh() end
    if ns.Buy and ns.Buy.Refresh then ns.Buy.Refresh() end -- the buy window counts it at once
end

--- When the bank and the mailbox were last seen (time() values, or nil).
function Inventory.Seen()
    local store = Store()
    if not store then return nil, nil end
    return store.bankTime, store.mailTime
end

------------------------------------------------------------------------
-- Scanning (only while the bank or the mailbox is open)
------------------------------------------------------------------------
local function BankContainers()
    local list = {}
    local bagIndex = Enum and Enum.BagIndex
    if bagIndex then
        for name, id in pairs(bagIndex) do
            if type(name) == "string" and type(id) == "number" and name:find("BankTab_%d") then
                list[#list + 1] = id
            end
        end
    end
    if #list == 0 then
        -- older layout: the bank window (-1) and bank bags after the backpack bags
        list[1] = BANK_CONTAINER or -1
        local first = (NUM_BAG_SLOTS or 4) + 1
        for id = first, first + (NUM_BANKBAGSLOTS or 7) - 1 do list[#list + 1] = id end
    end
    table.sort(list)
    return list
end

local function SlotItem(bag, slot)
    if Container and Container.GetContainerItemInfo then
        local ok, info = pcall(Container.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" and info.itemID then return info.itemID, info.stackCount or 1 end
        return nil
    end
    if GetContainerItemInfo and GetContainerItemID then
        local ok, _, count = pcall(GetContainerItemInfo, bag, slot)
        local okID, itemID = pcall(GetContainerItemID, bag, slot)
        if ok and okID and itemID then return itemID, count or 1 end
    end
    return nil
end

local function NumSlots(bag)
    local fn = (Container and Container.GetContainerNumSlots) or GetContainerNumSlots
    return Call(fn, bag)
end

function Inventory.ScanBank()
    local store = Store()
    if not store or not bankOpen then return end
    local counts = {}
    for _, bag in ipairs(BankContainers()) do
        for slot = 1, NumSlots(bag) do
            local itemID, count = SlotItem(bag, slot)
            if itemID then counts[itemID] = (counts[itemID] or 0) + count end
        end
    end
    store.bank, store.bankTime = counts, time()
    bankSeenThisSession = true
end

function Inventory.ScanMail()
    local store = Store()
    if not store or not mailOpen or not GetInboxNumItems or not GetInboxItem then return end
    local counts = {}
    local okCount, mails = pcall(GetInboxNumItems)
    local perMail = ATTACHMENTS_MAX_RECEIVE or 16
    for index = 1, (okCount and mails or 0) do
        for attachment = 1, perMail do
            local ok, _, itemID, _, count = pcall(GetInboxItem, index, attachment)
            if ok and itemID then counts[itemID] = (counts[itemID] or 0) + (count or 1) end
        end
    end
    -- bought items: what left the mailbox since the last look (while it stayed open) was picked
    -- up; once the purchase has had time to arrive, no more can be waiting than the mailbox holds
    local now = time()
    for itemID, entry in pairs(store.pending) do
        local inMail = counts[itemID] or 0
        if mailSeenOpen then
            local before = store.mail[itemID] or 0
            if inMail < before then entry.n = entry.n - (before - inMail) end
        end
        if inMail < entry.n and now - (entry.t or 0) > PENDING_ARRIVAL then entry.n = inMail end
        if entry.n <= 0 then store.pending[itemID] = nil end
    end
    store.mail, store.mailTime = counts, now
    mailSeenOpen = true
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local events = CreateFrame("Frame")
local scanQueued = {}

local function Queue(kind, fn)
    if scanQueued[kind] then return end
    scanQueued[kind] = true
    C_Timer.After(0.3, function()
        scanQueued[kind] = nil
        fn()
        ns.QueueRefresh()
    end)
end

for _, event in ipairs({ "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED",
    "PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED", "BAG_UPDATE_DELAYED", "MAIL_SHOW", "MAIL_INBOX_UPDATE", "MAIL_CLOSED" }) do
    pcall(events.RegisterEvent, events, event)
end

events:SetScript("OnEvent", function(_, event)
    if event == "BANKFRAME_OPENED" then
        bankOpen = true
        Queue("bank", Inventory.ScanBank)
    elseif event == "BANKFRAME_CLOSED" then
        if bankOpen then Inventory.ScanBank() end
        bankOpen = false
    elseif event == "MAIL_SHOW" then
        mailOpen, mailSeenOpen = true, false
        Queue("mail", Inventory.ScanMail)
    elseif event == "MAIL_CLOSED" then
        -- one last look, so a pickup right before closing still counts
        if mailOpen then Inventory.ScanMail() end
        mailOpen, mailSeenOpen = false, false
        ns.QueueRefresh()
    elseif event == "MAIL_INBOX_UPDATE" then
        if mailOpen then Queue("mail", Inventory.ScanMail) end
    elseif event == "BAG_UPDATE_DELAYED" and mailOpen then -- something taken from the mailbox
        Queue("mail", Inventory.ScanMail)
        if bankOpen then Queue("bank", Inventory.ScanBank) end
    elseif bankOpen then -- bank slots or bags changed while the bank is open
        Queue("bank", Inventory.ScanBank)
    end
end)

------------------------------------------------------------------------
-- Purchases: what is bought at the Auction House goes to the mailbox.
-- Read-only: these hooks run after the game's own calls and change nothing.
------------------------------------------------------------------------
local AH = C_AuctionHouse
local lastCommodity -- { id, n }: the commodity purchase in progress
local lastItemKey -- the last item searched, to find what an auction ID was
local bids = {} -- [auctionID] = { id, n }: buyouts waiting for the server

if AH and hooksecurefunc then
    local function Hook(name, fn)
        if type(AH[name]) == "function" then pcall(hooksecurefunc, AH, name, fn) end
    end
    local function Commodity(itemID, quantity)
        if itemID and quantity then lastCommodity = { id = itemID, n = quantity } end
    end
    Hook("StartCommoditiesPurchase", Commodity)
    Hook("ConfirmCommoditiesPurchase", Commodity)
    Hook("SendSearchQuery", function(itemKey) lastItemKey = itemKey end)
    Hook("PlaceBid", function(auctionID, bidAmount)
        if not auctionID or not lastItemKey or not AH.GetNumItemSearchResults then return end
        local okCount, count = pcall(AH.GetNumItemSearchResults, lastItemKey)
        for index = 1, (okCount and count or 0) do
            local ok, info = pcall(AH.GetItemSearchResultInfo, lastItemKey, index)
            if ok and type(info) == "table" and info.auctionID == auctionID then
                -- only a buyout is a purchase; a lower bid is not bought yet
                if info.buyoutAmount and bidAmount and bidAmount >= info.buyoutAmount then
                    bids[auctionID] = { id = info.itemKey and info.itemKey.itemID or lastItemKey.itemID,
                        n = info.quantity or 1 }
                end
                break
            end
        end
    end)
end

local buys = CreateFrame("Frame")
for _, event in ipairs({ "COMMODITY_PURCHASE_SUCCEEDED", "COMMODITY_PURCHASE_FAILED",
    "AUCTION_HOUSE_PURCHASE_COMPLETED", "AUCTION_HOUSE_CLOSED" }) do
    pcall(buys.RegisterEvent, buys, event)
end
buys:SetScript("OnEvent", function(_, event, arg1)
    if event == "COMMODITY_PURCHASE_SUCCEEDED" then
        if lastCommodity then AddPending(lastCommodity.id, lastCommodity.n) end
        lastCommodity = nil
    elseif event == "COMMODITY_PURCHASE_FAILED" then
        lastCommodity = nil
    elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then
        local bid = arg1 and bids[arg1]
        if bid then AddPending(bid.id, bid.n) end
        if arg1 then bids[arg1] = nil end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        lastCommodity, lastItemKey, bids = nil, nil, {}
        -- a reminder on the way out of the Auction House
        local list = Inventory.PendingList()
        if #list > 0 and ns.Print then ns.Print(Inventory.PendingText(list)) end
    end
end)

--- "Waiting in your mailbox: 72 Linen Cloth, 13 Bruiseweed and 2 more".
function Inventory.PendingText(list)
    list = list or Inventory.PendingList()
    local L = ns.L
    local parts = {}
    for index, entry in ipairs(list) do
        if index > 3 then break end
        parts[#parts + 1] = entry.n .. " " .. ns.ItemName(entry.id)
    end
    local text = table.concat(parts, ", ")
    if #list > 3 then text = text .. " " .. string.format(L.MAIL_MORE, #list - 3) end
    return string.format(L.MAIL_WAITING, text)
end
