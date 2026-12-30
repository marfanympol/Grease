-- Addon de la grasa - cheapest way to level a profession
--
-- For every skill point between the start and the target it picks the recipe
-- with the lowest expected cost for that point, using the classic skill-up
-- odds: orange always gives a point; yellow and green give it with chance
-- (grey - skill) / (grey - yellow); grey never does. A small penalty for
-- changing recipe keeps the plan to a few long steps. Recipe data is checked
-- against the game itself (see Recipes below); prices come from the add-on's
-- own Auction House scans, TSM as a backup, or vendors for thread, vials,
-- flux... It only calculates.
local ADDON, ns = ...
local L = ns.L

local Prof = {}
ns.Prof = Prof

local ceil, floor, max, min, huge, ipairs, pairs, type, pcall = math.ceil, math.floor, math.max, math.min, math.huge,
    ipairs, pairs, type, pcall

local CRAFT_DEPTH = 3 -- intermediate reagents crafted at most this deep
local SWITCH_FACTOR = 0.35 -- changing recipe must save at least this share of a point's cost
local GAP_ONLY = 1e9 -- selection cost of a recipe with no known price: used only to fill a gap

-- key = name used in ProfData.lua
Prof.LIST = {
    { key = "Alchemy", skillLine = 171, icon = "Interface\\Icons\\Trade_Alchemy", label = "PROF_1" },
    { key = "Blacksmithing", skillLine = 164, icon = "Interface\\Icons\\Trade_BlackSmithing", label = "PROF_2" },
    { key = "Enchanting", skillLine = 333, icon = "Interface\\Icons\\Trade_Engraving", label = "PROF_8" },
    { key = "Engineering", skillLine = 202, icon = "Interface\\Icons\\Trade_Engineering", label = "PROF_3" },
    { key = "Leatherworking", skillLine = 165, icon = "Interface\\Icons\\INV_Misc_ArmorKit_17", label = "PROF_4" },
    { key = "Tailoring", skillLine = 197, icon = "Interface\\Icons\\Trade_Tailoring", label = "PROF_5" },
    { key = "Cooking", skillLine = 185, icon = "Interface\\Icons\\INV_Misc_Food_15", label = "PROF_6" },
    { key = "First Aid", skillLine = 129, icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice", label = "PROF_7" },
}
Prof.BY_KEY = {}
for _, prof in ipairs(Prof.LIST) do Prof.BY_KEY[prof.key] = prof end

-- Training ranks: the cap of each rank, the skill and character level needed to train the next one
Prof.RANKS = {
    { cap = 75, label = "RANK_1" },
    { cap = 150, label = "RANK_2", skill = 50, level = 10 },
    { cap = 225, label = "RANK_3", skill = 125, level = 20 },
    { cap = 300, label = "RANK_4", skill = 200, level = 35 },
}
Prof.TARGETS = { 75, 150, 225, 300 }

-- Cooking and First Aid: Expert is a book a vendor sells, Artisan a quest (from skill 225, not 200)
local SECONDARY_ARTISAN = { cap = 300, label = "RANK_4", skill = 225, level = 35 }
local RANK_SOURCES = {
    Cooking = {
        [225] = { how = "book", item = 16072, cost = 10000 },
        [300] = { how = "quest", quest = "Clamlette Surprise", bring = { { 12207, 12 }, { 7974, 10 }, { 8932, 20 } } },
    },
    ["First Aid"] = {
        [225] = { how = "book", item = 16084, cost = 10000 },
        [300] = { how = "quest", quest = "Triage" },
    },
}

--- How a rank is learned when no trainer teaches it: { how = "book" / "quest", ... }, or nil.
function Prof.RankSource(key, cap)
    return RANK_SOURCES[key] and RANK_SOURCES[key][cap] or nil
end

--- A training rank (index in Prof.RANKS) as this profession has it.
local function RankOf(key, index)
    if index == 4 and RANK_SOURCES[key] then return SECONDARY_ARTISAN end
    return Prof.RANKS[index]
end

------------------------------------------------------------------------
-- Recipes: Classic data corrected by what the game says
------------------------------------------------------------------------
-- ProfData.lua holds the Classic recipe list. Forever changed some recipes, so
-- every recipe is checked against what the profession window showed (ProfGame):
--   * reagents, yield and the skill at which it turns grey come from the game;
--   * the skill to learn it and its trainer fee come from the trainer window;
--   * where it turns yellow and green the game never says: the add-on narrows it
--     down from the colours it has seen. Until then it keeps Classic's values when
--     Classic's grey matches the game's (marked "Classic"), or estimates them from
--     the usual proportions of the profession (marked "estimate");
--   * when the game lists recipes not yet learned, a Classic recipe missing from
--     that list does not exist in Forever and is dropped, and recipes Forever
--     added are planned too.
-- ProfForever.lua holds Forever's own colour levels for nearly every recipe (marked
-- "forever"). Where it has a recipe, its yellow and green replace Classic's values and the
-- estimates, and its learn and grey levels are used until the trainer and the profession
-- window have been read. Colours seen in the game still narrow everything down.
-- recipe.est says which values are not from the game: { learn, yellow, green, grey }.
local parsed = {}

-- Forever levels of a recipe: by spell ID, or else by English name when the name is unique
-- in that profession. Returns { orange, yellow, green, grey } or nil.
local foreverByName = {}
local function ForeverLevels(key, recipeID, name)
    local levels = ns.ProfForever and ns.ProfForever[key]
    if not levels then return nil end
    if recipeID and levels[recipeID] then return levels[recipeID] end
    if not name then return nil end
    local index = foreverByName[key]
    if not index then
        index = {}
        for _, entry in pairs(levels) do
            local lower = entry[5]:lower()
            index[lower] = (index[lower] == nil) and entry or false -- false: two recipes share it
        end
        foreverByName[key] = index
    end
    return index[name:lower()] or nil
end

--- Uses Forever's levels. Learn and grey levels already read from the game are kept.
local function ApplyForever(recipe, levels)
    if recipe.est.learn then recipe.orange, recipe.est.learn = levels[1], "forever" end
    if recipe.est.grey then recipe.grey, recipe.est.grey = levels[4], "forever" end
    recipe.yellow, recipe.green = levels[2], levels[3]
    recipe.est.yellow, recipe.est.green = "forever", "forever"
    recipe.yellow = max(recipe.orange, min(recipe.yellow, recipe.grey))
    recipe.green = max(recipe.yellow, min(recipe.green, recipe.grey))
end

