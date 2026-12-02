-- Addon de la grasa - why an item costs what it costs
--
-- Builds short, specific reasons for an item's price from three places, and
-- says which one each reason comes from:
--   * "data":    what TSM's own numbers show (a cheap listing, a trend, a gap
--                with the rest of the region, how well it sells);
--   * "demand":  who needs it, from data the add-on already has (Commerce
--                Authority crates and writs, profession levelling, crafting cost);
--   * "community": what guides and players have said about the item in
--                Forever (Community.lua), with source and date;
--   * "history": what happened to well-known items in earlier versions of
--                Classic. General knowledge, not a forecast.
local ADDON, ns = ...
local L = ns.L

local Insights = {}
ns.Insights = Insights

local floor, max, min, format, ipairs, pairs = math.floor, math.max, math.min, string.format, ipairs, pairs

------------------------------------------------------------------------
-- What happened in earlier versions of Classic (curated)
------------------------------------------------------------------------
local HISTORY = {
    {
        ids = { 13468 },
        enUS = "Black Lotus has been one of the most expensive herbs in every version of Classic: it appears rarely in a few high-level zones and every flask needs one. It tends to climb when a new raid opens and guilds start using flasks. Players on the 2019 forums put it at 25-70g in the first phase, and on the 2024 Anniversary realms it got so dear that Blizzard regulated it. In Forever a vendor sells it at a fixed price, so that history may not repeat.",
        esES = "El Black Lotus ha sido de las hierbas más caras en todas las versiones de Classic: sale muy pocas veces en unas pocas zonas de nivel alto y cada frasco necesita uno. Suele subir cuando abre una banda nueva y los gremios empiezan a usar frascos. En los foros de 2019 lo situaban en 25-70 g en la primera fase, y en los reinos Anniversary de 2024 llegó a estar tan caro que Blizzard lo reguló. En Forever lo vende un vendedor a precio fijo, así que esa historia puede no repetirse.",
    },
    {
        ids = { 12360, 12363 },
        enUS = "Arcanite comes only from an alchemy transmute that has a cooldown in Classic, and Arcane Crystals turn up only now and then when mining Thorium. With supply capped and high-level blacksmithing and engineering needing it, it stayed expensive for a long time. Records from 2019 give Arcane Crystals at about 35-50g in phase 1, about 80g just before phase 5 and 35-42g once phase 5 was out, when farming in Silithus flooded the market.",
        esES = "El Arcanite solo sale de una transmutación de alquimia que en Classic tiene enfriamiento, y el Arcane Crystal aparece de vez en cuando al minar Thorium. Con la oferta limitada y la herrería e ingeniería de nivel alto pidiéndolo, se mantuvo caro mucho tiempo. Según registros de 2019, el Arcane Crystal estaba a unos 35-50 g en la fase 1, a unos 80 g justo antes de la fase 5 y a 35-42 g ya con la fase 5, cuando el farmeo en Silithus inundó el mercado.",
    },
    {
        ids = { 10620, 12359 },
        enUS = "Thorium is the top-level metal. In earlier versions of Classic it started expensive, with blacksmiths, engineers and the Thorium Brotherhood all buying, and fell as more players reached level 60 and mined it.",
        esES = "El Thorium es el metal de nivel máximo. En otras versiones de Classic empezó caro, con herreros, ingenieros y la Thorium Brotherhood comprando, y fue bajando a medida que más jugadores llegaban a 60 y lo minaban.",
    },
    {
        ids = { 11370 },
        enUS = "Dark Iron Ore is only mined inside Blackrock Depths and Molten Core. In Classic it rose whenever guilds prepared fire resistance gear for Molten Core.",
        esES = "El Dark Iron Ore solo se mina dentro de Blackrock Depths y Molten Core. En Classic subía cada vez que los gremios preparaban equipo de resistencia al fuego para Molten Core.",
    },
    {
        ids = { 7068, 7067, 7069, 7070, 7078, 7076, 7080, 7082, 12808, 12803 },
        enUS = "Elementals and essences move with raids: in Classic they rose while guilds prepared resistance gear (fire for Molten Core, nature for Ahn'Qiraj, frost for Naxxramas) and fell once they had it.",
        esES = "Los elementales y esencias se mueven con las bandas: en Classic subían mientras los gremios preparaban equipo de resistencias (fuego para Molten Core, naturaleza para Ahn'Qiraj, escarcha para Naxxramas) y bajaban cuando ya lo tenían.",
    },
    {
        ids = { 14344, 14343, 16204, 16203 },
        enUS = "Level 60 enchanting materials have steady demand, because every new character at 60 gets its gear enchanted. Large Brilliant Shard is also part of Crusader, the standard melee weapon enchant. In Forever, enchanters can transmute shards into higher grades, which some guides expect to pull shard prices down.",
        esES = "Los materiales de encantamiento de nivel 60 tienen demanda constante, porque cada personaje nuevo que llega a 60 se encanta el equipo. El Large Brilliant Shard además forma parte de Crusader, el encantamiento de arma cuerpo a cuerpo estándar. En Forever, los encantadores pueden transmutar fragmentos a grados superiores, y algunas guías esperan que eso abarate los fragmentos.",
    },
    {
        ids = { 12811 },
        enUS = "Righteous Orb only drops in Stratholme and Crusader needs two, so its price usually follows how many people are enchanting Crusader.",
        esES = "El Righteous Orb solo sale en Stratholme y Crusader pide dos, así que su precio suele ir a la par de cuánta gente se encanta Crusader.",
    },
    {
        ids = { 14342 },
        enUS = "In Classic, each tailor could make one Mooncloth every four days, and only at a moonwell. Supply is small and steady, so it rarely gets cheap.",
        esES = "En Classic cada sastre solo podía fabricar un Mooncloth cada cuatro días, y en un pozo lunar. La oferta es pequeña y constante, así que rara vez se abarata.",
    },
    {
        ids = { 14047 },
        enUS = "Runecloth is wanted all year: it is handed in for capital city reputation, made into bandages and used in high-level tailoring. In earlier versions it started expensive and settled once many level 60s were killing humanoids.",
        esES = "La Runecloth se pide todo el año: se entrega para la reputación de las capitales, se hacen vendas con ella y la usa la sastrería de nivel alto. En otras versiones empezó cara y se estabilizó cuando hubo muchos personajes de nivel 60 matando humanoides.",
    },
    {
        ids = { 2589, 2592, 4306, 4338 },
        enUS = "Low and mid-level cloth drops in huge amounts from humanoids and is mostly bought by players levelling Tailoring or First Aid. In earlier versions of Classic it was dear in the first weeks and then fell once most people had levelled those professions.",
        esES = "La tela de nivel bajo y medio sale a montones de los humanoides y casi solo la compran quienes suben Sastrería o Primeros auxilios. En otras versiones de Classic fue cara las primeras semanas y luego bajó cuando la mayoría ya había subido esas profesiones.",
    },
    {
        ids = { 15417 },
        enUS = "Devilsaur Leather makes a pre-raid set that rogues and hunters wanted badly. In Classic it was very expensive early on and fell as players replaced it with raid gear.",
        esES = "El Devilsaur Leather sirve para un conjunto de equipo previo a las bandas que pícaros y cazadores querían a toda costa. En Classic estuvo carísimo al principio y bajó cuando la gente lo cambió por equipo de banda.",
    },
    {
        ids = { 13444, 13446, 13510, 13512, 13511, 13452, 13454, 5634, 13457, 3387, 20007, 12404, 12643 },
        enUS = "A raid consumable. In Classic its demand ran on two cycles: weekly, rising before raid nights and the weekly reset, and by phase, jumping when a new raid opened. Buying early in the week and selling before raid nights often leaves a margin.",
        esES = "Es un consumible de bandas. En Classic su demanda seguía dos ciclos: uno semanal, subiendo antes de los días de banda y del reinicio semanal, y otro por fases, disparándose al abrir una banda nueva. Comprar a principios de semana y vender antes de los días de banda suele dejar margen.",
    },
    {
        ids = { 13463, 13465, 13466, 13464, 13467, 8846, 8845 },
        enUS = "A high-level herb for raid potions and elixirs. It usually moves with raid consumables: dearer while guilds prepare a new raid.",
        esES = "Hierba de nivel alto para pociones y elixires de banda. Suele moverse igual que los consumibles de banda: más cara mientras los gremios preparan una banda nueva.",
    },
}

