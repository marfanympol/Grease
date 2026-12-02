-- Addon de la grasa - static game data (WoW Forever 1.60.1, checked 19 November 2026)
local ADDON, ns = ...

------------------------------------------------------------------------
-- Waylaid Crates
-- tier: 1 Apprentice, 2 Journeyman, 3 Expert, 4 Artisan
-- quality: 1 common, 2 uncommon (uncommon crates pay double Favor)
-- mats: { itemID, quantity, english name }  - any ONE bundle fills the crate
------------------------------------------------------------------------
ns.Crates = {
    { id = 248682, tier = 1, quality = 1, name = "Waylaid Crate: Apprentice Herbs", mats = {
        { 2447, 20, "Peacebloom" }, { 765, 20, "Silverleaf" }, { 2449, 10, "Earthroot" },
        { 785, 10, "Mageroyal" }, { 2450, 10, "Briarthorn" } } },
    { id = 248683, tier = 1, quality = 1, name = "Waylaid Crate: Apprentice Ore", mats = {
        { 2770, 20, "Copper Ore" }, { 2771, 20, "Tin Ore" } } },
    { id = 248684, tier = 1, quality = 1, name = "Waylaid Crate: Apprentice Textiles", mats = {
        { 2589, 40, "Linen Cloth" }, { 2318, 20, "Light Leather" } } },
    { id = 248685, tier = 1, quality = 1, name = "Waylaid Crate: Apprentice Curiosities", mats = {
        { 10940, 20, "Strange Dust" }, { 10939, 4, "Greater Magic Essence" },
        { 10978, 6, "Small Glimmering Shard" }, { 11084, 2, "Large Glimmering Shard" } } },
    { id = 248702, tier = 1, quality = 2, name = "Waylaid Crate: Apprentice Fabrics", mats = {
        { 4231, 2, "Cured Light Hide" }, { 2996, 20, "Bolt of Linen Cloth" } } },
    { id = 248703, tier = 1, quality = 2, name = "Waylaid Crate: Apprentice Ingots", mats = {
        { 2840, 20, "Copper Bar" }, { 3576, 20, "Tin Bar" }, { 2841, 10, "Bronze Bar" } } },
    { id = 248704, tier = 1, quality = 2, name = "Waylaid Crate: Apprentice Parts", mats = {
        { 4359, 16, "Handful of Copper Bolts" }, { 4361, 16, "Copper Tube" }, { 4363, 4, "Copper Modulator" } } },

    { id = 248686, tier = 2, quality = 1, name = "Waylaid Crate: Journeyman Herbs", mats = {
        { 3820, 10, "Stranglekelp" }, { 2453, 10, "Bruiseweed" }, { 3355, 10, "Wild Steelbloom" },
        { 3369, 10, "Grave Moss" }, { 3356, 10, "Kingsblood" } } },
    { id = 248687, tier = 2, quality = 1, name = "Waylaid Crate: Journeyman Ore", mats = {
        { 2775, 10, "Silver Ore" }, { 2772, 20, "Iron Ore" } } },
    { id = 248688, tier = 2, quality = 1, name = "Waylaid Crate: Journeyman Textiles", mats = {
        { 2592, 20, "Wool Cloth" }, { 4306, 40, "Silk Cloth" }, { 2319, 20, "Medium Leather" } } },
    { id = 248689, tier = 2, quality = 1, name = "Waylaid Crate: Journeyman Curiosities", mats = {
        { 11083, 20, "Soul Dust" }, { 11082, 4, "Greater Astral Essence" },
        { 11138, 6, "Small Glowing Shard" }, { 11139, 2, "Large Glowing Shard" } } },
    { id = 248705, tier = 2, quality = 2, name = "Waylaid Crate: Journeyman Fabrics", mats = {
        { 2997, 6, "Bolt of Woolen Cloth" }, { 4305, 10, "Bolt of Silk Cloth" }, { 4233, 2, "Cured Medium Hide" } } },
    { id = 248706, tier = 2, quality = 2, name = "Waylaid Crate: Journeyman Ingots", mats = {
        { 2842, 10, "Silver Bar" }, { 3575, 20, "Iron Bar" } } },
    { id = 248707, tier = 2, quality = 2, name = "Waylaid Crate: Journeyman Parts", mats = {
        { 4371, 8, "Bronze Tube" }, { 4375, 7, "Whirring Bronze Gizmo" },
        { 4382, 4, "Bronze Framework" }, { 10558, 45, "Gold Power Core" } } },

    { id = 248690, tier = 3, quality = 1, name = "Waylaid Crate: Earthly Expert Herbs", mats = {
        { 3357, 20, "Liferoot" }, { 3818, 10, "Fadeleaf" }, { 3821, 10, "Goldthorn" },
        { 3358, 10, "Khadgar's Whisker" } } },
    { id = 248691, tier = 3, quality = 1, name = "Waylaid Crate: Flowering Expert Herbs", mats = {
        { 3819, 10, "Wintersbite" }, { 4625, 10, "Firebloom" }, { 8831, 20, "Purple Lotus" },
        { 8836, 10, "Arthas' Tears" } } },
    { id = 248692, tier = 3, quality = 1, name = "Waylaid Crate: Expert Ore", mats = {
        { 2776, 10, "Gold Ore" }, { 3858, 20, "Mithril Ore" } } },
    { id = 248693, tier = 3, quality = 1, name = "Waylaid Crate: Expert Textiles", mats = {
        { 4338, 40, "Mageweave Cloth" }, { 4234, 20, "Heavy Leather" } } },
    { id = 248694, tier = 3, quality = 1, name = "Waylaid Crate: Expert Curiosities", mats = {
        { 11137, 20, "Vision Dust" }, { 11135, 4, "Greater Mystic Essence" },
        { 11177, 6, "Small Radiant Shard" }, { 11178, 2, "Large Radiant Shard" } } },
    { id = 248708, tier = 3, quality = 2, name = "Waylaid Crate: Expert Fabrics", mats = {
        { 4339, 8, "Bolt of Mageweave" }, { 4236, 2, "Cured Heavy Hide" } } },
    { id = 248709, tier = 3, quality = 2, name = "Waylaid Crate: Expert Ingots", mats = {
        { 3860, 20, "Mithril Bar" }, { 3859, 15, "Steel Bar" }, { 3577, 10, "Gold Bar" } } },
    { id = 248710, tier = 3, quality = 2, name = "Waylaid Crate: Expert Parts", mats = {
        { 4387, 8, "Iron Strut" }, { 10559, 5, "Mithril Tube" }, { 10560, 12, "Unstable Trigger" },
        { 10561, 5, "Mithril Casing" } } },

    { id = 248695, tier = 4, quality = 1, name = "Waylaid Crate: Earthly Artisan Herbs", mats = {
        { 13464, 10, "Golden Sansam" }, { 8838, 20, "Sungrass" }, { 8839, 10, "Blindweed" },
        { 8845, 10, "Ghost Mushroom" }, { 8846, 10, "Gromsblood" } } },
    { id = 248696, tier = 4, quality = 1, name = "Waylaid Crate: Flowering Artisan Herbs", mats = {
        { 13463, 20, "Dreamfoil" }, { 13465, 20, "Mountain Silversage" }, { 13466, 20, "Plaguebloom" },
        { 13467, 20, "Icecap" } } },
    { id = 248697, tier = 4, quality = 1, name = "Waylaid Crate: Artisan Ore", mats = {
        { 7911, 10, "Truesilver Ore" }, { 10620, 20, "Thorium Ore" }, { 11370, 20, "Dark Iron Ore" } } },
    { id = 248698, tier = 4, quality = 1, name = "Waylaid Crate: Artisan Textiles", mats = {
        { 14047, 40, "Runecloth" }, { 4304, 20, "Thick Leather" }, { 8170, 20, "Rugged Leather" } } },
    { id = 248699, tier = 4, quality = 1, name = "Waylaid Crate: Artisan Curiosities", mats = {
        { 11176, 20, "Dream Dust" }, { 11175, 4, "Greater Nether Essence" },
        { 14343, 6, "Small Brilliant Shard" }, { 14344, 2, "Large Brilliant Shard" } } },
    { id = 248711, tier = 4, quality = 2, name = "Waylaid Crate: Artisan Fabrics", mats = {
        { 14048, 8, "Bolt of Runecloth" }, { 8172, 2, "Cured Thick Hide" } } },
    { id = 248712, tier = 4, quality = 2, name = "Waylaid Crate: Artisan Ingots", mats = {
        { 11371, 2, "Dark Iron Bar" }, { 6037, 10, "Truesilver Bar" }, { 12359, 20, "Thorium Bar" } } },
    { id = 248713, tier = 4, quality = 2, name = "Waylaid Crate: Artisan Parts", mats = {
        { 15994, 5, "Thorium Widget" }, { 18631, 5, "Truesilver Transformer" }, { 16000, 2, "Thorium Tube" } } },
}

