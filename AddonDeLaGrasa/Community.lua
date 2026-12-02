-- Addon de la grasa - what the community says about specific items
--
-- Notes collected by hand from public guides, Blizzard's own posts and the
-- Reddit threads the guides quote, about World of Warcraft: Forever only. WoW
-- add-ons cannot reach the internet, so nothing here updates by itself: every
-- note keeps its source, its date and how well it was checked, and where the
-- source gave a price, the price at that date so it can be set against TSM's
-- value now. Discord servers are not public and are not included.
--
-- To add a note, copy an entry. Fields:
--   id        item ID (leave nil and set `name` when the ID is not confirmed)
--   tag       "cap" | "hold" | "sell" | "avoid" | "watch" | "demand"
--   cap       copper; a fixed vendor price that sets a ceiling (Black Market)
--   price     copper; the price the source quoted, on `date`
--   date      "YYYY-MM-DD", the day the source refers to
--   src       key into SOURCES
--   level     how well it was checked:
--               "official"     Blizzard said it
--               "multi"        two or more independent sources, or price data, agree
--               "single"       one source only
--               "beta"         seen on the beta, not confirmed on live servers
--               "contradicted" other data says otherwise (the note says what)
--   check     { enUS, esES }: what was checked and against what
--   enUS/esES the note itself
local ADDON, ns = ...

local Community = {}
local floor, format = math.floor, string.format
ns.Community = Community

local G, S = 10000, 100

-- `*` marks sites that sell gold, boosts or accounts
local SOURCES = {
    blizzard = { name = "Blizzard", url = "news.blizzard.com" },
    kami = { name = "Kami-Labs (r/classicwow)", url = "kami-labs.fr/en/wow-forever/marche-noir-wow-forever-riverglades" },
    pcgamer = { name = "PC Gamer", url = "pcgamer.com" },
    conquest = { name = "ConquestCapped*", url = "conquestcapped.com/guides/wow-forever" },
    foreverguides = { name = "The Forever Guides", url = "theforeverguides.com/gold-making/auction-house" },
    warcraftmaps = { name = "WarcraftMaps", url = "warcraftmaps.com/guides/auction-house-flipping" },
    timesaver = { name = "Timesaver.gg* (AH Ledger)", url = "timesaver.gg/blog/wow-forever-auction-house-prices-week-1" },
    allthings = { name = "AllThings.How", url = "allthings.how" },
    wiki = { name = "Warcraft Wiki", url = "warcraft.wiki.gg" },
    spreeder = { name = "Spreeder", url = "spreeder.com" },
    lfcarry = { name = "LFCarry*", url = "lfcarry.com/guides/wow-forever-gold-economy" },
}
Community.SOURCES = SOURCES
Community.COLLECTED = "2026-11-16"

-- Forever-only items the generated index does not know yet (IDs from Wowhead links)
local FOREVER_ITEMS = {
    { id = 249427, name = "Pristine Leather", quality = 1 },
    { id = 249429, name = "Pristine Scale", quality = 1 },
    { id = 249426, name = "Pitchblende", quality = 1 },
    { id = 249726, name = "Azerothium Bar", quality = 1 },
}

-- Shared check texts
local BM_BETA = {
    enUS = "Several guides (Kami-Labs, Seramate, LFCarry, ConquestCapped) give the same prices, all from beta screenshots. On live, Blizzard's MrGM said the vendor is there to cap prices like Black Lotus, but no live price has been published. The Bartering Legacy perk takes 10% off.",
    esES = "Varias guías (Kami-Labs, Seramate, LFCarry, ConquestCapped) dan los mismos precios, todos sacados de capturas de la beta. En los servidores normales, MrGM, de Blizzard, dijo que el vendedor está para poner techo a precios como el del Black Lotus, pero no se ha publicado ningún precio. La ventaja de Legacy Bartering descuenta un 10%.",
}
local BM_LIST = {
    enUS = "Only ConquestCapped's full vendor list gives this price (5g for item level 25, 20g for 45, 50g for 60). Another guide confirms he stocks it, but not the price. Not confirmed on live.",
    esES = "Solo la lista completa de ConquestCapped da este precio (5 g para nivel de objeto 25, 20 g para 45, 50 g para 60). Otra guía confirma que lo vende, pero no el precio. No confirmado en los servidores normales.",
}
local ONE_GUIDE = {
    enUS = "Only one guide gives these prices (ConquestCapped, which sells gold). No other price data found for this item.",
    esES = "Solo una guía da estos precios (ConquestCapped, que vende oro). No he encontrado otros datos de precio de este objeto.",
}

