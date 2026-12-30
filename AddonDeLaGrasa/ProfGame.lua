-- Addon de la grasa - what the game itself says about professions
--
-- While a profession window is open the game shows, for every recipe: its
-- name, whether the character knows it, its colour at the current skill, the
-- skill at which it turns grey, what it needs and what it makes. A trainer
-- shows what each recipe costs and the skill it needs. The add-on writes that
-- down (read-only: it never crafts or trains) and, each time it sees a recipe
-- change colour, narrows down where the colours change. Professions.lua uses
-- it in place of the old Classic data wherever the game has spoken.
local ADDON, ns = ...

local Game = {}
ns.ProfGame = Game
Game.version = 0 -- goes up whenever new game data is written down

local max, min, ipairs, pairs, type, pcall, time, lower = math.max, math.min, ipairs, pairs, type, pcall, time,
    string.lower

local TS = C_TradeSkillUI

-- skill line -> key used by Professions.lua
local BY_SKILL_LINE = {
    [171] = "Alchemy", [164] = "Blacksmithing", [202] = "Engineering", [165] = "Leatherworking",
    [197] = "Tailoring", [185] = "Cooking", [129] = "First Aid", [333] = "Enchanting",
}
Game.BY_SKILL_LINE = BY_SKILL_LINE

-- relative difficulty from the game: 0 optimal (orange), 1 medium (yellow), 2 easy (green), 3 trivial (grey)
local ORANGE, YELLOW, GREEN = 0, 1, 2 -- 3 is trivial (grey): nothing to narrow down

local function Store(key)
    ns.db.profGame = ns.db.profGame or {}
    ns.db.profGame[key] = ns.db.profGame[key] or { recipes = {}, trainer = {} }
    return ns.db.profGame[key]
end

--- What the game has said about a profession, or nil if its window was never opened.
function Game.Get(key)
    return ns.db and ns.db.profGame and ns.db.profGame[key] or nil
end

------------------------------------------------------------------------
-- Colour bounds: each observation narrows where the colours change
------------------------------------------------------------------------
-- entry.b = { learnHi, yellowLo, yellowHi, greenLo, greenHi }
--   learnHi  : the recipe was usable (orange or later) at this skill
--   yellowLo : still orange here, so yellow starts above
--   yellowHi : already yellow (or later) here
--   greenLo / greenHi : the same for green
local function Observe(entry, skill, difficulty)
    local b = entry.b or {}
    entry.b = b
    b[1] = min(b[1] or skill, skill)
    if difficulty == ORANGE then
        b[2] = max(b[2] or 0, skill + 1)
    elseif difficulty == YELLOW then
        b[3] = min(b[3] or skill, skill)
        b[4] = max(b[4] or 0, skill + 1)
    elseif difficulty == GREEN then
        b[3] = min(b[3] or skill, skill)
        b[5] = min(b[5] or skill, skill)
    end
end
Game.Observe = Observe

--- Known range of where yellow (or green) starts: lo, hi (either may be nil).
function Game.Bounds(entry, which)
    local b = entry and entry.b
    if not b then return nil, nil end
    if which == "yellow" then return b[2], b[3] end
    if which == "green" then return b[4], b[5] end
    return nil, b[1]
end

------------------------------------------------------------------------
-- Reading the profession window
------------------------------------------------------------------------
local function CurrentProfession()
    if not TS then return nil end
    local ok, info = pcall(TS.GetBaseProfessionInfo)
    if ok and type(info) == "table" and info.professionID and BY_SKILL_LINE[info.professionID] then
        return BY_SKILL_LINE[info.professionID], info.skillLevel, info.maxSkillLevel
    end
    -- older shape of the same information
    if GetTradeSkillLine then
        local okLine, name, rank, maxRank = pcall(GetTradeSkillLine)
        if okLine and name and ns.Prof then
            for _, prof in ipairs(ns.Prof.LIST) do
                if name == prof.key or name == ns.L[prof.label] then return prof.key, rank, maxRank end
            end
        end
    end
    return nil
end

local function RecipeIDs()
    for _, name in ipairs({ "GetAllRecipeIDs", "GetFilteredRecipeIDs" }) do
        if TS and TS[name] then
            local ok, ids = pcall(TS[name])
            if ok and type(ids) == "table" and #ids > 0 then return ids end
        end
    end
    return {}
end