-- Merchant's Favor for a gathered-goods (common) crate of each tier; crafted-goods
-- (uncommon) crates pay double. Apprentice to Expert are confirmed by player reports
-- (5/10/15 and 10/20/30). Nobody has reported the Artisan reward yet: every guide
-- expects 20 / 40, so it is used as an estimate and shown as unconfirmed.
ns.CrateFavor = { 5, 10, 15 }
ns.CrateFavorExpected = { [4] = 20 }

-- Where crates are handed in (and where receipts are bought). Three guides agree on both.
ns.Hubs = {
    Alliance = { zone = "redridge", x = 9.7, y = 70.9, npc = "Marcy Baker", name = "Three Corners" },
    Horde = { zone = "barrens", x = 50.0, y = 29.2, npc = "Dokimi", name = "Crossroads" },
}

------------------------------------------------------------------------
-- Craftsman's Writs
-- The 150 named orders have consecutive item IDs starting at 264011.
-- Each entry: { itemID to deliver, english name [, quantity] }
-- Order inside a tier: Alchemy, Blacksmithing, Engineering, Leatherworking, Tailoring.
------------------------------------------------------------------------
local FIRST_WRIT_ID = 264011
local QUEST_OFFSET = 169800 -- questID = writ itemID - 169800
local QUEST_OVERRIDE = { [264011] = 94004 }