Community.ENTRIES = {
    -- Black Market: fixed-price vendor, Mister Graphed, Powderfuse Port (Riverglades)
    { id = 13468, tag = "cap", cap = 50 * G, price = 11 * G, date = "2026-11-13", src = "kami", level = "beta", check = BM_BETA,
        enUS = "Mister Graphed, the Black Market vendor in Powderfuse Port (Riverglades), sells it at a fixed 50g with no limit. Players read it as a price ceiling: there is no reason to pay more on the Auction House, and buying them up to corner the market does not work. On 13 November it sold for about 11g, far below.",
        esES = "Mister Graphed, el vendedor del Mercado Negro en Powderfuse Port (Riverglades), lo vende a 50 g fijos y sin límite. La comunidad lo entiende como un techo de precio: no tiene sentido pagar más en la casa de subastas, y acapararlo para controlar el precio no funciona. El 13 de noviembre se vendía a unos 11 g, muy por debajo." },
    { id = 12363, tag = "cap", cap = 50 * G, price = 11 * G, date = "2026-11-13", src = "kami", level = "beta", check = BM_BETA,
        enUS = "Sold by Mister Graphed (Black Market, Powderfuse Port) at a fixed 50g with no limit, so 50g is the most it is worth on the Auction House. On 13 November it sold for about 11g.",
        esES = "Mister Graphed (Mercado Negro, Powderfuse Port) lo vende a 50 g fijos y sin límite, así que en la casa de subastas no vale más de 50 g. El 13 de noviembre se vendía a unos 11 g." },
    { id = 249429, tag = "cap", cap = 50 * G, price = 120 * S, date = "2026-11-13", src = "kami", level = "beta", check = BM_BETA,
        enUS = "Third-tier scarce leather. Mister Graphed (Black Market) sells it at a fixed 50g, which caps its price. On 13 November it sold for about 1g 20s.",
        esES = "Cuero escaso de tercer nivel. Mister Graphed (Mercado Negro) lo vende a 50 g fijos, lo que pone techo a su precio. El 13 de noviembre se vendía a 1 g 20 s." },
    { name = "Pristine Hide", tag = "cap", cap = 20 * G, price = 3 * S, date = "2026-11-13", src = "kami", level = "beta", check = BM_BETA,
        enUS = "Second-tier scarce leather (46 recipes). Mister Graphed sells it at a fixed 20g; on 13 November it sold for about 3s with over 3,400 listed. Its item ID is not confirmed, so the add-on cannot price it yet.",
        esES = "Cuero escaso de segundo nivel (46 recetas). Mister Graphed lo vende a 20 g fijos; el 13 de noviembre se vendía a unos 3 s con más de 3.400 a la venta. Su ID no está confirmado, así que el addon todavía no puede ponerle precio." },
    { name = "Stranglevine", tag = "cap", cap = 50 * G, price = 131 * S, date = "2026-11-13", src = "conquest", level = "single", check = BM_LIST,
        enUS = "New Scarce herb. Mister Graphed sells it (PC Gamer confirms), reportedly at 50g. On 13 November it sold for about 1g 31s.",
        esES = "Hierba escasa nueva. Mister Graphed la vende (PC Gamer lo confirma), al parecer a 50 g. El 13 de noviembre se vendía a 1 g 31 s." },
    { name = "Fel Crystal", tag = "cap", cap = 50 * G, date = "2026-11-13", src = "conquest", level = "single", check = BM_LIST,
        enUS = "New Forever crafting material that Mister Graphed sells (PC Gamer confirms), reportedly at 50g.",
        esES = "Material nuevo de Forever que vende Mister Graphed (PC Gamer lo confirma), al parecer a 50 g." },
    { name = "Pyrite", tag = "cap", cap = 5 * G, price = 2 * S, date = "2026-11-13", src = "lfcarry", level = "multi",
        check = { enUS = "LFCarry and ConquestCapped both give 5g at Mister Graphed (beta).", esES = "LFCarry y ConquestCapped dan los dos 5 g en Mister Graphed (beta)." },
        enUS = "Scarce ore. Mister Graphed sells it at 5g; on 13 November it sold for about 2s with over 1,800 listed.",
        esES = "Mineral escaso. Mister Graphed lo vende a 5 g; el 13 de noviembre se vendía a unos 2 s con más de 1.800 a la venta." },

    -- Scarce materials
    { id = 249427, tag = "watch", cap = 5 * G, price = 5 * S, date = "2026-11-13", src = "conquest", level = "single",
        check = { enUS = "The 126 recipes are confirmed by two sites (AllThings.How, ExpCarry). The fall in price and the 5g vendor price come only from ConquestCapped.",
            esES = "Las 126 recetas las confirman dos webs (AllThings.How, ExpCarry). La caída de precio y los 5 g del vendedor solo los da ConquestCapped." },
        enUS = "The most used Scarce material: 126 recipes in Blacksmithing, Leatherworking and Tailoring. Even so it fell from about 1g 60s on the beta to about 5s on 13 November, with some 1,600 listed, because many players skin it while levelling. Mister Graphed reportedly sells it at 5g.",
        esES = "El material escaso más usado: 126 recetas de Herrería, Peletería y Sastrería. Aun así bajó de 1 g 60 s en la beta a unos 5 s el 13 de noviembre, con unas 1.600 a la venta, porque mucha gente lo despelleja mientras sube de nivel. Mister Graphed lo vendería a 5 g." },
    { id = 249426, tag = "hold", cap = 50 * G, date = "2026-11", src = "wiki", level = "single",
        check = { enUS = "The recipe (2 Pitchblende and 1 Coal at 275) is from Warcraft Wiki, built from game data. That supply will be thin is one guide's opinion; the 50g vendor price is from ConquestCapped's list only.",
            esES = "La receta (2 Pitchblende y 1 carbón a 275) es de Warcraft Wiki, sacada de los datos del juego. Que habrá poca oferta es la opinión de una guía; los 50 g del vendedor solo salen en la lista de ConquestCapped." },
        enUS = "Forever-only scarce ore. Two of them and a Coal make an Azerothium Bar (smelting 275), which Thorium weapons and engineering gliders use. Guides expect thin supply.",
        esES = "Mineral escaso exclusivo de Forever. Dos y un carbón dan una barra de Azerothium (fundición 275), que usan las armas de Thorium y los planeadores de ingeniería. Las guías esperan poca oferta." },
    { id = 249726, tag = "watch", price = 30 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Fell from about 50s to about 30s after the 15 October change, and guides call its price volatile. Made from Pitchblende; used by Thorium weapons and engineering.",
        esES = "Bajó de unos 50 s a unos 30 s tras el cambio del 15 de octubre, y las guías dicen que su precio es inestable. Se hace con Pitchblende; lo usan armas de Thorium e ingeniería." },
    { name = "Frilled Lichen", tag = "hold", cap = 5 * G, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "New Scarce herb. One guide suggests keeping it until fewer players can gather it, then selling. Mister Graphed also stocks it. Its item ID is not confirmed.",
        esES = "Hierba escasa nueva. Una guía recomienda guardarla hasta que haya menos gente que pueda recolectarla y venderla entonces. Mister Graphed también la vende. Su ID no está confirmado." },
    { name = "Rosecap", tag = "hold", cap = 20 * G, price = 19 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "New Scarce herb. About 19s on 13 November; Mister Graphed reportedly sells it at 20g. Its item ID is not confirmed.",
        esES = "Hierba escasa nueva. Unos 19 s el 13 de noviembre; Mister Graphed la vendería a 20 g. Su ID no está confirmado." },
    { name = "Malignant Root", tag = "avoid", price = 19 * S, date = "2026-11-12", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Went from 3-5g on 6 November to about 19s on 12 November. Each character needs only one, so everything else ends up on the Auction House.",
        esES = "Pasó de 3-5 g el 6 de noviembre a unos 19 s el 12. Cada personaje solo necesita uno, así que el resto acaba en la casa de subastas." },

    -- Things that crashed
    { id = 4371, tag = "avoid", price = 4 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Fell from about 40s to about 4s, with some 900 listed. The guide says to leave it until the price recovers.",
        esES = "Cayó de unos 40 s a unos 4 s, con unas 900 a la venta. La guía dice que lo dejes hasta que el precio se recupere." },
    { id = 5500, tag = "avoid", price = 8 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Fell from about 1g on 9 November to about 8s on 13 November with over 1,300 listed. Worth farming for your own Leatherworking, not for resale.",
        esES = "Cayó de 1 g el 9 de noviembre a unos 8 s el 13, con más de 1.300 a la venta. Vale la pena para tu propia Peletería, no para revender." },
    { id = 4611, tag = "watch", price = 15 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "About 40s on 9 November and 15s on 13 November, against 50 copper at a vendor. The Pearl Diving quest keeps some demand.",
        esES = "Unos 40 s el 9 de noviembre y 15 s el 13, frente a 50 cobres en el vendedor. La misión Pearl Diving mantiene algo de demanda." },
    { id = 3829, tag = "avoid", price = 19 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Was profitable on 12 November, but on 13 November it sold for about 19s while its herbs cost about 38s. Check the margin before making it.",
        esES = "Daba beneficio el 12 de noviembre, pero el 13 se vendía a unos 19 s cuando sus hierbas costaban unos 38 s. Mira el margen antes de fabricarlo." },

    -- Starter materials, checked against AH Ledger's 16-market scans of 7 and 12 November
    { id = 2589, tag = "sell", price = 30, date = "2026-11-12", src = "timesaver", level = "multi",
        check = { enUS = "Scan data: 30c on 7 November and 30c on 12 November, with about 200,000 listed both days. That fits 'plenty of supply, cannot be cornered' (WarcraftMaps, ConquestCapped).",
            esES = "Datos de escaneo: 30 cobres el 7 de noviembre y 30 el 12, con unas 200.000 a la venta los dos días. Encaja con 'mucha oferta, no se puede acaparar' (WarcraftMaps, ConquestCapped)." },
        enUS = "Flat at about 30 copper in the first two weeks with some 200,000 listed. It cannot be cornered: someone always posts more. A Textiles crate takes 40.",
        esES = "Estable en unos 30 cobres las dos primeras semanas, con unas 200.000 a la venta. No se puede acaparar: siempre hay alguien que pone más. Una caja de tejidos pide 40." },
    { id = 2770, tag = "watch", price = 110, date = "2026-11-12", src = "timesaver", level = "contradicted",
        check = { enUS = "ConquestCapped advised selling ore rather than bars because bars sold for less. The scan data says otherwise on 12 November: in the US the bar was 1s 56c against 1s 10c for the ore; in the EU they were about equal.",
            esES = "ConquestCapped aconsejaba vender mineral y no barras porque la barra valía menos. Los datos de escaneo dicen lo contrario el 12 de noviembre: en EE. UU. la barra estaba a 1 s 56 c y el mineral a 1 s 10 c; en la UE estaban más o menos igual." },
        enUS = "Rose from 86c on 7 November to about 1s 10c on 12 November (+41%) instead of flooding. Compare ore and bar prices before smelting: which one sells for more has changed. An Ore crate takes 20.",
        esES = "Subió de 86 cobres el 7 de noviembre a 1 s 10 c el 12 (+41%) en vez de hundirse. Compara el precio del mineral y el de la barra antes de fundir: cuál se vende más caro ha cambiado. Una caja de mineral pide 20." },
    { id = 2840, tag = "watch", price = 156, date = "2026-11-12", src = "timesaver", level = "contradicted",
        check = { enUS = "ConquestCapped said bars often sold below the ore. The 12 November scan data shows the bar above the ore in the US (1s 56c vs 1s 10c) and about equal in the EU (1s 18c vs 1s 12c).",
            esES = "ConquestCapped decía que la barra se vendía a menudo por debajo del mineral. Los datos del 12 de noviembre la ponen por encima en EE. UU. (1 s 56 c frente a 1 s 10 c) y casi igual en la UE (1 s 18 c frente a 1 s 12 c)." },
        enUS = "Rose from 69c on 7 November to about 1s 56c on 12 November (+93%). Smelting to sell may pay again: compare with Copper Ore first.",
        esES = "Subió de 69 cobres el 7 de noviembre a 1 s 56 c el 12 (+93%). Fundir para vender puede volver a compensar: compáralo antes con el mineral de cobre." },
    { id = 2447, tag = "watch", price = 52, date = "2026-11-12", src = "timesaver", level = "contradicted",
        check = { enUS = "Guides said to sell starter herbs early because they flood. The scan data shows Peacebloom rising from 32c to 52c (+80%) between 7 and 12 November, with Earthroot +73%.",
            esES = "Las guías decían que vendieras pronto las hierbas iniciales porque inundan el mercado. Los datos muestran que el Peacebloom subió de 32 a 52 cobres (+80%) entre el 7 y el 12 de noviembre, y el Earthroot un 73%." },
        enUS = "Rose from about 32 copper on 7 November to 52 copper on 12 November instead of falling, like other starter herbs.",
        esES = "Subió de unos 32 cobres el 7 de noviembre a 52 el 12 en vez de bajar, como otras hierbas iniciales." },
    { id = 2318, tag = "watch", price = 54, date = "2026-11-12", src = "timesaver", level = "multi",
        check = { enUS = "Scan data: 38c on 7 November, 54c (US) and 34c (EU) on 12 November, with listings down from 138,000 to 115,000. ConquestCapped also says it is worth keeping.",
            esES = "Datos de escaneo: 38 cobres el 7 de noviembre, 54 (EE. UU.) y 34 (UE) el 12, con las unidades a la venta bajando de 138.000 a 115.000. ConquestCapped también dice que vale la pena guardarlo." },
        enUS = "Rising slightly in the second week while fewer are listed. A Textiles crate takes 20, so sell it in stacks of 20.",
        esES = "Sube un poco en la segunda semana y hay menos a la venta. Una caja de tejidos pide 20, así que véndelo en montones de 20." },
    { id = 2319, tag = "demand", price = 114, date = "2026-11-12", src = "timesaver", level = "multi",
        check = { enUS = "Two independent price sources agree it is falling: 1s 50c on 7 November and 1s 14c on 12 November (scan data), about 80c on 13 November (ConquestCapped). The Tanning Rack cost is from one guide.",
            esES = "Dos fuentes de precio independientes coinciden en que baja: 1 s 50 c el 7 de noviembre y 1 s 14 c el 12 (datos de escaneo), unos 80 cobres el 13 (ConquestCapped). Lo del Tanning Rack es de una sola guía." },
        enUS = "Each Tanning Rack (a 15-minute campsite station) takes 5, and a Journeyman Textiles crate takes 20. Even so the price has been falling as more is skinned.",
        esES = "Cada Tanning Rack (estación de campamento de 15 minutos) pide 5, y una caja de tejidos de oficial pide 20. Aun así, el precio baja a medida que se despelleja más." },
    { id = 4305, tag = "demand", price = 907, date = "2026-11-12", src = "foreverguides", level = "single",
        check = { enUS = "The Spinning Wheel cost is from one guide. Scan data shows the price falling from 14s 50c to 9s 7c between 7 and 12 November.",
            esES = "Lo de la Spinning Wheel es de una sola guía. Los datos de escaneo muestran el precio bajando de 14 s 50 c a 9 s 7 c entre el 7 y el 12 de noviembre." },
        enUS = "Each Spinning Wheel (a 15-minute campsite station) takes 5, which gives it demand beyond Tailoring.",
        esES = "Cada Spinning Wheel (estación de campamento de 15 minutos) pide 5, lo que le da demanda más allá de la Sastrería." },
    { id = 10940, tag = "hold", price = 108, date = "2026-11-12", src = "timesaver", level = "multi",
        check = { enUS = "An earlier note said to sell it to a vendor. That was wrong: it has no vendor price, and scan data puts it at about 1s on the Auction House. The deposit change is from Blizzard.",
            esES = "Una nota anterior decía que lo vendieras al vendedor. Era un error: no tiene precio de venta al vendedor, y los datos de escaneo lo ponen a 1 s en la casa de subastas. El cambio del depósito es de Blizzard." },
        enUS = "Sells for about 1s, the same as the minimum deposit until the 17 November maintenance. Listing it should pay once the deposit drops to 1 copper.",
        esES = "Se vende a 1 s, lo mismo que el depósito mínimo hasta el mantenimiento del 17 de noviembre. Ponerlo a la venta debería compensar cuando el depósito baje a 1 cobre." },

    -- Crafts
    { id = 3853, tag = "demand", price = 188 * S, date = "2026-11-13", src = "conquest", level = "single", check = ONE_GUIDE,
        enUS = "Sold for about 1g 88s on 13 November against about 1g 55s in materials (Blacksmithing 180).",
        esES = "Se vendía a 1 g 88 s el 13 de noviembre con unos 1 g 55 s en materiales (Herrería 180)." },
    { id = 4238, tag = "sell", date = "2026-11-12", src = "warcraftmaps", level = "multi",
        check = { enUS = "Fits the scan data: bags fell in the second week (Mageweave Bag -58%, Small Silk Pack -59%, Red Linen Bag -7%), so the early sales were the best ones.",
            esES = "Encaja con los datos de escaneo: las bolsas bajaron en la segunda semana (Mageweave Bag -58%, Small Silk Pack -59%, Red Linen Bag -7%), así que las primeras ventas fueron las mejores." },
        enUS = "Bags sell best at launch because everyone needs them, and their prices were already falling in the second week. Sell to players, not to vendors.",
        esES = "Las bolsas se venden mejor en el lanzamiento porque todo el mundo las necesita, y en la segunda semana ya estaban bajando. Véndelas a jugadores, no al vendedor." },
    { id = 5762, tag = "sell", date = "2026-11-12", src = "conquest", level = "multi",
        check = { enUS = "Scan data shows it 7% down in the second week, like other bags.", esES = "Los datos de escaneo la muestran un 7% más barata en la segunda semana, como otras bolsas." },
        enUS = "The recipe is available around level 10, and bags sell best at launch. Sell to players, not to vendors.",
        esES = "La receta está disponible hacia el nivel 10 y las bolsas se venden mejor en el lanzamiento. Véndelas a jugadores, no al vendedor." },
    { id = 12359, tag = "hold", date = "2026-11", src = "conquest", level = "single",
        check = { enUS = "One guide names it, without numbers. In 2019 Classic, Thorium was used for Arcanite all through the game.", esES = "Lo nombra una sola guía, sin cifras. En el Classic de 2019 el Thorium se usó para el Arcanite durante todo el juego." },
        enUS = "Guides name it, with Heavy Thorium, as feeding endgame crafts.",
        esES = "Las guías lo señalan, junto con el Heavy Thorium, como base de las fabricaciones de nivel máximo." },
}