local historyByItem
local function HistoryFor(itemID)
    if not historyByItem then
        historyByItem = {}
        for _, note in ipairs(HISTORY) do
            for _, id in ipairs(note.ids) do historyByItem[id] = note end
        end
    end
    local note = historyByItem[itemID]
    if not note then return nil end
    if ns.ActiveLanguage() == "esES" then return note.esES end
    return note.enUS
end
Insights.HistoryNotes = HISTORY

------------------------------------------------------------------------
-- Demand the add-on knows about
------------------------------------------------------------------------
local uses -- [itemID] = { crates = {...}, writs = {...}, prof = { [key] = { count, low, high } } }

local function BuildUses()
    uses = {}
    local function Entry(id)
        local entry = uses[id]
        if not entry then
            entry = { crates = {}, writs = {}, prof = {} }
            uses[id] = entry
        end
        return entry
    end
    for _, crate in ipairs(ns.Crates) do
        for _, mat in ipairs(crate.mats) do
            local list = Entry(mat[1]).crates
            list[#list + 1] = { crate = crate, qty = mat[2] }
        end
    end
    for _, writ in ipairs(ns.Writs) do
        local list = Entry(writ.item).writs
        list[#list + 1] = writ
    end
    for key, recipes in pairs(ns.ProfRecipes) do
        for _, raw in ipairs(recipes) do
            local flat = raw[7]
            for i = 1, #flat, 2 do
                local profUse = Entry(flat[i]).prof
                local stat = profUse[key] or { count = 0, low = 300, high = 0 }
                stat.count = stat.count + 1
                stat.low = min(stat.low, raw[3])
                stat.high = max(stat.high, raw[6])
                profUse[key] = stat
            end
        end
    end
end

--- Profession and recipe that makes an item, if any.
local function Maker(itemID)
    for _, prof in ipairs(ns.Prof.LIST) do
        local recipe = ns.Prof.Recipes(prof.key).byProduct[itemID]
        if recipe then return prof, recipe end
    end
    return nil
end

--- Cost of the reagents to craft one, at TSM / vendor prices (no crafting deeper).
local function CraftCost(recipe)
    local total = 0
    for _, reagent in ipairs(recipe.reagents) do
        local unit = ns.ProfVendorPrice[reagent.id] or ns.Price(reagent.id, ns.db.sourceMaterial)
        if not unit then return nil end
        total = total + unit * reagent.count
    end
    return total / recipe.yield
end

------------------------------------------------------------------------
-- Building the list
------------------------------------------------------------------------
local function Pct(value)
    return floor(value * 100 + 0.5)
end

--- Reasons for an item's price. stats: from ns.Market.Stats. Returns { { kind, text }, ... }
function Insights.For(itemID, stats)
    if not uses then BuildUses() end
    local reasons = {}
    local function Add(kind, text) reasons[#reasons + 1] = { kind = kind, text = text } end
    stats = stats or {}
    local cheapest, market, recent, historical, region = stats.minBuyout, stats.market, stats.recent, stats.historical,
        stats.region

    -- what TSM's numbers show
    local usual = recent or market
    if cheapest and usual and cheapest < usual * 0.75 then
        Add("data", format(L.WHY_DUMP, ns.Money(cheapest), Pct(1 - cheapest / usual), ns.Money(usual)))
    end
    if market and historical then
        local change = market / historical - 1
        if change >= 0.2 then
            Add("data", format(L.WHY_RISING, Pct(change)))
        elseif change <= -0.2 then
            Add("data", format(L.WHY_FALLING, Pct(-change)))
        end
    end
    if market and region then
        if market < region * 0.75 then
            Add("data", format(L.WHY_REGION_CHEAP, Pct(1 - market / region), ns.Money(region)))
        elseif market > region * 1.33 then
            Add("data", format(L.WHY_REGION_DEAR, Pct(market / region - 1), ns.Money(region)))
        end
    end
    if stats.soldPerDay then
        if stats.soldPerDay >= 20 then
            Add("data", format(L.WHY_LIQUID, format("%.0f", stats.soldPerDay)))
        elseif stats.soldPerDay < 0.5 then
            Add("data", L.WHY_ILLIQUID)
        end
    end

    -- who needs it
    local use = uses[itemID]
    if use then
        if #use.crates > 0 then
            local first = use.crates[1]
            local name = ns.ItemName(first.crate.id, first.crate.name):gsub("^Waylaid Crate: ", "")
            local text = format(L.WHY_CRATES, first.qty, name)
            if #use.crates > 1 then text = text .. " " .. format(L.WHY_CRATES_MORE, #use.crates - 1) end
            Add("demand", text)
        end
        if #use.writs > 0 then
            local writ = use.writs[1]
            Add("demand", format(L.WHY_WRIT, writ.qty, writ.rep))
        end
        local best, bestCount = nil, 0
        for key, stat in pairs(use.prof) do
            if stat.count > bestCount then best, bestCount = key, stat.count end
        end
        if best then
            local stat = use.prof[best]
            local high = min(300, stat.high)
            if stat.low >= high then
                Add("demand", format(L.WHY_PROF_AT, stat.count, L[ns.Prof.BY_KEY[best].label], stat.low))
            else
                Add("demand", format(L.WHY_PROF, stat.count, L[ns.Prof.BY_KEY[best].label], stat.low, high))
            end
        end
    end
    local prof, recipe = Maker(itemID)
    if prof then
        local cost = CraftCost(recipe)
        local price = market or cheapest
        if cost and price then
            if price < cost * 0.9 then
                Add("demand", format(L.WHY_BELOW_CRAFT, L[prof.label], ns.Money(cost)))
            elseif price > cost * 1.5 then
                Add("demand", format(L.WHY_ABOVE_CRAFT, L[prof.label], ns.Money(cost)))
            end
        end
    end

    -- what guides and players have said about it in Forever
    for _, entry in ipairs(ns.Community and ns.Community.For(itemID) or {}) do
        local text = ns.Community.Text(entry)
        local now = market or recent or cheapest
        if entry.price and now then
            text = text .. " " .. format(L.WHY_COMMUNITY_THEN, ns.Community.FormatDate(entry.date),
                ns.Money(entry.price), ns.Money(now))
        end
        if entry.cap and cheapest and cheapest >= entry.cap then
            text = text .. " " .. format(L.WHY_COMMUNITY_OVERCAP, ns.Money(cheapest))
        end
        local verdict, verdictText = ns.Community.PriceCheck(entry, stats)
        if verdictText and verdict ~= "trend" then text = text .. " " .. verdictText end
        reasons[#reasons + 1] = { kind = "community", text = text, tag = entry.tag, level = entry.level,
            source = format(L.WHY_COMMUNITY_SOURCE, ns.Community.Source(entry), ns.Community.FormatDate(entry.date))
                .. (entry.level and ("  ·  " .. L["COMM_LEVEL_" .. entry.level:upper()]) or "") }
    end

    -- what happened before
    local history = HistoryFor(itemID)
    if history then Add("history", history) end
    return reasons
end