local writItems = {
    -- Journeyman (264011 - 264055), 75 reputation
    { 3391, "Elixir of Ogre's Strength" }, { 3383, "Elixir of Wisdom" }, { 3385, "Lesser Mana Potion" },
    { 6048, "Shadow Protection Potion" }, { 5634, "Free Action Potion" }, { 3390, "Elixir of Lesser Agility" },
    { 3388, "Lesser Troll's Blood Elixir" }, { 8951, "Elixir of Defense" }, { 5996, "Draught of Water Breathing" },
    { 5540, "Pearl-Handled Dagger" }, { 11128, "Golden Rod" }, { 5541, "Iridescent Hammer" },
    { 15869, "Silver Skeleton Key" }, { 3491, "Heavy Bronze Mace" }, { 2865, "Rough Bronze Leggings" },
    { 3485, "Green Iron Gauntlets" }, { 3848, "Big Bronze Knife" }, { 3484, "Green Iron Boots" },
    { 5507, "Ornate Spyglass" }, { 4384, "Explosive Sheep" }, { 4383, "Moonsight Rifle" },
    { 4381, "Minor Recombobulator" }, { 6712, "Practice Lock" }, { 4373, "Shadow Goggles" },
    { 7506, "Gnomish Universal Remote" }, { 4380, "Big Bronze Bomb" }, { 8069, "Crafted Solid Shot", 200 },
    { 18662, "Heavy Leather Ball" }, { 5958, "Fine Leather Pants" }, { 7349, "Herbalist's Gloves" },
    { 2317, "Dark Leather Tunic" }, { 7358, "Pilferer's Gloves" }, { 7371, "Heavy Quiver" },
    { 4252, "Dark Leather Shoulders" }, { 4254, "Barbaric Gloves" }, { 7284, "Red Whelp Gloves" },
    { 5766, "Lesser Wizard's Robe" }, { 6263, "Blue Overalls" }, { 7048, "Azure Silk Hood" },
    { 4245, "Small Silk Pack" }, { 4317, "Phoenix Pants" }, { 4313, "Red Woolen Boots" },
    { 10048, "Colorful Kilt" }, { 6264, "Greater Adept's Robe" }, { 4321, "Spider Silk Slippers" },

    -- Expert (264056 - 264115), 125 reputation
    { 6050, "Frost Protection Potion" }, { 3823, "Lesser Invisibility Potion" }, { 4623, "Lesser Stoneshield Potion" },
    { 6052, "Nature Protection Potion" }, { 10592, "Catseye Draught" }, { 5633, "Great Rage Potion" },
    { 3827, "Mana Potion" }, { 6049, "Fire Protection Potion" }, { 3824, "Shadow Oil" },
    { 9061, "Goblin Rocket Fuel" }, { 8949, "Elixir of Agility" }, { 9144, "Wildvine Potion" },
    { 7922, "Steel Plate Helm" }, { 9060, "Inlaid Mithril Cylinder" }, { 6041, "Steel Weapon Chain" },
    { 7928, "Ornate Mithril Shoulders" }, { 7942, "Blue Glittering Axe" }, { 3853, "Moonsteel Broadsword" },
    { 3837, "Golden Scale Coif" }, { 7964, "Solid Sharpening Stone" }, { 7943, "Wicked Mithril Blade" },
    { 11144, "Truesilver Rod" }, { 9366, "Golden Scale Gauntlets" }, { 7941, "Heavy Mithril Axe" },
    { 4396, "Mechanical Dragonling" }, { 4392, "Advanced Target Dummy" }, { 4393, "Craftsman's Monocle" },
    { 4395, "Goblin Land Mine" }, { 10501, "Catseye Ultra Goggles" }, { 10560, "Unstable Trigger" },
    { 4852, "Flash Bomb" }, { 10500, "Fire Goggles" }, { 10514, "Mithril Frag Bomb" },
    { 10498, "Gyromatic Micro-Adjuster" }, { 11590, "Mechanical Repair Kit" }, { 16005, "Dark Iron Bomb" },
    { 8174, "Comfortable Leather Hat" }, { 5965, "Guardian Cloak" }, { 7378, "Dusky Bracers" },
    { 8214, "Wild Leather Helmet" }, { 8210, "Wild Leather Shoulders" }, { 8217, "Quickdraw Quiver" },
    { 7391, "Swift Boots" }, { 8192, "Nightscape Shoulders" }, { 8201, "Big Voodoo Mask" },
    { 8200, "Big Voodoo Robe" }, { 8189, "Turtle Scale Breastplate" }, { 8218, "Thick Leather Ammo Pouch" },
    { 10050, "Mageweave Bag" }, { 10023, "Shadoweave Gloves" }, { 7063, "Crimson Silk Robe" },
    { 10004, "Shadoweave Robe" }, { 22246, "Enchanted Mageweave Pouch" }, { 4329, "Star Belt" },
    { 9998, "Black Mageweave Vest" }, { 10009, "Red Mageweave Pants" }, { 10052, "Orange Martial Shirt" },
    { 10008, "White Bandit Mask" }, { 10042, "Cindercloth Robe" }, { 7061, "Earthen Silk Belt" },

    -- Artisan (264116 - 264160), 200 reputation
    { 9224, "Potion of Demonslaying" }, { 12190, "Dreamless Sleep Potion" }, { 13457, "Greater Fire Protection Potion" },
    { 9233, "Draught of Detect Demon" }, { 9088, "Gift of Arthas" }, { 13513, "Flask of Chromatic Resistance" },
    { 3387, "Limited Invulnerability Potion" }, { 18253, "Major Rejuvenation Potion" }, { 246948, "Distilled Firewater" },
    { 12417, "Radiant Circlet" }, { 12416, "Radiant Belt" }, { 7929, "Orcish War Leggings" },
    { 7969, "Mithril Spurs" }, { 12422, "Imperial Plate Chest" }, { 20549, "Darkrune Gauntlets" },
    { 12775, "Huge Thorium Battleaxe" }, { 15872, "Arcanite Skeleton Key" }, { 7947, "Ebon Shiv" },
    { 16023, "Masterwork Target Dummy" }, { 10504, "Green Lens" }, { 15996, "Lifelike Mechanical Toad" },
    { 18645, "Gnomish Alarm-O-Bot" }, { 18587, "Goblin Jumper Cables XL" }, { 18232, "Field Repair Bot 74A" },
    { 18631, "Truesilver Transformer" }, { 10548, "Sniper Scope" }, { 21277, "Tranquil Mechanical Yeti" },
    { 18258, "Gordok Ogre Suit" }, { 15087, "Wicked Leather Pants" }, { 15053, "Volcanic Breastplate" },
    { 15094, "Runic Leather Headband" }, { 15084, "Wicked Leather Bracers" }, { 15075, "Chimeric Vest" },
    { 15080, "Heavy Scorpid Helm" }, { 15092, "Runic Leather Bracers" }, { 15071, "Frostsaber Boots" },
    { 14130, "Wizardweave Turban" }, { 14046, "Runecloth Bag" }, { 13864, "Runecloth Boots" },
    { 14108, "Felcloth Boots" }, { 10036, "Tuxedo Jacket" }, { 10025, "Shadoweave Mask" },
    { 21340, "Soul Pouch" }, { 14141, "Ghostweave Vest" }, { 22251, "Cenarion Herb Bag" },
}