-- General advice and dates that apply to many items
Community.EVENTS = {
    { date = "2026-11-17", src = "blizzard", level = "official",
        check = { enUS = "Kaivax (Blizzard) in the hotfix thread, 12 November. EU realms get it on 18 November.", esES = "Kaivax (Blizzard) en el hilo de hotfixes, 12 de noviembre. Los reinos de la UE lo reciben el 18 de noviembre." },
        enUS = "Weekly maintenance: the minimum Auction House deposit goes from 1 silver to 1 copper. Expect many more cheap materials to be listed. Guides advise holding low-level cloth, ore and leather until then.",
        esES = "Mantenimiento semanal: el depósito mínimo de la casa de subastas pasa de 1 plata a 1 cobre. Se pondrán a la venta muchos más materiales baratos. Las guías aconsejan guardar tela, mineral y cuero de nivel bajo hasta entonces." },
    { date = "2026-12-09", src = "blizzard", level = "official",
        check = { enUS = "Blizzard's roadmap: Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40) open on 9 December. That consumables sell before raid nights is guides' advice and the usual pattern in every Classic.",
            esES = "Hoja de ruta de Blizzard: Barrow Deeps (10), Hyjal Summit (20) y Onyxia's Lair (40) abren el 9 de diciembre. Que los consumibles se vendan antes de los días de banda es consejo de las guías y lo de siempre en todas las versiones de Classic." },
        enUS = "First raids open. Guides expect flasks, potions and enchants to sell well before the first reset and suggest stocking them in November.",
        esES = "Abren las primeras bandas. Las guías esperan que frascos, pociones y encantamientos se vendan bien antes del primer reinicio, y recomiendan acumularlos en noviembre." },
}