local function Median(values)
    if #values == 0 then return nil end
    table.sort(values)
    return values[floor((#values + 1) / 2)]
end

-- Recipes in ProfData.lua that were added in The Burning Crusade, below skill 300: the source
-- data mixes them in. They are left out of the Classic list; if Forever does have one, the
-- profession window lists it and it comes back as a recipe Forever added.
local NOT_CLASSIC = {
    [29201] = true, -- Thick Bronze Darts (Blacksmithing)
    [29202] = true, -- Whirling Steel Axes (Blacksmithing)
    [29964] = true, -- Blackstorm Leggings (Leatherworking)
    [29970] = true, -- Wildfeather Leggings (Leatherworking)
    [29971] = true, -- Dragonstrike Leggings (Leatherworking)
    [24105] = true, -- Roasted Moongraze Tenderloin (Cooking)
    [27635] = true, -- Lynx Steak (Cooking)
    [27636] = true, -- Bat Bites (Cooking)
    [22645] = true, -- Crunchy Spider Surprise (Cooking)
}

local function ClassicList(key)
    local list, ratiosY, ratiosG = {}, {}, {}
    for index, raw in ipairs(ns.ProfRecipes[key] or {}) do
        if not NOT_CLASSIC[raw[1]] then
            local reagents = {}
            local flat = raw[7]
            for position = 1, #flat, 2 do
                reagents[#reagents + 1] = { id = flat[position], count = flat[position + 1] }
            end
            local source = raw[8]
            local recipe = {
                index = index, product = raw[1], yield = raw[2],
                orange = raw[3], yellow = raw[4], green = raw[5], grey = raw[6],
                reagents = reagents, est = { learn = "classic", yellow = "classic", green = "classic", grey = "classic" },
            }
            if source == 0 then
                recipe.source = "trainer"
            elseif type(source) == "table" and source[2] then
                recipe.source, recipe.recipeItem, recipe.vendorCost, recipe.faction = "vendor", source[1], source[2], source[3]
            elseif type(source) == "table" then
                recipe.source, recipe.recipeItem = "drop", source[1]
            end
            if recipe.grey > recipe.orange then
                ratiosY[#ratiosY + 1] = (recipe.yellow - recipe.orange) / (recipe.grey - recipe.orange)
                ratiosG[#ratiosG + 1] = (recipe.green - recipe.orange) / (recipe.grey - recipe.orange)
            end
            list[#list + 1] = recipe
        end
    end
    return list, Median(ratiosY) or 0.4, Median(ratiosG) or 0.7
end

local function GameReagents(flat)
    local reagents = {}
    for position = 1, #(flat or {}), 2 do
        reagents[#reagents + 1] = { id = flat[position], count = flat[position + 1] }
    end
    return reagents
end

-- Fits yellow and green inside what has been observed, and keeps the order orange <= yellow <= green <= grey.
local function FitColours(recipe, entry)
    local Game = ns.ProfGame
    for _, which in ipairs({ "yellow", "green" }) do
        local lo, hi = Game.Bounds(entry, which)
        local value = recipe[which]
        if lo and value < lo then value = lo end
        if hi and value > hi then value = hi end
        recipe[which] = value
        if lo and hi and lo >= hi then recipe.est[which] = nil
        elseif (lo or hi) and recipe.est[which] and recipe.est[which] ~= "forever" then
            recipe.est[which] = "observed"
        end
    end
    recipe.yellow = max(recipe.orange, min(recipe.yellow, recipe.grey))
    recipe.green = max(recipe.yellow, min(recipe.green, recipe.grey))
end

------------------------------------------------------------------------
-- Enchanting: Forever's own recipe list (ProfEnchanting.lua)
------------------------------------------------------------------------
-- Classic data has no Enchanting, and Forever reworked it (Mote of Magic, renamed enchants,
-- camp items, wands and off-hands), so its list comes straight from Forever's data. Enchants
-- make no item: recipe.enchant, no product. What the profession window shows (reagents, grey,
-- known, trainer) overrides it, matched by spell ID or name.

-- The runed rod an enchant needs in the bags. Forever's data does not say which, so it is
-- taken from the enchant's learn level: each rod's own learn level starts its range.
Prof.RODS = {
    { from = 0, item = 6218 }, -- Runed Copper Rod
    { from = 100, item = 6339 }, -- Runed Silver Rod
    { from = 150, item = 11130 }, -- Runed Golden Rod
    { from = 200, item = 11145 }, -- Runed Truesilver Rod
    { from = 290, item = 16207 }, -- Runed Arcanite Rod
}
--- The tools (item IDs) the game says a recipe needs: from the profession window, else from
--- ProfTools.lua (read from the game's windows). nil when the game has not said.
local function KnownTools(recipe)
    if recipe.needs then
        local list = {}
        for _, name in ipairs(recipe.needs) do
            local station = Prof.STATIONS[name]
            local item = Prof.TOOL_ITEMS[name] or (station and station.placed and station.item)
            if item then list[#list + 1] = item end
        end
        return list
    end
    local id = recipe.recipeID or recipe.spellID
    return id and id > 0 and ns.ProfTools and ns.ProfTools[id] or nil
end

function Prof.RodFor(recipe)
    local known = KnownTools(recipe)
    if known then
        for _, item in ipairs(known) do
            if Prof.IsRod(item) then return item end
        end
        return nil
    end
    -- the game has not said: estimated from the enchant's learn level
    if not recipe.enchant then return nil end
    local rod
    for _, tier in ipairs(Prof.RODS) do
        if recipe.orange >= tier.from then rod = tier.item end
    end
    return rod
end

function Prof.IsRod(item)
    for _, tier in ipairs(Prof.RODS) do
        if tier.item == item then return true end
    end
    return false
end

-- Tools the profession window names that are items to carry (workstations like an Anvil or a
-- Forge are places, not items, and are only mentioned).
Prof.TOOL_ITEMS = {
    ["Philosopher's Stone"] = 9149,
    ["Blacksmith Hammer"] = 5956,
    ["Arclight Spanner"] = 6219,
    ["Gyromatic Micro-Adjustor"] = 10498,
    ["Flint and Tinder"] = 4471,
    ["Runed Copper Rod"] = 6218,
    ["Runed Silver Rod"] = 6339,
    ["Runed Golden Rod"] = 11130,
    ["Runed Truesilver Rod"] = 11145,
    ["Runed Arcanite Rod"] = 16207,
}

-- What the recipes that need the Philosopher's Stone make (the transmutes, Elemental Fire,
-- Refined Scale of Onyxia, Legionite), for when the game has not said what a recipe needs
local TRANSMUTED = { [3577] = true, [6037] = true, [12360] = true, [7076] = true, [7078] = true,
    [7080] = true, [7082] = true, [12803] = true, [12808] = true, [7068] = true, [17967] = true, [251290] = true }

local function IsTransmute(key, recipe)
    local name = recipe.gameName or recipe.name
    if name and name:find("^Transmute") then return true end
    if recipe.product and TRANSMUTED[recipe.product] then return true end
    local entry = Prof.SourceOf(key, recipe)
    return entry and entry.r and entry.r:find("Transmute") and true or false
end

-- Workstations the profession window names: places to craft at. Forever has a "Blueprint"
-- recipe that makes some of them (item, profession). `placed`: it exists only where a player
-- placed one from its blueprint, so the plan makes it like a tool (an Anvil is in every town).
Prof.STATIONS = {
    ["Fermenter"] = { item = 279970, prof = "Alchemy", placed = true },
    ["Alchemy Lab"] = { item = 279990, prof = "Alchemy", placed = true },
    ["Anvil"] = { item = 279988, prof = "Blacksmithing" },
    ["Master Forge"] = { item = 279955, prof = "Blacksmithing", placed = true },
    ["Tanning Rack"] = { item = 279941, prof = "Leatherworking", placed = true },
    ["Sewing Machine"] = { item = 279945, prof = "Leatherworking", placed = true },
    ["Spinning Wheel"] = { item = 279943, prof = "Tailoring", placed = true },
    ["Loom"] = { item = 279959, prof = "Tailoring", placed = true },
    ["Iron Oven"] = { item = 279982, prof = "Cooking", placed = true },
}

--- True when `item` is a workstation the player places from its blueprint.
function Prof.IsPlacedStation(item)
    for _, station in pairs(Prof.STATIONS) do
        if station.placed and station.item == item then return true end
    end
    return false
end

--- The workstations a recipe needs, as "Where to go" rows: { name, station = true, zone (text),
--- blueprint item and profession when one can be made }.
function Prof.StationsFor(recipe)
    local list = {}
    for _, name in ipairs(recipe and recipe.needs or {}) do
        if not Prof.TOOL_ITEMS[name] then
            local made = Prof.STATIONS[name]
            list[#list + 1] = { name = name, station = true, x = 0, y = 0, faction = "",
                blueprint = made and made.item, blueprintProf = made and made.prof, placed = made and made.placed }
        end
    end
    return list
end

--- Item IDs of the tools a recipe needs in the bags: what the profession window said, else
--- what is known without it (a transmute needs the Philosopher's Stone, smithing a hammer).
function Prof.ToolsFor(key, recipe)
    local list = {}
    if not recipe or recipe.disenchant then return list end
    local known = KnownTools(recipe)
    if known then
        for _, item in ipairs(known) do list[#list + 1] = item end
        return list
    end
    -- the game has not said: what is known without it
    local rod = Prof.RodFor(recipe)
    if rod then list[1] = rod end
    if key == "Alchemy" and IsTransmute(key, recipe) then
        list[#list + 1] = 9149
    elseif key == "Blacksmithing" then
        list[#list + 1] = 5956
    end
    return list
end

local function EnchantingList(key, game, known, result)
    local Game = ns.ProfGame
    local list, byProduct = {}, {}
    local bySpell, byName = {}, {}
    if game then
        for recipeID, entry in pairs(game.recipes) do
            bySpell[recipeID] = entry
            if entry.n then byName[entry.n:lower()] = byName[entry.n:lower()] == nil and recipeID or false end
        end
    end
    local used = {}
    local function Add(recipe)
        recipe.index = #list + 1
        list[#list + 1] = recipe
        if recipe.product then
            local current = byProduct[recipe.product]
            if not current or recipe.source == "trainer" or recipe.known then byProduct[recipe.product] = recipe end
        end
    end
    local function FromGame(recipe, recipeID, entry)
        used[recipeID] = true
        recipe.recipeID, recipe.inGame, recipe.gameName = recipeID, true, entry.n
        recipe.needs = entry.q
        recipe.gameCooldown = entry.cd
        recipe.known = known[recipeID] and true or nil
        if entry.r and #entry.r > 0 then recipe.reagents, recipe.incomplete = GameReagents(entry.r), nil end
        if entry.p then recipe.product, recipe.enchant = entry.p, nil end
        recipe.yield = entry.y or recipe.yield
        if entry.g then recipe.grey, recipe.est.grey = entry.g, nil end
        local trainer = entry.n and Game.Trainer(key, entry.n)
        if trainer and trainer.s then
            recipe.orange, recipe.est.learn = trainer.s, nil
            recipe.source, recipe.trainerCost = "trainer", trainer.c
        elseif recipe.known and recipe.source ~= "trainer" then
            recipe.source = "trainer" -- already learned: nothing left to pay
        end
        FitColours(recipe, entry)
    end
    for index, raw in ipairs(ns.ProfEnchanting or {}) do
        local spellID, product, yield, o, y, g, x, flat, source, faction, fee, new, name, missing =
            raw[1], raw[2], raw[3], raw[4], raw[5], raw[6], raw[7], raw[8], raw[9], raw[10], raw[11], raw[12], raw[13], raw[14]
        local recipe = {
            spellID = spellID > 0 and spellID or nil, product = product > 0 and product or nil,
            enchant = product == 0 or nil, name = name, yield = yield,
            orange = o, yellow = y, green = g, grey = x, reagents = GameReagents(flat),
            est = { learn = "forever", yellow = "forever", green = "forever", grey = "forever" },
            isNew = new == 1 or nil, incomplete = missing == 1 or nil,
        }
        if source == "trainer" then
            recipe.source, recipe.trainerCost = "trainer", fee >= 0 and fee or nil
        elseif source == "vendor" then
            recipe.source, recipe.faction = "vendor", faction ~= "N" and faction or nil
        elseif source == "drop" then
            recipe.source = "drop"
        else
            recipe.source = "unknown" -- Merchant's Favor or not listed: only used to fill a gap
        end
        local recipeID = recipe.spellID and bySpell[recipe.spellID] and recipe.spellID or byName[name:lower()]
        if recipeID then
            FromGame(recipe, recipeID, bySpell[recipeID])
        elseif game and game.full then
            result.removed = result.removed + 1 -- the game lists the profession and not this recipe
            recipe = nil
        end
        if recipe and not recipe.incomplete then Add(recipe) end
    end
    -- recipes the game shows that the Forever data does not have
    if game then
        for recipeID, entry in pairs(game.recipes) do
            if not used[recipeID] and entry.g and entry.r and #entry.r > 0 then
                local trainer = entry.n and Game.Trainer(key, entry.n)
                local learnHi = select(2, Game.Bounds(entry, "learn"))
                local orange = trainer and trainer.s or (known[recipeID] and learnHi) or nil
                if orange and entry.g > orange then
                    local recipe = {
                        product = entry.p, enchant = not entry.p or nil, name = entry.n, yield = entry.y or 1,
                        orange = orange, grey = entry.g,
                        yellow = floor(orange + 0.5 * (entry.g - orange) + 0.5),
                        green = floor(orange + 0.75 * (entry.g - orange) + 0.5),
                        reagents = GameReagents(entry.r), recipeID = recipeID, inGame = true, gameName = entry.n,
                        needs = entry.q, gameCooldown = entry.cd,
                        known = known[recipeID] and true or nil, isNew = true,
                        est = { yellow = "estimate", green = "estimate", learn = (not trainer) and "observed" or nil },
                        source = (trainer or known[recipeID]) and "trainer" or "unknown",
                        trainerCost = trainer and trainer.c or nil,
                    }
                    FitColours(recipe, entry)
                    Add(recipe)
                    result.added = result.added + 1
                end
            end
        end
    end
    -- Forever's data puts the first recipes (Runed Copper Rod, Minor Wizard Oil) at skill 5, but
    -- learning the profession gives skill 1 and those are what take it from there
    local lowest = huge
    for _, recipe in ipairs(list) do lowest = min(lowest, recipe.orange) end
    if lowest > 1 and lowest < huge then
        for _, recipe in ipairs(list) do
            if recipe.orange == lowest then recipe.orange = 1 end
        end
    end
    return list, byProduct
end

--- Recipes learned while their profession window was not open: the game said the spell's
-- name (ProfGame.Learned), which is the name of what the recipe makes.
local function MarkLearnedByName(list)
    local names = ns.char and ns.char.profLearnedNames
    if not names or not next(names) then return end
    for _, recipe in ipairs(list) do
        if not recipe.known and names[string.lower(Prof.RecipeName(recipe))] then recipe.known = true end
    end
end

local function Recipes(key)
    local Game = ns.ProfGame
    local game = Game and Game.Get(key)
    local stamp = (Game and Game.version or 0) .. ":" .. (game and game.t or 0)
    if parsed[key] and parsed[key].stamp == stamp then return parsed[key] end

    if key == "Enchanting" then
        local known = ns.char and ns.char.profLearned and ns.char.profLearned[key] or {}
        local result = { stamp = stamp, removed = 0, added = 0, fromGame = game and true or false }
        result.list, result.byProduct = EnchantingList(key, game, known, result)
        MarkLearnedByName(result.list)
        parsed[key] = result
        return result
    end

    local classic, ratioY, ratioG = ClassicList(key)
    local list, byProduct = {}, {}
    local known = ns.char and ns.char.profLearned and ns.char.profLearned[key] or {}
    local result = { stamp = stamp, removed = 0, added = 0, fromGame = game and true or false }

    local gameByProduct, used = {}, {}
    if game then
        for recipeID, entry in pairs(game.recipes) do
            if entry.p and (not gameByProduct[entry.p] or known[recipeID]) then
                gameByProduct[entry.p] = { id = recipeID, entry = entry }
            end
        end
    end

    local function Add(recipe)
        recipe.index = #list + 1
        list[#list + 1] = recipe
        local current = byProduct[recipe.product]
        if not current or recipe.source == "trainer" or recipe.known then byProduct[recipe.product] = recipe end
    end

    -- The trainer window names recipes, and the game client also holds recipes from other WoW
    -- versions with the same name (Season of Discovery's Long Silken Cloak, item 217252, next
    -- to Classic's, item 4326). A trainer entry belongs to one recipe only:
    --   * if the trainer said what the recipe makes (t.p), to the recipe making that item;
    --   * otherwise to the Classic recipe of that name, and failing that to one recipe Forever
    --     added: the one the character knows, else the newest (highest recipe ID).
    local claimed = {} -- [lower name] = recipeID the trainer entry belongs to
    local function TrainerFor(recipeID, entry)
        local trainer = Game.Trainer(key, entry.n)
        if not trainer then return nil end
        -- (only trusted when some recorded recipe makes that item, in case the link is something else)
        if trainer.p and gameByProduct[trainer.p] then return trainer.p == entry.p and trainer or nil end
        return claimed[entry.n:lower()] == recipeID and trainer or nil
    end
    if game then
        for _, recipe in ipairs(classic) do
            local match = gameByProduct[recipe.product]
            if match and match.entry.n then claimed[match.entry.n:lower()] = match.id end
        end
        local candidates = {}
        for recipeID, entry in pairs(game.recipes) do
            local name = entry.n and entry.n:lower()
            if name and not claimed[name] then
                local current = candidates[name]
                if not current or (known[recipeID] and not known[current])
                    or (known[recipeID] == known[current] and recipeID > current) then
                    candidates[name] = recipeID
                end
            end
        end
        for name, recipeID in pairs(candidates) do claimed[name] = recipeID end
    end

    for _, recipe in ipairs(classic) do
        local match = gameByProduct[recipe.product]
        if match then
            used[match.id] = true
            local entry = match.entry
            recipe.recipeID, recipe.inGame, recipe.gameName = match.id, true, entry.n
            recipe.needs = entry.q
            recipe.gameCooldown = entry.cd
            recipe.known = known[match.id] and true or nil
            if entry.r and #entry.r > 0 then recipe.reagents = GameReagents(entry.r) end
            recipe.yield = entry.y or recipe.yield
            local classicGrey, classicOrange = recipe.grey, recipe.orange
            if entry.g then recipe.grey, recipe.est.grey = entry.g, nil end
            local trainer = TrainerFor(match.id, entry)
            if trainer and trainer.s then
                recipe.orange, recipe.est.learn = trainer.s, nil
                recipe.source, recipe.trainerCost = "trainer", trainer.c
            end
            local forever = ForeverLevels(key, match.id, entry.n)
            if forever then
                ApplyForever(recipe, forever)
            elseif recipe.grey ~= classicGrey or recipe.orange ~= classicOrange then
                -- Classic's colours no longer fit: rescale them to the game's range
                local span = max(1, classicGrey - classicOrange)
                local yFrac, gFrac = (recipe.yellow - classicOrange) / span, (recipe.green - classicOrange) / span
                local newSpan = max(1, recipe.grey - recipe.orange)
                recipe.yellow = floor(recipe.orange + yFrac * newSpan + 0.5)
                recipe.green = floor(recipe.orange + gFrac * newSpan + 0.5)
                recipe.est.yellow, recipe.est.green = "estimate", "estimate"
            end
            FitColours(recipe, entry)
            Add(recipe)
        elseif game and game.full then
            result.removed = result.removed + 1 -- the game lists the profession and this recipe is not in it
        else
            -- profession window not read yet: Forever's levels, matched by the item's name
            local forever = ForeverLevels(key, nil, ns.ProfItemNames[recipe.product])
            if forever then ApplyForever(recipe, forever) end
            Add(recipe)
        end
    end

    -- recipes Forever added (or Classic data missed)
    if game then
        for recipeID, entry in pairs(game.recipes) do
            if not used[recipeID] and entry.p and entry.g and gameByProduct[entry.p] and gameByProduct[entry.p].id == recipeID then
                local trainer = entry.n and TrainerFor(recipeID, entry)
                local learnHi = select(2, Game.Bounds(entry, "learn"))
                -- by ID only: a same-named recipe from another WoW version must not borrow its levels
                local forever = ForeverLevels(key, recipeID)
                local orange = trainer and trainer.s or (known[recipeID] and learnHi) or (forever and forever[1]) or nil
                if orange and entry.g > orange then
                    local recipe = {
                        product = entry.p, yield = entry.y or 1, orange = orange, grey = entry.g,
                        yellow = floor(orange + ratioY * (entry.g - orange) + 0.5),
                        green = floor(orange + ratioG * (entry.g - orange) + 0.5),
                        reagents = GameReagents(entry.r), recipeID = recipeID, inGame = true, gameName = entry.n,
                        needs = entry.q, gameCooldown = entry.cd,
                        known = known[recipeID] and true or nil, isNew = true,
                        est = { yellow = "estimate", green = "estimate", learn = (not trainer) and "observed" or nil },
                    }
                    if trainer then
                        recipe.source, recipe.trainerCost = "trainer", trainer.c
                    elseif recipe.known then
                        recipe.source = "trainer"
                    else
                        recipe.source = "unknown" -- only used to fill a gap (see LearnCost)
                    end
                    if forever then ApplyForever(recipe, forever) end
                    FitColours(recipe, entry)
                    Add(recipe)
                    result.added = result.added + 1
                end
            end
        end
    end

    MarkLearnedByName(list)
    result.list, result.byProduct = list, byProduct
    parsed[key] = result
    return result
end
Prof.Recipes = Recipes

--- How much of a recipe's data is the game's own: "game" (all of it), "forever" (Forever's
-- published levels, ProfForever.lua), "classic" (Classic values that match the game's grey)
-- or "estimate".
function Prof.Confidence(recipe)
    local est = recipe.est or {}
    local worst = "game"
    for _, field in ipairs({ "learn", "yellow", "green", "grey" }) do
        local value = est[field]
        if value == "estimate" or (value == "classic" and not recipe.inGame) then return "estimate" end
        if value == "forever" then
            if worst == "game" then worst = "forever" end
        elseif value then
            worst = "classic"
        end
    end
    return worst
end

function Prof.ItemName(itemID)
    return ns.ItemName(itemID, ns.ProfItemNames[itemID])
end

--- Name of what a recipe makes. Items Forever added are not in ProfItemNames and the client
-- may not have them cached yet; the profession window gave the recipe's name, which is the
-- item's name for nearly every recipe, so that is used before falling back to "item:ID".
function Prof.RecipeName(recipe)
    -- enchants and disenchanting make no item: the recipe's own name
    if not recipe.product then return recipe.gameName or recipe.name or "?" end
    local fallback = ns.ProfItemNames[recipe.product] or recipe.gameName or recipe.name
    if not fallback and C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, recipe.product) -- GET_ITEM_INFO_RECEIVED refreshes the window
    end
    return ns.ItemName(recipe.product, fallback)
end

------------------------------------------------------------------------
-- Where a recipe comes from and what else it needs (ProfSources.lua)
------------------------------------------------------------------------
local sourceByProduct, sourceByName = {}, {}

--- Source entry of a recipe (see ProfSources.lua): by spell ID, else by what it makes, else by
-- name. nil for trainer recipes with nothing unusual about them.
function Prof.SourceOf(key, recipe)
    local list = ns.ProfSources and ns.ProfSources[key]
    if not list or recipe.disenchant then return nil end
    local id = recipe.recipeID or recipe.spellID
    if id then
        if list[id] then return list[id] end
        -- a spell the Forever data knows and the sources leave out: a plain trainer recipe
        if ns.ProfForever and ns.ProfForever[key] and ns.ProfForever[key][id] then return nil end
    end
    if not sourceByProduct[key] then
        local byProduct, byName = {}, {}
        for spell, entry in pairs(list) do
            if type(spell) == "string" then
                byName[spell:sub(6)] = entry
            elseif entry.pr and (not byProduct[entry.pr] or spell < byProduct[entry.pr].spell) then
                byProduct[entry.pr] = { spell = spell, entry = entry }
            end
        end
        sourceByProduct[key], sourceByName[key] = byProduct, byName
    end
    local match = recipe.product and sourceByProduct[key][recipe.product]
    if match then return match.entry end
    return sourceByName[key][string.lower(Prof.RecipeName(recipe))]
end

-- Cooldowns the sources leave out, by what the recipe makes: Forever's "lesser transmutations"
-- (Iron to Gold, Mithril to Truesilver) can be done once an hour.
local COOLDOWN_BY_PRODUCT = { Alchemy = { [3577] = 1, [6037] = 1 } }

--- Hours a recipe has to wait between two crafts, or nil.
function Prof.Cooldown(key, recipe)
    -- (kept on the recipe: the planner asks for every recipe on every round)
    if recipe.cooldownHours == nil then
        local entry = Prof.SourceOf(key, recipe)
        local extra = COOLDOWN_BY_PRODUCT[key] and recipe.product and COOLDOWN_BY_PRODUCT[key][recipe.product]
        -- what the game's own description said wins (0: it said nothing about a cooldown)
        local game = recipe.gameCooldown
        if game and game > 0 then
            recipe.cooldownHours = game
        else
            recipe.cooldownHours = (entry and entry.cd) or extra or false
        end
    end
    return recipe.cooldownHours or nil
end

local function PlayerFaction()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    return faction == "Horde" and "H" or "A"
end
Prof.PlayerFaction = PlayerFaction

--- An NPC of the sources data: { id, name, zone (English), x, y (0-100, 0 when not known),
-- faction "A" / "H" / "" }, or nil.
function Prof.NPC(id)
    local raw = ns.ProfNPC and ns.ProfNPC[id]
    if not raw then return nil end
    return { id = id, name = raw[1], zoneID = raw[2], zone = ns.ProfZone and ns.ProfZone[raw[2]] or "?",
        x = raw[3], y = raw[4], faction = raw[5] }
end

--- Adds the travel time from here to each NPC (npc.seconds, nil when a position is not known).
local function AddTravel(list)
    local TravelTo = ns.Route and ns.Route.TravelTo
    if not TravelTo then return end
    for _, npc in ipairs(list) do
        local ok, seconds = pcall(TravelTo, npc)
        npc.seconds = ok and seconds or nil
    end
end

--- Vendors of a recipe, the closest first; the other faction's are left out.
function Prof.Vendors(key, recipe)
    local entry = Prof.SourceOf(key, recipe)
    local list = {}
    if not entry or not entry.v then return list end
    local mine = PlayerFaction()
    for _, id in ipairs(entry.v) do
        local npc = Prof.NPC(id)
        if npc and (npc.faction == "" or npc.faction == mine) then list[#list + 1] = npc end
    end
    AddTravel(list)
    table.sort(list, function(a, b)
        if a.seconds ~= b.seconds then return (a.seconds or huge) < (b.seconds or huge) end
        if (a.faction == mine) ~= (b.faction == mine) then return a.faction == mine end
        return a.name < b.name
    end)
    return list
end

--- The best (or only) way to get a recipe the character does not know yet.
-- owned(itemID): what the character has (nil = not checked).
-- Returns { how, cost (copper), name, zone, favor, text }, how being one of
-- "known", "bags", "trainer", "vendor", "ah", "favor", "quest", "drop", "object", "world", "unknown".
-- Gold first: the trainer, else the cheaper of a vendor and the Auction House, then a Merchant's
-- Favor vendor, then what has to be done for it (quest, drop, object).
function Prof.LearnWay(key, recipe, owned)
    if recipe.known then return { how = "known" } end
    if recipe.source == "trainer" then
        local trainer = Prof.Trainers(key, math.min(300, (recipe.orange or 0) + 1))[1]
        return { how = "trainer", cost = recipe.trainerCost, name = trainer and trainer.name,
            zone = trainer and trainer.zone }
    end
    local entry = Prof.SourceOf(key, recipe)
    local item = recipe.recipeItem or (entry and entry.i)
    if item and owned and owned(item) > 0 then return { how = "bags" } end
    local ah = item and ns.Price(item, ns.db.sourceListing)
    local vendor = Prof.Vendors(key, recipe)[1]
    local favor = entry and entry.f
    if vendor and not favor then
        -- a vendor whose price is not known is still taken over the Auction House
        if not ah or not recipe.vendorCost or recipe.vendorCost <= ah then
            return { how = "vendor", cost = recipe.vendorCost, name = vendor.name, zone = vendor.zone,
                text = not recipe.vendorCost and entry and entry.p or nil }
        end
    end
    if ah then return { how = "ah", cost = ah } end
    if vendor and favor then return { how = "favor", favor = favor, name = vendor.name, zone = vendor.zone } end
    local kinds = entry and entry.k or recipe.source or ""
    for _, line in ipairs(entry and entry.t or {}) do
        local label, rest = line:match("^(%a+): (.+)$")
        if label == "Quest" then return { how = "quest", text = rest } end
        if label == "Drop" then return { how = "drop", text = (rest:match("^([^;]+)") or rest) } end
        if label == "Object" then return { how = "object", text = (rest:match("^([^;]+)") or rest) } end
        if kinds:find("world") then return { how = "world", text = line } end
        if kinds:find("drop") then return { how = "drop", text = line } end
    end
    if kinds:find("drop") or kinds:find("world") then return { how = "drop" } end
    return { how = "unknown" }
end

--- Who teaches a profession up to at least `cap`, the closest first, the character's faction only.
-- forRank: who gives the rank with that cap, also the vendor of its book or its quest giver;
-- otherwise only who teaches recipes.
function Prof.Trainers(key, cap, forRank)
    local list, best, mine = {}, nil, PlayerFaction()
    local source = forRank and Prof.RankSource(key, cap)
    local function Collect(least)
        for _, entry in ipairs(ns.ProfTrainers and ns.ProfTrainers[key] or {}) do
            local kind, fits = entry[3], nil
            if source then
                fits = kind and entry[2] == cap
            else
                fits = kind ~= "book" and kind ~= "quest" and entry[2] >= least
            end
            local npc = fits and Prof.NPC(entry[1])
            if npc and (npc.faction == "" or npc.faction == mine) then
                npc.cap = entry[2]
                list[#list + 1] = npc
                best = max(best or 0, entry[2])
            end
        end
    end
    Collect(cap)
    if #list == 0 and not forRank then
        -- no trainer listed that high (Cooking's teach every trainer recipe): the highest there are
        Collect(0)
        for index = #list, 1, -1 do if list[index].cap < best then table.remove(list, index) end end
    end
    AddTravel(list)
    table.sort(list, function(a, b)
        if a.seconds ~= b.seconds then return (a.seconds or huge) < (b.seconds or huge) end
        if a.cap ~= b.cap then return a.cap < b.cap end
        return a.name < b.name
    end)
    return list
end

--- What a plan still has to learn, in order: ranks and recipes, each with who to visit.
-- { { kind = "rank" / "recipe", at = skill needed, by = skill it is needed by, name, npcs (closest
--     first), cost, rank, source, recipe, way }, ... }
function Prof.Lessons(plan, owned)
    local key, list, seen = plan.key, {}, {}
    for _, step in ipairs(plan.steps) do
        if step.kind == "train" then
            local source = Prof.RankSource(key, step.rank.cap)
            list[#list + 1] = { kind = "rank", at = step.rank.skill or 1, by = step.at, name = step.name, rank = step.rank,
                source = source, cost = source and source.cost, npcs = Prof.Trainers(key, step.rank.cap, true) }
        end
        local recipe = step.recipe
        if recipe and not recipe.known and not recipe.disenchant and not seen[recipe] then
            seen[recipe] = true
            local way = Prof.LearnWay(key, recipe, owned)
            local npcs = {}
            if way.how == "trainer" then
                npcs = Prof.Trainers(key, min(300, (recipe.orange or 0) + 1))
            elseif way.how == "vendor" or way.how == "favor" then
                npcs = Prof.Vendors(key, recipe)
            end
            list[#list + 1] = { kind = "recipe", at = recipe.orange or 1, by = step.from, name = Prof.RecipeName(recipe),
                recipe = recipe, way = way, cost = way.cost, npcs = npcs }
        end
    end
    return list
end

------------------------------------------------------------------------
-- Current skill
------------------------------------------------------------------------
-- Every skill the character has, read at most once per frame (a page refresh asks for each
-- profession several times): { [skillLine] = { rank, maxRank } } and { [name] = { rank, maxRank } }.
local skillsByLine, skillsByName, skillsAt = {}, {}, nil

local function ReadSkills()
    local now = GetTime and GetTime() or 0
    if skillsAt == now then return end
    skillsAt = now
    wipe(skillsByLine)
    wipe(skillsByName)
    if GetProfessions and GetProfessionInfo then
        -- one slot per kind of profession, nil when empty: an empty first slot (a profession just
        -- unlearned) must not hide the ones after it, so every slot is read, not only up to a nil
        local slots = { pcall(GetProfessions) }
        if slots[1] then
            for slot = 2, table.maxn(slots) do
                local index = slots[slot]
                if index then
                    local okInfo, _, _, rank, maxRank, _, _, skillLine = pcall(GetProfessionInfo, index)
                    if okInfo and skillLine then skillsByLine[skillLine] = { rank, maxRank } end
                end
            end
        end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        local okCount, count = pcall(GetNumSkillLines)
        for index = 1, (okCount and count or 0) do
            local okLine, name, isHeader, _, rank, _, _, maxRank = pcall(GetSkillLineInfo, index)
            if okLine and name and not isHeader then skillsByName[name] = { rank, maxRank } end
        end
    end
end

--- Returns rank, maxRank for a profession, or nil when the character does not have it.
function Prof.GetSkill(prof)
    ReadSkills()
    local skill = skillsByLine[prof.skillLine] or skillsByName[L[prof.label]] or skillsByName[prof.key]
    if skill then return skill[1], skill[2] end
    return nil
end

--- Forget the skills read this frame (after learning or unlearning a profession).
function Prof.ForgetSkills()
    skillsAt = nil
end

------------------------------------------------------------------------
-- Prices
------------------------------------------------------------------------
local priceMemo = {}
local priceFactor = {} -- [itemID] = share still to buy (character mode), 1 when absent

function Prof.WipePrices()
    for key in pairs(priceMemo) do priceMemo[key] = nil end
end

--- Market price of one unit, buying it: auction house or vendor, whichever is cheaper.
-- Never discounted by what the character owns. Returns copper, how ("ah" / "vendor").
local function BuyPrice(itemID)
    local best, how
    local market = ns.Price(itemID, ns.db.sourceMaterial)
    if market then best, how = market, "ah" end
    local vendor = ns.ProfVendorPrice[itemID] or ns.Price(itemID, "vendorbuy")
    if vendor and (not best or vendor < best) then best, how = vendor, "vendor" end
    return best, how
end
Prof.BuyPrice = BuyPrice

local AH_CUT = 0.05 -- the Auction House keeps 5% of a sale
local GetItemInfoFn = (C_Item and C_Item.GetItemInfo) or GetItemInfo

--- What one unit of a crafted item sells for: to a vendor, or on the Auction House after
-- its cut, whichever pays more. Returns copper (0 when unknown), how ("vendor" / "ah").
local function SellPrice(itemID)
    local vendor
    if GetItemInfoFn then vendor = select(11, GetItemInfoFn(itemID)) end
    if type(vendor) ~= "number" or vendor <= 0 then vendor = ns.Price(itemID, "vendorsell") end
    local ah = ns.Price(itemID, ns.db.sourceListing)
    ah = ah and ah * (1 - AH_CUT)
    if ah and (not vendor or ah > vendor) then return ah, "ah" end
    if vendor then return vendor, "vendor" end
    return 0, nil
end
Prof.SellPrice = SellPrice

--- Identity of a recipe that survives a reload (for locked plans).
local function LockId(recipe)
    if recipe.disenchant then return "disenchant:" .. (recipe.deSkill or 0) end
    if not recipe.product then return "e:" .. (recipe.recipeID or recipe.spellID or 0) .. ":" .. (recipe.name or "") end
    return recipe.product .. ":" .. (recipe.recipeID or 0)
end

--- What one craft of a recipe gives: { { id, count }, ... } (none for an enchant). Disenchanting
-- gives several materials, each an expected amount.
local function Outputs(recipe)
    if recipe.outputs then return recipe.outputs end
    if recipe.product then
        recipe.outputs = { { id = recipe.product, count = recipe.yield } }
        return recipe.outputs
    end
    return {}
end
Prof.Outputs = Outputs

------------------------------------------------------------------------
-- Disenchanting (Enchanting)
------------------------------------------------------------------------
-- What green and blue gear disenchants into, by the level needed to wear it
-- (wow-professions.com's WoW Forever table; Forever Mastery and wowforeverinfo agree):
-- { up to required level, dust, average count, essence, average count, shard }
local DE_BANDS = {
    { 10, 10940, 1.5, 10938, 1.5, 10978 }, -- Strange Dust, Lesser Magic Essence, Small Glimmering Shard
    { 15, 10940, 2.5, 10939, 1.5, 10978 }, -- Greater Magic Essence
    { 20, 10940, 5.0, 10998, 1.5, 10978 }, -- Lesser Astral Essence
    { 25, 11083, 1.5, 11082, 1.5, 11084 }, -- Soul Dust, Greater Astral Essence, Large Glimmering Shard
    { 30, 11083, 3.5, 11134, 1.5, 11138 }, -- Lesser Mystic Essence, Small Glowing Shard
    { 35, 11137, 1.5, 11135, 1.5, 11139 }, -- Vision Dust, Greater Mystic Essence, Large Glowing Shard
    { 40, 11137, 3.5, 11174, 1.5, 11177 }, -- Lesser Nether Essence, Small Radiant Shard
    { 45, 11176, 1.5, 11175, 1.5, 11178 }, -- Dream Dust, Greater Nether Essence, Large Radiant Shard
    { 50, 11176, 3.5, 16202, 1.5, 14343 }, -- Lesser Eternal Essence, Small Brilliant Shard
    { 55, 16204, 1.5, 16203, 1.5, 14344 }, -- Illusion Dust, Greater Eternal Essence, Large Brilliant Shard
    { 60, 16204, 3.5, 16203, 2.0, 14344 },
}
-- green armour is mostly dust, green weapons mostly essence; a shard now and then (3-5%)
local DE_SPLIT = { a = { 0.75, 0.20, 0.04 }, w = { 0.20, 0.75, 0.04 } }
-- Skill-ups. Wowhead's Forever levelling guide: disenchanting green or better gear gives a point
-- each time up to 20, then less and less often, and nothing from 60. That is what low gear does.
-- In Classic each band of gear needed more skill the higher its item level (the Warcraft Wiki
-- table below) and gave skill-ups from that skill on. Forever lets any skill disenchant any
-- gear (Blizzard forums), so every band is orange from skill 1; each band's later colours are
-- assumed to sit as far above its Classic skill as Wowhead's are above 1: yellow +19, green +39,
-- grey +59. Nothing published gives the real ranges, so they are marked as estimates.
-- { up to item level, Classic skill needed (green) }; blue and purple need at least 25
local DE_SKILL = {
    { 20, 1 }, { 25, 25 }, { 30, 50 }, { 35, 75 }, { 40, 100 }, { 45, 125 }, { 50, 150 }, { 55, 175 },
    { 60, 200 }, { 9999, 225 },
}
local DE_YELLOW, DE_GREEN, DE_GREY = 19, 39, 59
local DE_UNITS = 100 -- the cheapest this many pieces of each band make up its disenchanting pool

--- Classic skill a piece of gear needed to be disenchanted, and its band's item-level range text.
function Prof.DisenchantSkill(quality, itemLevel)
    local low, skill, range = 1, 225, "61+"
    for _, row in ipairs(DE_SKILL) do
        if itemLevel <= row[1] then
            skill = row[2]
            range = row[1] >= 9999 and (low .. "+") or (low .. "-" .. row[1])
            break
        end
        low = row[1] + 1
    end
    if quality >= 3 and skill < 25 then skill, range = 25, "1-25" end
    return skill, range
end

--- Expected materials from disenchanting one piece: { { id, count }, ... } or nil.
-- quality 2 green, 3 blue; level: required level; kind "a" armour / "w" weapon.
function Prof.DisenchantYield(quality, level, kind)
    if not level or level < 1 then return nil end
    local band
    for _, row in ipairs(DE_BANDS) do
        if level <= row[1] then band = row break end
    end
    band = band or DE_BANDS[#DE_BANDS]
    if quality == 3 then return { { id = band[6], count = 1 } } end -- blue: one shard
    if quality ~= 2 then return nil end
    local split = DE_SPLIT[kind] or DE_SPLIT.a
    return { { id = band[2], count = split[1] * band[3] }, { id = band[4], count = split[2] * band[5] },
        { id = band[6], count = split[3] } }
end

--- Item level of a piece: the client's, or the required level + 5 (the usual gap) if not cached.
local function ItemLevel(itemID, required)
    if GetItemInfo then
        local ok, _, _, _, level = pcall(GetItemInfo, itemID)
        if ok and type(level) == "number" and level > 0 then return level end
    end
    return required + 5
end

local deCache = {}
--- The "Disenchant" steps, one per band of gear (by the skill it needed in Classic): the cheapest
-- green and blue gear of the band on the Auction House (net of what it disenchants into),
-- DE_UNITS pieces of it. Needs a full scan made by this version (it notes each piece's quality
-- and level). Returns a list of recipes, empty without such a scan.
function Prof.DisenchantRecipes()
    local Scan = ns.Scan
    if not Scan or not Scan.Items then return {} end
    local house = (ns.db.priceHouse == "neutral") and "neutral" or "faction"
    local items = Scan.Items(house)
    if not items then return {} end
    if deCache.items == items then return deCache.list end
    local bands = {} -- [skill] = { range, units }
    for itemID, entry in pairs(items) do
        local yield = entry.r and Prof.DisenchantYield(entry.c, entry.r, entry.k)
        if yield then
            local value = 0
            for _, out in ipairs(yield) do
                value = value + (ns.Price(out.id, ns.db.sourceMaterial) or 0) * (1 - AH_CUT) * out.count
            end
            local skill, range = Prof.DisenchantSkill(entry.c, ItemLevel(itemID, entry.r))
            local band = bands[skill] or { range = range, units = {} }
            bands[skill] = band
            if entry.c == 2 then band.range = range end -- named after the green range
            for _, level in ipairs(Scan.Levels(itemID, house)) do
                band.units[#band.units + 1] = { id = itemID, price = level[1], qty = level[2],
                    net = level[1] - value, yield = yield }
            end
        end
    end
    local list = {}
    for skill, band in pairs(bands) do
        table.sort(band.units, function(a, b) return a.net < b.net end)
        local taken, cost, byItem, outputs = 0, 0, {}, {}
        for _, unit in ipairs(band.units) do
            if taken >= DE_UNITS then break end
            local qty = min(unit.qty, DE_UNITS - taken)
            taken, cost = taken + qty, cost + unit.price * qty
            byItem[unit.id] = (byItem[unit.id] or 0) + qty
            for _, out in ipairs(unit.yield) do outputs[out.id] = (outputs[out.id] or 0) + out.count * qty end
        end
        if taken > 0 then
            local reagents, outs = {}, {}
            for itemID, qty in pairs(byItem) do reagents[#reagents + 1] = { id = itemID, count = qty / taken } end
            table.sort(reagents, function(a, b) return a.count > b.count end)
            for itemID, count in pairs(outputs) do outs[#outs + 1] = { id = itemID, count = count / taken } end
            list[#list + 1] = {
                disenchant = true, deSkill = skill, deRange = band.range,
                name = string.format(L.PROF_DE_BAND, band.range), yield = 1, reagents = reagents, outputs = outs,
                fixedCost = cost / taken, pool = taken, source = "trainer", known = true,
                orange = 1, yellow = skill + DE_YELLOW, green = skill + DE_GREEN, grey = skill + DE_GREY,
                est = { learn = "estimate", yellow = "estimate", green = "estimate", grey = "estimate" },
            }
        end
    end
    table.sort(list, function(a, b) return a.deSkill < b.deSkill end)
    deCache.items, deCache.list = items, list
    return list
end

--- Every recipe the planner may use: the profession's, plus disenchanting for Enchanting.
local function AllRecipes(key, options)
    local list = Recipes(key).list
    if key ~= "Enchanting" or not options.disenchant then return list end
    local extra = Prof.DisenchantRecipes()
    if #extra == 0 then return list end
    local all = {}
    for index, item in ipairs(list) do all[index] = item end
    for _, recipe in ipairs(extra) do all[#all + 1] = recipe end
    return all
end

--- Cheapest way to get one unit: auction house, vendor, or crafting it (same profession).
-- maxSkill is the skill the character has when it needs the item: only recipes it can
-- already craft at that skill count. In character mode the buying price is scaled by the
-- share of the item still to buy (priceFactor).
-- Returns copper, how ("ah" / "vendor" / "craft"), recipe when crafted.
local function UnitPrice(key, itemID, depth, maxSkill)
    local memoKey = key .. ":" .. itemID .. ":" .. maxSkill .. ":" .. depth
    local memo = priceMemo[memoKey]
    if memo then return memo[1], memo[2], memo[3] end
    priceMemo[memoKey] = { nil } -- guards against recipe loops

    local best, how = BuyPrice(itemID)
    local via
    if best and priceFactor[itemID] then best = best * priceFactor[itemID] end
    if depth < CRAFT_DEPTH then
        local recipe = Recipes(key).byProduct[itemID]
        if recipe and recipe.source == "trainer" and recipe.orange <= maxSkill then
            local cost = 0
            for _, reagent in ipairs(recipe.reagents) do
                local unit = UnitPrice(key, reagent.id, depth + 1, maxSkill)
                if not unit then
                    cost = nil
                    break
                end
                cost = cost + unit * reagent.count
            end
            if cost then
                cost = cost / recipe.yield
                if not best or cost < best then best, how, via = cost, "craft", recipe end
            end
        end
    end
    priceMemo[memoKey] = { best, how, via }
    return best, how, via
end
Prof.UnitPrice = UnitPrice

local function CraftCost(key, recipe, maxSkill)
    -- disenchanting: the average price of the gear in its pool, each piece at its own listing
    if recipe.fixedCost then return recipe.fixedCost end
    local cost = 0
    for _, reagent in ipairs(recipe.reagents) do
        local unit = UnitPrice(key, reagent.id, 1, maxSkill)
        if not unit then return nil, reagent.id end
        cost = cost + unit * reagent.count
    end
    return cost
end

--- One-time cost to learn a recipe.
-- Returns selection cost (what the planner weighs), real cost (shown), and whether the price is unknown.
local function LearnCost(recipe, options)
    if recipe.known then return 0, 0 end -- the character already knows it (seen in its profession window)
    if recipe.source == "trainer" then return recipe.trainerCost or 0, recipe.trainerCost or 0 end
    if recipe.source == "unknown" then return GAP_ONLY, 0, true end
    if recipe.source == "vendor" then
        if options.owned and recipe.recipeItem and options.owned(recipe.recipeItem) > 0 then return 0, 0 end
        if not options.vendor then return nil end
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        if recipe.faction == "A" and faction == "Horde" then return nil end
        if recipe.faction == "H" and faction ~= "Horde" then return nil end
        -- (Forever's Enchanting data names the vendor but not the price)
        return recipe.vendorCost or 0, recipe.vendorCost or 0, recipe.vendorCost == nil or nil
    end
    if options.owned and recipe.recipeItem and options.owned(recipe.recipeItem) > 0 then return 0, 0 end
    if not options.drop then return nil end
    -- a drop whose recipe item is not known cannot be priced: only fills a gap
    if not recipe.recipeItem then return GAP_ONLY, 0, true end
    local price = ns.Price(recipe.recipeItem, ns.db.sourceListing)
    if price then return price, price end
    return GAP_ONLY, 0, true
end

--- What the tools a recipe needs would cost, for choosing between recipes: tools every recipe of
--- the profession needs anyway (runed rods, the Blacksmith Hammer) and owned tools weigh nothing.
local UNIVERSAL_TOOL = { [5956] = true }
local function ToolWeight(key, recipe, options)
    local total = 0
    for _, item in ipairs(Prof.ToolsFor(key, recipe)) do
        if not UNIVERSAL_TOOL[item] and not Prof.IsRod(item)
            and not (options.owned and options.owned(item) > 0) then
            local toolRecipe = Recipes(key).byProduct[item]
            local cost = toolRecipe and CraftCost(key, toolRecipe, toolRecipe.orange or 1)
            if cost then cost = cost + (select(2, LearnCost(toolRecipe, options)) or 0) end
            -- whichever is cheaper: making it or buying it
            local buy = BuyPrice(item)
            if buy and (not cost or buy < cost) then cost = buy end
            total = total + (cost or 0)
        end
    end
    return total
end

--- True when a recipe needs a tool the player chose to do without (options.avoidTools), unless
--- the character already has that tool.
local function Avoided(key, recipe, options)
    if not options.avoidTools then return false end
    for _, item in ipairs(Prof.ToolsFor(key, recipe)) do
        if options.avoidTools[item] and not (options.owned and options.owned(item) > 0) then return true end
    end
    return false
end
Prof.Avoided = Avoided

------------------------------------------------------------------------
-- Skill-up odds
------------------------------------------------------------------------
--- Chance that one craft at `skill` raises the skill, or nil if the recipe cannot be used.
local function Chance(recipe, skill)
    if skill < recipe.orange or skill >= recipe.grey then return nil end
    if skill < recipe.yellow then return 1 end
    return (recipe.grey - skill) / (recipe.grey - recipe.yellow)
end
Prof.Chance = Chance

------------------------------------------------------------------------
-- Planning
------------------------------------------------------------------------
--- Plan from skill `from` to `to`.
-- options = { vendor = bool, drop = bool, owned = function(itemID) or nil, maxRank = number or nil,
--   profit = bool (a craft costs its materials minus what the item sells for),
--   lock = { { r = LockId, a = from, b = to }, ... } or nil (keep these recipes, see Prof.LockOf) }
-- Result: { steps, shopping, total, crafts, blockedAt, excluded, from, to, toBuy, sale }, or nil
-- when a lock no longer fits the recipe data.
--- Candidate recipes with a price, for planning from `from` to `to`. A craft's cost can drop as
-- the skill rises, because intermediate reagents become craftable: it is worked out per skill
-- point (CostAt). A recipe with a cooldown is a candidate but `blocked` (never chosen) unless
-- options.cooldown is on or the player picked it for a range (options.prefer).
-- Returns candidates, CostAt, lockIndex ([LockId] = index, locked plans only).
local function Candidates(key, from, to, options, result)
    local candidates = {}
    local function Candidate(recipe, learn, learnReal, learnUnknown)
        local sale, credit = 0, 0
        for _, out in ipairs(Outputs(recipe)) do
            if options.profit then sale = sale + SellPrice(out.id) * out.count end
            -- what the item saves later in the plan, where later recipes use it (see Credits)
            local share = options.credit and options.credit[out.id]
            if share then credit = credit + (UnitPrice(key, out.id, 1, to - 1) or 0) * out.count * share end
        end
        local cooldown = Prof.Cooldown(key, recipe)
        local candidate = { recipe = recipe, learn = learn, learnReal = learnReal,
            learnUnknown = learnUnknown, costs = {}, sale = sale,
            value = max(sale * (options.saleWeight or 1), credit),
            cooldown = cooldown,
            blocked = cooldown and not options.cooldown or nil }
        candidates[#candidates + 1] = candidate
        return candidate
    end
    local lockIndex -- [LockId] = candidate index, locked plans only
    if options.lock then
        -- the locked recipes only, priced or not
        local wanted = {}
        for _, segment in ipairs(options.lock) do wanted[segment.r] = true end
        lockIndex = {}
        for _, recipe in ipairs(AllRecipes(key, options)) do
            local id = LockId(recipe)
            if wanted[id] and not lockIndex[id] then
                local learn, learnReal, learnUnknown = LearnCost(recipe, options)
                if learn == nil or learn >= GAP_ONLY then learn = 0 end
                Candidate(recipe, learn, learnReal or 0, learnUnknown)
                lockIndex[id] = #candidates
            end
        end
    else
        for _, recipe in ipairs(AllRecipes(key, options)) do
            if recipe.orange < to and recipe.grey > from and not Avoided(key, recipe, options) then
                local learn, learnReal, learnUnknown = LearnCost(recipe, options)
                -- a tool only some recipes need (the Philosopher's Stone) weighs on choosing them
                if learn and learn < GAP_ONLY then learn = learn + ToolWeight(key, recipe, options) end
                -- the most it can ever be crafted with: the highest skill it is used at
                local cost = learn and CraftCost(key, recipe, min(to, recipe.grey) - 1)
                if cost then
                    Candidate(recipe, learn, learnReal, learnUnknown)
                elseif learn then
                    result.excluded = result.excluded + 1
                end
            end
        end
    end
    local function CostAt(candidate, skill)
        local cost = candidate.costs[skill]
        if cost == nil then
            cost = CraftCost(key, candidate.recipe, skill) or false
            candidate.costs[skill] = cost
        end
        return cost or nil
    end
    return candidates, CostAt, lockIndex
end

local function PlanOnce(key, from, to, options)
    Prof.WipePrices()
    from = max(1, min(299, floor(from or 1)))
    to = max(from + 1, min(300, floor(to or 300)))
    local result = { key = key, from = from, to = to, steps = {}, shopping = {}, total = 0, crafts = 0, excluded = 0,
        sale = 0, profit = options.profit or nil, saleWeight = options.saleWeight }
    local candidates, CostAt, lockIndex = Candidates(key, from, to, options, result)

    -- recipes the player picked for a range of points (see Prof.Alternatives): only that recipe
    -- is used there, wherever it can give skill
    local forced
    if options.prefer and not lockIndex then
        local byId = {}
        for index, candidate in ipairs(candidates) do
            local id = LockId(candidate.recipe)
            if not byId[id] then byId[id] = index end
        end
        for _, pick in ipairs(options.prefer) do
            local index = byId[pick.r]
            if index then
                candidates[index].blocked = nil
                candidates[index].picked = true
                forced = forced or {}
                for s = max(from, pick.a), min(to, pick.b) - 1 do forced[s] = index end
            end
        end
    end

    local perPoint = {}
    local last
    if lockIndex then
        -- locked: the recipe of every point comes from the lock
        local lockEnd = 0
        for _, segment in ipairs(options.lock) do lockEnd = max(lockEnd, segment.b) end
        last = to - 1
        for s = from, to - 1 do
            if s >= lockEnd then
                -- the locked plan was blocked here too
                result.blockedAt, last = s, s - 1
                break
            end
            local index
            for _, segment in ipairs(options.lock) do
                if s >= segment.a and s < segment.b then index = lockIndex[segment.r] break end
            end
            if not index or not Chance(candidates[index].recipe, s) then return nil end
            perPoint[s] = index
        end
        if last < from then return result end
    else
        last = Prof.Choose(candidates, CostAt, from, to, result, forced)
        if last < from then return result end
        perPoint = result.perPoint
        result.perPoint = nil
    end

    return Prof.Build(key, from, to, last, options, result, candidates, CostAt, perPoint)
end

--- Dynamic programme over skill points: best[r] = cheapest way to reach this point ending on
-- recipe r. Fills result.perPoint and result.blockedAt; returns the last point covered.
-- forced: [skill point] = candidate index the player picked there (used wherever it gives skill).
-- Blocked candidates (cooldowns) are used only at a point nothing else can cover.
function Prof.Choose(candidates, CostAt, from, to, result, forced)
    local count = #candidates
    local best, choice = {}, {}
    local prevBest, prevMinIndex, prevMin = {}, nil, 0
    for s = from, to - 1 do
        local here, picks = {}, {}
        local pointMin, grossMin = huge, huge
        local only = forced and forced[s]
        if only and not (Chance(candidates[only].recipe, s) and CostAt(candidates[only], s)) then only = nil end
        for pass = 1, 2 do
            for r = 1, count do
                local candidate = candidates[r]
                local allowed
                if only then allowed = r == only
                elseif pass == 1 then allowed = not candidate.blocked
                else allowed = candidate.blocked end
                local chance = allowed and Chance(candidate.recipe, s)
                local cost = chance and CostAt(candidate, s)
                if cost then
                    -- what the item is worth comes off its cost: what it sells for (profit mode) or what
                    -- it saves later in the plan (it can go below zero)
                    local pointCost = (cost - candidate.value) / chance
                    if pointCost < pointMin then pointMin = pointCost end
                    if cost / chance < grossMin then grossMin = cost / chance end
                    here[r] = pointCost
                end
            end
            if pointMin < huge or only then break end
            -- nothing else gives skill here: a recipe with a cooldown has to do
        end
        if pointMin == huge then
            result.blockedAt = s
            break
        end
        -- from the materials' cost, so a sale value cannot make switching free
        local penalty = grossMin * SWITCH_FACTOR
        local curMin, curMinIndex = huge, nil
        for r = 1, count do
            local pointCost = here[r]
            if pointCost then
                local stay = prevBest[r]
                local switch = prevMin + candidates[r].learn + (s > from and penalty or 0)
                local value, from_ = switch, prevMinIndex or 0
                if stay and stay <= switch then value, from_ = stay, r end
                value = value + pointCost
                here[r] = value
                picks[r] = from_
                if value < curMin then curMin, curMinIndex = value, r end
            end
        end
        best[s], choice[s] = here, picks
        prevBest, prevMin, prevMinIndex = here, curMin, curMinIndex
    end

    local last = (result.blockedAt or to) - 1
    if last < from then return last end

    -- walk back to recover the recipe used at every point
    local perPoint = {}
    local r = prevMinIndex
    for s = last, from, -1 do
        perPoint[s] = r
        r = choice[s][r]
        if r == 0 then r = nil end
    end
    result.perPoint = perPoint
    return last
end

--- Shopping list for a list of plan steps: materials (intermediates expanded into what they
-- are made from), crafted materials and recipes to buy. `to` is the plan's target skill.
local function Shopping(key, steps, to, options)
    local shopping = {}
    -- shopping list, intermediates expanded into what they are made from
    -- Market prices, not the character-mode discount, decide what is crafted: the discount
    -- only steers which recipes are chosen.
    local savedFactor = {}
    for itemID, factor in pairs(priceFactor) do
        savedFactor[itemID] = factor
        priceFactor[itemID] = nil
    end
    Prof.WipePrices()

    local need = {}
    local spare = {} -- crafted materials the character already has, not yet given to a step
    local function Spare(itemID)
        if spare[itemID] == nil then spare[itemID] = options.owned and options.owned(itemID) or 0 end
        return spare[itemID]
    end
    local function Entry(itemID)
        local entry = need[itemID]
        if not entry then
            entry = { id = itemID, quantity = 0, full = 0, parents = {} }
            need[itemID] = entry
        end
        return entry
    end
    -- quantity: what is still needed; full: what it would take if nothing had been crafted yet.
    -- skill: what the character has when it crafts, so only what it can craft by then is crafted.
    -- parent: the crafted material this one goes into.
    local made = {} -- items earlier plan steps crafted while levelling, not used yet
    local function Add(itemID, quantity, full, depth, skill, parent)
        local _, how, via = UnitPrice(key, itemID, depth, skill)
        local entry = Entry(itemID)
        if parent and not entry.parents[parent] then
            entry.parents[parent] = true
            entry.parents[#entry.parents + 1] = parent
        end
        -- made by an earlier step of the plan: neither bought nor crafted again
        local fromSteps = min(made[itemID] or 0, quantity)
        if fromSteps > 0 then
            made[itemID] = made[itemID] - fromSteps
            entry.fromSteps = (entry.fromSteps or 0) + fromSteps
            quantity, full = quantity - fromSteps, max(0, full - fromSteps)
            if quantity < 0.001 and full < 0.001 then return end
        end
        if how == "craft" and via then
            -- what the character already crafted is used first; only the rest is made from scratch
            local used = min(Spare(itemID), quantity)
            spare[itemID] = spare[itemID] - used
            entry.via = via
            entry.craftNeed = (entry.craftNeed or 0) + quantity
            -- when it is first needed (the skill of that step) and how deep in the chain it sits
            entry.firstAt = min(entry.firstAt or skill, skill)
            entry.depth = max(entry.depth or 0, depth)
            entry.craftUsed = (entry.craftUsed or 0) + used
            -- the skill of the first step that what is already crafted does not cover
            if quantity - used > 0.001 then entry.shortAt = min(entry.shortAt or skill, skill) end
            for _, reagent in ipairs(via.reagents) do
                Add(reagent.id, (quantity - used) / via.yield * reagent.count, full / via.yield * reagent.count,
                    depth + 1, skill, itemID)
            end
            return
        end
        entry.quantity = entry.quantity + quantity
        entry.full = entry.full + full
        entry.how = how
    end
    for _, step in ipairs(steps) do
        if step.kind == "craft" then
            for _, reagent in ipairs(step.recipe.reagents) do
                local count = reagent.count * step.crafts
                Add(reagent.id, count, count, 1, step.from)
                if step.recipe.disenchant then Entry(reagent.id).disenchant = true end
            end
            -- what this step makes (or disenchants into) can feed the steps after it
            for _, out in ipairs(Outputs(step.recipe)) do
                made[out.id] = (made[out.id] or 0) + step.crafts * out.count
            end
        elseif step.kind == "tool" then
            -- a runed rod: its materials, or the rod itself when it is bought
            if step.recipe then
                for _, reagent in ipairs(step.recipe.reagents) do
                    Add(reagent.id, reagent.count, reagent.count, 1, step.from, step.item)
                end
            else
                Add(step.item, 1, 1, 1, step.from)
            end
        end
    end

    local bought, crafted = {}, {}
    for itemID, entry in pairs(need) do
        local name = Prof.ItemName(itemID)
        if entry.full > 0.001 then
            -- bought (or vendor) material. Crossed out when everything it was for is already crafted.
            local crossed = entry.quantity < 0.001
            local quantity = crossed and ceil(entry.full - 0.001) or ceil(entry.quantity - 0.001)
            -- full market price: what is owned is already left out of toBuy, so it must not be
            -- discounted a second time by priceFactor
            local unit = BuyPrice(itemID)
            local have = options.owned and options.owned(itemID) or 0
            local toBuy = crossed and 0 or max(0, quantity - have)
            local row = {
                id = itemID, name = name, quantity = quantity, have = have, toBuy = toBuy,
                unit = unit, cost = unit and unit * toBuy or nil, how = entry.how, crossed = crossed or nil,
                faded = crossed or nil, parents = #entry.parents > 0 and entry.parents or nil,
                disenchant = entry.disenchant,
            }
            shopping[#shopping + 1] = row
            bought[itemID] = row
        end
        if entry.craftNeed or entry.fromSteps then
            -- a material crafted on the way: its own row, Need = how many are still to craft
            -- besides what the character already has and what the levelling steps make
            local fromSteps = floor((entry.fromSteps or 0) + 0.001)
            local used = floor((entry.craftUsed or 0) + 0.001)
            local rest = entry.craftNeed and max(0, ceil(entry.craftNeed - (entry.craftUsed or 0) - 0.001)) or 0
            local via = entry.via or Recipes(key).byProduct[itemID]
            local row = {
                id = itemID, name = name, kind = "craft", how = "craft",
                quantity = rest, total = rest + used + fromSteps, used = used, fromSteps = fromSteps,
                have = options.owned and options.owned(itemID) or 0, toBuy = 0,
                unit = UnitPrice(key, itemID, 1, to - 1),
                fromDisenchant = not via or nil, -- no recipe makes it: the disenchanting steps do
                -- the reminder: craft `crafts` times with `via` (what from, see the shopping list)
                via = via, crafts = via and rest > 0 and ceil(rest / (via.yield or 1) - 0.001) or 0,
                firstReagent = via and via.reagents[1] and via.reagents[1].id,
                parents = #entry.parents > 0 and entry.parents or nil,
                at = entry.firstAt, shortAt = entry.shortAt, depth = entry.depth,
            }
            shopping[#shopping + 1] = row
            crafted[itemID] = row
        end
    end
    -- a crafted material is listed right under the first material it is made from
    for _, row in pairs(crafted) do
        row.under = row.firstReagent and (bought[row.firstReagent] or crafted[row.firstReagent]) or nil
        row.firstReagent = nil
    end
    -- recipes bought on the Auction House (world drops): a row each until the character has
    -- learned them; a recipe already in the bags is shown as owned, nothing left to buy
    -- (recipes sold by a vendor get a row too, to say where; they are bought there, not here)
    for _, step in ipairs(steps) do
        local recipe = step.recipe
        if step.kind == "craft" and step.firstUse and (recipe.source == "drop" or recipe.source == "vendor")
            and recipe.recipeItem and not recipe.known then
            local have = options.owned and options.owned(recipe.recipeItem) or 0
            local toBuy = have > 0 and 0 or 1
            local vendor = recipe.source == "vendor"
            local unit = vendor and recipe.vendorCost or ns.Price(recipe.recipeItem, ns.db.sourceListing)
            shopping[#shopping + 1] = {
                id = recipe.recipeItem, name = Prof.ItemName(recipe.recipeItem), kind = "recipe",
                how = vendor and "vendor" or "ah", recipe = recipe,
                quantity = 1, have = have, toBuy = toBuy, unit = unit, cost = unit and unit * toBuy or nil,
                forStep = step.name, forSkill = step.from,
            }
            step.learnRow = true -- its price is counted on the shopping list, not again as a learn cost
        end
    end

    for itemID, factor in pairs(savedFactor) do priceFactor[itemID] = factor end
    Prof.WipePrices()
    return shopping
end

-- A few missing out of many are bad luck with skill-ups, not a batch still to craft
local PREP_SMALL = 0.05

--- Reagents crafted on the way (Bolts of Cloth, Grinding Stones...) as steps of their own, so the
-- plan says to make them before the crafts that use them: all at the start when the skill already
-- allows their recipe, else right before the first step that needs them. Deeper reagents first
-- (the Bolts before what is made from Bolts). They cost nothing extra: their materials are already
-- in the shopping list and their price in the steps that use them.
local function AddPrepSteps(result, from)
    local preps, byItem = {}, {}
    for _, row in ipairs(result.shopping) do
        if row.kind == "craft" and row.via and (row.crafts or 0) > 0 then
            local at = (row.via.orange or 1) <= from and from or (row.at or from)
            -- The plan also levels with this recipe before it is needed: the batch goes after that
            -- step. Before it, the batch would use up the step's crafts and its number never reach 0.
            for _, step in ipairs(result.steps) do
                if step.kind == "craft" and step.recipe.product == row.id and step.to > at
                    and step.to <= (row.at or from) then
                    at = step.to
                end
            end
            -- nearly all crafted: what is missing waits for the step that runs short
            if (row.used or 0) > 0 and row.quantity <= max(1, (row.used + row.quantity) * PREP_SMALL) then
                at = max(at, row.shortAt or at)
            end
            local prep = { kind = "prep", item = row.id, recipe = row.via, crafts = row.crafts,
                quantity = row.quantity, from = at, to = at, cost = 0, name = row.name, depth = row.depth or 1,
                parents = row.parents }
            preps[#preps + 1] = prep
            byItem[row.id] = prep
        end
    end
    if #preps == 0 then return end
    -- what is made from another batch cannot come before it
    for _ = 1, #preps do
        local moved = false
        for _, prep in ipairs(preps) do
            for _, reagent in ipairs(prep.recipe.reagents) do
                local child = byItem[reagent.id]
                if child and child ~= prep and child.from > prep.from then
                    prep.from, prep.to, moved = child.from, child.from, true
                end
            end
        end
        if not moved then break end
    end
    for _, prep in ipairs(preps) do prep.start = prep.from == from or nil end
    table.sort(preps, function(a, b)
        if a.from ~= b.from then return a.from < b.from end
        if a.depth ~= b.depth then return a.depth > b.depth end
        return a.name < b.name
    end)
    local merged, cursor = {}, 1
    for _, step in ipairs(result.steps) do
        -- after a training reminder: the rank comes first
        while preps[cursor] and step.kind ~= "train" and step.from >= preps[cursor].from do
            merged[#merged + 1] = preps[cursor]
            cursor = cursor + 1
        end
        merged[#merged + 1] = step
    end
    for index = cursor, #preps do merged[#merged + 1] = preps[index] end
    result.steps = merged
    result.prepSteps = #preps
end

--- Steps, training reminders and shopping list from the recipe chosen for every point.
function Prof.Build(key, from, to, last, options, result, candidates, CostAt, perPoint)
    -- group consecutive points into steps
    local stepsByRecipe = {}
    local s = from
    while s <= last do
        local index = perPoint[s]
        local candidate = candidates[index]
        local each = CostAt(candidate, s)
        -- a new step also starts where the same recipe gets cheaper (a reagent becomes craftable)
        local stop = s
        while stop + 1 <= last and perPoint[stop + 1] == index and CostAt(candidate, stop + 1) == each do
            stop = stop + 1
        end
        local expected = 0
        for point = s, stop do expected = expected + 1 / Chance(candidate.recipe, point) end
        local crafts = ceil(expected - 0.05)
        local firstUse = not stepsByRecipe[index]
        stepsByRecipe[index] = true
        local learn = firstUse and candidate.learnReal or 0
        local step = {
            kind = "craft", recipe = candidate.recipe, from = s, to = stop + 1, crafts = crafts,
            expected = expected, each = each, learn = learn, cost = crafts * (each or 0) + learn,
            learnUnknown = firstUse and candidate.learnUnknown or nil, firstUse = firstUse,
            name = Prof.RecipeName(candidate.recipe),
            saleEach = options.profit and #Outputs(candidate.recipe) > 0 and candidate.sale or nil,
            sale = options.profit and candidate.sale * crafts or nil,
            -- a cooldown: one craft, then wait (days the step takes at the least)
            cooldown = candidate.cooldown, days = candidate.cooldown and (crafts - 1) * candidate.cooldown / 24 or nil,
            picked = candidate.picked,
            -- held back by the options, used only because nothing else priced gives skill here
            noOther = candidate.blocked and not candidate.picked or nil,
        }
        if step.cooldown then result.cooldownSteps = (result.cooldownSteps or 0) + 1 end
        -- disenchanting: more pieces than the pool holds means buying dearer gear than priced
        if candidate.recipe.disenchant and crafts > (candidate.recipe.pool or 0) then step.poolShort = true end
        if step.learnUnknown then result.unknownRecipes = (result.unknownRecipes or 0) + 1 end
        result.steps[#result.steps + 1] = step
        result.total = result.total + step.cost
        result.sale = result.sale + (step.sale or 0)
        result.crafts = result.crafts + crafts
        s = stop + 1
    end

    -- Tools a recipe needs in the bags (a runed rod, the Philosopher's Stone, a Blacksmith
    -- Hammer...): made (or bought) once, right before the first step that needs it, unless the
    -- character has it or the plan makes it.
    do
        local covered = {}
        for _, step in ipairs(result.steps) do
            if step.recipe and step.recipe.product then covered[step.recipe.product] = true end
        end
        local withTools = {}
        for _, step in ipairs(result.steps) do
            for _, item in ipairs(step.kind == "craft" and Prof.ToolsFor(key, step.recipe) or {}) do
                if not covered[item] then
                    covered[item] = true
                    if not (options.owned and options.owned(item) > 0) then
                        local toolRecipe = Recipes(key).byProduct[item]
                        local craftable = toolRecipe ~= nil
                        local each, learn = nil, 0
                        -- made only once the skill reaches it
                        local tooLow = toolRecipe and (toolRecipe.orange or 0) > step.from or nil
                        if toolRecipe and not tooLow then
                            each = CraftCost(key, toolRecipe, step.from)
                            learn = select(2, LearnCost(toolRecipe, options)) or 0
                        end
                        -- bought (Auction House or vendor) when it cannot be made yet, its making has
                        -- no price, or buying it costs less than making it; then there is no recipe to learn
                        if ns.Scan and ns.Scan.AddInterest then ns.Scan.AddInterest(item) end -- keep its price history
                        local buy, how = BuyPrice(item)
                        if buy and (not each or buy < each + learn) then
                            each, toolRecipe, learn = buy, nil, 0
                        elseif not each then
                            toolRecipe = nil
                        end
                        local tool = { kind = "tool", item = item, recipe = toolRecipe, name = Prof.ItemName(item),
                            from = step.from, to = step.from, crafts = 1, each = each, learn = learn,
                            cost = (each or 0) + learn, rod = Prof.IsRod(item) or nil, station = Prof.IsPlacedStation(item) or nil,
                            tooLow = tooLow, craftable = craftable or nil, buyHow = not toolRecipe and buy and how or nil,
                            noPrice = not each or nil, forStep = step.name }
                        withTools[#withTools + 1] = tool
                        result.total = result.total + tool.cost
                    end
                end
            end
            withTools[#withTools + 1] = step
        end
        result.steps = withTools
    end

    -- training reminders where a rank cap is crossed, unless the character already has
    -- that rank (options.maxRank: its current skill cap, character mode only)
    for index = 2, #Prof.RANKS do
        if options.maxRank and options.maxRank >= Prof.RANKS[index].cap then result["train" .. index] = true end
    end
    local withTraining = result.steps
    local final = {}
    for _, step in ipairs(withTraining) do
        for index = 2, #Prof.RANKS do
            local rank = RankOf(key, index)
            local previousCap = Prof.RANKS[index - 1].cap
            if step.from <= previousCap and step.to > previousCap and not result["train" .. index] then
                result["train" .. index] = true
                final[#final + 1] = { kind = "train", rank = rank, at = previousCap, cost = 0, crafts = 0,
                    name = L[rank.label], from = rank.skill, to = previousCap }
            end
        end
        final[#final + 1] = step
    end
    -- a reminder for a rank whose cap is exactly the start
    for index = 2, #Prof.RANKS do
        local previousCap = Prof.RANKS[index - 1].cap
        if from == previousCap and not result["train" .. index] then
            local rank = RankOf(key, index)
            table.insert(final, 1, { kind = "train", rank = rank, at = previousCap, cost = 0,
                crafts = 0, name = L[rank.label], from = rank.skill, to = previousCap })
            result["train" .. index] = true
        end
    end
    result.steps = final

    result.shopping = Shopping(key, result.steps, to, options)
    AddPrepSteps(result, from)
    table.sort(result.shopping, function(a, b) return (a.cost or 0) > (b.cost or 0) end)
    result.toBuy, result.learnTotal = 0, 0
    for _, entry in ipairs(result.shopping) do result.toBuy = result.toBuy + (entry.cost or 0) end
    for _, step in ipairs(result.steps) do
        if not step.learnRow then result.learnTotal = result.learnTotal + (step.learn or 0) end
    end
    result.spend = result.toBuy + result.learnTotal -- gold actually needed
    return result
end

--- What a plan is judged by: gold needed, minus what the crafts sell for in profit mode.
local function Score(plan)
    return (plan.spend or huge) - (plan.profit and plan.sale * (plan.saleWeight or 1) or 0)
end

--- Other recipes for the points of a craft step, cheapest first: what each would cost to cover
-- the step (or as far into it as it can go), its learn cost and what else it needs. Market
-- prices, options as for Prof.Plan. Returns a list of
-- { recipe, id (LockId), to, crafts, cost, learn, learnUnknown, perPoint, sale, cooldown, days, full }.
function Prof.Alternatives(key, step, options, limit)
    if not step or step.kind ~= "craft" then return {} end
    Prof.WipePrices()
    local saved = { lock = options.lock, credit = options.credit, saleWeight = options.saleWeight }
    options.lock, options.credit = nil, nil
    local candidates = Candidates(key, step.from, step.to, options, { excluded = 0 })
    options.lock, options.credit, options.saleWeight = saved.lock, saved.credit, saved.saleWeight
    local current = LockId(step.recipe)
    local list = {}
    for _, candidate in ipairs(candidates) do
        local recipe = candidate.recipe
        local id = LockId(recipe)
        if id ~= current and Chance(recipe, step.from) then
            local cost, expected, reach = 0, 0, step.from
            for s = step.from, step.to - 1 do
                local chance = Chance(recipe, s)
                local each = chance and CraftCost(key, recipe, s)
                if not each then break end
                expected = expected + 1 / chance
                cost = cost + each / chance
                reach = s + 1
            end
            if reach > step.from then
                local crafts = ceil(expected - 0.05)
                local sale = options.profit and candidate.sale * crafts or 0
                local learn = candidate.learnUnknown and GAP_ONLY or (candidate.learnReal or 0)
                list[#list + 1] = {
                    recipe = recipe, id = id, from = step.from, to = reach, crafts = crafts, cost = cost,
                    learn = candidate.learnReal or 0, learnUnknown = candidate.learnUnknown,
                    perPoint = (cost + learn - sale) / (reach - step.from), sale = options.profit and sale or nil,
                    cooldown = candidate.cooldown,
                    days = candidate.cooldown and (crafts - 1) * candidate.cooldown / 24 or nil,
                    full = reach >= step.to, name = Prof.RecipeName(recipe),
                }
            end
        end
    end
    -- the ones that cover the whole step first, then by gold per point
    table.sort(list, function(a, b)
        if a.full ~= b.full then return a.full end
        if a.perPoint ~= b.perPoint then return a.perPoint < b.perPoint end
        return a.name < b.name
    end)
    for index = (limit or 6) + 1, #list do list[index] = nil end
    Prof.WipePrices()
    return list
end

Prof.LockId = LockId

--- The recipe used at every point of a plan, to keep it with options.lock.
function Prof.LockOf(plan)
    local lock = {}
    for _, step in ipairs(plan.steps) do
        if step.kind == "craft" then lock[#lock + 1] = { r = LockId(step.recipe), a = step.from, b = step.to } end
    end
    return lock
end

--- Highest skill the character may reach with its level: the cap of the best trainable rank.
function Prof.LevelCap(level)
    local cap, nextRank = Prof.RANKS[1].cap, nil
    for index, rank in ipairs(Prof.RANKS) do
        if not rank.level or level >= rank.level then
            cap = rank.cap
        elseif not nextRank then
            nextRank = rank
        end
        if index > 1 and rank.level and level < rank.level then break end
    end
    return cap, nextRank
end

-- A new plan replaces the one the character is following only when it saves at least this
-- share of the gold still needed, and at least STICK_MIN copper.
local STICK_SHARE = 0.10
local STICK_MIN = 5000 -- 50 silver

--- Credits for the next round: for every item some plan step crafts, the share of what it makes
-- that the rest of the plan needs (bought or crafted otherwise if that step did not make it).
local function Credits(plan)
    local made, wanted = {}, {}
    for _, step in ipairs(plan.steps) do
        if step.kind == "craft" then
            for _, out in ipairs(Outputs(step.recipe)) do
                made[out.id] = (made[out.id] or 0) + step.crafts * out.count
            end
        end
    end
    for _, row in ipairs(plan.shopping) do
        local amount
        if row.kind == "craft" then amount = (row.fromSteps or 0) + row.quantity
        elseif not row.crossed then amount = row.toBuy end
        if amount and amount > 0 then wanted[row.id] = (wanted[row.id] or 0) + amount end
    end
    local credit = {}
    for itemID, amount in pairs(wanted) do
        local share = made[itemID] and made[itemID] > 0 and min(1, amount / made[itemID]) or 1
        credit[itemID] = share
    end
    return credit
end

local function SameCredits(a, b)
    for itemID, share in pairs(a) do
        if math.abs((b[itemID] or 0) - share) > 0.02 then return false end
    end
    for itemID in pairs(b) do
        if not a[itemID] then return false end
    end
    return true
end

--- options as for PlanOnce, plus previous = the lock of the plan shown last time (kept unless
-- a new plan is clearly better).
function Prof.Plan(key, from, to, options)
    for id in pairs(priceFactor) do priceFactor[id] = nil end
    options.credit = nil
    -- a locked plan keeps its recipes: nothing to choose, so no re-planning either
    if options.lock then return PlanOnce(key, from, to, options) end

    -- Re-plan a few times:
    --   * crafts whose items later recipes use get credit for them (a Bolt of Silk Cloth made
    --     while levelling is one the vests later do not need crafted or bought);
    --   * in character mode, materials the character owns are priced by the share still to
    --     buy, so recipes that use what is in the bags, bank or mail get a chance.
    -- Those only steer the search: every plan is judged on the gold it really needs.
    -- A plan that gets further always wins; between plans that reach the same skill, the one
    -- that needs less gold (minus what the crafts sell for, in profit mode).
    local function Reach(plan) return plan.blockedAt or plan.to end
    local function Better(plan, than)
        return Reach(plan) > Reach(than) or (Reach(plan) == Reach(than) and Score(plan) < Score(than))
    end
    local function Search()
        local best
        for id in pairs(priceFactor) do priceFactor[id] = nil end
        options.credit = nil
        for _ = 1, 5 do
            local plan = PlanOnce(key, from, to, options)
            if not best or Better(plan, best) then best = plan end
            local changed = false
            local credit = Credits(plan)
            if not SameCredits(credit, options.credit or {}) then changed = true end
            options.credit = credit
            if options.owned then
                local need, factors = {}, {}
                for _, step in ipairs(plan.steps) do
                    if step.kind == "craft" then
                        for _, reagent in ipairs(step.recipe.reagents) do
                            need[reagent.id] = (need[reagent.id] or 0) + reagent.count * step.crafts
                        end
                    end
                end
                for _, entry in ipairs(plan.shopping) do
                    -- crafted rows count everything they are needed for; crossed-out rows nothing
                    if not entry.crossed then need[entry.id] = max(need[entry.id] or 0, entry.total or entry.quantity) end
                end
                for itemID, quantity in pairs(need) do
                    local have = options.owned(itemID)
                    if have > 0 and quantity > 0 then factors[itemID] = max(0, quantity - have) / quantity end
                end
                -- rebuilt from scratch each round: an item the new plan no longer uses goes back to full
                -- price instead of keeping the discount of an earlier plan
                for itemID, factor in pairs(factors) do
                    if math.abs((priceFactor[itemID] or 1) - factor) > 0.01 then changed = true end
                end
                for itemID, factor in pairs(priceFactor) do
                    if not factors[itemID] and math.abs(factor - 1) > 0.01 then changed = true end
                    priceFactor[itemID] = nil
                end
                for itemID, factor in pairs(factors) do priceFactor[itemID] = factor end
            end
            if not changed then break end
        end
        options.credit = nil
        for id in pairs(priceFactor) do priceFactor[id] = nil end
        return best
    end

    local budget = options.profit and options.budget and options.budget > 0 and options.budget or nil
    local function Fits(plan) return not budget or (plan.spend or huge) <= budget end
    local best = Search()

    -- Cost - sale with a gold limit: the plan that earns most back may need more gold up front
    -- than the player has. Count sales for less and less until a plan that gets as far fits;
    -- at weight 0 it is the cheapest plan, shown (and flagged) even if it still does not fit.
    if budget and not Fits(best) then
        local reach, cheapest = Reach(best), best
        best = nil
        for _, weight in ipairs({ 0.75, 0.5, 0.25, 0 }) do
            options.saleWeight = weight
            local plan = Search()
            if Reach(plan) >= reach and Fits(plan) then
                best = plan
                break
            end
            if Reach(plan) >= Reach(cheapest) and (plan.spend or huge) < (cheapest.spend or huge) then
                cheapest = plan
            end
        end
        options.saleWeight = nil
        if best then
            best.budgeted = true
        else
            best = cheapest
            best.overBudget = true
        end
        -- judged again with the full sale value, like any other plan in this mode
        best.saleWeight = nil
        best.budget = budget
    end

    -- Stick to the plan the character was following: buying its materials, a few listings
    -- going up or bags changing must not reshuffle it. Only a clearly cheaper plan replaces it.
    if options.previous then
        options.lock = options.previous
        local kept = PlanOnce(key, from, to, options)
        options.lock = nil
        -- not when it waits on a cooldown the options now leave out (unless the player picked it)
        if kept and not options.cooldown then
            for _, step in ipairs(kept.steps) do
                if step.cooldown and not step.picked then kept = nil break end
            end
        end
        -- a kept plan must also stay within the gold limit, unless the new one does not either
        if kept and not (Reach(best) > Reach(kept)) and (Fits(kept) or not Fits(best)) then
            local margin = max(STICK_MIN, math.abs(Score(kept)) * STICK_SHARE)
            if Reach(kept) > Reach(best) or Score(best) > Score(kept) - margin then
                kept.kept = true
                if budget then kept.budget, kept.overBudget = budget, not Fits(kept) or nil end
                best = kept
            end
        end
    end
    -- tooltips read market prices again
    Prof.WipePrices()
    return best
end

------------------------------------------------------------------------
-- "Everything bought": a quiet notice when a shopping list is complete
------------------------------------------------------------------------
local function Announce(key, to)
    local L = ns.L
    local info = Prof.BY_KEY[key]
    local text = string.format(L.PROF_ALL_BOUGHT, info and L[info.label] or key, to)
    if ns.Print then ns.Print(text) end
    -- the fading green line in the middle of the screen, like the game's own notices
    if UIErrorsFrame and UIErrorsFrame.AddMessage then UIErrorsFrame:AddMessage(text, 0.45, 1, 0.45) end
end

--- Remembers the shopping list shown for a profession (character mode), so the notice can come
-- even with the window closed. Announces when a list that had something to buy is now complete.
-- rows: the plan's shopping rows; nothingToBuy: every row's To buy is 0.
function Prof.NoteNeeds(key, to, rows, nothingToBuy)
    local store = ns.char and ns.char.profNeeds
    if not store then return end
    local items = {}
    for _, row in ipairs(rows) do
        if row.kind ~= "craft" and not row.crossed and row.id and row.quantity > 0 then
            items[row.id] = (items[row.id] or 0) + row.quantity
        end
    end
    local previous = store[key]
    if nothingToBuy and next(items) and previous and previous.to == to and not previous.done then
        Announce(key, to)
    end
    store[key] = { to = to, items = items, done = nothingToBuy and next(items) ~= nil, t = time() }
end

------------------------------------------------------------------------
-- Materials shared between professions
------------------------------------------------------------------------
-- Every remembered shopping list (character mode) sets its materials aside, in the order of
-- Prof.LIST: a profession only sees what the professions above it leave. A list stops counting
-- when its profession reaches the target, or when it has not been opened for SHARE_DAYS days.
local SHARE_DAYS = 14

--- The remembered lists still in use: { { key, to, items, saved }, ... } in Prof.LIST order.
function Prof.ActiveLists()
    local store = ns.char and ns.char.profNeeds
    local list = {}
    if not store then return list end
    local now = time()
    for _, prof in ipairs(Prof.LIST) do
        local saved = store[prof.key]
        if saved and type(saved.items) == "table" and next(saved.items) then
            local rank = Prof.GetSkill(prof)
            if (rank and rank >= (saved.to or 0)) or not saved.t or now - saved.t > SHARE_DAYS * 86400 then
                store[prof.key] = nil -- reached or forgotten: its materials are free again
            elseif rank then
                list[#list + 1] = { key = prof.key, to = saved.to, items = saved.items, saved = saved }
            end
        end
    end
    return list
end

--- What a profession can count as owned: bags plus purchases in the mail, minus what the
-- lists above it take. Returns owned(itemID), and setAside(itemID) = { { key, n }, ... }.
function Prof.OwnedFor(key, lists)
    local before = {}
    for _, entry in ipairs(lists or Prof.ActiveLists()) do
        if entry.key == key then break end
        before[#before + 1] = entry
    end
    local function Share(itemID)
        local available, taken = ns.ItemCount(itemID), {}
        for _, entry in ipairs(before) do
            local need = entry.items[itemID]
            if need and available > 0 then
                local take = min(available, need)
                available = available - take
                taken[#taken + 1] = { key = entry.key, n = take }
            end
        end
        return available, taken
    end
    return function(itemID) return (Share(itemID)) end,
        function(itemID) return select(2, Share(itemID)) end
end

--- Checks every remembered list against what it can count (see Prof.OwnedFor).
function Prof.CheckBought()
    local lists = Prof.ActiveLists()
    for _, entry in ipairs(lists) do
        if not entry.saved.done then
            local owned = Prof.OwnedFor(entry.key, lists)
            local complete = true
            for itemID, count in pairs(entry.items) do
                if owned(itemID) < count then complete = false break end
            end
            if complete then
                entry.saved.done = true
                Announce(entry.key, entry.to)
            end
        end
    end
end

local checkQueued = false
function Prof.QueueBoughtCheck()
    if checkQueued or not C_Timer then return end
    checkQueued = true
    C_Timer.After(0.5, function()
        checkQueued = false
        Prof.CheckBought()
    end)
end