-- tier index (2 Journeyman, 3 Expert, 4 Artisan) -> first index, count, per-profession block, reputation
local tierLayout = {
    { tier = 2, first = 1, count = 45, block = 9, rep = 75 },
    { tier = 3, first = 46, count = 60, block = 12, rep = 125 },
    { tier = 4, first = 106, count = 45, block = 9, rep = 200 },
}

------------------------------------------------------------------------
-- Zones. areaID gives a localised name on any client language; mapID is the
-- Classic uiMapID and is verified by name at runtime before it is trusted.
------------------------------------------------------------------------
ns.Zones = {
    stonetalon = { name = "Stonetalon Mountains", areaID = 406, mapID = 1442 },
    wetlands = { name = "Wetlands", areaID = 11, mapID = 1437 },
    duskwood = { name = "Duskwood", areaID = 10, mapID = 1431 },
    needles = { name = "Thousand Needles", areaID = 400, mapID = 1441 },
    arathi = { name = "Arathi Highlands", areaID = 45, mapID = 1417 },
    ashenvale = { name = "Ashenvale", areaID = 331, mapID = 1440 },
    stranglethorn = { name = "Stranglethorn Vale", areaID = 33, mapID = 1434 },
    alterac = { name = "Alterac Mountains", areaID = 36, mapID = 1416 },
    hillsbrad = { name = "Hillsbrad Foothills", areaID = 267, mapID = 1424 },
    dustwallow = { name = "Dustwallow Marsh", areaID = 15, mapID = 1445 },
    badlands = { name = "Badlands", areaID = 3, mapID = 1418 },
    desolace = { name = "Desolace", areaID = 405, mapID = 1443 },
    moonglade = { name = "Moonglade", areaID = 493, mapID = 1450 },
    riverglades = { name = "Riverglades" },
    swamp = { name = "Swamp of Sorrows", areaID = 8, mapID = 1435 },
    tanaris = { name = "Tanaris", areaID = 440, mapID = 1446 },
    felwood = { name = "Felwood", areaID = 361, mapID = 1448 },
    searing = { name = "Searing Gorge", areaID = 51, mapID = 1427 },
    feralas = { name = "Feralas", areaID = 357, mapID = 1444 },
    hinterlands = { name = "The Hinterlands", areaID = 47, mapID = 1425 },
    ungoro = { name = "Un'Goro Crater", areaID = 490, mapID = 1449 },
    blasted = { name = "Blasted Lands", areaID = 4, mapID = 1419 },
    deadwind = { name = "Deadwind Pass", areaID = 41, mapID = 1430 },
    epl = { name = "Eastern Plaguelands", areaID = 139, mapID = 1423 },
    wpl = { name = "Western Plaguelands", areaID = 28, mapID = 1422 },
    silithus = { name = "Silithus", areaID = 1377, mapID = 1451 },
    azshara = { name = "Azshara", areaID = 16, mapID = 1447 },
    burning = { name = "Burning Steppes", areaID = 46, mapID = 1428 },
    redridge = { name = "Redridge Mountains", areaID = 44, mapID = 1433 },
    -- zones that only matter as ports
    barrens = { name = "The Barrens", areaID = 17, mapID = 1413 },
    darkshore = { name = "Darkshore", areaID = 148, mapID = 1439 },
    durotar = { name = "Durotar", areaID = 14, mapID = 1411 },
    tirisfal = { name = "Tirisfal Glades", areaID = 85, mapID = 1420 },
    stormwind = { name = "Stormwind City", areaID = 1519, mapID = 1453 },
}

