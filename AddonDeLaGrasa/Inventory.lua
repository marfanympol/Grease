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
local bankSeenThisSession = false

local function Store()
    local char = ns.char
    if not char then return nil end
    if type(char.inventory) ~= "table" then char.inventory = {} end
    local store = char.inventory
    if type(store.bank) ~= "table" then store.bank = {} end
    if type(store.mail) ~= "table" then store.mail = {} end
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
    store.mail, store.mailTime = counts, time()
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
        mailOpen = true
        Queue("mail", Inventory.ScanMail)
    elseif event == "MAIL_CLOSED" then
        mailOpen = false
    elseif event == "MAIL_INBOX_UPDATE" then
        if mailOpen then Queue("mail", Inventory.ScanMail) end
    elseif bankOpen then -- bank slots or bags changed while the bank is open
        Queue("bank", Inventory.ScanBank)
    end
end)