local function Schematic(recipeID)
    if not (TS and TS.GetRecipeSchematic) then return nil end
    local ok, schematic = pcall(TS.GetRecipeSchematic, recipeID, false)
    if not ok or type(schematic) ~= "table" then return nil end
    -- an enchant makes no item: no product, only its reagents
    local product = schematic.outputItemID
    local reagents = {}
    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        local reagent = slot.reagents and slot.reagents[1]
        if reagent and reagent.itemID and (slot.quantityRequired or 0) > 0 then
            reagents[#reagents + 1] = reagent.itemID
            reagents[#reagents + 1] = slot.quantityRequired
        end
    end
    local yield = ((schematic.quantityMin or 1) + (schematic.quantityMax or schematic.quantityMin or 1)) / 2
    return product, max(1, yield), reagents
end

--- What a recipe needs besides its reagents (tools, an anvil or forge nearby...), as the game
-- names it: { "Blacksmith Hammer", "Anvil" }, or nil when nothing or the game does not say.
local function Requirements(recipeID)
    if not (TS and TS.GetRecipeRequirements) then return nil end
    local ok, list = pcall(TS.GetRecipeRequirements, recipeID)
    if not ok or type(list) ~= "table" then return nil end
    local names = {}
    for _, requirement in ipairs(list) do
        local name = type(requirement) == "table" and requirement.name
        if type(name) == "string" and name ~= "" then names[#names + 1] = name end
    end
    return #names > 0 and names or nil
end

-- How a recipe's description says it has a cooldown ("may only be performed once per hour").
local NUMBER_WORDS = { one = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7,
    dos = 2, tres = 3, cuatro = 4, cinco = 5, seis = 6, siete = 7 }
local function Count(text)
    return tonumber(text) or NUMBER_WORDS[text]
end

--- Hours between two crafts as the recipe's description says, or nil.
local function DescribedCooldown(recipeID)
    if not (TS and TS.GetRecipeDescription) then return nil end
    local ok, text = pcall(TS.GetRecipeDescription, recipeID)
    if not ok or type(text) ~= "string" or text == "" then return nil end
    text = text:lower()
    if text:find("once per hour") or text:find("once an hour") or text:find("una vez por hora")
        or text:find("una vez cada hora") then return 1 end
    if text:find("once per day") or text:find("once a day") or text:find("once every day")
        or text:find("una vez al d") or text:find("una vez por d") or text:find("una vez cada d.a[^s]") then return 24 end
    local n, unit = text:match("once every (%w+) (%a+)")
    if not n then n, unit = text:match("una vez cada (%w+) (%a+)") end
    n = n and Count(n)
    if n and unit then
        if unit:find("^hour") or unit:find("^hora") then return n end
        if unit:find("^day") or unit:find("^d") then return n * 24 end
    end
    return nil
end

--- Reads every recipe of the open profession window. Returns the number read.
function Game.Capture()
    if not ns.db then return 0 end
    local key, skill = CurrentProfession()
    if not key or not skill then return 0 end
    local store = Store(key)
    local learned = {}
    local read, unlearned = 0, 0
    for _, recipeID in ipairs(RecipeIDs()) do
        local okInfo, info = pcall(TS.GetRecipeInfo, recipeID)
        -- enchants are read too (Enchanting); salvage spells such as Disenchant are not recipes
        if okInfo and type(info) == "table" and not info.isSalvageRecipe then
            local product, yield, reagents = Schematic(recipeID)
            if product or (key == "Enchanting" and reagents and #reagents > 0) then
                local entry = store.recipes[recipeID] or {}
                entry.n, entry.p, entry.y, entry.r = info.name, product, yield, reagents
                entry.q = Requirements(recipeID)
                -- 0: the description was read and names no cooldown
                entry.cd = DescribedCooldown(recipeID) or (TS.GetRecipeDescription and 0 or nil)
                if info.maxTrivialLevel and info.maxTrivialLevel > 0 then entry.g = info.maxTrivialLevel end
                if info.learned then
                    learned[recipeID] = true
                    if info.relativeDifficulty then Observe(entry, skill, info.relativeDifficulty) end
                else
                    unlearned = unlearned + 1
                end
                store.recipes[recipeID] = entry
                read = read + 1
            end
        end
    end
    if read == 0 then return 0 end
    store.t, store.skill = time(), skill
    -- the game lists recipes the character does not know yet: then a Classic recipe that
    -- is missing from the list does not exist in Forever
    if unlearned > 0 then store.full = true end
    Game.version = Game.version + 1
    ns.char.profLearned = ns.char.profLearned or {}
    ns.char.profLearned[key] = learned
    if ns.Scan then
        for _, entry in pairs(store.recipes) do
            for index = 1, #(entry.r or {}), 2 do ns.Scan.AddInterest(entry.r[index]) end
        end
    end
    return read
end

------------------------------------------------------------------------
-- Reading a trainer
------------------------------------------------------------------------
--- Writes down what a profession trainer offers: cost and skill needed, by recipe name.
function Game.CaptureTrainer()
    if not (ns.db and GetNumTrainerServices and GetTrainerServiceInfo) then return 0 end
    if IsTradeskillTrainer then
        local ok, isTrade = pcall(IsTradeskillTrainer)
        if ok and not isTrade then return 0 end
    end
    local okCount, count = pcall(GetNumTrainerServices)
    if not okCount or type(count) ~= "number" then return 0 end
    local read = 0
    for index = 1, count do
        local ok, name, _, category = pcall(GetTrainerServiceInfo, index)
        if ok and name and category ~= "header" then
            local okReq, skillName, skillRank = false, nil, nil
            if GetTrainerServiceSkillReq then okReq, skillName, skillRank = pcall(GetTrainerServiceSkillReq, index) end
            local okCost, cost = false, nil
            if GetTrainerServiceCost then okCost, cost = pcall(GetTrainerServiceCost, index) end
            local key
            if okReq and skillName and ns.Prof then
                for _, prof in ipairs(ns.Prof.LIST) do
                    if skillName == prof.key or skillName == ns.L[prof.label] then key = prof.key end
                end
            end
            -- what the recipe makes, when the game says: it tells apart recipes that share a name
            local product
            if GetTrainerServiceItemLink then
                local okLink, link = pcall(GetTrainerServiceItemLink, index)
                if okLink and type(link) == "string" then product = tonumber(link:match("item:(%d+)")) end
            end
            if key then
                Store(key).trainer[lower(name)] = { c = okCost and cost or nil, s = okReq and skillRank or nil,
                    p = product }
                read = read + 1
                Game.version = Game.version + 1
            end
        end
    end
    return read
end

--- Trainer entry for a recipe name in a profession, or nil.
function Game.Trainer(key, name)
    local store = Game.Get(key)
    if not store or not name then return nil end
    return store.trainer[lower(name)]
end

--- A recipe was just learned (from a recipe item or a trainer): marked as learned in every
-- profession that lists it, so it leaves the shopping list without reopening the window.
function Game.Learned(recipeID)
    if not (ns.db and ns.db.profGame and ns.char and type(recipeID) == "number") then return 0 end
    local marked = 0
    for key, store in pairs(ns.db.profGame) do
        if store.recipes and store.recipes[recipeID] then
            ns.char.profLearned = ns.char.profLearned or {}
            ns.char.profLearned[key] = ns.char.profLearned[key] or {}
            ns.char.profLearned[key][recipeID] = true
            marked = marked + 1
        end
    end
    -- recipes not read from the window yet are matched by the spell's name (Professions.lua)
    local name
    if C_Spell and C_Spell.GetSpellName then
        local ok, value = pcall(C_Spell.GetSpellName, recipeID)
        if ok then name = value end
    end
    if not name and GetSpellInfo then
        local ok, value = pcall(GetSpellInfo, recipeID)
        if ok then name = value end
    end
    if type(name) == "string" and name ~= "" then
        ns.char.profLearnedNames = ns.char.profLearnedNames or {}
        ns.char.profLearnedNames[lower(name)] = true
        marked = marked + 1
    end
    if marked > 0 then Game.version = Game.version + 1 end
    return marked
end

------------------------------------------------------------------------
-- Events (reading only)
------------------------------------------------------------------------
local events = CreateFrame("Frame")
local queued = false
local function Queue(fn)
    if queued then return end
    queued = true
    C_Timer.After(1, function()
        queued = false
        local ok, read = pcall(fn)
        if ok and read and read > 0 and ns.QueueRefresh then ns.QueueRefresh() end
    end)
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" then
        for _, name in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED",
            "SKILL_LINES_CHANGED", "TRAINER_SHOW", "TRAINER_UPDATE", "NEW_RECIPE_LEARNED", "LEARNED_SPELL_IN_TAB" }) do
            pcall(events.RegisterEvent, events, name)
        end
    elseif event == "NEW_RECIPE_LEARNED" or event == "LEARNED_SPELL_IN_TAB" then
        local ok, marked = pcall(Game.Learned, arg1)
        if ok and marked and marked > 0 and ns.QueueRefresh then ns.QueueRefresh() end
        Queue(Game.Capture) -- the window, if open, says the rest
    elseif event == "TRAINER_SHOW" or event == "TRAINER_UPDATE" then
        Queue(Game.CaptureTrainer)
    elseif event == "SKILL_LINES_CHANGED" then
        -- a profession learned, unlearned or skilled up: the list of professions changes now
        if ns.Prof and ns.Prof.ForgetSkills then ns.Prof.ForgetSkills() end
        if ns.QueueRefresh then ns.QueueRefresh() end
        Queue(Game.Capture)
    else
        Queue(Game.Capture)
    end
end)