------------------------------------------------------------------------
-- Boats and zeppelins
-- Port positions are zone coordinates (0-100) of the dock or tower, good to a
-- few dozen yards; "approx" marks ports whose exact dock is not documented yet.
------------------------------------------------------------------------
ns.Ports = {
    ratchet = { zone = "barrens", x = 63.7, y = 38.6, name = "Ratchet" },
    bootybay = { zone = "stranglethorn", x = 25.9, y = 73.1, name = "Booty Bay" },
    steamwheedle = { zone = "tanaris", x = 68.6, y = 23.0, name = "Steamwheedle Port" },
    powderfuse = { zone = "riverglades", x = 80.6, y = 54.6, name = "Powderfuse Port" },
    stormwind = { zone = "stormwind", x = 30.0, y = 55.0, name = "Stormwind Harbor", approx = true },
    auberdine = { zone = "darkshore", x = 32.4, y = 43.8, name = "Auberdine" },
    menethil = { zone = "wetlands", x = 4.8, y = 60.0, name = "Menethil Harbor" },
    theramore = { zone = "dustwallow", x = 71.6, y = 56.4, name = "Theramore" },
    southshore = { zone = "hillsbrad", x = 50.8, y = 60.5, name = "Southshore", approx = true },
    orgrimmar = { zone = "durotar", x = 50.8, y = 13.6, name = "Orgrimmar" },
    undercity = { zone = "tirisfal", x = 60.8, y = 58.8, name = "Undercity" },
    gromgol = { zone = "stranglethorn", x = 31.5, y = 29.6, name = "Grom'gol" },
}

