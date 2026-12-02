-- Addon de la grasa - cheapest way to each reputation standing
--
-- Reputation sources (same for both supply factions):
--   * Craftsman's Writs: 75 / 125 / 200 reputation, each distinct order once a day.
--   * From Friendly: a Forged Delivery Receipt (15 Merchant's Favor) turns any
--     empty Waylaid Crate into 50 reputation, with no daily limit.
--   * Once per character: the first filled crate starts "Shipping Label", worth
--     2,000 reputation and 50 Favor. Reputation is never lost, so below 2,000 it
--     cannot have been done yet.
-- The planner picks the cheapest mix of those for a chosen number of days,
-- assuming today's prices and listings hold. It only calculates.
local ADDON, ns = ...
local L = ns.L

local Plan = {}
ns.Plan = Plan

local ceil, floor, max, min, huge, ipairs, pairs, type, pcall = math.ceil, math.floor, math.max, math.min, math.huge,
    ipairs, pairs, type, pcall

local UNIT = 25 -- every reputation amount is a multiple of 25
local WRIT_UNITS = { [2] = 3, [3] = 5, [4] = 8 } -- 75, 125, 200
local RECEIPT_UNITS = 2 -- 50
local RECEIPT_REP = 50
local RECEIPT_FAVOR = 15
local FRIENDLY = 3000
local LABEL_REP = 2000

Plan.FACTION_ID = { Alliance = 2586, Horde = 2587 }
-- reaction index (as in FACTION_STANDING_LABEL) and reputation counted from the start of Neutral
Plan.TIERS = {
    { reaction = 5, threshold = 3000 },
    { reaction = 6, threshold = 9000 },
    { reaction = 7, threshold = 21000 },
    { reaction = 8, threshold = 42000 },
}
Plan.HORIZONS = { 1, 3, 7, 14, 30 }

function Plan.StandingName(reaction)
    return (_G["FACTION_STANDING_LABEL" .. reaction]) or L["STANDING_" .. reaction]
end

--- Current standing with the player's supply faction.
-- Returns { value, known, reaction, floor, ceiling }
function Plan.GetStanding()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local factionID = Plan.FACTION_ID[faction == "Horde" and "Horde" or "Alliance"]
    local value
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
        if ok and type(data) == "table" and type(data.currentStanding) == "number" then
            value = data.currentStanding
        end
    end
    local standing = { value = value or 0, known = value ~= nil, reaction = 4, floor = 0, ceiling = FRIENDLY }
    for _, tier in ipairs(Plan.TIERS) do
        if standing.value >= tier.threshold then
            standing.reaction, standing.floor = tier.reaction, tier.threshold
            standing.ceiling = nil
        elseif not standing.ceiling then
            standing.ceiling = tier.threshold
        end
    end
    if standing.reaction == 4 then standing.ceiling = FRIENDLY end
    return standing
end

------------------------------------------------------------------------
-- Sources
------------------------------------------------------------------------

--- Every purchasable use of every writ over `days` days, cheapest first, per tier.
local function WritUses(days)
    local uses = { [2] = {}, [3] = {}, [4] = {} }
    for _, row in ipairs(ns.AnalyzeWrits(nil, true)) do
        local obtainable = row.ahPrice or row.owned > 0 or row.onQuest
        local list = uses[row.tier]
        if obtainable and list then
            local first = row.done and 2 or 1 -- an order delivered today is free again tomorrow
            for day = first, days do
                local cost
                if day == first and row.total then
                    cost = row.total -- what the player already owns counts once
                else
                    cost = row.value -- later days: a new writ and all its items at market price
                end
                if cost then list[#list + 1] = { row = row, cost = cost, today = day == 1 } end
            end
        end
    end
    local prefix = {}
    for tier, list in pairs(uses) do
        table.sort(list, function(a, b)
            if a.cost ~= b.cost then return a.cost < b.cost end
            return a.row.id < b.row.id
        end)
        local sums = { [0] = 0 }
        for index, use in ipairs(list) do sums[index] = sums[index - 1] + use.cost end
        prefix[tier] = sums
    end
    return uses, prefix
end

--- What one Forged Delivery Receipt costs in gold, and where that comes from.
local function ReceiptSource(valueFavor)
    local source = { available = false }
    for _, row in ipairs(ns.AnalyzeCrates(true)) do
        if row.ahPrice and (not source.crate or row.ahPrice < source.crate.ahPrice) then source.crate = row end
        if row.perFavor and (not source.favorCrate or row.perFavor < source.favorCrate.perFavor) then
            source.favorCrate = row
        end
    end
    if not source.crate then return source end
    source.crateCost = source.crate.ahPrice
    if valueFavor then
        if not source.favorCrate then return source end
        source.favorCost = source.favorCrate.perFavor * RECEIPT_FAVOR
    else
        source.favorCost = 0
    end
    source.cost = source.crateCost + source.favorCost
    source.available = true
    return source
end

------------------------------------------------------------------------
-- Optimisation
------------------------------------------------------------------------
-- Inside one tier every writ gives the same reputation, so the cheapest way to
-- use k of them is always the k cheapest: only the three counts need deciding.

--- Compute plans for every standing above the current one.
-- Returns { standing, days, receipt, targets = { ... }, uses }
function Plan.Compute(days, valueFavor)
    days = max(1, floor(days or 1))
    local standing = Plan.GetStanding()
    local uses, prefix = WritUses(days)
    local receipt = ReceiptSource(valueFavor)
    local result = { standing = standing, days = days, receipt = receipt, uses = uses, targets = {} }

    -- the one-time Shipping Label: the cheapest crate to buy and fill, worth 2,000
    local label
    if standing.known and standing.value < LABEL_REP then
        for _, row in ipairs(ns.AnalyzeCrates(true)) do
            local cost = row.fill and ((row.owned or 0) > 0 and row.fill or (row.ahPrice and row.ahPrice + row.fill))
            if cost and (not label or cost < label.cost) then label = { crate = row, cost = cost } end
        end
    end
    result.label = label
    local base = standing.value + (label and LABEL_REP or 0)

    local top = Plan.TIERS[#Plan.TIERS].threshold
    local maxUnits = max(0, ceil((top - base) / UNIT))

    -- f1: Journeyman only; f2: + Expert; f3: + Artisan. Index = reputation units needed.
    local journeyman, expert, artisan = prefix[2], prefix[3], prefix[4]
    local countJ, countE, countA = #uses[2], #uses[3], #uses[4]
    local f1, f2, f3, pickE, pickA = {}, {}, {}, {}, {}
    for units = 0, maxUnits do
        local need = ceil(units / WRIT_UNITS[2])
        f1[units] = need <= countJ and journeyman[need] or huge
    end
    for units = 0, maxUnits do
        local best, bestCount = f1[units], 0
        local limit = min(countE, ceil(units / WRIT_UNITS[3]))
        for count = 1, limit do
            local rest = units - count * WRIT_UNITS[3]
            local cost = expert[count] + f1[rest > 0 and rest or 0]
            if cost < best then best, bestCount = cost, count end
        end
        f2[units], pickE[units] = best, bestCount
    end
    for units = 0, maxUnits do
        local best, bestCount = f2[units], 0
        local limit = min(countA, ceil(units / WRIT_UNITS[4]))
        for count = 1, limit do
            local rest = units - count * WRIT_UNITS[4]
            local cost = artisan[count] + f2[rest > 0 and rest or 0]
            if cost < best then best, bestCount = cost, count end
        end
        f3[units], pickA[units] = best, bestCount
    end

    local totalWritRep = (countJ * WRIT_UNITS[2] + countE * WRIT_UNITS[3] + countA * WRIT_UNITS[4]) * UNIT

    for index, tier in ipairs(Plan.TIERS) do
        local target = { index = index, reaction = tier.reaction, threshold = tier.threshold,
            name = Plan.StandingName(tier.reaction) }
        target.need = max(0, tier.threshold - standing.value)
        target.reached = target.need == 0
        target.label = label and not target.reached or nil
        local need = max(0, tier.threshold - base)
        if not target.reached and need == 0 then
            target.reachable, target.cost, target.writs, target.receipts, target.rep = true, label.cost, 0, 0, LABEL_REP
            target.counts = { [2] = 0, [3] = 0, [4] = 0 }
        elseif not target.reached then
            local units = ceil(need / UNIT)
            -- receipts only exist from Friendly on, so writs must cover the part below it
            local receiptsAllowed = receipt.available and tier.threshold > FRIENDLY
            local writFloor = receiptsAllowed and ceil(max(0, FRIENDLY - base) / UNIT) or units
            local bestCost, bestWritUnits, bestReceipts = huge, nil, 0
            for writUnits = writFloor, units do
                local receipts = ceil((units - writUnits) / RECEIPT_UNITS)
                local cost = f3[writUnits] + receipts * (receipt.cost or 0)
                if cost < bestCost then bestCost, bestWritUnits, bestReceipts = cost, writUnits, receipts end
            end
            if bestWritUnits then
                local countArtisan = pickA[bestWritUnits]
                local rest = max(0, bestWritUnits - countArtisan * WRIT_UNITS[4])
                local countExpert = pickE[rest]
                rest = max(0, rest - countExpert * WRIT_UNITS[3])
                local countJourneyman = ceil(rest / WRIT_UNITS[2])
                target.reachable = true
                target.cost = bestCost
                target.counts = { [2] = countJourneyman, [3] = countExpert, [4] = countArtisan }
                target.writs = countJourneyman + countExpert + countArtisan
                target.receipts = bestReceipts
                target.rep = (countJourneyman * WRIT_UNITS[2] + countExpert * WRIT_UNITS[3]
                    + countArtisan * WRIT_UNITS[4]) * UNIT + bestReceipts * RECEIPT_REP
                if label then
                    target.cost = target.cost + label.cost
                    target.rep = target.rep + LABEL_REP
                end
            else
                target.reachable = false
                target.shortfall = max(0, need - totalWritRep)
                target.maxRep = totalWritRep
            end
        end
        result.targets[index] = target
    end
    return result
end

--- Rows describing how to carry out the plan for one target, cheapest reputation first.
function Plan.Steps(result, index)
    local target = result.targets[index]
    local steps = {}
    if not target or not target.reachable then return steps end

    local labelStep
    if target.label and result.label then
        labelStep = { kind = "label", name = L.PLAN_STEP_LABEL, crate = result.label.crate, times = 1,
            each = result.label.cost, cost = result.label.cost, rep = LABEL_REP, repEach = LABEL_REP,
            perRep = result.label.cost / LABEL_REP }
    end

    local byWrit, order = {}, {}
    for tier = 2, 4 do
        local list = result.uses[tier]
        for position = 1, target.counts[tier] do
            local use = list[position]
            local step = byWrit[use.row.id]
            if not step then
                step = { kind = "writ", row = use.row, id = use.row.id, name = use.row.name, tier = use.row.tier,
                    times = 0, cost = 0, rep = 0, repEach = use.row.rep, today = false }
                byWrit[use.row.id] = step
                order[#order + 1] = step
            end
            step.times = step.times + 1
            step.cost = step.cost + use.cost
            step.rep = step.rep + use.row.rep
            if use.today then step.today = true end
        end
    end
    for _, step in ipairs(order) do
        step.each = step.cost / step.times
        step.perRep = step.cost / step.rep
        steps[#steps + 1] = step
    end
    table.sort(steps, function(a, b)
        if a.perRep ~= b.perRep then return a.perRep < b.perRep end
        return a.id < b.id
    end)
    if labelStep then table.insert(steps, 1, labelStep) end

    if target.receipts > 0 then
        local receipt = result.receipt
        steps[#steps + 1] = {
            kind = "receipt", name = L.PLAN_STEP_RECEIPT, crate = receipt.crate, times = target.receipts,
            each = receipt.crateCost, cost = receipt.crateCost * target.receipts,
            rep = target.receipts * RECEIPT_REP, repEach = RECEIPT_REP,
            perRep = receipt.cost / RECEIPT_REP,
        }
        local favor = target.receipts * RECEIPT_FAVOR
        local crate = receipt.favorCrate
        if receipt.favorCost > 0 and crate then
            local crates = ceil(favor / crate.favor)
            steps[#steps + 1] = {
                kind = "favor", name = L.PLAN_STEP_FAVOR, crate = crate, favor = favor, times = crates,
                each = crate.total, cost = receipt.favorCost * target.receipts, rep = 0,
            }
        else
            steps[#steps + 1] = { kind = "favor", name = L.PLAN_STEP_FAVOR_OWN, favor = favor, times = favor,
                cost = 0, rep = 0, own = true }
        end
    end
    return steps
end

--- Adds the writs of a plan that can be delivered today to the route selection.
function Plan.SelectToday(steps)
    local added = 0
    for _, step in ipairs(steps) do
        if step.kind == "writ" and step.today and not ns.char.selected[step.id] then
            ns.char.selected[step.id] = true
            added = added + 1
        end
    end
    return added
end