Community.TIPS = {
    { src = "blizzard", level = "official",
        check = { enUS = "Blizzard's Legacy announcement: one point for reaching 150, 225 and 300 in each non-gathering primary profession, once per account.",
            esES = "Anuncio de Legacy de Blizzard: un punto por llegar a 150, 225 y 300 en cada profesión principal que no sea de recolección, una vez por cuenta." },
        enUS = "Materials sell just before skill 150, 225 and 300 in Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking and Tailoring, because each of those levels pays a Legacy Point.",
        esES = "Los materiales se venden justo antes de las habilidades 150, 225 y 300 de Alquimia, Herrería, Encantamiento, Ingeniería, Peletería y Sastrería, porque cada uno de esos niveles da un Legacy Point." },
    { src = "timesaver", level = "multi",
        check = { enUS = "Scan data, 7 to 12 November: Runecloth -72%, Goldthorn -73%, Mithril Bar -54%, Iron Ore -53%, with listings multiplying, while starter materials held or rose. Players on the 2019 forums described the same: prices unsettled for weeks, then falling as more players arrived.",
            esES = "Datos de escaneo del 7 al 12 de noviembre: Runecloth -72%, Goldthorn -73%, Mithril Bar -54%, Iron Ore -53%, con muchas más unidades a la venta, mientras los materiales iniciales se mantenían o subían. En los foros de 2019 los jugadores contaban lo mismo: precios revueltos durante semanas y bajando a medida que llegaba más gente." },
        enUS = "On a fresh economy, a material is dearest while few players have reached its level and falls when the levelling wave gets there. Sell mid-level materials as soon as you gather them; don't stock them hoping they rise.",
        esES = "En una economía nueva, un material está más caro mientras poca gente ha llegado a su nivel, y baja cuando llega la ola de jugadores. Vende los materiales de nivel medio en cuanto los recojas; no los acumules esperando que suban." },
    { src = "warcraftmaps", level = "single",
        enUS = "Do not flip food and water (a vendor caps the price), bind-on-pickup items, or rare gear with only one buyer.",
        esES = "No hagas flips de comida y agua (el vendedor limita el precio), de objetos que se ligan al recogerlos ni de equipo raro con un solo comprador." },
    { src = "foreverguides", level = "single",
        enUS = "A Waylaid Crate takes one full stack of one material, so list in exactly that size: 40 Linen or 20 Light Leather, 20 Wool, 40 Silk or 20 Medium Leather, 20 Copper or Tin Ore, 10 Silver or 20 Iron Ore.",
        esES = "Una Waylaid Crate pide un montón entero de un material, así que vende justo ese tamaño: 40 de lino o 20 de cuero ligero; 20 de lana, 40 de seda o 20 de cuero medio; 20 de mineral de cobre o estaño; 10 de plata o 20 de hierro." },
    { src = "spreeder", level = "single",
        enUS = "Weekly rhythm: buy materials early in the week, craft midweek, list consumables before raid nights, and hold what did not sell instead of dumping it.",
        esES = "Ritmo semanal: compra materiales a principios de semana, fabrica a mitad, pon consumibles a la venta antes de los días de banda y guarda lo que no se venda en vez de malvenderlo." },
    { src = "conquest", level = "multi",
        check = { enUS = "Matches how Blizzard describes commodities: the buyer picks a quantity and the house fills it from the cheapest units.",
            esES = "Coincide con cómo describe Blizzard los materiales: el comprador elige una cantidad y la casa la llena con las unidades más baratas." },
        enUS = "Buying small stacks to resell as big ones does not work: the Auction House sells commodities by quantity from the cheapest units first.",
        esES = "Comprar montones pequeños para revenderlos como grandes no funciona: la casa de subastas vende los materiales por cantidad, empezando por las unidades más baratas." },
}