-- faction: who may board. oneWay: the ship only sails from -> to.
ns.Transports = {
    { from = "ratchet", to = "bootybay", kind = "boat", faction = "Neutral" },
    { from = "steamwheedle", to = "powderfuse", kind = "boat", faction = "Neutral" },
    { from = "stormwind", to = "auberdine", kind = "boat", faction = "Alliance" },
    { from = "menethil", to = "theramore", kind = "boat", faction = "Alliance" },
    -- the three-port loop sails one way: Menethil -> Southshore -> Auberdine -> Menethil
    { from = "menethil", to = "southshore", kind = "boat", faction = "Alliance", oneWay = true },
    { from = "southshore", to = "auberdine", kind = "boat", faction = "Alliance", oneWay = true },
    { from = "auberdine", to = "menethil", kind = "boat", faction = "Alliance", oneWay = true },
    { from = "orgrimmar", to = "undercity", kind = "zeppelin", faction = "Horde" },
    { from = "orgrimmar", to = "gromgol", kind = "zeppelin", faction = "Horde" },
    { from = "undercity", to = "gromgol", kind = "zeppelin", faction = "Horde" },
}

-- Customers. x / y are zone coordinates (0-100); missing ones are learned in game.
local customers = {
    ziz = { zone = "stonetalon", npc = "Ziz Fizziks", x = 59.0, y = 62.4 },
    kixxle = { zone = "wetlands", npc = "Kixxle", x = 50.2, y = 37.8 },
    kzixx = { zone = "duskwood", npc = "Kzixx", x = 81.8, y = 19.8 },
    trunk = { zone = "duskwood", npc = "Battered Trunk" },
    rizzle = { zone = "needles", npc = "Rizzle Brassbolts" },
    plucky = { zone = "needles", npc = "\"Plucky\" Johnson", x = 79.6, y = 75.6 },
    razzeric = { zone = "needles", npc = "Razzeric" },
    pitboss = { zone = "needles", npc = "Goblin Pit Boss" },
    tirth = { zone = "needles", npc = "Magus Tirth" },
    muggol = { zone = "arathi", npc = "Muggol Breezebeard", x = 48.8, y = 55.8 },
    alyce = { zone = "arathi", npc = "Alyce", x = 34.0, y = 23.2 },
    ashalari = { zone = "ashenvale", npc = "Ash'alari", x = 60.2, y = 72.6 },
    peon = { zone = "ashenvale", npc = "Cowardly Peon", x = 78.4, y = 68.8 },
    grembly = { zone = "ashenvale", npc = "Grembly" },
    murache = { zone = "ashenvale", npc = "Murache" },
    shortjohn = { zone = "stranglethorn", npc = "Short John Mithril", x = 29.6, y = 47.4 },
    seawolf = { zone = "stranglethorn", npc = "\"Sea Wolf\" MacKinley" },
    scooty = { zone = "stranglethorn", npc = "Scooty", x = 27.6, y = 77.4 },
    narkk = { zone = "stranglethorn", npc = "Narkk" },
    hekshi = { zone = "stranglethorn", npc = "Hekshi" },
    sneeks = { zone = "alterac", npc = "Alan Sneeks", x = 30.6, y = 61.0 },
    sosmol = { zone = "alterac", npc = "Sos'mol", x = 38.4, y = 61.2 },
    bathrah = { zone = "alterac", npc = "Bath'rah the Windwatcher" },
    gnoll = { zone = "hillsbrad", npc = "Webbed Mudsnout Gnoll", x = 62.2, y = 69.2 },
    gorgrash = { zone = "hillsbrad", npc = "Gorgrash", x = 80.0, y = 48.2 },
    legace = { zone = "hillsbrad", npc = "Kris Legace" },
    mudcrush = { zone = "dustwallow", npc = "Mudcrush Durtfeet" },
    ugbert = { zone = "dustwallow", npc = "Ugbert" },
    ravenous = { zone = "dustwallow", npc = "The Ravenous" },
    lotwil = { zone = "badlands", npc = "Lotwil Veriatus" },
    digger = { zone = "badlands", npc = "Furious Shadowforge Digger" },
    garek = { zone = "badlands", npc = "Garek" },
    pariah = { zone = "desolace", npc = "Centaur Pariah" },
    bibbly = { zone = "desolace", npc = "Bibbly F'utzbuckle" },
    azore = { zone = "desolace", npc = "Azore Aldamort" },
    dendrite = { zone = "moonglade", npc = "Dendrite Starblaze" },
    meliri = { zone = "moonglade", npc = "Meliri" },
    narianna = { zone = "moonglade", npc = "Narianna" },
    spek = { zone = "riverglades", npc = "Spek" },
    mukomonji = { zone = "swamp", npc = "Mukomonji" },
    bullets = { zone = "swamp", npc = "Bullets Bigblast" },
    pestlezugg = { zone = "tanaris", npc = "Alchemist Pestlezugg" },
    luglunket = { zone = "tanaris", npc = "Spigot Operator Luglunket" },
    jhordy = { zone = "tanaris", npc = "Jhordy Lapforge" },
    greta = { zone = "felwood", npc = "Greta Mosshoof" },
    jessir = { zone = "felwood", npc = "Jessir Moonbow" },
    durganon = { zone = "searing", npc = "Durganon" },
    burninate = { zone = "searing", npc = "Master Smith Burninate" },
    raroul = { zone = "feralas", npc = "Scout Raroul" },
    rhapsody = { zone = "hinterlands", npc = "Rhapsody Shindigger" },
    -- added from ConquestCapped's writ list (15 November)
    willow = { zone = "desolace", npc = "Willow" },
    tabetha = { zone = "dustwallow", npc = "Tabetha" },
    taronn = { zone = "felwood", npc = "Taronn Redfeather" },
    ivy = { zone = "felwood", npc = "Ivy Leafrunner" },
    eridan = { zone = "felwood", npc = "Eridan Bluewind" },
    mylentha = { zone = "moonglade", npc = "Mylentha Riverbend" },
    evonice = { zone = "searing", npc = "Evonice Sootsmoker" },
    lolo = { zone = "searing", npc = "Lookout Captain Lolo Longstriker" },
    yehkinya = { zone = "tanaris", npc = "Yeh'kinya" },
    vizzklick = { zone = "tanaris", npc = "Vizzklick" },
    rigglefuzz = { zone = "badlands", npc = "Rigglefuzz" },
    juo = { zone = "hinterlands", npc = "Juo" },
    atalai = { zone = "hinterlands", npc = "Atal'ai Exile" },
    spark = { zone = "ungoro", npc = "Spark Nilminer" },
    torwa = { zone = "ungoro", npc = "Torwa Pathfinder" },
    nergal = { zone = "ungoro", npc = "Nergal" },
    petra = { zone = "ungoro", npc = "Petra Grossen" },
    kumisha = { zone = "blasted", npc = "Kum'isha the Collector" },
    hastings = { zone = "deadwind", npc = "Hastings" },
    adon = { zone = "epl", npc = "Adon" },
    miranda = { zone = "epl", npc = "Quartermaster Miranda Breechlock" },
    khur = { zone = "silithus", npc = "Khur Hornstriker" },
    ortell = { zone = "silithus", npc = "Hermit Ortell" },
    xylem = { zone = "azshara", npc = "Archmage Xylem" },
    gorzeeki = { zone = "burning", npc = "Gorzeeki Wildeyes" },
    fallen = { zone = "wpl", npc = "Fallen Adventurer" },
}