-- Lookup
------------------------------------------------------------------------
local byItem = {}

-- teach the item index the Forever-only items, so search and the flip finder see them
do
    local index = ns.ItemIndex
    if index then
        local known = {}
        for _, id in ipairs(index.ids) do known[id] = true end
        for _, item in ipairs(FOREVER_ITEMS) do
            if not known[item.id] then
                index.ids[#index.ids + 1] = item.id
                index.names[#index.names + 1] = item.name
                index.quality = index.quality .. tostring(item.quality or 1)
            end
        end
    end
    for _, entry in ipairs(Community.ENTRIES) do
        if entry.id then
            byItem[entry.id] = byItem[entry.id] or {}
            local list = byItem[entry.id]
            list[#list + 1] = entry
        end
    end
end

local function Lang()
    return (ns.ActiveLanguage and ns.ActiveLanguage() == "esES") and "esES" or "enUS"
end

function Community.Text(entry)
    return entry[Lang()] or entry.enUS
end

function Community.Source(entry)
    local source = SOURCES[entry.src]
    return source and source.name or entry.src or "?"
end

--- Notes for an item, or nil.
function Community.For(itemID)
    return itemID and byItem[itemID] or nil
end

--- The lowest fixed vendor price that caps an item, or nil.
function Community.Cap(itemID)
    local cap
    for _, entry in ipairs(byItem[itemID] or {}) do
        if entry.cap and (not cap or entry.cap < cap) then cap = entry.cap end
    end
    return cap
end

--- True when a note says to stay away from the item.
function Community.Avoid(itemID)
    for _, entry in ipairs(byItem[itemID] or {}) do
        if entry.tag == "avoid" then return true end
    end
    return false
end

local function ParseDate(text)
    local y, m, d = (text or ""):match("^(%d+)-(%d+)-?(%d*)")
    if not y then return nil end
    return time({ year = tonumber(y), month = tonumber(m), day = tonumber(d ~= "" and d or 15), hour = 12 })
end
Community.ParseDate = ParseDate

--- "13 Nov" / "13 nov", or "Nov 2026" when the day is not known.
function Community.FormatDate(text)
    local y, m, d = (text or ""):match("^(%d+)-(%d+)-?(%d*)")
    if not y then return text or "" end
    local months = Lang() == "esES"
        and { "ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic" }
        or { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
    local month = months[tonumber(m)] or m
    if d == "" then return month .. " " .. y end
    return tonumber(d) .. " " .. month
end

--- Days from now until a "YYYY-MM-DD" date (negative when past).
function Community.DaysUntil(text)
    local when = ParseDate(text)
    if not when then return nil end
    return math.floor((when - time()) / 86400 + 0.5)
end

--- Upcoming events, soonest first (and those from the last 2 days).
function Community.Upcoming()
    local list = {}
    for _, event in ipairs(Community.EVENTS) do
        local days = Community.DaysUntil(event.date)
        if days and days >= -2 then list[#list + 1] = { event = event, days = days } end
    end
    table.sort(list, function(a, b) return a.days < b.days end)
    return list
end

function Community.CheckText(entry)
    return entry.check and (entry.check[Lang()] or entry.check.enUS) or nil
end

--- Does today's TSM data agree with the note? Returns "agrees" | "disagrees" | "trend" | nil, and a sentence.
-- stats: minBuyout, market (14 days), historical (60 days).
function Community.PriceCheck(entry, stats)
    local L = ns.L
    if not entry.id or not stats then return nil end
    local cheapest, market, historical = stats.minBuyout, stats.market, stats.historical
    if entry.tag == "cap" and entry.cap then
        if not cheapest then return nil end
        if cheapest > entry.cap then
            return "disagrees", format(L.COMM_CHECK_CAP_OVER, ns.Money(cheapest), ns.Money(entry.cap))
        end
        return "agrees", format(L.COMM_CHECK_CAP_OK, ns.Money(cheapest), ns.Money(entry.cap))
    end
    if not market or not historical or historical <= 0 then return nil end
    local change = market / historical - 1
    local trend = format(L.COMM_CHECK_TREND, ns.Money(market), ns.Money(historical),
        floor(change * 100 + (change >= 0 and 0.5 or -0.5)))
    if entry.tag == "sell" or entry.tag == "avoid" then
        -- the note expects it to stay low or fall
        if change <= 0.05 then return "agrees", trend .. " " .. L.COMM_CHECK_AGREES end
        if change >= 0.25 then return "disagrees", trend .. " " .. L.COMM_CHECK_DISAGREES end
    elseif entry.tag == "hold" then
        -- the note expects it to keep or gain value
        if change >= -0.05 then return "agrees", trend .. " " .. L.COMM_CHECK_AGREES end
        if change <= -0.25 then return "disagrees", trend .. " " .. L.COMM_CHECK_DISAGREES end
    end
    return "trend", trend
end