-- Customers known only by the item they want (resolved by name when the table is built)
local deliveryByItem = {
    -- Expert
    ["Inlaid Mithril Cylinder"] = "bibbly", ["Shadoweave Gloves"] = "willow", ["Crimson Silk Robe"] = "tabetha",
    ["Ornate Mithril Shoulders"] = "taronn", ["Wild Leather Helmet"] = "ivy", ["Shadoweave Robe"] = "eridan",
    ["Quickdraw Quiver"] = "narianna", ["Star Belt"] = "mylentha", ["Flash Bomb"] = "spek",
    ["Black Mageweave Vest"] = "spek", ["Fire Goggles"] = "durganon", ["Nightscape Shoulders"] = "evonice",
    ["Red Mageweave Pants"] = "lolo", ["Big Voodoo Robe"] = "yehkinya", ["White Bandit Mask"] = "vizzklick",
    ["Mageweave Bag"] = "rigglefuzz", ["Orange Martial Shirt"] = "bullets", ["Elixir of Agility"] = "juo",
    ["Turtle Scale Breastplate"] = "juo", ["Cindercloth Robe"] = "atalai", ["Wildvine Potion"] = "spark",
    ["Heavy Mithril Axe"] = "torwa", ["Thick Leather Ammo Pouch"] = "nergal", ["Earthen Silk Belt"] = "petra",
    ["Catseye Draught"] = "raroul", ["Blue Glittering Axe"] = "raroul",
    -- Artisan
    ["Dreamless Sleep Potion"] = "kumisha", ["Radiant Belt"] = "kumisha", ["Runecloth Bag"] = "kumisha",
    ["Draught of Detect Demon"] = "hastings", ["Runic Leather Headband"] = "hastings", ["Tuxedo Jacket"] = "hastings",
    ["Gift of Arthas"] = "adon", ["Wicked Leather Bracers"] = "miranda", ["Truesilver Transformer"] = "khur",
    ["Shadoweave Mask"] = "ortell", ["Potion of Demonslaying"] = "xylem", ["Runecloth Boots"] = "gorzeeki",
    ["Runic Leather Bracers"] = "fallen",
}

-- writ itemID -> customer key
local delivery = {
    [264016] = "ziz", [264025] = "ziz", [264034] = "ziz", [264043] = "ziz", [264052] = "ziz",
    [264019] = "kixxle", [264028] = "kixxle", [264037] = "kixxle", [264046] = "kixxle", [264055] = "kixxle",
    [264014] = "kzixx", [264032] = "kzixx", [264041] = "kzixx", [264050] = "kzixx",
    [264023] = "trunk",
    [264018] = "rizzle", [264027] = "plucky", [264036] = "razzeric", [264045] = "pitboss", [264054] = "tirth",
    [264012] = "muggol", [264021] = "muggol",
    [264030] = "alyce", [264039] = "alyce", [264048] = "alyce",
    [264013] = "ashalari", [264022] = "peon", [264049] = "peon", [264031] = "grembly", [264040] = "murache",
    [264017] = "shortjohn", [264026] = "seawolf", [264035] = "scooty", [264044] = "narkk", [264053] = "hekshi",
    [264020] = "sneeks", [264029] = "sneeks", [264047] = "sneeks", [264038] = "sosmol", [264051] = "bathrah",
    [264015] = "gnoll", [264024] = "gorgrash", [264033] = "gorgrash", [264042] = "legace",

    [264058] = "mudcrush", [264070] = "ugbert", [264082] = "ravenous", [264094] = "ravenous",
    [264056] = "lotwil", [264068] = "digger", [264092] = "garek",
    [264057] = "pariah", [264081] = "bibbly", [264093] = "azore",
    [264061] = "dendrite", [264073] = "meliri", [264085] = "narianna",
    [264062] = "spek", [264074] = "spek", [264098] = "spek",
    [264064] = "mukomonji", [264088] = "bullets", [264100] = "mukomonji",
    [264065] = "pestlezugg", [264077] = "luglunket", [264089] = "jhordy",
    [264059] = "greta", [264083] = "jessir",
    [264063] = "durganon", [264075] = "burninate",
    [264084] = "raroul", [264090] = "rhapsody",
}

------------------------------------------------------------------------
-- Build the writ table
------------------------------------------------------------------------
ns.Writs = {}
ns.WritByID = {}
ns.WritByQuest = {}

for _, layout in ipairs(tierLayout) do
    for offset = 0, layout.count - 1 do
        local index = layout.first + offset
        local entry = writItems[index]
        local writID = FIRST_WRIT_ID + index - 1
        local customer = customers[delivery[writID] or deliveryByItem[entry[2]]]
        local writ = {
            id = writID,
            quest = QUEST_OVERRIDE[writID] or (writID - QUEST_OFFSET),
            item = entry[1],
            itemName = entry[2],
            qty = entry[3] or 1,
            tier = layout.tier,
            prof = math.floor(offset / layout.block) + 1,
            rep = layout.rep,
            zone = customer and customer.zone or nil,
            npc = customer and customer.npc or nil,
            x = customer and customer.x or nil,
            y = customer and customer.y or nil,
        }
        ns.Writs[#ns.Writs + 1] = writ
        ns.WritByID[writID] = writ
        ns.WritByQuest[writ.quest] = writ
    end
end
