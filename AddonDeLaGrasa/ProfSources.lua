-- Addon de la grasa - where recipes come from (generated, do not edit)
-- Sources: timesaver.gg's WoW Forever profession pages (recipe sources, trainers with /way, cooldowns;
-- their data is wow.gg's, CC BY 4.0); pfQuest's database (MIT) for vendor coordinates and factions.
-- Retrieved 4 December 2026.
-- ns.ProfSources[profession] = { [spell ID or "name:lower name"] = entry }
--   entry = { k = kinds ("vendor,drop,..."), i = recipe item, r = recipe item name, v = { NPC IDs },
--             lim = limited stock, p = vendor price text, f = Merchant's Favor, m = more vendors,
--             t = { other source lines }, cd = cooldown in hours, pr = product item }
-- ns.ProfNPC[npcID] = { name, zone, x, y, faction 'A'/'H'/'' }; ns.ProfZone[zone] = English name
-- ns.ProfTrainers[profession] = { { npcID, highest skill it trains to }, ... }
--   a third value marks who gives a rank another way: "book" sells it, "quest" gives it as a quest reward,
--   "teacher" gives it as a quest reward and teaches recipes too
-- Zones, factions and rank NPCs repaired with tools/fix_npcs.pl (Wowhead's WoW Forever pages, 30 December 2026).
local ADDON, ns = ...

ns.ProfSources = {
    ["Alchemy"] = {
        [1250793] = { k = "drop", r = "Recipe: Elixir of Minor Spirit", t = { "Drop: Gnarlpine Gardener (Teldrassil) 0.1%; Kul Tiras Sailor (Durotar) 0.02%" }, pr = 250344 }, -- Elixir of Minor Spirit
        [1250788] = { k = "drop", r = "Recipe: Minor Mageblood Elixir", t = { "Drop: Young Wendigo (Dun Morogh)" }, pr = 250339 }, -- Minor Mageblood Elixir
        [1251741] = { k = "drop", r = "Recipe: Minor Mender's Potion", t = { "Drop: Gnarlpine Mystic (Teldrassil)" }, pr = 250944 }, -- Minor Mender's Potion
        [1251729] = { k = "drop", r = "Recipe: Minor Spellblasting Potion", t = { "Drop: Kobold Geomancer (Elwynn Forest)" }, pr = 250932 }, -- Minor Spellblasting Potion
        [1251735] = { k = "drop", r = "Recipe: Minor Frenzy Potion", t = { "Drop: Windfury Wind Witch (Mulgore) 0.07%; Bloodfeather Harpy (Teldrassil) 0.03%" }, pr = 250938 }, -- Minor Frenzy Potion
        [2329] = { k = "unknown" }, -- Elixir of Minor Strength
        [1250779] = { k = "drop", r = "Recipe: Minor Cleric's Elixir", t = { "Drop: Vile Fin Attacker (Tirisfal Glades) 0.62%; Murloc Forager (Elwynn Forest) 0.03% +1 more" }, pr = 250330 }, -- Minor Cleric's Elixir
        [4508] = { k = "quest", r = "Recipe: Minor Discolored Healing Potion", t = { "Quest: Wild Hearts (Horde)" }, pr = 4596 }, -- Minor Discolored Healing Potion
        [3230] = { k = "world", i = 2553, r = "Recipe: Elixir of Minor Agility", t = { "World drop, mobs level 5–25" }, pr = 2457 }, -- Elixir of Minor Agility
        [2334] = { k = "unknown", i = 3830, r = "Recipe: Elixir of Fortitude" }, -- Elixir of Minor Fortitude
        [6617] = { k = "vendor", i = 5640, r = "Recipe: Rage Potion", v = { 1685, 3335, 1669, 3499 }, lim = true, p = "1 silver", pr = 5631 }, -- Rage Potion
        [2335] = { k = "world", i = 2555, r = "Recipe: Swiftness Potion", t = { "World drop, mobs level 5–25" }, pr = 2459 }, -- Swiftness Potion
        [1250794] = { k = "favor,vendor", r = "Recipe: Elixir of Lesser Spirit", v = { -2, -3 }, f = 45 }, -- Elixir of Lesser Spirit
        [1250789] = { k = "favor,vendor", r = "Recipe: Lesser Mageblood Elixir", v = { -2, -3 }, f = 45 }, -- Lesser Mageblood Elixir
        [1251742] = { k = "drop", r = "Recipe: Lesser Mender's Potion", t = { "Drop: Theramore Preserver (The Barrens) 0.02%; Stormscale Siren (Darkshore) 0.01%" }, pr = 250945 }, -- Lesser Mender's Potion
        [1251730] = { k = "drop", r = "Recipe: Lesser Spellblasting Potion", t = { "Drop: Witchwing Windcaller (The Barrens)" }, pr = 250933 }, -- Lesser Spellblasting Potion
        [1251736] = { k = "drop", r = "Recipe: Lesser Frenzy Potion", t = { "Drop: Raging Rot Hide (Silverpine Forest)" }, pr = 250939 }, -- Lesser Frenzy Potion
        [8240] = { k = "drop", i = 6663, r = "Recipe: Elixir of Giant Growth", t = { "Drop: Captain Gerogg Hammertoe (The Barrens) 1.18%; Silithid Harvester (The Barrens) 0.54% +1 more" }, pr = 6662 }, -- Elixir of Giant Growth
        [1250801] = { k = "favor,vendor", r = "Recipe: Elixir of Lesser Intellect", v = { -2, -3 }, f = 45 }, -- Elixir of Lesser Intellect
        [1250780] = { k = "favor,vendor", r = "Recipe: Lesser Cleric's Elixir", v = { -2, -3 }, f = 45 }, -- Lesser Cleric's Elixir
        [7255] = { k = "vendor", i = 6053, r = "Recipe: Holy Protection Potion", v = { 1685, 3490, 3134 }, lim = true, p = "8 silver", pr = 6051 }, -- Holy Protection Potion
        [3172] = { k = "drop", i = 3393, r = "Recipe: Minor Magic Resistance Potion", t = { "Drop: Hannah Bladeleaf (The Barrens) 0.22%; Grawmug (Loch Modan) 0.18% +1 more" }, pr = 3384 }, -- Minor Magic Resistance Potion
        [1250795] = { k = "drop", r = "Recipe: Elixir of Spirit", t = { "Drop: Bloodfury Harpy (Stonetalon Mountains)" }, pr = 250346 }, -- Elixir of Spirit
        [1250791] = { k = "favor,vendor", r = "Recipe: Lesser Arcane Elixir", v = { -2, -3 }, f = 45 }, -- Lesser Arcane Elixir
        [3174] = { k = "drop", r = "Recipe: Potion of Poison Cleansing", t = { "Drop: Dal Bloodclaw (Ashenvale) 0.14%; Hagg Taurenbane (The Barrens) 0.1% +1 more" } }, -- Potion of Poison Cleansing
        [1251743] = { k = "favor,vendor", r = "Recipe: Mender's Potion", v = { -2, -3 }, f = 45 }, -- Mender's Potion
        [1250802] = { k = "drop", r = "Recipe: Elixir of Intellect", t = { "Drop: Galak Mauler (Thousand Needles)" }, pr = 250354 }, -- Elixir of Intellect
        [1251731] = { k = "favor,vendor", r = "Recipe: Spellblasting Potion", v = { -2, -3 }, f = 45 }, -- Spellblasting Potion
        [7256] = { k = "vendor", i = 6054, r = "Recipe: Shadow Protection Potion", v = { 3956, 2393 }, lim = true, p = "9 silver", pr = 6048 }, -- Shadow Protection Potion
        [1263005] = { k = "drop,vendor", r = "Blueprint: Fermenter", v = { -4 }, p = "15 silver", t = { "Drops in Wailing Caverns, Ruins of Lordaeron" }, pr = 279970 }, -- Fermenter
        [1251737] = { k = "favor,vendor", r = "Recipe: Frenzy Potion", v = { -2, -3 }, f = 45 }, -- Frenzy Potion
        [2333] = { k = "drop", i = 3396, r = "Recipe: Elixir of Lesser Agility", t = { "Drop: Rok'Alim the Pounder (Thousand Needles) 0.12%; Singe (Redridge Mountains) 0.08% +1 more" }, pr = 3390 }, -- Elixir of Lesser Agility
        [1250781] = { k = "drop", r = "Recipe: Cleric's Elixir", t = { "Drop: Xavian Hellcaller (Ashenvale)" }, pr = 250332 }, -- Cleric's Elixir
        [1250783] = { k = "unknown", i = 3830, r = "Recipe: Elixir of Fortitude", pr = 250334 }, -- Elixir of Fortitude
        [1250798] = { k = "unknown", r = "Recipe: Elixir of Strength", pr = 250349 }, -- Elixir of Strength
        [3188] = { k = "drop", r = "Recipe: Elixir of Ogre's Strength", t = { "Drop: Splinter Fist Firemonger (Duskwood) 3.92%; Mudsnout Shaman (Hillsbrad Foothills) 3.88% +1 more" }, pr = 3391 }, -- Elixir of Ogre Strength
        [6624] = { k = "vendor", i = 5642, r = "Recipe: Free Action Potion", v = { 4226, 3348, 5178 }, lim = true, p = "18 silver", pr = 5634 }, -- Free Action Potion
        [1250796] = { k = "favor,vendor", r = "Recipe: Elixir of Greater Spirit", v = { -2, -3 }, f = 120 }, -- Elixir of Greater Spirit
        [3449] = { k = "vendor", i = 6068, r = "Recipe: Shadow Oil", v = { 4878, 2481 }, lim = true, p = "15 silver", pr = 3824 }, -- Shadow Oil
        [7257] = { k = "vendor", i = 6055, r = "Recipe: Fire Protection Potion", v = { 2380, 4083 }, lim = true, p = "15 silver", pr = 6049 }, -- Fire Protection Potion
        [1250790] = { k = "favor,vendor", r = "Recipe: Greater Mageblood Elixir", v = { -2, -3 }, f = 120 }, -- Greater Mageblood Elixir
        [11447] = { k = "unknown" }, -- Draught of Water Walking
        [3450] = { k = "drop", r = "Recipe: Elixir of Lesser Fortitude", t = { "Drop: Whirlwind Shredder (Desolace) 0.08%; Murkgill Oracle (Stranglethorn Vale) 0.06% +1 more" }, pr = 3825 }, -- Elixir of Lesser Fortitude
        [6618] = { k = "vendor", i = 5643, r = "Recipe: Great Rage Potion", v = { 4226, 3335 }, lim = true, p = "20 silver", pr = 5633 }, -- Great Rage Potion
        [1251744] = { k = "unknown", r = "Recipe: Greater Mender's Potion" }, -- Greater Mender's Potion
        [3451] = { k = "drop", r = "Recipe: Troll's Blood Elixir", t = { "Drop: Stromgarde Cavalryman (Arathi Highlands) 0.16%; Prince Galen Trollbane (Arathi Highlands) 0.12% +1 more" }, pr = 3826 }, -- Troll's Blood Elixir
        [1251732] = { k = "vendor", r = "Recipe: Greater Spellblasting Potion", v = { -5 } }, -- Greater Spellblasting Potion
        [1251738] = { k = "vendor", r = "Recipe: Greater Frenzy Potion", v = { -5 } }, -- Greater Frenzy Potion
        [7258] = { k = "vendor", i = 6056, r = "Recipe: Frost Protection Potion", v = { 2812, 2848 }, lim = true, p = "20 silver", pr = 6050 }, -- Frost Protection Potion
        [21923] = { k = "drop", i = 17709, r = "Recipe: Elixir of Frost Power", t = { "Drop: Frenzied Plaguehound (Eastern Plaguelands) 0.02%" } }, -- Elixir of Frost Power
        [7259] = { k = "vendor", i = 6057, r = "Recipe: Nature Protection Potion", v = { 8157, 8158, 2848, 5594 }, lim = true, p = "20 silver", pr = 6052 }, -- Nature Protection Potion
        [1250782] = { k = "favor,vendor", r = "Recipe: Greater Cleric's Elixir", v = { -2, -3 }, f = 120 }, -- Greater Cleric's Elixir
        [1250776] = { k = "unknown", r = "Recipe: Potion of Predatory Senses", pr = 250327 }, -- Potion of Predatory Senses
        [3453] = { k = "drop", i = 3832, r = "Recipe: Elixir of Detect Lesser Invisibility", t = { "Drop: Witherbark Berserker (Arathi Highlands) 0.14%; Silithid Ravager (Thousand Needles) 0.11% +1 more" }, pr = 3828 }, -- Draught of Detect Lesser Invisibility
        [1250784] = { k = "favor,vendor", r = "Recipe: Elixir of Greater Fortitude", v = { -2, -3 }, f = 120 }, -- Elixir of Greater Fortitude
        [3454] = { k = "vendor", i = 14634, r = "Recipe: Frost Oil", v = { 2480 }, lim = true, p = "25 silver", pr = 3829 }, -- Frost Oil
        [11456] = { k = "unknown", i = 10644, r = "Recipe: Goblin Rocket Fuel", pr = 9061 }, -- Goblin Rocket Fuel
        [11453] = { k = "drop", i = 9293, r = "Recipe: Magic Resistance Potion", t = { "Drop: Brutus (Stranglethorn Vale) 0.2%; Anathemus (Badlands) 0.18% +1 more" }, pr = 9036 }, -- Magic Resistance Potion
        [11452] = { k = "unknown" }, -- Restorative Potion
        [4942] = { k = "quest", i = 4624, r = "Recipe: Lesser Stoneshield Potion", t = { "Quest: Liquid Stone" }, pr = 4623 }, -- Lesser Stoneshield Potion
        [11458] = { k = "drop", i = 9294, r = "Recipe: Wildvine Potion", t = { "Drop: Zalas Witherbark (Arathi Highlands) 2%; Mith'rethis the Enchanter (The Hinterlands) 1.24% +1 more" }, pr = 9144 }, -- Wildvine Potion
        [11459] = { k = "vendor", r = "Recipe: Philosopher's Stone", v = { 5594 }, p = "80 silver", pr = 9149 }, -- Philosopher's Stone
        [11479] = { k = "vendor", i = 9304, r = "Recipe: Transmute Iron to Gold", v = { 5594 }, p = "80 silver", pr = 3577 }, -- Gold Bar
        [11480] = { k = "vendor", i = 9305, r = "Recipe: Transmute Mithril to Truesilver", v = { 5594 }, lim = true, p = "80 silver", pr = 6037 }, -- Truesilver Bar
        [1251745] = { k = "unknown", r = "Recipe: Superior Mender's Potion", pr = 250948 }, -- Superior Mender's Potion
        [1251733] = { k = "unknown", r = "Recipe: Superior Spellblasting Potion", pr = 250936 }, -- Superior Spellblasting Potion
        [11464] = { k = "drop", i = 9295, r = "Recipe: Invisibility Potion", t = { "Drop: Lord Sakrasis (Stranglethorn Vale) 0.38%; Magister Hawkhelm (Azshara) 0.36% +1 more" }, pr = 9172 }, -- Invisibility Potion
        [1251739] = { k = "unknown", r = "Recipe: Superior Frenzy Potion", pr = 250942 }, -- Superior Frenzy Potion
        [11468] = { k = "drop", r = "Recipe: Draught of Dream Vision", t = { "Drop: Makrinni Snapclaw (Azshara) 0.03%; Blood Elf Reclaimer (Azshara) 0.02% +1 more" }, pr = 9197 }, -- Draught of Dream Vision
        [11466] = { k = "drop", i = 9296, r = "Recipe: Gift of Arthas", t = { "Drop: Slavering Ghoul (Western Plaguelands) 0.92%; Skeletal Flayer (Western Plaguelands) 0.9%" }, pr = 9088 }, -- Gift of Arthas
        [1251751] = { k = "favor,vendor", r = "Recipe: Dragonfire Potion", v = { -2, -3 }, f = 120 }, -- Dragonfire Potion
        [11472] = { k = "drop", i = 9298, r = "Recipe: Elixir of Giants", t = { "Drop: Wave Strider (Feralas) 0.16%; Hitah'ya the Keeper (Arathi Highlands) 0.1% +1 more" }, pr = 9206 }, -- Elixir of Greater Strength
        [11473] = { k = "vendor", i = 9302, r = "Recipe: Ghost Dye", v = { 8157, 8158 }, lim = true, p = "90 silver", pr = 9210 }, -- Ghost Dye
        [1250778] = { k = "favor,vendor", r = "Recipe: Elixir of the Phalanx", v = { -2, -3 }, f = 180 }, -- Elixir of the Phalanx
        [1244421] = { k = "unknown", r = "Recipe: Distilled Firewater" }, -- Distilled Firewater
        [26277] = { k = "drop", r = "Recipe: Elixir of Holy Power", t = { "Drop: Dark Iron Watchman (Searing Gorge) 1.2%; Dark Iron Slaver (Searing Gorge) 1.1% +1 more" }, pr = 21546 }, -- Elixir of Holy Power
        [11476] = { k = "vendor", i = 9301, r = "Recipe: Elixir of Shadow Power", v = { 1313, 4610 }, lim = true, p = "1 gold", pr = 9264 }, -- Elixir of Shadow Power
        [11477] = { k = "vendor", r = "Recipe: Potion of Demon Slaying", v = { 8178, 8177 }, lim = true, p = "1 gold", pr = 9224 }, -- Potion of Demon Slaying
        [3175] = { k = "drop", i = 3395, r = "Recipe: Limited Invulnerability Potion", t = { "Drop: Witherheart the Stalker (The Hinterlands) 0.46%; Ravasaur Matriarch (Un'Goro Crater) 0.28% +1 more" }, pr = 3387 }, -- Limited Invulnerability Potion
        [17552] = { k = "drop", i = 13476, r = "Recipe: Mighty Rage Potion", t = { "Drop: Blackrock Slayer (Burning Steppes) 3.78%" }, pr = 13442 }, -- Mighty Rage Potion
        [17553] = { k = "vendor", i = 13477, r = "Recipe: Superior Mana Potion", v = { 4226, 4610 }, lim = true, p = "1 gold 20 silver", pr = 13443 }, -- Superior Mana Potion
        [1251749] = { k = "favor,vendor", r = "Recipe: Caustic Smog Potion", v = { -2, -3 }, f = 180 }, -- Caustic Smog Potion
        [17554] = { k = "vendor", i = 13478, r = "Recipe: Elixir of Superior Defense", v = { 5178, 3348 }, lim = true, p = "1 gold 30 silver", pr = 13445 }, -- Elixir of Greater Defense
        [17555] = { k = "drop", i = 13479, r = "Recipe: Elixir of the Sages", t = { "Drop: Scarlet Curate (Eastern Plaguelands) 2.44%; Scarlet Enchanter (Eastern Plaguelands) 2.14% +1 more" }, pr = 13447 }, -- Elixir of the Sages
        [1250777] = { k = "favor,vendor", r = "Recipe: Elixir of Cunning", v = { -2, -3 }, f = 180 }, -- Elixir of Cunning
        [1250799] = { k = "favor,vendor", r = "Recipe: Elixir of Ferocity", v = { -2, -3 }, f = 180 }, -- Elixir of Ferocity
        [1250787] = { k = "favor,vendor", r = "Recipe: Elixir of Sages", v = { -2, -3 }, f = 180 }, -- Elixir of Sages
        [1250797] = { k = "favor,vendor", r = "Recipe: Elixir of the Whale", v = { -2, -3 }, f = 180 }, -- Elixir of the Whale
        [1251748] = { k = "favor,vendor", r = "Recipe: Potion of Venomous Blood", v = { -2, -3 }, f = 180 }, -- Potion of Venomous Blood
        [17559] = { k = "vendor", i = 13482, r = "Recipe: Transmute Air to Fire", v = { 11536, 10856, 10857 }, p = "1 gold 50 silver", cd = 23, pr = 7078 }, -- Essence of Fire
        [17187] = { k = "vendor", i = 12958, r = "Recipe: Transmute Arcanite", v = { 5594 }, p = "5 gold", cd = 47, pr = 12360 }, -- Arcanite Bar
        [17566] = { k = "drop", i = 13489, r = "Recipe: Transmute Earth to Life", t = { "Drop: Anguished Highborne (Winterspring) 0.02%; Blackrock Slayer (Burning Steppes) 0.02% +1 more" }, cd = 23, pr = 12803 }, -- Living Essence
        [17561] = { k = "vendor", i = 13484, r = "Recipe: Transmute Earth to Water", v = { 11557 }, lim = true, p = "1 gold 50 silver", cd = 23, pr = 7080 }, -- Essence of Water
        [17560] = { k = "vendor", i = 13483, r = "Recipe: Transmute Fire to Earth", v = { -6 }, p = "1 gold 50 silver", cd = 23, pr = 7076 }, -- Essence of Earth
        [1317279] = { k = "unknown", r = "Recipe: Transmute Legionite", cd = 47, pr = 251290 }, -- Legionite Bar
        [17565] = { k = "drop", i = 13488, r = "Recipe: Transmute Life to Earth", t = { "Drop: Anguished Highborne (Winterspring) 0.02%; Black Dragonspawn (Burning Steppes) 0.02% +1 more" }, cd = 23, pr = 7076 }, -- Essence of Earth
        [17563] = { k = "drop", i = 13486, r = "Recipe: Transmute Undeath to Water", t = { "Drop: Angerclaw Grizzly (Felwood) 0.02%; Arkkoran Pincer (Azshara) 0.02% +1 more" }, cd = 23, pr = 7080 }, -- Essence of Water
        [17562] = { k = "vendor", i = 13485, r = "Recipe: Transmute Water to Air", v = { 11278 }, lim = true, p = "1 gold 50 silver", cd = 23, pr = 7082 }, -- Essence of Air
        [17564] = { k = "drop", i = 13487, r = "Recipe: Transmute Water to Undeath", t = { "Drop: Angerclaw Mauler (Felwood) 0.02%; Black Broodling (Burning Steppes) 0.02% +1 more" }, cd = 23, pr = 12808 }, -- Essence of Undeath
        [17557] = { k = "object", i = 13481, r = "Recipe: Elixir of Brute Force", t = { "Object: Small Brown-wrapped Package" }, pr = 13453 }, -- Elixir of Brute Force
        [24366] = { k = "vendor", i = 20012, r = "Recipe: Greater Dreamless Sleep", v = { 14921 }, p = "5 gold", pr = 20002 }, -- Greater Dreamless Sleep Potion
        [24365] = { k = "vendor", r = "Recipe: Mageblood Elixir", v = { 14921 }, p = "5 gold", pr = 20007 }, -- Mageblood Elixir
        [17632] = { k = "vendor", r = "Recipe: Alchemist's Stone", v = { -7 } }, -- Alchemist's Stone
        [1250786] = { k = "favor,vendor", r = "Recipe: Elixir of the Owl", v = { -2, -3 }, f = 180 }, -- Elixir of the Owl
        [1251747] = { k = "favor,vendor", r = "Recipe: Major Mender's Potion", v = { -2, -3 }, f = 180 }, -- Major Mender's Potion
        [1251753] = { k = "unknown", r = "Recipe: Potion of Beast Slaying" }, -- Potion of Beast Slaying
        [1251752] = { k = "favor,vendor", r = "Recipe: Potion of Elemental Purging", v = { -2, -3 }, f = 180 }, -- Potion of Elemental Purging
        [17571] = { k = "drop", i = 13491, r = "Recipe: Elixir of the Mongoose", t = { "Drop: Jadefire Rogue (Felwood) 4%; Legashi Rogue (Azshara) 3.64%" }, pr = 13452 }, -- Elixir of the Mongoose
        [17570] = { k = "drop", i = 13490, r = "Recipe: Greater Stoneshield Potion", t = { "Drop: Dessecus (Felwood) 0.86%; Shade of Ambermoon (Silithus) 0.62% +1 more" }, pr = 13455 }, -- Greater Stoneshield Potion
        [1250792] = { k = "favor,vendor", r = "Recipe: Elixir of Nature Power", v = { -2, -3 }, f = 180 }, -- Elixir of Nature Power
        [1250785] = { k = "favor,vendor", r = "Recipe: Elixir of Wicked Regeneration", v = { -2, -3 }, f = 180 }, -- Elixir of Wicked Regeneration
        [1251734] = { k = "favor,vendor", r = "Recipe: Major Spellblasting Potion", v = { -2, -3 }, f = 180 }, -- Major Spellblasting Potion
        [17573] = { k = "drop", i = 13493, r = "Recipe: Greater Arcane Elixir", t = { "Drop: Angerclaw Grizzly (Felwood) 0.02%; Blighted Horror (Eastern Plaguelands) 0.02% +1 more" }, pr = 13454 }, -- Greater Arcane Elixir
        [24367] = { k = "vendor", i = 20013, r = "Recipe: Living Action Potion", v = { 14921 }, p = "5 gold", pr = 20008 }, -- Living Action Potion
        [17572] = { k = "drop", i = 13492, r = "Recipe: Purification Potion", t = { "Drop: Lethlas (Feralas) 0.62%; Rak'shiri (Winterspring) 0.24% +1 more" } }, -- Purification Potion
        [1251740] = { k = "favor,vendor", r = "Recipe: Major Frenzy Potion", v = { -2, -3 }, f = 240 }, -- Major Frenzy Potion
        [17577] = { k = "drop", i = 13497, r = "Recipe: Greater Arcane Protection Potion", t = { "Drop: Cobalt Mageweaver (Winterspring) 3.46%" }, pr = 13461 }, -- Greater Arcane Protection Potion
        [17574] = { k = "drop", i = 13494, r = "Recipe: Greater Fire Protection Potion", t = { "Drop: Firebrand Invoker (Blackrock Spire) 4.36%; Firebrand Pyromancer (Blackrock Spire) 4.24%" }, pr = 13457 }, -- Greater Fire Protection Potion
        [17575] = { k = "drop", i = 13495, r = "Recipe: Greater Frost Protection Potion", t = { "Drop: Frostmaul Giant (Winterspring) 4.04%" }, pr = 13456 }, -- Greater Frost Protection Potion
        [17579] = { k = "drop", i = 13500, r = "Recipe: Greater Holy Protection Potion", t = { "Drop: Scarlet Alchemist (Scarlet Enclave)" } }, -- Greater Holy Protection Potion
        [17576] = { k = "drop", i = 13496, r = "Recipe: Greater Nature Protection Potion", t = { "Drop: Rotting Behemoth (Western Plaguelands) 1.9%; Decaying Horror (Western Plaguelands) 0.98%" }, pr = 13458 }, -- Greater Nature Protection Potion
        [17578] = { k = "drop", i = 13499, r = "Recipe: Greater Shadow Protection Potion", t = { "Drops in Eastern Plaguelands" }, pr = 13459 }, -- Greater Shadow Protection Potion
        [24368] = { k = "vendor", r = "Recipe: Major Troll's Blood Elixir", v = { 14921 }, p = "5 gold", pr = 20004 }, -- Major Troll's Blood Elixir
        [17580] = { k = "vendor", i = 13501, r = "Recipe: Major Mana Potion", v = { 11278 }, p = "3 gold", pr = 13444 }, -- Major Mana Potion
        [1263078] = { k = "unknown", r = "Blueprint: Alchemy Laboratory", pr = 279990 }, -- Alchemy Laboratory
        [25146] = { k = "vendor", i = 20761, r = "Recipe: Transmute Elemental Fire", v = { -8 }, p = "12 gold", pr = 7068 }, -- Elemental Fire
        [1250800] = { k = "favor,vendor", r = "Recipe: Elixir of the Grizzly", v = { -2, -3 }, f = 240 }, -- Elixir of the Grizzly
        [22732] = { k = "drop", i = 18257, r = "Recipe: Major Rejuvenation Potion", t = { "Drops in Molten Core" } }, -- Major Rejuvenation Potion
        [17638] = { k = "drop,vendor", i = 13522, r = "Recipe: Flask of Chromatic Resistance", v = { -9 }, p = "4 gold", t = { "Drop: Gyth (Blackrock Spire)" }, pr = 13513 }, -- Flask of Chromatic Resistance
        [17636] = { k = "drop,vendor", i = 13520, r = "Recipe: Flask of Distilled Wisdom", v = { -9 }, p = "4 gold", t = { "Drops in Stratholme" }, pr = 13511 }, -- Flask of Distilled Wisdom
        [17634] = { k = "drop", i = 13518, r = "Recipe: Flask of Petrification", t = { "Drop: Frostmaul Giant (Winterspring) 0.1%; Chieftain Bloodmaw (Felwood) 0.02% +1 more" }, pr = 13506 }, -- Flask of Petrification
        [17637] = { k = "drop", i = 13521, r = "Recipe: Flask of Supreme Power", t = { "Drop: Ras Frostwhisper (Scholomance) 4%" }, pr = 13512 }, -- Flask of Supreme Power
        [17635] = { k = "drop", i = 13519, r = "Recipe: Flask of the Titans", t = { "Drop: General Drakkisath (Blackrock Spire) 3%" }, pr = 13510 }, -- Flask of the Titans
        [1293559] = { k = "unknown", r = "Recipe: Flask of Natural Accuracy" }, -- Flask of Natural Accuracy
        [1293560] = { k = "unknown", r = "Recipe: Flask of Natural Aggression" }, -- Flask of Natural Aggression
        [1293561] = { k = "unknown", r = "Recipe: Flask of Natural Precision" }, -- Flask of Natural Precision
        [1293562] = { k = "unknown", r = "Recipe: Flask of Natural Swiftness" }, -- Flask of Natural Swiftness
        [24266] = { k = "unknown" }, -- Gurubashi Mojo Madness
        [22430] = { k = "unknown" }, -- Refined Scale of Onyxia
    },
    ["Blacksmithing"] = {
        [3321] = { k = "quest,world", i = 3609, r = "Plans: Copper Chain Vest", t = { "Quest: Supplying the Front (Alliance)", "World drop, mobs level 5–25" }, pr = 3471 }, -- Copper Chain Vest
        [1252229] = { k = "unknown", r = "Plans: Gemmed Copper Boots" }, -- Gemmed Copper Boots
        [1252231] = { k = "unknown", r = "Plans: Glowing Copper Boots" }, -- Glowing Copper Boots
        [1252230] = { k = "unknown", r = "Plans: Strange Copper Boots" }, -- Strange Copper Boots
        [3325] = { k = "world", i = 3610, r = "Plans: Gemmed Copper Gauntlets", t = { "World drop, mobs level 5–25" }, pr = 3474 }, -- Gemmed Copper Gauntlets
        [1252265] = { k = "favor,vendor", r = "Plans: Acolyte's Chain Belt", v = { -10, -11 }, f = 30 }, -- Acolyte's Chain Belt
        [1252266] = { k = "favor,vendor", r = "Plans: Crusader's Chain Belt", v = { -10, -11 }, f = 30 }, -- Crusader's Chain Belt
        [1252263] = { k = "favor,vendor", r = "Plans: Guard's Chain Belt", v = { -10, -11 }, f = 30 }, -- Guard's Chain Belt
        [1252264] = { k = "favor,vendor", r = "Plans: Protector's Chain Belt", v = { -10, -11 }, f = 30 }, -- Protector's Chain Belt
        [1252262] = { k = "favor,vendor", r = "Plans: Veteran's Chain Belt", v = { -10, -11 }, f = 30 }, -- Veteran's Chain Belt
        [1301448] = { k = "vendor", r = "Plans: Azure Skyforged Chain", v = { -12 }, p = "9 silver 50 copper", pr = 277019 }, -- Azure Skyforged Chain
        [1301446] = { k = "vendor", r = "Plans: Azure Skyforged Wristguards", v = { -12 }, p = "9 silver 50 copper", pr = 277017 }, -- Azure Skyforged Wristguards
        [1301424] = { k = "vendor", r = "Plans: Cloudy Skyforged Chain", v = { -12 }, p = "9 silver 50 copper", pr = 276995 }, -- Cloudy Skyforged Chain
        [1301422] = { k = "vendor", r = "Plans: Cloudy Skyforged Wristguards", v = { -12 }, p = "9 silver 50 copper", pr = 276993 }, -- Cloudy Skyforged Wristguards
        [1302598] = { k = "quest", r = "Plans: Rough Copper Chain Boots", t = { "Quest: The Quarry's Smith; This Is Spinal Axe (Horde)" }, pr = 277672 }, -- Rough Copper Chain Boots
        [1301447] = { k = "vendor", r = "Plans: Azure Skyforged Gauntlets", v = { -12 }, p = "11 silver", pr = 277018 }, -- Azure Skyforged Gauntlets
        [1301450] = { k = "vendor", r = "Plans: Azure Skyforged Greaves", v = { -12 }, p = "11 silver", pr = 277021 }, -- Azure Skyforged Greaves
        [1301423] = { k = "vendor", r = "Plans: Cloudy Skyforged Gauntlets", v = { -12 }, p = "11 silver", pr = 276994 }, -- Cloudy Skyforged Gauntlets
        [1301426] = { k = "vendor", r = "Plans: Cloudy Skyforged Greaves", v = { -12 }, p = "11 silver", pr = 276997 }, -- Cloudy Skyforged Greaves
        [2667] = { k = "drop", i = 2881, r = "Plans: Runed Copper Breastplate", t = { "Drop: Boahn (The Barrens) 0.64%; Lady Vespia (Ashenvale) 0.26% +1 more" }, pr = 2864 }, -- Runed Copper Breastplate
        [1301445] = { k = "vendor", r = "Plans: Azure Skyforged Chainmail", v = { -12 }, p = "13 silver 15 copper", pr = 277016 }, -- Azure Skyforged Chainmail
        [1301449] = { k = "vendor", r = "Plans: Azure Skyforged Legguards", v = { -12 }, p = "13 silver 15 copper", pr = 277020 }, -- Azure Skyforged Legguards
        [1301421] = { k = "vendor", r = "Plans: Cloudy Skyforged Chainmail", v = { -12 }, p = "13 silver 15 copper", pr = 276992 }, -- Cloudy Skyforged Chainmail
        [1301425] = { k = "vendor", r = "Plans: Cloudy Skyforged Legguards", v = { -12 }, p = "13 silver 15 copper", pr = 276996 }, -- Cloudy Skyforged Legguards
        [8366] = { k = "unknown" }, -- Ironforge Chain
        [1252238] = { k = "unknown", r = "Plans: Guard's Chain Shirt" }, -- Guard's Chain Shirt
        [1252260] = { k = "favor,vendor", r = "Plans: Acolyte's Gloves", v = { -10, -11 }, f = 30 }, -- Acolyte's Gloves
        [1252351] = { k = "drop", r = "Plans: Brass Knuckles", t = { "Drop: Gogger Rock Keeper (Stonetalon Mountains)" } }, -- Brass Knuckles
        [1252261] = { k = "favor,vendor", r = "Plans: Crusader's Gloves", v = { -10, -11 }, f = 30 }, -- Crusader's Gloves
        [1252258] = { k = "favor,vendor", r = "Plans: Guard's Gloves", v = { -10, -11 }, f = 30 }, -- Guard's Gloves
        [1252259] = { k = "favor,vendor", r = "Plans: Protector's Gloves", v = { -10, -11 }, f = 30 }, -- Protector's Gloves
        [1252257] = { k = "favor,vendor", r = "Plans: Veteran's Gloves", v = { -10, -11 }, f = 30 }, -- Veteran's Gloves
        [1252255] = { k = "favor,vendor", r = "Plans: Acolyte's Boots", v = { -10, -11 }, f = 30 }, -- Acolyte's Boots
        [1252256] = { k = "favor,vendor", r = "Plans: Crusader's Boots", v = { -10, -11 }, f = 30 }, -- Crusader's Boots
        [1252253] = { k = "favor,vendor", r = "Plans: Guard's Boots", v = { -10, -11 }, f = 30 }, -- Guard's Boots
        [1252254] = { k = "favor,vendor", r = "Plans: Protector's Boots", v = { -10, -11 }, f = 30 }, -- Protector's Boots
        [1252252] = { k = "favor,vendor", r = "Plans: Veteran's Boots", v = { -10, -11 }, f = 30 }, -- Veteran's Boots
        [1252280] = { k = "favor,vendor", r = "Plans: Acolyte's Silvered Chain Helm", v = { -10, -11 }, f = 30 }, -- Acolyte's Silvered Chain Helm
        [1252352] = { k = "drop", r = "Plans: Bronze Dory", t = { "Drop: Dark Strand Enforcer (Ashenvale)" } }, -- Bronze Dory
        [1252281] = { k = "favor,vendor", r = "Plans: Crusader's Silvered Chain Helm", v = { -10, -11 }, f = 30 }, -- Crusader's Silvered Chain Helm
        [1252278] = { k = "favor,vendor", r = "Plans: Guard's Silvered Chain Helm", v = { -10, -11 }, f = 30 }, -- Guard's Silvered Chain Helm
        [1252279] = { k = "favor,vendor", r = "Plans: Protector's Silvered Chain Helm", v = { -10, -11 }, f = 30 }, -- Protector's Silvered Chain Helm
        [1252277] = { k = "favor,vendor", r = "Plans: Veteran's Silvered Chain Helm", v = { -10, -11 }, f = 30 }, -- Veteran's Silvered Chain Helm
        [2671] = { k = "unknown" }, -- Rough Bronze Bracers
        [8367] = { k = "quest", i = 6735, r = "Plans: Ironforge Breastplate", t = { "Quest: Gearing Redridge (Alliance)" }, pr = 6731 }, -- Ironforge Breastplate
        [3295] = { k = "drop", i = 2883, r = "Plans: Deadly Bronze Poniard", t = { "Drop: Mirelow (Wetlands) 0.86%; Thule Ravenclaw (Silverpine Forest) 0.16% +1 more" }, pr = 3490 }, -- Deadly Bronze Poniard
        [3330] = { k = "drop", i = 2882, r = "Plans: Silvered Bronze Shoulders", t = { "Drop: Fey Dragon (Stonetalon Mountains) 0.16%; Owatanka (The Barrens) 0.12% +1 more" }, pr = 3481 }, -- Silvered Bronze Shoulders
        [1252232] = { k = "drop", r = "Plans: Sterling Silver Boots", t = { "Drop: Syndicate Watchman (Hillsbrad Foothills)" } }, -- Sterling Silver Boots
        [2673] = { k = "drop", i = 5578, r = "Plans: Silvered Bronze Breastplate", t = { "Drop: Carnivous the Breaker (Darkshore) 0.26%; Razorfen Servitor (The Barrens) 0.14% +1 more" }, pr = 2869 }, -- Silvered Bronze Breastplate
        [1252234] = { k = "drop", r = "Plans: Sterling Silver Gauntlet", t = { "Drop: Wrathtail Myrmidon (Ashenvale)" } }, -- Sterling Silver Gauntlet
        [1252233] = { k = "drop", r = "Plans: Sterling Silver Leggings", t = { "Drop: Skeletal Warrior (Duskwood)" } }, -- Sterling Silver Leggings
        [1317962] = { k = "unknown", r = "Plans: Cracked Blacksmith Hammer" }, -- Cracked Blacksmith Hammer
        [1252270] = { k = "favor,vendor", r = "Plans: Acolyte's Silvered Chain Shirt", v = { -10, -11 }, f = 30 }, -- Acolyte's Silvered Chain Shirt
        [1252271] = { k = "favor,vendor", r = "Plans: Crusader's Silvered Chain Shirt", v = { -10, -11 }, f = 30 }, -- Crusader's Silvered Chain Shirt
        [1252268] = { k = "favor,vendor", r = "Plans: Guard's Silvered Chain Shirt", v = { -10, -11 }, f = 30 }, -- Guard's Silvered Chain Shirt
        [1252269] = { k = "favor,vendor", r = "Plans: Protector's Silvered Chain Shirt", v = { -10, -11 }, f = 30 }, -- Protector's Silvered Chain Shirt
        [1252235] = { k = "drop", r = "Plans: Sterling Silver Shoulders", t = { "Drop: Shadowhide Gnoll (Redridge Mountains)" } }, -- Sterling Silver Shoulders
        [1252267] = { k = "favor,vendor", r = "Plans: Veteran's Silvered Chain Shirt", v = { -10, -11 }, f = 30 }, -- Veteran's Silvered Chain Shirt
        [6518] = { k = "drop", i = 5543, r = "Plans: Iridescent Hammer", t = { "Drop: Ravenclaw Regent (Silverpine Forest) 0.26%; Grandpa Vishas (Alterac Mountains) 0.14% +1 more" }, pr = 5541 }, -- Iridescent Hammer
        [3334] = { k = "drop", i = 3611, r = "Plans: Green Iron Boots", t = { "Drop: Bloodfury Ripper (Stonetalon Mountains) 0.5%; Nal'taszar (Stonetalon Mountains) 0.23% +1 more" }, pr = 3484 }, -- Green Iron Boots
        [3297] = { k = "drop", i = 3608, r = "Plans: Mighty Iron Hammer", t = { "Drop: Marcus Bel (The Barrens) 0.18%; Grandpa Vishas (Alterac Mountains) 0.08% +1 more" }, pr = 3492 }, -- Mighty Iron Hammer
        [8368] = { k = "unknown" }, -- Ironforge Gauntlets
        [1252275] = { k = "favor,vendor", r = "Plans: Acolyte's Silvered Chain Leggings", v = { -10, -11 }, f = 30 }, -- Acolyte's Silvered Chain Leggings
        [1252276] = { k = "favor,vendor", r = "Plans: Crusader's Silvered Chain Leggings", v = { -10, -11 }, f = 30 }, -- Crusader's Silvered Chain Leggings
        [3336] = { k = "drop", i = 3612, r = "Plans: Green Iron Gauntlets", t = { "Drop: Warsong Shredder (Ashenvale) 0.2%; Dun Garok Mountaineer (Hillsbrad Foothills) 0.06% +1 more" }, pr = 3485 }, -- Green Iron Gauntlets
        [1252273] = { k = "favor,vendor", r = "Plans: Guard's Silvered Chain Leggings", v = { -10, -11 }, f = 30 }, -- Guard's Silvered Chain Leggings
        [7221] = { k = "drop", i = 6044, r = "Plans: Iron Shield Spike", t = { "Drop: Sentinel Amarassan (Stonetalon Mountains) 0.5%; Dark Iron Demolitionist (Wetlands) 0.1% +1 more" }, pr = 6042 }, -- Iron Shield Spike
        [1252274] = { k = "favor,vendor", r = "Plans: Protector's Silvered Chain Leggings", v = { -10, -11 }, f = 30 }, -- Protector's Silvered Chain Leggings
        [1252236] = { k = "drop", r = "Plans: Sterling Silver Breastplate", t = { "Drop: Grimtotem Bandit (Thousand Needles)" } }, -- Sterling Silver Breastplate
        [1252272] = { k = "favor,vendor", r = "Plans: Veteran's Silvered Chain Leggings", v = { -10, -11 }, f = 30 }, -- Veteran's Silvered Chain Leggings
        [1252353] = { k = "drop", r = "Plans: Iron Fists", t = { "Drop: Bleakheart Hellcaller (Ashenvale)" } }, -- Iron Fists
        [12259] = { k = "drop", i = 10424, r = "Plans: Silvered Bronze Leggings", t = { "Drop: Vengeful Ancient (Stonetalon Mountains) 0.2%; Captain Ironhill (Hillsbrad Foothills) 0.1% +1 more" }, pr = 10423 }, -- Silvered Bronze Leggings
        [3494] = { k = "vendor", i = 10858, r = "Plans: Solid Iron Maul", v = { 1471, 8878, 9179 }, lim = true, p = "30 silver", pr = 3851 }, -- Solid Iron Maul
        [9813] = { k = "quest", i = 7979, r = "Plans: Barbaric Iron Breastplate", t = { "Quest: Barbaric Battlements (Horde)" }, pr = 7914 }, -- Barbaric Iron Breastplate
        [9811] = { k = "quest", i = 7978, r = "Plans: Barbaric Iron Shoulders", t = { "Quest: On Iron Pauldrons (Horde)" }, pr = 7913 }, -- Barbaric Iron Shoulders
        [3504] = { k = "drop", i = 3870, r = "Plans: Green Iron Shoulders", t = { "Drop: Heartrazor (Thousand Needles) 0.31%; Nancy Vishas (Alterac Mountains) 0.12% +1 more" }, pr = 3840 }, -- Green Iron Shoulders
        [3492] = { k = "vendor", i = 12162, r = "Plans: Hardened Iron Shortsword", v = { 5512, 3356, 2843 }, lim = true, p = "30 silver", pr = 3849 }, -- Hardened Iron Shortsword
        [1263041] = { k = "vendor", r = "Blueprint: Anvil", v = { -4 }, p = "15 silver", pr = 279988 }, -- Anvil
        [7222] = { k = "drop", i = 6045, r = "Plans: Iron Counterweight", t = { "Drop: Lieutenant Valorcall (Arathi Highlands) 0.14%; Keeper Ordanus (Ashenvale) 0.06% +1 more" }, pr = 6043 }, -- Iron Counterweight
        [3495] = { k = "drop", i = 3867, r = "Plans: Golden Iron Destroyer", t = { "Drop: Writhing Mage (Hillsbrad Foothills) 0.12%; Maraudine Stormer (Desolace) 0.1% +1 more" }, pr = 3852 }, -- Golden Iron Destroyer
        [3507] = { k = "drop", i = 3872, r = "Plans: Golden Scale Leggings", t = { "Drop: Rok'Alim the Pounder (Thousand Needles) 0.12%; Captain Ironhill (Hillsbrad Foothills) 0.1% +1 more" }, pr = 3843 }, -- Golden Scale Leggings
        [1252282] = { k = "drop", r = "Plans: Hard Gold Cuirass", t = { "Drop: Screeching Roguefeather (Thousand Needles)" } }, -- Hard Gold Cuirass
        [9814] = { k = "quest", i = 7980, r = "Plans: Barbaric Iron Helm", t = { "Quest: Horns of Frenzy (Horde)" }, pr = 7915 }, -- Barbaric Iron Helm
        [3505] = { k = "drop", i = 3871, r = "Plans: Golden Scale Shoulders", t = { "Drop: Gath'Ilzogg (Redridge Mountains) 0.04%; Adolescent Whelp (Swamp of Sorrows) 0.02% +1 more" }, pr = 3841 }, -- Golden Scale Shoulders
        [1252283] = { k = "drop", r = "Plans: Hard Gold Boots", t = { "Drop: Syndicate Highwayman (Arathi Highlands)" } }, -- Hard Gold Boots
        [3493] = { k = "drop", i = 3866, r = "Plans: Jade Serpentblade", t = { "Drop: Lord Falconcrest (Arathi Highlands) 0.12%; Geltharis (Ashenvale) 0.1% +1 more" }, pr = 3850 }, -- Jade Serpentblade
        [9818] = { k = "quest", i = 7981, r = "Plans: Barbaric Iron Boots", t = { "Quest: Trampled Under Foot (Horde)" }, pr = 7916 }, -- Barbaric Iron Boots
        [3496] = { k = "vendor", i = 12163, r = "Plans: Moonsteel Broadsword", v = { 2482 }, lim = true, p = "44 silver", pr = 3853 }, -- Moonsteel Broadsword
        [9820] = { k = "quest", i = 7982, r = "Plans: Barbaric Iron Gloves", t = { "Quest: Joys of Omosh (Horde)" }, pr = 7917 }, -- Barbaric Iron Gloves
        [1252284] = { k = "unknown", r = "Plans: Hard Gold Bracers" }, -- Hard Gold Bracers
        [3498] = { k = "vendor", i = 12164, r = "Plans: Massive Iron Axe", v = { 1146, 2483 }, lim = true, p = "44 silver", pr = 3855 }, -- Massive Iron Axe
        [3513] = { k = "drop", i = 3874, r = "Plans: Polished Steel Boots", t = { "Drop: Khan Jehn (Desolace) 0.1%; Withervine Rager (Dustwallow Marsh) 0.1% +1 more" }, pr = 3846 }, -- Polished Steel Boots
        [1252354] = { k = "drop", r = "Plans: Steel Spear", t = { "Drop: Saltstone Crystalhide (Thousand Needles)" } }, -- Steel Spear
        [21913] = { k = "drop", i = 17706, r = "Plans: Edge of Winter", t = { "Drop: Redridge Alpha (Redridge Mountains) 0.02%" } }, -- Edge of Winter
        [3503] = { k = "vendor", i = 6047, r = "Plans: Golden Scale Coif", v = { 5411 }, lim = true, p = "44 silver", pr = 3837 }, -- Golden Scale Coif
        [1252285] = { k = "drop", r = "Plans: Hard Gold Leggings", t = { "Drop: Kurzen Jungle Fighter (Stranglethorn Vale)" } }, -- Hard Gold Leggings
        [1252355] = { k = "vendor", r = "Plans: Iron Morningstar", v = { -5 }, p = "60 silver", pr = 250606 }, -- Iron Morningstar
        [15973] = { k = "drop", i = 12261, r = "Plans: Searing Golden Blade", t = { "Drop: Adolescent Whelp (Swamp of Sorrows) 0.02%; Boulderfist Magus (Arathi Highlands) 0.02% +1 more" }, pr = 12260 }, -- Searing Golden Blade
        [7224] = { k = "drop", i = 6046, r = "Plans: Steel Weapon Chain", t = { "Drop: Doomwarder (Desolace) 0.02%; Dreaming Whelp (Swamp of Sorrows) 0.02% +1 more" }, pr = 6041 }, -- Steel Weapon Chain
        [3511] = { k = "drop", i = 3873, r = "Plans: Golden Scale Cuirass", t = { "Drop: Mana Eater (Desolace) 0.14%; Ambassador Malcin (The Barrens) 0.12% +1 more" }, pr = 3845 }, -- Golden Scale Cuirass
        [1252286] = { k = "drop", r = "Plans: Hard Gold Coif", t = { "Drop: Dustbelcher Warrior (Badlands)" } }, -- Hard Gold Coif
        [1301534] = { k = "vendor", r = "Plans: Azure Skyforged Helm", v = { -13 }, p = "10 gold", pr = 277048 }, -- Azure Skyforged Helm
        [1301535] = { k = "vendor", r = "Plans: Azure Skyforged Pauldrons", v = { -13 }, p = "10 gold", pr = 277049 }, -- Azure Skyforged Pauldrons
        [1301526] = { k = "vendor", r = "Plans: Cloudy Skyforged Helm", v = { -14 }, p = "10 gold", pr = 277040 }, -- Cloudy Skyforged Helm
        [1301527] = { k = "vendor", r = "Plans: Cloudy Skyforged Pauldrons", v = { -14 }, p = "10 gold", pr = 277041 }, -- Cloudy Skyforged Pauldrons
        [3497] = { k = "drop", i = 3868, r = "Plans: Frost Tiger Blade", t = { "Drop: Murk Thresher (Dustwallow Marsh) 0.11%; Granistad (Hillsbrad Foothills) 0.08% +1 more" }, pr = 3854 }, -- Frost Tiger Blade
        [3515] = { k = "drop", i = 3875, r = "Plans: Golden Scale Boots", t = { "Drop: Singer (Arathi Highlands) 0.11%; Bloodsail Warlock (Stranglethorn Vale) 0.02% +1 more" }, pr = 3847 }, -- Golden Scale Boots
        [1252287] = { k = "vendor", r = "Plans: Hard Gold Gauntlet", v = { -5 }, p = "62 silver 50 copper", pr = 250538 }, -- Hard Gold Gauntlet
        [1252288] = { k = "drop", r = "Plans: Hard Gold Pauldrons", t = { "Drop: Crushridge Ogre (Alterac Mountains)" } }, -- Hard Gold Pauldrons
        [1252319] = { k = "favor,vendor", r = "Plans: Justicar's Gauntlet", v = { -10, -11 }, f = 60 }, -- Justicar's Gauntlet
        [1252315] = { k = "favor,vendor", r = "Plans: Officer's Gauntlet", v = { -10, -11 }, f = 60 }, -- Officer's Gauntlet
        [1252318] = { k = "favor,vendor", r = "Plans: Prefect's Gauntlet", v = { -10, -11 }, f = 60 }, -- Prefect's Gauntlet
        [1252316] = { k = "favor,vendor", r = "Plans: Sentinel's Gauntlet", v = { -10, -11 }, f = 60 }, -- Sentinel's Gauntlet
        [3500] = { k = "drop", i = 3869, r = "Plans: Shadow Crescent Axe", t = { "Drop: Lord Aliden Perenolde (Alterac Mountains) 0.18%; Khan Jehn (Desolace) 0.1% +1 more" }, pr = 3856 }, -- Shadow Crescent Axe
        [1252317] = { k = "favor,vendor", r = "Plans: Warder's Gauntlet", v = { -10, -11 }, f = 60 }, -- Warder's Gauntlet
        [11643] = { k = "quest", i = 9367, r = "Plans: Golden Scale Gauntlets", t = { "Quest: The Origins of Smithing (Alliance)" }, pr = 9366 }, -- Golden Scale Gauntlets
        [1252356] = { k = "drop", r = "Plans: Mithril Shortsword", t = { "Drop: Mirefin Coastrunner (Dustwallow Marsh)" } }, -- Mithril Shortsword
        [9933] = { k = "drop", i = 7975, r = "Plans: Heavy Mithril Pants", t = { "Drop: Lord Aliden Perenolde (Alterac Mountains) 0.28%; Gan'zulah (Stranglethorn Vale) 0.22% +1 more" }, pr = 7921 }, -- Heavy Mithril Pants
        [9937] = { k = "vendor", r = "Plans: Mithril Plate Bracers", v = { 8161, 8176 }, lim = true, p = "60 silver", pr = 7924 }, -- Mithril Plate Bracers
        [9939] = { k = "drop", i = 7976, r = "Plans: Mithril Shield Spike", t = { "Drop: Oozeworm (Dustwallow Marsh) 1.12%; Foulbelly (Arathi Highlands) 0.58% +1 more" }, pr = 7967 }, -- Mithril Shield Spike
        [1252357] = { k = "vendor", r = "Plans: Mithril Warhammer", v = { -15 }, p = "75 silver", pr = 250608 }, -- Mithril Warhammer
        [1317963] = { k = "unknown", r = "Plans: Mithril Blacksmith Hammer" }, -- Mithril Blacksmith Hammer
        [1252358] = { k = "drop", r = "Plans: Mithril Claws", t = { "Drop: Stonevault Bonesnapper (Badlands)" } }, -- Mithril Claws
        [1252359] = { k = "unknown", r = "Plans: Mithril Claymore" }, -- Mithril Claymore
        [9950] = { k = "quest", i = 7984, r = "Plans: Ornate Mithril Gloves", t = { "Quest: The Great Silver Deceiver" }, pr = 7927 }, -- Ornate Mithril Gloves
        [9945] = { k = "quest", i = 7983, r = "Plans: Ornate Mithril Pants", t = { "Quest: Smelt On, Smelt Off" }, pr = 7926 }, -- Ornate Mithril Pants
        [1252289] = { k = "unknown", r = "Plans: Shining Mithril Breastplate" }, -- Shining Mithril Breastplate
        [1252290] = { k = "unknown", r = "Plans: Shining Mithril Pauldrons" }, -- Shining Mithril Pauldrons
        [9995] = { k = "drop", i = 7992, r = "Plans: Blue Glittering Axe", t = { "Drop: Witherheart the Stalker (The Hinterlands) 0.46%; Caretaker Weston (Arathi Highlands) 0.3% +1 more" }, pr = 7942 }, -- Blue Glittering Axe
        [1252299] = { k = "unknown", r = "Plans: Justicar's Boots" }, -- Justicar's Boots
        [1252295] = { k = "unknown", r = "Plans: Officer's Boots" }, -- Officer's Boots
        [1252298] = { k = "unknown", r = "Plans: Prefect's Boots" }, -- Prefect's Boots
        [1252296] = { k = "drop", r = "Plans: Sentinel's Boots", t = { "Drop: Ragglesnout (Razorfen Downs)" } }, -- Sentinel's Boots
        [1252297] = { k = "unknown", r = "Plans: Warder's Boots" }, -- Warder's Boots
        [11454] = { k = "unknown", i = 10713, r = "Plans: Inlaid Mithril Cylinder", pr = 9060 }, -- Inlaid Mithril Cylinder
        [9942] = { k = "unknown" }, -- Mithril Plate Gloves
        [9952] = { k = "quest", r = "Plans: Ornate Mithril Shoulders", t = { "Quest: The Art of the Imbue" }, pr = 7928 }, -- Ornate Mithril Shoulders
        [1252291] = { k = "drop", r = "Plans: Shining Mithril Boots", t = { "Drop: Stonevault Shaman (Badlands)" } }, -- Shining Mithril Boots
        [9997] = { k = "drop", i = 8029, r = "Plans: Wicked Mithril Blade", t = { "Drop: Rock Borer (Desolace) 0.94%; Fozruk (Arathi Highlands) 0.84% +1 more" } }, -- Wicked Mithril Blade
        [9957] = { k = "unknown" }, -- Orcish War Leggings
        [1252329] = { k = "favor,vendor", r = "Plans: Justicar's Pauldrons", v = { -10, -11 }, f = 60 }, -- Justicar's Pauldrons
        [9966] = { k = "drop", r = "Plans: Mithril Plate Shoulders", t = { "Drop: Gan'zulah (Stranglethorn Vale) 0.08%; Black Dragonspawn (Burning Steppes) 0.02% +1 more" }, pr = 7932 }, -- Mithril Plate Shoulders
        [9964] = { k = "drop", i = 7989, r = "Plans: Mithril Spurs", t = { "Drop: Lady Szallah (Feralas) 0.96%; Foulbelly (Arathi Highlands) 0.58% +1 more" }, pr = 7969 }, -- Mithril Spurs
        [1252360] = { k = "drop", r = "Plans: Mithril Stiletto", t = { "Drop: Lost One Hunter (Swamp of Sorrows)" } }, -- Mithril Stiletto
        [1252325] = { k = "favor,vendor", r = "Plans: Officer's Pauldrons", v = { -10, -11 }, f = 60 }, -- Officer's Pauldrons
        [1252328] = { k = "favor,vendor", r = "Plans: Prefect's Pauldrons", v = { -10, -11 }, f = 60 }, -- Prefect's Pauldrons
        [1252326] = { k = "favor,vendor", r = "Plans: Sentinel's Pauldrons", v = { -10, -11 }, f = 60 }, -- Sentinel's Pauldrons
        [1252327] = { k = "favor,vendor", r = "Plans: Warder's Pauldrons", v = { -10, -11 }, f = 60 }, -- Warder's Pauldrons
        [1252361] = { k = "unknown", r = "Plans: Charged Mithril Battleaxe" }, -- Charged Mithril Battleaxe
        [10005] = { k = "drop", i = 7993, r = "Plans: Dazzling Mithril Rapier", t = { "Drop: Hazzali Stinger (Tanaris) 0.22%; Slave Master Blackheart (Searing Gorge) 0.2% +1 more" }, pr = 7944 }, -- Dazzling Mithril Rapier
        [9970] = { k = "drop", i = 7990, r = "Plans: Heavy Mithril Helm", t = { "Drop: Grimungous (The Hinterlands) 2.02%; Shore Strider (Feralas) 0.38% +1 more" }, pr = 7934 }, -- Heavy Mithril Helm
        [9972] = { k = "unknown" }, -- Ornate Mithril Breastplate
        [1252294] = { k = "unknown", r = "Plans: Shining Mithril Gauntlet" }, -- Shining Mithril Gauntlet
        [1252293] = { k = "unknown", r = "Plans: Shining Mithril Pants" }, -- Shining Mithril Pants
        [10009] = { k = "drop", i = 8028, r = "Plans: Runed Mithril Hammer", t = { "Drop: Highlord Mastrogonde (Searing Gorge) 0.46%; Centipaar Worker (Tanaris) 0.06% +1 more" }, pr = 7946 }, -- Runed Mithril Hammer
        [9979] = { k = "unknown" }, -- Ornate Mithril Boots
        [9980] = { k = "unknown" }, -- Ornate Mithril Helm
        [16642] = { k = "drop", i = 12682, r = "Plans: Thorium Armor", t = { "Drop: Mok'rash (Stranglethorn Vale) 0.2%; Terrorspark (Burning Steppes) 0.2% +1 more" }, pr = 12405 }, -- Thorium Armor
        [16643] = { k = "drop", i = 12683, r = "Plans: Thorium Belt", t = { "Drop: Scarlet Executioner (Western Plaguelands) 0.89%; Uhk'loc (Un'Goro Crater) 0.58% +1 more" }, pr = 12406 }, -- Thorium Belt
        [1252334] = { k = "favor,vendor", r = "Plans: Justicar's Wristguards", v = { -10, -11 }, f = 90 }, -- Justicar's Wristguards
        [1252330] = { k = "favor,vendor", r = "Plans: Officer's Wristguard", v = { -10, -11 }, f = 90 }, -- Officer's Wristguards
        [1252333] = { k = "favor,vendor", r = "Plans: Prefect's Wristguard", v = { -10, -11 }, f = 90 }, -- Prefect's Wristguards
        [1252331] = { k = "favor,vendor", r = "Plans: Sentinel's Wristguard", v = { -10, -11 }, f = 90 }, -- Sentinel's Wristguards
        [1252332] = { k = "favor,vendor", r = "Plans: Warder's Wristguard", v = { -10, -11 }, f = 90 }, -- Warder's Wristguards
        [16644] = { k = "drop", i = 12684, r = "Plans: Thorium Bracers", t = { "Drop: Manahound (Blasted Lands) 0.3%; Deep Strider (Feralas) 0.12% +1 more" }, pr = 12408 }, -- Thorium Bracers
        [10013] = { k = "vendor", i = 8030, r = "Plans: Ebon Shiv", v = { 11278 }, p = "1 gold", pr = 7947 }, -- Ebon Shiv
        [16645] = { k = "drop", i = 12685, r = "Plans: Radiant Belt", t = { "Drop: Anguished Highborne (Winterspring) 0.02%; Arkkoran Oracle (Azshara) 0.02% +1 more" }, pr = 12416 }, -- Radiant Belt
        [1252336] = { k = "unknown", r = "Plans: Blessed Plate Boots" }, -- Blessed Plate Boots
        [1252335] = { k = "unknown", r = "Plans: Blessed Plate Pauldrons" }, -- Blessed Plate Pauldrons
        [15292] = { k = "drop", i = 11610, r = "Plans: Dark Iron Pulverizer", t = { "Drop: Grizzle (Blackrock Depths)" }, pr = 11608 }, -- Dark Iron Pulverizer
        [16647] = { k = "quest", i = 12688, r = "Plans: Imperial Plate Belt", t = { "Quest: Imperial Plate Belt" }, pr = 12424 }, -- Imperial Plate Belt
        [16646] = { k = "quest", i = 12687, r = "Plans: Imperial Plate Shoulders", t = { "Quest: Imperial Plate Shoulders" }, pr = 12428 }, -- Imperial Plate Shoulders
        [1252314] = { k = "favor,vendor", r = "Plans: Justicar's Sabatons", v = { -10, -11 }, f = 90 }, -- Justicar's Sabatons
        [1252310] = { k = "favor,vendor", r = "Plans: Officer's Sabatons", v = { -10, -11 }, f = 90 }, -- Officer's Sabatons
        [1252313] = { k = "favor,vendor", r = "Plans: Prefect's Sabatons", v = { -10, -11 }, f = 90 }, -- Prefect's Sabatons
        [1252311] = { k = "favor,vendor", r = "Plans: Sentinel's Sabatons", v = { -10, -11 }, f = 90 }, -- Sentinel's Sabatons
        [1252312] = { k = "favor,vendor", r = "Plans: Warder's Sabatons", v = { -10, -11 }, f = 90 }, -- Warder's Sabatons
        [1252337] = { k = "unknown", r = "Plans: Blessed Plate Gauntlet" }, -- Blessed Plate Gauntlet
        [15293] = { k = "object", i = 11614, r = "Plans: Dark Iron Mail", t = { "Object: Blacksmithing Plans (Blackrock Depths)" } }, -- Dark Iron Mail
        [16649] = { k = "quest", i = 12690, r = "Plans: Imperial Plate Bracers", t = { "Quest: Imperial Plate Bracer" }, pr = 12425 }, -- Imperial Plate Bracers
        [16648] = { k = "drop", i = 12689, r = "Plans: Radiant Breastplate", t = { "Drop: Shade of Ambermoon (Silithus) 0.18%; Highlord Mastrogonde (Searing Gorge) 0.14% +1 more" }, pr = 12415 }, -- Radiant Breastplate
        [16960] = { k = "unknown" }, -- Thorium Greatsword
        [1252304] = { k = "unknown", r = "Plans: Justicar's Gloves" }, -- Justicar's Gloves
        [1252300] = { k = "unknown", r = "Plans: Officer's Gloves" }, -- Officer's Gloves
        [1252303] = { k = "unknown", r = "Plans: Prefect's Gloves" }, -- Prefect's Gloves
        [1252301] = { k = "unknown", r = "Plans: Sentinel's Gloves" }, -- Sentinel's Gloves
        [1252302] = { k = "unknown", r = "Plans: Warder's Gloves" }, -- Warder's Gloves
        [15294] = { k = "drop", i = 11611, r = "Plans: Dark Iron Sunderer", t = { "Drop: Ribbly's Crony (Blackrock Depths) 9.24%; Hammered Patron (Blackrock Depths) 7.76%" }, pr = 11607 }, -- Dark Iron Sunderer
        [1252324] = { k = "favor,vendor", r = "Plans: Justicar's Waistguard", v = { -10, -11 }, f = 90 }, -- Justicar's Waistguard
        [1252320] = { k = "favor,vendor", r = "Plans: Officer's Waistguard", v = { -10, -11 }, f = 90 }, -- Officer's Waistguard
        [1252321] = { k = "favor,vendor", r = "Plans: Sentinel's Waistguard", v = { -10, -11 }, f = 90 }, -- Sentinel's Waistguard
        [1252363] = { k = "favor,vendor", r = "Plans: Thorium Cestus", v = { -10, -11 }, f = 90 }, -- Thorium Cestus
        [1252362] = { k = "favor,vendor", r = "Plans: Thorium Greatmace", v = { -10, -11 }, f = 90 }, -- Thorium Greatmace
        [16651] = { k = "drop", i = 12692, r = "Plans: Thorium Shield Spike", t = { "Drop: Angerclaw Mauler (Felwood) 0.02%; Black Dragonspawn (Burning Steppes) 0.02% +1 more" }, pr = 12645 }, -- Thorium Shield Spike
        [1252322] = { k = "favor,vendor", r = "Plans: Warder's Waistguard", v = { -10, -11 }, f = 90 }, -- Warder's Waistguard
        [16970] = { k = "quest", r = "Plans: Dawn's Edge", t = { "Quest: Snakestone of the Shadow Huntress" }, pr = 12774 }, -- Dawn's Edge
        [16969] = { k = "vendor", i = 12819, r = "Plans: Ornate Thorium Handaxe", v = { 11278 }, p = "1 gold 60 silver", pr = 12773 }, -- Ornate Thorium Handaxe
        [1252339] = { k = "unknown", r = "Plans: Blessed Plate Bracers" }, -- Blessed Plate Bracers
        [15295] = { k = "object", i = 11615, r = "Plans: Dark Iron Shoulders", t = { "Object: Blacksmithing Plans (Blackrock Depths)" } }, -- Dark Iron Shoulders
        [1252338] = { k = "unknown", r = "Plans: Imperial Plate Gauntlets" }, -- Imperial Plate Gauntlets
        [16652] = { k = "drop", i = 12693, r = "Plans: Thorium Boots", t = { "Drop: Foreman Jerris (Western Plaguelands) 0.48%; Dreamstalker (Ashenvale) 0.36% +1 more" }, pr = 12409 }, -- Thorium Boots
        [16653] = { k = "drop", i = 12694, r = "Plans: Thorium Helm", t = { "Drop: Hive'Zora Reaver (Silithus) 0.12%; Hive'Ashi Sandstalker (Silithus) 0.07% +1 more" }, pr = 12410 }, -- Thorium Helm
        [16965] = { k = "unknown" }, -- Bleakwood Hew
        [16967] = { k = "unknown" }, -- Inlaid Thorium Hammer
        [16978] = { k = "quest", i = 12825, r = "Plans: Blazing Rapier", t = { "Quest: Corruption" }, pr = 12777 }, -- Blazing Rapier
        [16973] = { k = "quest", i = 12824, r = "Plans: Enchanted Battlehammer", t = { "Quest: Sweet Serenity" }, pr = 12776 }, -- Enchanted Battlehammer
        [16971] = { k = "vendor", i = 12823, r = "Plans: Huge Thorium Battleaxe", v = { 11278 }, p = "2 gold", pr = 12775 }, -- Huge Thorium Battleaxe
        [15296] = { k = "drop", i = 11612, r = "Plans: Dark Iron Plate", t = { "Drop: Ribbly Screwspigot (Blackrock Depths)" }, pr = 11604 }, -- Dark Iron Plate
        [16667] = { k = "quest", i = 12696, r = "Plans: Demon Forged Breastplate", t = { "Quest: The Demon Forge" }, pr = 12628 }, -- Demon Forged Breastplate
        [16654] = { k = "drop", i = 12695, r = "Plans: Radiant Gloves", t = { "Drop: Rex Ashil (Silithus) 0.4%; Lapress (Silithus) 0.28% +1 more" }, pr = 12418 }, -- Radiant Gloves
        [1252364] = { k = "unknown", r = "Plans: Thorium Poleaxe" }, -- Thorium Poleaxe
        [16983] = { k = "object", i = 12827, r = "Plans: Serenity", t = { "Object: Blacksmithing Plans (Stratholme)" }, pr = 12781 }, -- Serenity
        [16660] = { k = "drop", i = 12698, r = "Plans: Dawnbringer Shoulders", t = { "Drops in Azshara, Onyxia's Lair, Blasted Lands" } }, -- Dawnbringer Shoulders
        [16655] = { k = "quest", i = 12699, r = "Plans: Fiery Plate Gauntlets", t = { "Quest: Fiery Plate Gauntlets" }, pr = 12631 }, -- Fiery Plate Gauntlets
        [23632] = { k = "vendor", i = 19203, r = "Plans: Girdle of the Dawn", v = { 11536, 10856, 10857 }, p = "2 gold 20 silver", pr = 19051 }, -- Girdle of the Dawn
        [16656] = { k = "drop", i = 12697, r = "Plans: Radiant Boots", t = { "Drop: Jademir Boughguard (Feralas) 0.2%; Red Dragonspawn (Wetlands) 0.18% +1 more" }, pr = 12419 }, -- Radiant Boots
        [16985] = { k = "object", i = 12830, r = "Plans: Corruption", t = { "Object: Blacksmithing Plans (Stratholme)" }, pr = 12782 }, -- Corruption
        [16984] = { k = "drop", i = 12828, r = "Plans: Volcanic Hammer", t = { "Drop: Volchan (Burning Steppes) 100%" }, pr = 12792 }, -- Volcanic Hammer
        [1317964] = { k = "unknown", r = "Plans: Arcanite Blacksmith Hammer" }, -- Arcanite Blacksmith Hammer
        [1252341] = { k = "unknown", r = "Plans: Blessed Plate Belt" }, -- Blessed Plate Belt
        [1252340] = { k = "unknown", r = "Plans: Blessed Plate Leggings" }, -- Blessed Plate Leggings
        [1252365] = { k = "vendor", r = "Plans: Bold Dirk", v = { -16 }, p = "10 gold", pr = 250616 }, -- Bold Dirk
        [20874] = { k = "vendor", i = 17051, r = "Plans: Dark Iron Bracers", v = { -8 }, p = "7 gold", pr = 17014 }, -- Dark Iron Bracers
        [20872] = { k = "vendor", i = 17049, r = "Plans: Fiery Chain Girdle", v = { -8 }, p = "9 gold", pr = 16989 }, -- Fiery Chain Girdle
        [16657] = { k = "quest", i = 12700, r = "Plans: Imperial Plate Boots", t = { "Quest: Imperial Plate Boots" }, pr = 12426 }, -- Imperial Plate Boots
        [16658] = { k = "quest", i = 12701, r = "Plans: Imperial Plate Helm", t = { "Quest: Imperial Plate Helm" }, pr = 12427 }, -- Imperial Plate Helm
        [16659] = { k = "drop", i = 12702, r = "Plans: Radiant Circlet", t = { "Drop: Berserk Owlbeast (Winterspring) 0.02%; Black Dragonspawn (Burning Steppes) 0.02% +1 more" }, pr = 12417 }, -- Radiant Circlet
        [1252342] = { k = "unknown", r = "Plans: Blessed Plate Helm" }, -- Blessed Plate Helm
        [16663] = { k = "quest", i = 12705, r = "Plans: Imperial Plate Chest", t = { "Quest: Imperial Plate Chest" }, pr = 12422 }, -- Imperial Plate Chest
        [16665] = { k = "drop", i = 12707, r = "Plans: Runic Plate Boots", t = { "Drop: Scarlet Cavalier (Western Plaguelands) 10.02%" } }, -- Runic Plate Boots
        [16664] = { k = "drop", i = 12706, r = "Plans: Runic Plate Shoulders", t = { "Drop: Strashaz Serpent Guard (Dustwallow Marsh) 9.21%" } }, -- Runic Plate Shoulders
        [16662] = { k = "drop", i = 12704, r = "Plans: Thorium Leggings", t = { "Drop: Krellack (Silithus) 0.52%; Strashaz Hydra (Dustwallow Marsh) 0.29% +1 more" }, pr = 12414 }, -- Thorium Leggings
        [1252343] = { k = "unknown", r = "Plans: Blessed Plate Chest" }, -- Blessed Plate Chest
        [16730] = { k = "quest", i = 12715, r = "Plans: Imperial Plate Leggings", t = { "Quest: Imperial Plate Leggings" }, pr = 12429 }, -- Imperial Plate Leggings
        [16725] = { k = "drop", i = 12713, r = "Plans: Radiant Leggings", t = { "Drop: Jademir Oracle (Feralas) 0.72%; Lethlas (Feralas) 0.62% +1 more" }, pr = 12420 }, -- Radiant Leggings
        [16726] = { k = "drop", i = 12714, r = "Plans: Runic Plate Helm", t = { "Drop: Strashaz Warrior (Dustwallow Marsh) 5.52%" } }, -- Runic Plate Helm
        [1297141] = { k = "vendor", r = "Plans: Clutchlord's Grips", v = { 15176 }, p = "7 gold 50 silver", pr = 275625 }, -- Clutchlord's Grips
        [1297138] = { k = "vendor", r = "Plans: Goregasher Grips", v = { 15176 }, p = "7 gold 50 silver", pr = 275622 }, -- Goregasher Grips
        [16731] = { k = "drop", i = 12718, r = "Plans: Runic Breastplate", t = { "Drop: Strashaz Myrmidon (Dustwallow Marsh) 11.44%" } }, -- Runic Breastplate
        [16732] = { k = "drop", i = 12719, r = "Plans: Runic Plate Leggings", t = { "Drop: Scarlet Smith (Western Plaguelands) 100%" } }, -- Runic Plate Leggings
        [1297142] = { k = "vendor", r = "Plans: Clutchlord's Support", v = { 15176 }, p = "7 gold 50 silver", pr = 275626 }, -- Clutchlord's Support
        [1297139] = { k = "vendor", r = "Plans: Goregasher Support", v = { 15176 }, p = "7 gold 50 silver", pr = 275623 }, -- Goregasher Support
        [16724] = { k = "drop", i = 12711, r = "Plans: Whitesoul Helm", t = { "Drop: Angerclaw Grizzly (Felwood) 0.02%; Berserk Owlbeast (Winterspring) 0.02% +1 more" }, pr = 12633 }, -- Whitesoul Helm
        [1297143] = { k = "vendor", r = "Plans: Clutchlord's Stompers", v = { 15176 }, p = "7 gold 50 silver", pr = 275627 }, -- Clutchlord's Stompers
        [1297140] = { k = "vendor", r = "Plans: Goregasher Stompers", v = { 15176 }, p = "7 gold 50 silver", pr = 275624 }, -- Goregasher Stompers
        [22757] = { k = "drop", i = 18264, r = "Plans: Elemental Sharpening Stone", t = { "Drops in Molten Core" } }, -- Elemental Sharpening Stone
        [1263073] = { k = "unknown", r = "Blueprint: Master Forge", pr = 279955 }, -- Master Forge
        [16991] = { k = "drop", i = 12835, r = "Plans: Annihilator", t = { "Drop: Quartermaster Zigris (Blackrock Spire) 10%" }, pr = 12798 }, -- Annihilator
        [23652] = { k = "vendor", i = 19211, r = "Plans: Blackguard", v = { -8 }, p = "12 gold", pr = 19168 }, -- Blackguard
        [23650] = { k = "vendor", i = 19210, r = "Plans: Ebon Hand", v = { -8 }, p = "12 gold", pr = 19170 }, -- Ebon Hand
        [23653] = { k = "vendor", i = 19212, r = "Plans: Nightfall", v = { -8 }, p = "12 gold", pr = 19169 }, -- Nightfall
        [1306539] = { k = "unknown", r = "Plans: Azerothium Legplates" }, -- Azerothium Legplates
        [1306537] = { k = "unknown", r = "Plans: Depleted Thorium Sabatons" }, -- Depleted Thorium Sabatons
        [1306536] = { k = "unknown", r = "Plans: Evergreen Shield" }, -- Evergreen Shield
        [1306534] = { k = "unknown", r = "Plans: Forest Defender's Axe" }, -- Forest Defender's Axe
        [1306535] = { k = "unknown", r = "Plans: Greenhammer" }, -- Greenhammer
        [1306538] = { k = "unknown", r = "Plans: Heavy Thorium Gauntlets" }, -- Heavy Thorium Gauntlets
        [1306533] = { k = "unknown", r = "Plans: Ironwood Blade" }, -- Ironwood Blade
        [1292982] = { k = "vendor", r = "Plans: Gauntlets of Glory", v = { -17 } }, -- Gauntlets of Glory
        [1292984] = { k = "vendor", r = "Plans: Greaves of Glory", v = { -17 } }, -- Greaves of Glory
        [1292986] = { k = "vendor", r = "Plans: Handguards of Glory", v = { -17 } }, -- Handguards of Glory
        [1292951] = { k = "vendor", r = "Plans: Justice Epaulets", v = { -17 } }, -- Justice Epaulets
        [1292946] = { k = "vendor", r = "Plans: Justice Gauntlets", v = { -17 } }, -- Justice Gauntlets
        [1292950] = { k = "vendor", r = "Plans: Justice Gloves", v = { -17 } }, -- Justice Gloves
        [1292948] = { k = "vendor", r = "Plans: Justice Greaves", v = { -17 } }, -- Justice Greaves
        [1292954] = { k = "vendor", r = "Plans: Justice Handguards", v = { -17 } }, -- Justice Handguards
        [1292945] = { k = "vendor", r = "Plans: Justice Leggings", v = { -17 } }, -- Justice Leggings
        [1292953] = { k = "vendor", r = "Plans: Justice Legguards", v = { -17 } }, -- Justice Legguards
        [1292949] = { k = "vendor", r = "Plans: Justice Legplates", v = { -17 } }, -- Justice Legplates
        [1292955] = { k = "vendor", r = "Plans: Justice Pauldrons", v = { -17 } }, -- Justice Pauldrons
        [1292956] = { k = "vendor", r = "Plans: Justice Sabatons", v = { -17 } }, -- Justice Sabatons
        [1292947] = { k = "vendor", r = "Plans: Justice Spaulders", v = { -17 } }, -- Justice Spaulders
        [1292952] = { k = "vendor", r = "Plans: Justice Treads", v = { -17 } }, -- Justice Treads
        [1292985] = { k = "vendor", r = "Plans: Legguards of Glory", v = { -17 } }, -- Legguards of Glory
        [1292981] = { k = "vendor", r = "Plans: Legplates of Glory", v = { -17 } }, -- Legplates of Glory
        [1292987] = { k = "vendor", r = "Plans: Pauldrons of Glory", v = { -17 } }, -- Pauldrons of Glory
        [1292988] = { k = "vendor", r = "Plans: Sabatons of Glory", v = { -17 } }, -- Sabatons of Glory
        [1292983] = { k = "vendor", r = "Plans: Shoulders of Glory", v = { -17 } }, -- Shoulders of Glory
        [16990] = { k = "drop", i = 12834, r = "Plans: Arcanite Champion", t = { "Drop: Goraluk Anvilcrack (Blackrock Spire)" }, pr = 12790 }, -- Arcanite Champion
        [16994] = { k = "drop", i = 12838, r = "Plans: Arcanite Reaper", t = { "Drop: Bannok Grimaxe (Blackrock Spire) 5%" }, pr = 12784 }, -- Arcanite Reaper
        [1252367] = { k = "unknown", r = "Plans: Bagh Nakh" }, -- Bagh Nakh
        [23638] = { k = "vendor", i = 19208, r = "Plans: Black Amnesty", v = { -8 }, p = "7 gold", pr = 19166 }, -- Black Amnesty
        [27589] = { k = "drop", i = 22220, r = "Plans: Black Grasp of the Destroyer", t = { "Drop: Moam (Ruins of Ahn'Qiraj) 15%" } }, -- Black Grasp of the Destroyer
        [23639] = { k = "vendor", i = 19209, r = "Plans: Blackfury", v = { -8 }, p = "7 gold", pr = 19167 }, -- Blackfury
        [24136] = { k = "vendor", i = 19776, r = "Plans: Bloodsoul Breastplate", v = { 14921 }, p = "5 gold", pr = 19690 }, -- Bloodsoul Breastplate
        [24138] = { k = "vendor", i = 19778, r = "Plans: Bloodsoul Gauntlets", v = { 14921 }, p = "5 gold", pr = 19692 }, -- Bloodsoul Gauntlets
        [24137] = { k = "vendor", i = 19777, r = "Plans: Bloodsoul Shoulders", v = { 14921 }, p = "5 gold", pr = 19691 }, -- Bloodsoul Shoulders
        [1252350] = { k = "unknown", r = "Plans: Breastplate of Salvation" }, -- Breastplate of Salvation
        [1252347] = { k = "unknown", r = "Plans: Champion's Legplates" }, -- Champion's Legplates
        [24399] = { k = "vendor", i = 20040, r = "Plans: Dark Iron Boots", v = { -8 }, p = "8 gold", pr = 20039 }, -- Dark Iron Boots
        [20897] = { k = "vendor", i = 17060, r = "Plans: Dark Iron Destroyer", v = { -8 }, p = "22 gold", pr = 17016 }, -- Dark Iron Destroyer
        [23637] = { k = "vendor", i = 19207, r = "Plans: Dark Iron Gauntlets", v = { -8 }, p = "8 gold", pr = 19164 }, -- Dark Iron Gauntlets
        [23636] = { k = "vendor", i = 19206, r = "Plans: Dark Iron Helm", v = { -8 }, p = "6 gold", pr = 19148 }, -- Dark Iron Helm
        [20876] = { k = "vendor", i = 17052, r = "Plans: Dark Iron Leggings", v = { -8 }, p = "18 gold", pr = 17013 }, -- Dark Iron Leggings
        [20890] = { k = "vendor", i = 17059, r = "Plans: Dark Iron Reaver", v = { -8 }, p = "22 gold", pr = 17015 }, -- Dark Iron Reaver
        [24914] = { k = "object", i = 20554, r = "Plans: Darkrune Breastplate", t = { "Object: Decoded True Believer Clippings" }, pr = 20550 }, -- Darkrune Breastplate
        [24912] = { k = "object", i = 20553, r = "Plans: Darkrune Gauntlets", t = { "Object: Decoded True Believer Clippings" }, pr = 20549 }, -- Darkrune Gauntlets
        [24913] = { k = "drop", i = 20555, r = "Plans: Darkrune Helm", t = { "Drops in Silithus" }, pr = 20551 }, -- Darkrune Helm
        [24139] = { k = "vendor", i = 19779, r = "Plans: Darksoul Breastplate", v = { 14921 }, p = "5 gold", pr = 19693 }, -- Darksoul Breastplate
        [24140] = { k = "vendor", i = 19780, r = "Plans: Darksoul Leggings", v = { 14921 }, p = "5 gold", pr = 19694 }, -- Darksoul Leggings
        [24141] = { k = "vendor", i = 19781, r = "Plans: Darksoul Shoulders", v = { 14921 }, p = "5 gold", pr = 19695 }, -- Darksoul Shoulders
        [16745] = { k = "quest", i = 12727, r = "Plans: Enchanted Thorium Breastplate", t = { "Quest: Enchanted Thorium Platemail: Volume I" }, pr = 12618 }, -- Enchanted Thorium Breastplate
        [16742] = { k = "quest", i = 12725, r = "Plans: Enchanted Thorium Helm", t = { "Quest: Enchanted Thorium Platemail: Volume III" }, pr = 12620 }, -- Enchanted Thorium Helm
        [16744] = { k = "quest", i = 12726, r = "Plans: Enchanted Thorium Leggings", t = { "Quest: Enchanted Thorium Platemail: Volume II" }, pr = 12619 }, -- Enchanted Thorium Leggings
        [1252344] = { k = "favor,vendor", r = "Plans: Enriched Thorium Breastplate", v = { -10, -11 }, f = 120 }, -- Enriched Thorium Breastplate
        [1252346] = { k = "favor,vendor", r = "Plans: Enriched Thorium Helm", v = { -10, -11 }, f = 120 }, -- Enriched Thorium Helm
        [1252345] = { k = "favor,vendor", r = "Plans: Enriched Thorium Leggings", v = { -10, -11 }, f = 120 }, -- Enriched Thorium Leggings
        [20873] = { k = "vendor", i = 17053, r = "Plans: Fiery Chain Shoulders", v = { -8 }, p = "20 gold", pr = 16988 }, -- Fiery Chain Shoulders
        [16992] = { k = "drop", i = 12836, r = "Plans: Frostguard", t = { "Drops in Western Plaguelands" }, pr = 12797 }, -- Frostguard
        [23633] = { k = "vendor", i = 19205, r = "Plans: Gloves of the Dawn", v = { 11536, 10856, 10857 }, p = "4 gold", pr = 19057 }, -- Gloves of the Dawn
        [16988] = { k = "drop", i = 12833, r = "Plans: Hammer of the Titans", t = { "Drop: Maleki the Pallid (Stratholme) 6%" }, pr = 12796 }, -- Hammer of the Titans
        [16995] = { k = "drop", i = 12839, r = "Plans: Heartseeker", t = { "Drop: Cannon Master Willey (Stratholme) 6%" }, pr = 12783 }, -- Heartseeker
        [28244] = { k = "unknown", i = 22705, r = "Plans: Icebane Bracers" }, -- Icebane Bracers
        [28242] = { k = "unknown", i = 22703, r = "Plans: Icebane Breastplate" }, -- Icebane Breastplate
        [28243] = { k = "unknown", i = 22704, r = "Plans: Icebane Gauntlets" }, -- Icebane Gauntlets
        [27586] = { k = "vendor", i = 22219, r = "Plans: Jagged Obsidian Shield", v = { -18 }, p = "5 gold", pr = 22198 }, -- Jagged Obsidian Shield
        [1252368] = { k = "favor,vendor", r = "Plans: Legionite Glaive", v = { -10, -11 }, f = 120 }, -- Legionite Glaive
        [16729] = { k = "drop", i = 12717, r = "Plans: Lionheart Helm", t = { "Drop: Blackhand Elite (Blackrock Spire) 0.02%; Blackhand Iron Guard (Blackrock Spire) 0.02% +5 more" }, pr = 12640 }, -- Lionheart Helm
        [1252349] = { k = "unknown", r = "Plans: Martyr's Legplates" }, -- Martyr's Legplates
        [16993] = { k = "drop", i = 12837, r = "Plans: Masterwork Stormhammer", t = { "Drop: Goraluk Anvilcrack (Blackrock Spire)" }, pr = 12794 }, -- Masterwork Stormhammer
        [27590] = { k = "vendor", i = 22221, r = "Plans: Obsidian Mail Tunic", v = { -18 }, p = "8 gold", pr = 22191 }, -- Obsidian Mail Tunic
        [27830] = { k = "drop", i = 22390, r = "Plans: Persuader", t = { "Drop: Bony Construct (Naxxramas) 0.03%; Ancient Core Hound (Molten Core) 0.02% +6 more" }, pr = 22384 }, -- Persuader
        [27832] = { k = "drop", i = 22389, r = "Plans: Sageblade", t = { "Drop: Razzashi Broodwidow (Zul'Gurub) 0.03%; Risen Deathknight (Naxxramas) 0.03% +5 more" }, pr = 22383 }, -- Sageblade
        [1252348] = { k = "unknown", r = "Plans: Stalwart Helm" }, -- Stalwart Helm
        [1252366] = { k = "unknown", r = "Plans: Stormcarver" }, -- Stormcarver
        [16741] = { k = "drop", i = 12720, r = "Plans: Stronghold Gauntlets", t = { "Drop: Araj the Summoner (Western Plaguelands) 0.06%; Dreadlord (Blasted Lands) 0.06%" }, pr = 12639 }, -- Stronghold Gauntlets
        [27587] = { k = "drop", i = 22222, r = "Plans: Thick Obsidian Breastplate", t = { "Drop: The Prophet Skeram (Ahn'Qiraj Temple) 15%" } }, -- Thick Obsidian Breastplate
        [27829] = { k = "drop", i = 22388, r = "Plans: Titanic Leggings", t = { "Drop: Hive'Zora Reaver (Silithus) 0.02%" } }, -- Titanic Leggings
        [27585] = { k = "unknown" }, -- Heavy Obsidian Belt
        [27588] = { k = "unknown" }, -- Light Obsidian Belt
        [21161] = { k = "quest", i = 18592, r = "Plans: Sulfuron Hammer", t = { "Quest: A Binding Contract" }, pr = 17193 }, -- Sulfuron Hammer
        [16986] = { k = "unknown" }, -- Blood Talon
        [16987] = { k = "unknown" }, -- Darkspear
    },
    ["Enchanting"] = {
        ["name:enchant chest - minor intellect"] = { k = "drop,vendor", v = { 4228, 5158 }, t = { "Drop: Carnivous the Breaker (Darkshore) 0.07%" } }, -- Enchant Chest - Minor Intellect
        ["name:enchant bracer - minor spirit"] = { k = "drop", t = { "Drop: Mugglefin (Ashenvale) 0.56%; Apothecary Berard (Silverpine Forest) 0.28% +1 more" } }, -- Enchant Bracer - Minor Spirit
        ["name:enchant bracer - minor intellect"] = { k = "drop", t = { "Drop: Vile Fin Tidehunter (Silverpine Forest) 0.09%" } }, -- Enchant Bracer - Minor Intellect
        ["name:enchant bracer - minor strength"] = { k = "drop", t = { "Drop: Wild Buck (Ashenvale) 0.99%; Cannoneer Whessan (The Barrens) 0.18% +1 more" } }, -- Enchant Bracer - Minor Strength
        ["name:enchant chest - lesser intellect"] = { k = "vendor", v = { 3346, 5757 } }, -- Enchant Chest - Lesser Intellect
        ["name:enchant cloak - minor protection"] = { k = "unknown" }, -- Enchant Cloak - Minor Protection
        ["name:enchant bracer - minor healing power"] = { k = "unknown" }, -- Enchant Bracer - Minor Healing Power
        ["name:enchant weapon - minor beastslayer"] = { k = "drop", t = { "Drop: Takk the Leaper (The Barrens) 0.36%; Firecaller Radison (Darkshore) 0.3% +1 more" } }, -- Enchant Weapon - Minor Beastslayer
        ["name:enchant 2h weapon - lesser intellect"] = { k = "vendor", v = { 5158, 3346 } }, -- Enchant 2H Weapon - Lesser Intellect
        ["name:enchant 2h weapon - lesser spirit"] = { k = "drop", t = { "Drop: Lord Condar (Loch Modan) 0.4%; Foreman Rigger (Stonetalon Mountains) 0.3% +1 more" } }, -- Enchant 2H Weapon - Lesser Spirit
        ["name:enchant cloak - minor agility"] = { k = "drop,vendor", v = { 3954, 12043 }, t = { "Drop: Mist Howler (Ashenvale) 0.46%; Taskmaster Whipfang (Stonetalon Mountains) 0.28% +1 more" } }, -- Enchant Cloak - Minor Agility
        ["name:enchant shield - lesser protection"] = { k = "drop", t = { "Drop: Lake Thresher (Redridge Mountains) 0.36%; Apothecary Berard (Silverpine Forest) 0.18% +1 more" } }, -- Enchant Shield - Lesser Protection
        ["name:enchant bracer - lesser spirit"] = { k = "drop", t = { "Drop: Azzere the Skyblade (The Barrens) 0.16%; Gatekeeper Kordurus (Stonetalon Mountains) 0.16% +1 more" } }, -- Enchant Bracer - Lesser Spirit
        ["name:enchant boots - minor agility"] = { k = "vendor", v = { 3537, 3012 } }, -- Enchant Boots - Minor Agility
        [7863] = { k = "unknown" }, -- Enchant Boots - Minor Stamina
        ["name:enchant cloak - lesser shadow resistance"] = { k = "drop", t = { "Drop: Sister Riven (Stonetalon Mountains) 0.26%; Holdout Warrior (Dun Morogh) 0.16% +1 more" } }, -- Enchant Cloak - Lesser Shadow Resistance
        ["name:enchant weapon - insight"] = { k = "favor,vendor", v = { -19, -20 }, f = 45 }, -- Enchant Weapon - Insight
        ["name:enchant weapon - recovery"] = { k = "favor,vendor", v = { -19, -20 }, f = 45 }, -- Enchant Weapon - Recovery
        ["name:enchant weapon - revelation"] = { k = "favor,vendor", v = { -19, -20 }, f = 45 }, -- Enchant Weapon - Revelation
        ["name:enchant bracer - lesser agility"] = { k = "vendor", v = { -5 } }, -- Enchant Bracer - Lesser Agility
        ["name:enchant bracer - lesser strength"] = { k = "vendor", v = { 3954, 12043 } }, -- Enchant Bracer - Lesser Strength
        ["name:enchant gloves - fishing"] = { k = "drop", t = { "Drop: Torn Fin Muckdweller (Hillsbrad Foothills) 2.18%; Torn Fin Oracle (Hillsbrad Foothills) 2.04% +1 more" } }, -- Enchant Gloves - Fishing
        ["name:enchant gloves - herbalism"] = { k = "drop", t = { "Drop: Blackened Ancient (Stonetalon Mountains) 2.44%; Withered Ancient (Ashenvale) 2.16% +1 more" } }, -- Enchant Gloves - Herbalism
        ["name:enchant gloves - mining"] = { k = "drop", t = { "Drop: Dark Iron Saboteur (Wetlands) 2.5%; Dark Iron Tunneler (Wetlands) 2.44% +1 more" } }, -- Enchant Gloves - Mining
        ["name:enchant bracer - lesser deflection"] = { k = "vendor", v = { 2821, 2381 } }, -- Enchant Bracer - Lesser Deflection
        ["name:enchant weapon - lesser beastslayer"] = { k = "drop", t = { "Drop: Morbent Fel (Duskwood) 0.1%; Taneel Darkwood (Ashenvale) 0.1% +1 more" } }, -- Enchant Weapon - Lesser Beastslayer
        ["name:enchant weapon - lesser elemental slayer"] = { k = "drop", t = { "Drop: Noxious Flayer (Dustwallow Marsh) 0.99%; Horde Grunt (Ashenvale) 0.08% +1 more" } }, -- Enchant Weapon - Lesser Elemental Slayer
        ["name:enchant boots - lesser spirit"] = { k = "drop", t = { "Drop: Ruul Onestone (Arathi Highlands) 0.47%; Khan Shaka (Desolace) 0.16% +1 more" } }, -- Enchant Boots - Lesser Spirit
        ["name:enchant weapon - winter's might"] = { k = "unknown" }, -- Enchant Weapon - Winter's Might
        ["name:enchant bracer - agility"] = { k = "unknown" }, -- Enchant Bracer - Agility
        ["name:enchant shield - lesser block"] = { k = "drop", t = { "Drop: Bloodscalp Hunter (Stranglethorn Vale) 0.02%; Boulderfist Shaman (Arathi Highlands) 0.02% +1 more" } }, -- Enchant Shield - Lesser Block
        ["name:enchant gloves - skinning"] = { k = "drop", t = { "Drop: Witherbark Headhunter (Arathi Highlands) 2.12%; Witherbark Shadow Hunter (Arathi Highlands) 2.06% +1 more" } }, -- Enchant Gloves - Skinning
        ["name:enchant bracer - lesser healing power"] = { k = "vendor", v = { -5 } }, -- Enchant Bracer - Lesser Healing Power
        ["name:enchant necklace - agility"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Necklace - Agility
        ["name:enchant necklace - deflection"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Necklace - Deflection
        ["name:enchant necklace - healing power"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Necklace - Healing Power
        ["name:enchant necklace - spell power"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Necklace - Spell Power
        ["name:enchant necklace - strength"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Necklace - Strength
        ["name:enchant 2h weapon - lesser agility"] = { k = "unknown" }, -- Enchant 2H Weapon - Lesser Agility
        ["name:enchant shield - stamina"] = { k = "drop", t = { "Drop: Caretaker Alaric (Arathi Highlands) 0.28%; Mosh'Ogg Lord (Stranglethorn Vale) 0.14% +1 more" } }, -- Enchant Shield - Stamina
        ["name:enchant gloves - advanced mining"] = { k = "drop", t = { "Drop: Venture Co. Strip Miner (Stranglethorn Vale) 4%" } }, -- Enchant Gloves - Advanced Mining
        ["name:enchant chest - absorption"] = { k = "favor,vendor", v = { -19, -20 }, f = 120 }, -- Enchant Chest - Absorption
        ["name:enchant 2h weapon - lesser strength"] = { k = "unknown" }, -- Enchant 2H Weapon - Lesser Strength
        ["name:enchant bracer - greater spirit"] = { k = "drop", t = { "Drop: Deepstrider Searcher (Desolace) 0.16%; Ambassador Malcin (The Barrens) 0.12% +1 more" } }, -- Enchant Bracer - Greater Spirit
        ["name:enchant cloak - lesser agility"] = { k = "drop", t = { "Drop: Syndicate Assassin (Alterac Mountains) 2%; Wastewander Assassin (Tanaris) 1.98%" } }, -- Enchant Cloak - Lesser Agility
        ["name:enchant gloves - advanced herbalism"] = { k = "drop", t = { "Drop: Swampwalker (Swamp of Sorrows) 2.08%; Molt Thorn (Swamp of Sorrows) 1.9% +1 more" } }, -- Enchant Gloves - Advanced Herbalism
        ["name:enchant weapon - demonslaying"] = { k = "drop", t = { "Drop: Emerald Ooze (The Hinterlands) 0.24%; Mok'rash (Stranglethorn Vale) 0.2% +1 more" } }, -- Enchant Weapon - Demonslaying
        ["name:enchant bracer - deflection"] = { k = "vendor", v = { 4229, 989 } }, -- Enchant Bracer - Deflection
        ["name:enchant shield - frost resistance"] = { k = "drop", t = { "Drop: Terrorspark (Burning Steppes) 0.2%; Stinglasher (Feralas) 0.03% +1 more" } }, -- Enchant Shield - Frost Resistance
        ["name:enchant bracer - greater agility"] = { k = "unknown" }, -- Enchant Bracer - Greater Agility
        ["name:enchant bracer - greater stamina"] = { k = "drop", t = { "Drop: Enslaved Archaeologist (Searing Gorge) 7.7%; Death Howl (Felwood) 1.56% +1 more" } }, -- Enchant Bracer - Greater Stamina
        ["name:enchant gloves - advanced skinning"] = { k = "unknown" }, -- Enchant Gloves - Advanced Skinning
        ["name:enchant gloves - riding skill"] = { k = "drop", t = { "Drop: Blazing Elemental (Searing Gorge) 0.02%; Bloodsail Swabby (Stranglethorn Vale) 0.02% +1 more" } }, -- Enchant Gloves - Riding Skill
        ["name:enchant bracer - greater intellect"] = { k = "drop", t = { "Drop: Vilebranch Shadowcaster (The Hinterlands) 1.96%" } }, -- Enchant Bracer - Greater Intellect
        ["name:enchant boots - greater stamina"] = { k = "drop", t = { "Drop: Krellack (Silithus) 1.02%; Stegodon (Un'Goro Crater) 0.28% +1 more" } }, -- Enchant Boots - Greater Stamina
        ["name:enchant cloak - greater resistance"] = { k = "drop", t = { "Drops in Sunken Temple" } }, -- Enchant Cloak - Greater Resistance
        ["name:enchant shield - greater stamina"] = { k = "vendor", v = { 4229, 4561 } }, -- Enchant Shield - Greater Stamina
        ["name:enchant weapon - fiery weapon"] = { k = "drop", t = { "Drops in Blackrock Depths" } }, -- Enchant Weapon - Fiery Weapon
        ["name:enchant bracer - superior spirit"] = { k = "drop", t = { "Drop: Hitah'ya the Keeper (Arathi Highlands) 0.14%; Emerald Ooze (The Hinterlands) 0.12% +1 more" } }, -- Enchant Bracer - Superior Spirit
        ["name:enchant gloves - greater agility"] = { k = "drop", t = { "Drop: Legashi Rogue (Azshara) 0.9%" } }, -- Enchant Gloves - Greater Agility
        ["name:enchant boots - spirit"] = { k = "drop", t = { "Drop: Hematos (Burning Steppes) 0.74%; Spellmaw (Winterspring) 0.22% +1 more" } }, -- Enchant Boots - Spirit
        ["name:enchant chest - major stamina"] = { k = "vendor", v = { 11189 } }, -- Enchant Chest - Major Stamina
        ["name:enchant shield - superior spirit"] = { k = "drop", t = { "Drop: Scarlet Warder (Eastern Plaguelands) 0.44%" } }, -- Enchant Shield - Superior Spirit
        ["name:enchant cloak - superior defense"] = { k = "vendor", v = { 12022 } }, -- Enchant Cloak - Superior Defense
        ["name:enchant weapon - icy chill"] = { k = "drop", t = { "Drop: Anguished Highborne (Winterspring) 0.92%" } }, -- Enchant Weapon - Icy Chill
        ["name:enchant 2h weapon - strength"] = { k = "unknown" }, -- Enchant 2H Weapon - Strength
        ["name:enchant 2h weapon - agility"] = { k = "vendor", v = { 11557 } }, -- Enchant 2H Weapon - Agility
        ["name:enchant bracer - mana regeneration"] = { k = "vendor", v = { 11536, 10856 } }, -- Enchant Bracer - Mana Regeneration
        ["name:enchant chest - major intellect"] = { k = "drop", t = { "Drop: Scarlet Enchanter (Eastern Plaguelands) 1.02%" } }, -- Enchant Chest - Major Intellect
        ["name:enchant weapon - agility"] = { k = "vendor", v = { 11557 } }, -- Enchant Weapon - Agility
        ["name:enchant weapon - strength"] = { k = "vendor", v = { -8 } }, -- Enchant Weapon - Strength
        ["name:enchant gloves - lotus claw"] = { k = "unknown" }, -- Enchant Gloves - Lotus Claw
        ["name:enchant 2h weapon - superior impact"] = { k = "drop", t = { "Drops in Blackrock Spire" } }, -- Enchant 2H Weapon - Superior Impact
        ["name:enchant boots - greater agility"] = { k = "drop", t = { "Drop: Strashaz Hydra (Dustwallow Marsh) 0.29%; Verdantine Boughguard (The Hinterlands) 0.24% +1 more" } }, -- Enchant Boots - Greater Agility
        ["name:enchant bracer - superior agility"] = { k = "unknown" }, -- Enchant Bracer - Superior Agility
        ["name:enchant bracer - superior strength"] = { k = "drop", t = { "Drop: Deadwind Warlock (Blasted Lands) 0.9%" } }, -- Enchant Bracer - Superior Strength
        ["name:enchant gloves - greater strength"] = { k = "drop", t = { "Drops in Blackrock Spire" } }, -- Enchant Gloves - Greater Strength
        ["name:enchant weapon - unholy weapon"] = { k = "drop", t = { "Drops in Stratholme" } }, -- Enchant Weapon - Unholy Weapon
        ["name:enchant 2h weapon - major intellect"] = { k = "drop", t = { "Drops in Stratholme" } }, -- Enchant 2H Weapon - Major Intellect
        ["name:enchant 2h weapon - major spirit"] = { k = "drop", t = { "Drops in Scholomance" } }, -- Enchant 2H Weapon - Major Spirit
        ["name:enchant 2h weapon - mighty healing power"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant 2H Weapon - Mighty Healing Power
        ["name:enchant 2h weapon - mighty spell power"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant 2H Weapon - Mighty Spell Power
        ["name:enchant 2h weapon - spellblasting"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant 2H Weapon - Spellblasting
        ["name:enchant bracer - greater spellpower"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Bracer - Greater Spellpower
        ["name:enchant bracer - healing power"] = { k = "vendor", v = { 11536, 10856 } }, -- Enchant Bracer - Healing Power
        ["name:enchant bracer - superior deflection"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Bracer - Superior Deflection
        ["name:enchant bracer - superior intellect"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Bracer - Superior Intellect
        ["name:enchant bracer - superior stamina"] = { k = "drop", t = { "Drop: Nathanos Blightcaller (Eastern Plaguelands) 1.14%; Demetria (Eastern Plaguelands) 1.06% +1 more" } }, -- Enchant Bracer - Superior Stamina
        ["name:enchant chest - greater stats"] = { k = "drop", t = { "Drop: Hive'Regal Hive Lord (Silithus) 0.02%" } }, -- Enchant Chest - Greater Stats
        ["name:enchant cloak - agility"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Cloak - Agility
        ["name:enchant cloak - dodge"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Cloak - Dodge
        ["name:enchant cloak - greater fire resistance"] = { k = "vendor", v = { 15419 } }, -- Enchant Cloak - Greater Fire Resistance
        ["name:enchant cloak - greater nature resistance"] = { k = "vendor", v = { 15419 } }, -- Enchant Cloak - Greater Nature Resistance
        ["name:enchant cloak - stealth"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Cloak - Stealth
        ["name:enchant cloak - subtlety"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple" } }, -- Enchant Cloak - Subtlety
        ["name:enchant gloves - arcane power"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Gloves - Arcane Power
        ["name:enchant gloves - fire power"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Gloves - Fire Power
        ["name:enchant gloves - frost power"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Gloves - Frost Power
        ["name:enchant gloves - healing power"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Gloves - Healing Power
        ["name:enchant gloves - holy power"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Gloves - Holy Power
        ["name:enchant gloves - natural power"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Gloves - Natural Power
        ["name:enchant gloves - shadow power"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Gloves - Shadow Power
        ["name:enchant gloves - superior agility"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple, Ruins of Ahn'Qiraj" } }, -- Enchant Gloves - Superior Agility
        ["name:enchant gloves - superior strength"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Gloves - Superior Strength
        ["name:enchant gloves - threat"] = { k = "drop", t = { "Drops in Ahn'Qiraj Temple" } }, -- Enchant Gloves - Threat
        ["name:enchant off-hand - wisdom"] = { k = "favor,vendor", v = { -19, -20 }, f = 240 }, -- Enchant Off-Hand - Wisdom
        ["name:enchant weapon - crusader"] = { k = "drop", t = { "Drop: Scarlet Spellbinder (Western Plaguelands) 0.75%" } }, -- Enchant Weapon - Crusader
        ["name:enchant weapon - healing power"] = { k = "drop", t = { "Drops in Molten Core" } }, -- Enchant Weapon - Healing Power
        ["name:enchant weapon - lifestealing"] = { k = "drop", t = { "Drops in Scholomance" } }, -- Enchant Weapon - Lifestealing
        ["name:enchant weapon - mighty intellect"] = { k = "vendor", v = { -8 } }, -- Enchant Weapon - Mighty Intellect
        ["name:enchant weapon - mighty spirit"] = { k = "vendor", v = { -8 } }, -- Enchant Weapon - Mighty Spirit
        ["name:enchant weapon - spell power"] = { k = "drop", t = { "Drops in Molten Core" } }, -- Enchant Weapon - Spell Power
        ["name:enchant weapon - superior striking"] = { k = "drop", t = { "Drops in Blackrock Spire" } }, -- Enchant Weapon - Superior Striking
    },
    ["Engineering"] = {
        [1266893] = { k = "favor,vendor", r = "Schematic: SAF-T Tabs", v = { -21, -22 }, f = 45, pr = 260784 }, -- SAF-T Tabs
        [1266905] = { k = "favor,vendor", r = "Schematic: SAF-T Dynamite", v = { -21, -22 }, f = 45, pr = 260792 }, -- SAF-T Dynamite
        [1266906] = { k = "favor,vendor", r = "Schematic: SAF-T Copper Bomb", v = { -21, -22 }, f = 45, pr = 260793 }, -- SAF-T Copper Bomb
        [1302161] = { k = "quest", r = "Schematic: Harvester Override Signalcaster", t = { "Quest: Harvesting the Harvesters" }, pr = 277132 }, -- Harvester Override Signalcaster
        [3928] = { k = "world", i = 4408, r = "Schematic: Mechanical Squirrel", t = { "World drop, mobs level 5–25" }, pr = 4401 }, -- Mechanical Squirrel Box
        [1317958] = { k = "favor,vendor", r = "Schematic: Satchel of Copper Bombs", v = { -21, -22 }, f = 45 }, -- Satchel of Copper Bombs
        [1266907] = { k = "favor,vendor", r = "Schematic: EZ-Thro Wrap", v = { -21, -22 }, f = 45, pr = 260794 }, -- EZ-Thro Wrap
        [8339] = { k = "drop", i = 6716, r = "Schematic: EZ-Thro Dynamite", t = { "Drop: Mystlash Flayer (Ashenvale) 0.66%; Swinegart Spearhide (The Barrens) 0.54% +1 more" }, pr = 6714 }, -- Ez-Thro Dynamite
        [3933] = { k = "drop", i = 4409, r = "Schematic: Small Seaforium Charge", t = { "Drop: Mystlash Flayer (Ashenvale) 1.3%; Wild Buck (Ashenvale) 0.99% +1 more" }, pr = 4367 }, -- Small Seaforium Charge
        [3939] = { k = "vendor", i = 13309, r = "Schematic: Lovingly Crafted Boomstick", v = { 2682, 6730 }, lim = true, p = "10 silver", pr = 4372 }, -- Lovingly Crafted Boomstick
        [3940] = { k = "drop", i = 4410, r = "Schematic: Shadow Goggles", t = { "Drop: Mystlash Flayer (Ashenvale) 0.15%; Darkslayer Mordenthal (Ashenvale) 0.13% +1 more" }, pr = 4373 }, -- Shadow Goggles
        [1293088] = { k = "drop", r = "Schematic: 9-60 Battery Pack", t = { "Drop: Crowd Pummeler 9-60 (Gnomeregan)" } }, -- 9-60 Battery Pack
        [26416] = { k = "unknown", i = 21724, r = "Schematic: Small Blue Rocket" }, -- Small Blue Rocket
        [26417] = { k = "unknown", i = 21725, r = "Schematic: Small Green Rocket" }, -- Small Green Rocket
        [1319154] = { k = "unknown", r = "Schematic: Small Purple Rocket" }, -- Small Purple Rocket
        [26418] = { k = "unknown", i = 21726, r = "Schematic: Small Red Rocket" }, -- Small Red Rocket
        [1319155] = { k = "unknown", r = "Schematic: Small White Rocket" }, -- Small White Rocket
        [1319156] = { k = "unknown", r = "Schematic: Small Yellow Rocket" }, -- Small Yellow Rocket
        [3944] = { k = "drop", i = 4411, r = "Schematic: Flame Deflector", t = { "Drop: Mekgineer Thermaplugg (Gnomeregan) 2%" }, pr = 4376 }, -- Flame Deflector
        [9269] = { k = "vendor", i = 7560, r = "Schematic: Gnomish Universal Remote", v = { 5175, 6730 }, lim = true, p = "12 silver", pr = 7506 }, -- Gnomish Universal Remote
        [1266908] = { k = "favor,vendor", r = "Schematic: EZ-Thro Copper Bomb XL", v = { -21, -22 }, f = 45, pr = 260795 }, -- EZ-Thro Copper Bomb XL
        [8895] = { k = "drop", i = 7192, r = "Schematic: Goblin Rocket Boots", t = { "Drops in Gnomeregan" }, pr = 7189 }, -- Goblin Rocket Boots
        [1263034] = { k = "vendor", r = "Blueprint: Repair Bot", v = { -4 }, p = "15 silver", pr = 279949 }, -- Repair Bot
        [1286796] = { k = "vendor", r = "Schematic: Hoof-Shaped Foot Pedal", v = { -5 }, p = "30 silver", pr = 269902 }, -- Hoof-Shaped Foot Pedal
        [3952] = { k = "vendor", i = 14639, r = "Schematic: Minor Recombobulator", v = { 2683, 2682 }, lim = true, p = "15 silver", pr = 4381 }, -- Minor Recombobulator
        [1266909] = { k = "favor,vendor", r = "Schematic: No Slip SAF-T Padding", v = { -21, -22 }, f = 45, pr = 260796 }, -- No Slip SAF-T Padding
        [1266910] = { k = "drop", r = "Schematic: SAF-T Bronze Bomb", t = { "Drop: Scarlet Scout (Tirisfal Glades)" }, pr = 260797 }, -- SAF-T Bronze Bomb
        [3954] = { k = "drop", i = 4412, r = "Schematic: Moonsight Rifle", t = { "Drop: Wandering Protector (Ashenvale) 0.3%; Lake Thresher (Redridge Mountains) 0.1% +1 more" }, pr = 4383 }, -- Moonsight Rifle
        [1266911] = { k = "unknown", r = "Schematic: SAF-T Jumbo Dynamite", pr = 260798 }, -- SAF-T Jumbo Dynamite
        [23067] = { k = "vendor", i = 18649, r = "Schematic: Blue Firework", v = { 1304, 5175 }, lim = true, p = "18 silver", pr = 9312 }, -- Blue Firework
        [23068] = { k = "vendor", i = 18648, r = "Schematic: Green Firework", v = { 2838, 3495 }, lim = true, p = "18 silver", pr = 9313 }, -- Green Firework
        [23066] = { k = "vendor", i = 18647, r = "Schematic: Red Firework", v = { 3413 }, lim = true, p = "18 silver", pr = 9318 }, -- Red Firework
        [3957] = { k = "vendor", i = 13308, r = "Schematic: Ice Deflector", v = { 2684 }, lim = true, p = "18 silver", pr = 4386 }, -- Ice Deflector
        [3959] = { k = "drop", i = 4413, r = "Schematic: Discombobulator Ray", t = { "Drop: Mekgineer Thermaplugg (Gnomeregan) 2%" }, pr = 4388 }, -- Discombobulator Ray
        [1317959] = { k = "favor,vendor", r = "Schematic: Satchel of Bronze Bombs", v = { -21, -22 }, f = 180 }, -- Satchel of Bronze Bombs
        [9273] = { k = "vendor", i = 7561, r = "Schematic: Goblin Jumper Cables", v = { 3134, 3537, 4086 }, lim = true, p = "20 silver", pr = 7148 }, -- Goblin Jumper Cables
        [3960] = { k = "drop", i = 4414, r = "Schematic: Portable Bronze Mortar", t = { "Drop: Nancy Vishas (Alterac Mountains) 0.2%; Geltharis (Ashenvale) 0.1% +1 more" }, pr = 4403 }, -- Portable Bronze Mortar
        [1266912] = { k = "favor,vendor", r = "Schematic: SAF-T Bell", v = { -21, -22 }, f = 180, pr = 260799 }, -- SAF-T Bell
        [1308180] = { k = "favor,vendor", r = "Schematic: Clanking Cord", v = { -21, -22 }, f = 180 }, -- Clanking Cord
        [1308179] = { k = "favor,vendor", r = "Schematic: Gizmo Girdle", v = { -21, -22 }, f = 180 }, -- Gizmo Girdle
        [1308178] = { k = "favor,vendor", r = "Schematic: Whimsical Waistwrap", v = { -21, -22 }, f = 180 }, -- Whimsical Waistwrap
        [26420] = { k = "unknown", i = 21727, r = "Schematic: Large Blue Rocket" }, -- Large Blue Rocket
        [26421] = { k = "unknown", i = 21728, r = "Schematic: Large Green Rocket" }, -- Large Green Rocket
        [1319157] = { k = "unknown", r = "Schematic: Large Purple Rocket" }, -- Large Purple Rocket
        [26422] = { k = "unknown", i = 21729, r = "Schematic: Large Red Rocket" }, -- Large Red Rocket
        [1319158] = { k = "unknown", r = "Schematic: Large White Rocket" }, -- Large White Rocket
        [1319159] = { k = "unknown", r = "Schematic: Large Yellow Rocket" }, -- Large Yellow Rocket
        [12587] = { k = "drop", i = 10601, r = "Schematic: Bright-Eye Goggles", t = { "Drop: Drulzegar Skraghook (Desolace) 2.1%; Darbel Montrose (Arathi Highlands) 0.7% +1 more" }, pr = 10499 }, -- Bright-Eye Goggles
        [1266913] = { k = "unknown", r = "Schematic: Shafety Sheep", pr = 260800 }, -- Shafety Sheep
        [3979] = { k = "vendor", i = 13310, r = "Schematic: Accurate Scope", v = { 2685 }, lim = true, p = "20 silver", pr = 4407 }, -- Accurate Scope
        [8243] = { k = "quest", i = 6672, r = "Schematic: Flash Bomb", t = { "Quest: Flash Bomb Recipe" }, pr = 4852 }, -- Flash Bomb
        [3966] = { k = "drop", r = "Schematic: Craftsman's Monocle", t = { "Drop: Stonard Scout (Swamp of Sorrows) 0.04%; Whirlwind Shredder (Desolace) 0.04% +1 more" }, pr = 4393 }, -- Craftsman's Monocle
        [1266914] = { k = "favor,vendor", r = "Schematic: EZ-Thro Fireproof Fuse", v = { -21, -22 }, f = 180, pr = 260801 }, -- EZ-Thro Fireproof Fuse
        [1286792] = { k = "vendor", r = "Schematic: Centaur Banner Deployment Device", v = { -5 }, p = "30 silver", pr = 269900 }, -- Centaur Banner Deployment Device
        [21940] = { k = "unknown", i = 17720, r = "Schematic: Snowmaster 9000" }, -- Snowmaster 9000
        [1266915] = { k = "unknown", r = "Schematic: EZ-Thro Bronze Mortar", pr = 260802 }, -- EZ-Thro Bronze Mortar
        [12900] = { k = "unknown" }, -- Mobile Alarm
        [3968] = { k = "drop", i = 4416, r = "Schematic: Goblin Land Mine", t = { "Drop: Lieutenant Valorcall (Arathi Highlands) 0.14%; Dying Kodo (Desolace) 0.13% +1 more" }, pr = 4395 }, -- Goblin Land Mine
        [12719] = { k = "unknown" }, -- Explosive Arrow
        [1308184] = { k = "favor,vendor", r = "Schematic: Bent Goggles", v = { -21, -22 }, f = 180 }, -- Bent Goggles
        [1308186] = { k = "favor,vendor", r = "Schematic: Dented Goggles", v = { -21, -22 }, f = 180 }, -- Dented Goggles
        [1308183] = { k = "favor,vendor", r = "Schematic: Floppy Goggles", v = { -21, -22 }, f = 180 }, -- Floppy Goggles
        [1308185] = { k = "favor,vendor", r = "Schematic: Stuckbutton Goggles", v = { -21, -22 }, f = 180 }, -- Stuckbutton Goggles
        [23069] = { k = "vendor", i = 18650, r = "Schematic: EZ-Thro Dynamite II", v = { 8131 }, lim = true, p = "50 silver", pr = 18588 }, -- Ez-Thro Dynamite II
        [1266916] = { k = "unknown", r = "Schematic: EZ-Thro Grenade", pr = 260803 }, -- EZ-Thro Grenade
        [3972] = { k = "drop", i = 4417, r = "Schematic: Large Seaforium Charge", t = { "Drop: Ambassador Malcin (The Barrens) 0.22%; Noboru the Cudgel (Swamp of Sorrows) 0.08% +1 more" }, pr = 4398 }, -- Large Seaforium Charge
        [3971] = { k = "drop,vendor", i = 7742, r = "Schematic: Gnomish Cloaking Device", v = { 6777 }, lim = true, p = "24 silver", t = { "Drop: Mekgineer Thermaplugg (Gnomeregan) 2%" }, pr = 4397 }, -- Gnomish Cloaking Device
        [3969] = { k = "vendor", i = 13311, r = "Schematic: Mechanical Dragonling", v = { 2687 }, lim = true, p = "1 gold", pr = 4396 }, -- Mechanical Dragonling
        [15633] = { k = "drop", r = "Schematic: Lil' Smoky", t = { "Drop: Crowd Pummeler 9-60 (Gnomeregan) 2%" } }, -- Lil' Smoky
        [15628] = { k = "drop", i = 11828, r = "Schematic: Pet Bombling", t = { "Drop: Mekgineer Thermaplugg (Gnomeregan) 15%" } }, -- Pet Bombling
        [12597] = { k = "vendor", i = 10602, r = "Schematic: Deadly Scope", v = { 9544, 8679 }, lim = true, p = "30 silver", pr = 10546 }, -- Deadly Scope
        [1266917] = { k = "unknown", r = "Schematic: SAF-T Casing", pr = 260804 }, -- SAF-T Casing
        [1266918] = { k = "unknown", r = "Schematic: SAF-T Bomb", pr = 260805 }, -- SAF-T Bomb
        [12607] = { k = "drop", i = 10603, r = "Schematic: Catseye Ultra Goggles", t = { "Drop: Caretaker Nevlin (Arathi Highlands) 0.26%; King Bangalash (Stranglethorn Vale) 0.06% +1 more" }, pr = 10501 }, -- Catseye Ultra Goggles
        [12614] = { k = "drop", i = 10604, r = "Schematic: Mithril Heavy-bore Rifle", t = { "Drop: General Fangferror (Azshara) 0.54%; Emerald Ooze (The Hinterlands) 0.12% +1 more" }, pr = 10510 }, -- Mithril Heavy-bore Rifle
        [1266920] = { k = "favor,vendor", r = "Schematic: Compact Critter Carrier", v = { -21, -22 }, f = 270 }, -- Compact Critter Carrier
        [26423] = { k = "unknown", i = 21730, r = "Schematic: Blue Rocket Cluster" }, -- Blue Rocket Cluster
        [26424] = { k = "unknown", i = 21731, r = "Schematic: Green Rocket Cluster" }, -- Green Rocket Cluster
        [1319160] = { k = "unknown", r = "Schematic: Purple Rocket Cluster" }, -- Purple Rocket Cluster
        [26425] = { k = "unknown", i = 21732, r = "Schematic: Red Rocket Cluster" }, -- Red Rocket Cluster
        [1319161] = { k = "unknown", r = "Schematic: White Rocket Cluster" }, -- White Rocket Cluster
        [1319162] = { k = "unknown", r = "Schematic: Yellow Rocket Cluster" }, -- Yellow Rocket Cluster
        [1266919] = { k = "favor,vendor", r = "Schematic: Emergency Field Cloak", v = { -21, -22 }, f = 270 }, -- Emergency Field Cloak
        [26442] = { k = "quest", i = 21738, r = "Schematic: Firework Launcher", t = { "Quest: Firework Launcher" }, pr = 21569 }, -- Firework Launcher
        [12616] = { k = "drop", i = 10606, r = "Schematic: Parachute Cloak", t = { "Drop: The Rot (Dustwallow Marsh) 0.85%; Venture Co. Foreman (Stranglethorn Vale) 0.14% +1 more" }, pr = 10518 }, -- Parachute Cloak
        [12615] = { k = "drop", i = 10605, r = "Schematic: Spellpower Goggles Xtreme", t = { "Drop: Prince Galen Trollbane (Arathi Highlands) 0.22%; Nagaz (Alterac Mountains) 0.06% +1 more" }, pr = 10502 }, -- Spellpower Goggles Xtreme
        [1317960] = { k = "favor,vendor", r = "Schematic: Satchel of Iron Bombs", v = { -21, -22 }, f = 270 }, -- Satchel of Iron Bombs
        [12617] = { k = "vendor", i = 10607, r = "Schematic: Deepdive Helmet", v = { 8678 }, lim = true, p = "36 silver", pr = 10506 }, -- Deepdive Helmet
        [1266921] = { k = "unknown", r = "Schematic: EZ-Thro Tru-Trigger", pr = 260808 }, -- EZ-Thro Tru-Trigger
        [1266922] = { k = "unknown", r = "Schematic: Tru-Trigger Frag Bomb", pr = 260809 }, -- Tru-Trigger Frag Bomb
        [12620] = { k = "drop", i = 10608, r = "Schematic: Sniper Scope", t = { "Drop: Thunderstomp Stegodon (Un'Goro Crater) 0.14%; Dreadmaul Ogre Mage (Blasted Lands) 0.04% +1 more" }, pr = 10548 }, -- Sniper Scope
        [1266924] = { k = "favor,vendor", r = "Schematic: Gnomish Army Knife", v = { -21, -22 }, f = 270 }, -- Gnomish Army Knife
        [23507] = { k = "vendor", i = 19027, r = "Schematic: Snake Burst Firework", v = { 14637 }, p = "50 silver", pr = 19026 }, -- Snake Burst Firework
        [12624] = { k = "vendor", i = 10609, r = "Schematic: Mithril Mechanical Dragonling", v = { 2688 }, lim = true, p = "40 silver", pr = 10576 }, -- Mithril Mechanical Dragonling
        [1266923] = { k = "favor,vendor", r = "Schematic: SAF-T Disposable Parachute", v = { -21, -22 }, f = 270 }, -- SAF-T Disposable Parachute
        [23129] = { k = "drop", i = 18661, r = "Schematic: World Enlarger", t = { "Drop: Weapon Technician (Blackrock Depths) 1.99%" }, pr = 18660 }, -- World Enlarger
        [23071] = { k = "vendor", i = 18651, r = "Schematic: Truesilver Transformer", v = { 2685 }, lim = true, p = "1 gold 20 silver", pr = 18631 }, -- Truesilver Transformer
        [23077] = { k = "vendor", i = 18652, r = "Schematic: Gyrofreeze Ice Reflector", v = { 11185 }, lim = true, p = "1 gold 20 silver", pr = 18634 }, -- Gyrofreeze Ice Reflector
        [19790] = { k = "vendor", i = 16041, r = "Schematic: Thorium Grenade", v = { 5175, 3413 }, lim = true, p = "1 gold 20 silver", pr = 15993 }, -- Thorium Grenade
        [19792] = { k = "drop", i = 16043, r = "Schematic: Thorium Rifle", t = { "Drop: Crimson Courier (Eastern Plaguelands) 0.28%; Obsidion (Searing Gorge) 0.22% +1 more" }, pr = 15995 }, -- Thorium Rifle
        [19791] = { k = "vendor", i = 16042, r = "Schematic: Thorium Widget", v = { 5175, 3413 }, lim = true, p = "1 gold 20 silver", pr = 15994 }, -- Thorium Widget
        [1317270] = { k = "unknown", r = "Schematic: Unsanctified Grenade", pr = 284869 }, -- Unsanctified Grenade
        [23096] = { k = "drop", i = 18654, r = "Schematic: Gnomish Alarm-O-Bot", t = { "Drop: Weapon Technician (Blackrock Depths) 1.89%" }, pr = 18645 }, -- Gnomish Alarm-O-Bot
        [23078] = { k = "drop", i = 18653, r = "Schematic: Goblin Jumper Cables XL", t = { "Drop: Plugger Spazzring (Blackrock Depths)" }, pr = 18587 }, -- Goblin Jumper Cables XL
        [19793] = { k = "drop", i = 16044, r = "Schematic: Lifelike Mechanical Toad", t = { "Drop: Angerclaw Grizzly (Felwood) 0.02%; Anguished Highborne (Winterspring) 0.02% +1 more" }, pr = 15996 }, -- Lifelike Mechanical Toad
        [23486] = { k = "unknown" }, -- Dimensional Ripper - Everlook
        [23489] = { k = "unknown" }, -- Ultrasafe Transporter: Gadgetzan
        [19794] = { k = "drop", i = 16045, r = "Schematic: Spellpower Goggles Xtreme Plus", t = { "Drop: Spitelash Siren (Azshara) 0.8%" }, pr = 15999 }, -- Spellpower Goggles Xtreme Plus
        [1266925] = { k = "favor,vendor", r = "Schematic: Loot-A-Rang", v = { -21, -22 }, f = 270 }, -- Loot-A-Rang
        [1266926] = { k = "unknown", r = "Schematic: SAF-T Tube", pr = 260813 }, -- SAF-T Tube
        [26426] = { k = "unknown", i = 21733, r = "Schematic: Large Blue Rocket Cluster" }, -- Large Blue Rocket Cluster
        [26427] = { k = "unknown", i = 21734, r = "Schematic: Large Green Rocket Cluster" }, -- Large Green Rocket Cluster
        [1319163] = { k = "unknown", r = "Schematic: Large Purple Rocket Cluster" }, -- Large Purple Rocket Cluster
        [26428] = { k = "unknown", i = 21735, r = "Schematic: Large Red Rocket Cluster" }, -- Large Red Rocket Cluster
        [1319164] = { k = "unknown", r = "Schematic: Large White Rocket Cluster" }, -- Large White Rocket Cluster
        [1319165] = { k = "unknown", r = "Schematic: Large Yellow Rocket Cluster" }, -- Large Yellow Rocket Cluster
        [23080] = { k = "vendor", i = 18656, r = "Schematic: Powerful Seaforium Charge", v = { 11185 }, lim = true, p = "1 gold 60 silver", pr = 18594 }, -- Powerful Seaforium Charge
        [1266927] = { k = "unknown", r = "Schematic: SAF-T Clever Dynamite", pr = 260814 }, -- SAF-T Clever Dynamite
        [23079] = { k = "object", i = 18655, r = "Schematic: Major Recombobulator", t = { "Object: Gordok Tribute (Dire Maul)" }, pr = 18637 }, -- Major Recombobulator
        [19796] = { k = "drop", i = 16048, r = "Schematic: Dark Iron Rifle", t = { "Drop: Doomforge Craftsman (Blackrock Depths) 1.8%" }, pr = 16004 }, -- Dark Iron Rifle
        [26443] = { k = "quest", i = 21737, r = "Schematic: Cluster Launcher", t = { "Quest: Cluster Launcher" }, pr = 21570 }, -- Cluster Launcher
        [19814] = { k = "vendor", i = 16046, r = "Schematic: Masterwork Target Dummy", v = { 11185 }, lim = true, p = "1 gold 60 silver", pr = 16023 }, -- Masterwork Target Dummy
        [28327] = { k = "quest", i = 22729, r = "Schematic: Steam Tonk Controller", t = { "Quest: 40 Tickets - Schematic: Steam Tonk Controller" }, pr = 22728 }, -- Steam Tonk Controller
        [19795] = { k = "vendor", i = 16047, r = "Schematic: Thorium Tube", v = { 11185 }, lim = true, p = "1 gold 60 silver", pr = 16000 }, -- Thorium Tube
        [1266928] = { k = "unknown", r = "Schematic: EZ-Thro Shell", pr = 260815 }, -- EZ-Thro Shell
        [1317961] = { k = "favor,vendor", r = "Schematic: Satchel of Dark Iron Bombs", v = { -21, -22 }, f = 270 }, -- Satchel of Dark Iron Bombs
        [1266929] = { k = "unknown", r = "Schematic: EZ-Thro Thorium Grenade", pr = 260816 }, -- EZ-Thro Thorium Grenade
        [19799] = { k = "drop", i = 16049, r = "Schematic: Dark Iron Bomb", t = { "Drop: Weapon Technician (Blackrock Depths) 1.03%" }, pr = 16005 }, -- Dark Iron Bomb
        [19815] = { k = "vendor", i = 16050, r = "Schematic: Delicate Arcanite Converter", v = { 11185 }, lim = true, p = "2 gold", pr = 16006 }, -- Delicate Arcanite Converter
        [19800] = { k = "drop", i = 16051, r = "Schematic: Thorium Shells", t = { "Drop: Doomguard Commander (Blasted Lands) 0.24%; Hive'Ashi Swarmer (Silithus) 0.1% +1 more" }, pr = 15997 }, -- Thorium Shells
        [23081] = { k = "drop", i = 18657, r = "Schematic: Hyper-Radiant Flame Reflector", t = { "Drop: Solakar Flamewreath (Blackrock Spire)" }, pr = 18638 }, -- Hyper-Radiant Flame Reflector
        [19825] = { k = "drop", r = "Schematic: Master Engineer's Goggles", t = { "Drop: Doomforge Arcanasmith (Blackrock Depths) 0.7%" }, pr = 16008 }, -- Master Engineer's Goggles
        [19819] = { k = "drop", i = 16052, r = "Schematic: Voice Amplification Modulator", t = { "Drop: Crimson Inquisitor (Stratholme)" }, pr = 16009 }, -- Voice Amplification Modulator
        [1263083] = { k = "unknown", r = "Blueprint: Anarchist's Workbench", pr = 279989 }, -- Anarchist's Workbench
        [1293849] = { k = "unknown", r = "Schematic: Swiftfeather Arrow" }, -- Swiftfeather Arrow
        [1293850] = { k = "unknown", r = "Schematic: Swiftstrike Shot" }, -- Swiftstrike Shot
        [1306547] = { k = "unknown", r = "Schematic: Hyper Deluxe Sniper Rifle Mk XVII" }, -- Hyper Deluxe Sniper Rifle Mk XVII
        [1306546] = { k = "unknown", r = "Schematic: SAF-T Ultra Precision Scope" }, -- SAF-T Ultra Precision Scope
        [19831] = { k = "drop", i = 16055, r = "Schematic: Arcane Bomb", t = { "Drop: Cyclone Warrior (Silithus) 0.09%; Hive'Zora Waywatcher (Silithus) 0.04% +1 more" }, pr = 16040 }, -- Arcane Bomb
        [19830] = { k = "drop", i = 16054, r = "Schematic: Arcanite Dragonling", t = { "Drop: Cobalt Mageweaver (Winterspring) 0.78%" }, pr = 16022 }, -- Arcanite Dragonling
        [22793] = { k = "drop", i = 18290, r = "Schematic: Biznicks 247x128 Accurascope", t = { "Drops in Molten Core" } }, -- Biznicks 247x128 Accurascope
        [24356] = { k = "vendor", i = 20000, r = "Schematic: Bloodvine Goggles", v = { 14921 }, p = "12 gold", pr = 19999 }, -- Bloodvine Goggles
        [24357] = { k = "vendor", i = 20001, r = "Schematic: Bloodvine Lens", v = { 14921 }, p = "5 gold", pr = 19998 }, -- Bloodvine Lens
        [22795] = { k = "drop", i = 18292, r = "Schematic: Core Marksman Rifle", t = { "Drops in Molten Core" } }, -- Core Marksman Rifle
        [1266936] = { k = "vendor", r = "Schematic: Dimensional Transporter: Mt. Hyjal", v = { -16 }, p = "10 gold", pr = 260823 }, -- Dimensional Transporter - Mt. Hyjal
        [1266934] = { k = "unknown", r = "Schematic: EZ and SAF Field Transporter: Mt. Hyjal", pr = 260821 }, -- EZ and SAF Field Transporter: Mt. Hyjal
        [1266930] = { k = "unknown", r = "Schematic: EZ-Thro Dark Bomb", pr = 260817 }, -- EZ-Thro Dark Bomb
        [1266932] = { k = "unknown", r = "Schematic: EZ-Thro Field Transporter: Gadgetzan", pr = 260819 }, -- EZ-Thro Field Transporter: Gadgetzan
        [1266942] = { k = "unknown", r = "Schematic: EZ-Thro Magnetic Displacer" }, -- EZ-Thro Magnetic Displacer
        [1266931] = { k = "unknown", r = "Schematic: EZ-Thro Mana Bomb", pr = 260818 }, -- EZ-Thro Mana Bomb
        [22704] = { k = "unknown", i = 18235, r = "Schematic: Field Repair Bot 74A" }, -- Field Repair Bot 74A
        [19833] = { k = "drop", i = 16056, r = "Schematic: Flawless Arcanite Rifle", t = { "Drop: Mossflayer Shadowhunter (Eastern Plaguelands) 1%" }, pr = 16007 }, -- Flawless Arcanite Rifle
        [22797] = { k = "drop", i = 18291, r = "Schematic: Force Reactive Disk", t = { "Drops in Molten Core" } }, -- Force Reactive Disk
        [1266937] = { k = "favor,vendor", r = "Schematic: Gnomish Poultryizer", v = { -21, -22 }, f = 360 }, -- Gnomish Poultryizer
        [1266939] = { k = "unknown", r = "Schematic: Gnomish Weather Machine" }, -- Gnomish Weather Machine NYI
        [1266933] = { k = "unknown", r = "Schematic: SAF-T Emergency Ripper: Everlook", pr = 260820 }, -- SAF-T Emergency Ripper: Everlook
        [1266941] = { k = "unknown", r = "Schematic: SAF-T Nitro Boosts" }, -- SAF-T Nitro Boosts
        [1266943] = { k = "unknown", r = "Schematic: SAF-T Teleport" }, -- SAF-T Teleport
        [1266940] = { k = "favor,vendor", r = "Schematic: Stealthman 52", v = { -21, -22 }, f = 360 }, -- Stealthman 52
        [23082] = { k = "drop", i = 18658, r = "Schematic: Ultra-Flash Shadow Reflector", t = { "Drop: Crimson Inquisitor (Stratholme)" }, pr = 18639 }, -- Ultra-Flash Shadow Reflector
        [1266938] = { k = "favor,vendor", r = "Schematic: Ultralight Goblin Glider", v = { -21, -22 }, f = 360 }, -- Ultralight Goblin Glider
        [1266935] = { k = "favor,vendor", r = "Schematic: Ultrasafe Rechargeable Battery", v = { -21, -22 }, f = 360 }, -- Ultrasafe Rechargeable Battery
        [26011] = { k = "unknown" }, -- Tranquil Mechanical Yeti
    },
    ["Leatherworking"] = {
        [1302604] = { k = "quest,vendor", r = "Pattern: Light Leather Reagent Bag", v = { 4225 }, p = "1 silver 50 copper", t = { "Quest: Beasts of Thunder Ridge" }, pr = 277715 }, -- Light Leather Reagent Bag
        [9064] = { k = "world", i = 7288, r = "Pattern: Rugged Leather Pants", t = { "World drop, mobs level 5–25" }, pr = 7280 }, -- Rugged Leather Pants
        [1255146] = { k = "vendor", r = "Pattern: Black Whelp Slippers", v = { -23 }, p = "5 silver", pr = 252424 }, -- Black Whelp Slippers
        [1255145] = { k = "vendor", r = "Pattern: Dark Leather Boots", v = { -23 }, p = "5 silver", pr = 252425 }, -- Dark Leather Boots
        [1255143] = { k = "vendor", r = "Pattern: Moonglow Boots", v = { -23 }, p = "5 silver", pr = 252427 }, -- Moonglow Boots
        [1255144] = { k = "vendor", r = "Pattern: Murloc Scale Shoes", v = { -23 }, p = "5 silver", pr = 252426 }, -- Murloc Scale Shoes
        [5244] = { k = "quest", i = 5083, r = "Pattern: Kodo Hide Bag", t = { "Quest: Kodo Hide Bag (Horde)" }, pr = 5081 }, -- Kodo Hide Bag
        [2163] = { k = "world", i = 2407, r = "Pattern: White Leather Jerkin", t = { "World drop, mobs level 5–25" }, pr = 2311 }, -- White Leather Jerkin
        [1301454] = { k = "vendor", r = "Pattern: Azure Gustwoven Belt", v = { -12 }, p = "9 silver 50 copper", pr = 277025 }, -- Azure Gustwoven Belt
        [1301452] = { k = "vendor", r = "Pattern: Azure Gustwoven Bracers", v = { -12 }, p = "9 silver 50 copper", pr = 277023 }, -- Azure Gustwoven Bracers
        [1301458] = { k = "vendor", r = "Pattern: Azure Windraveled Armguards", v = { -12 }, p = "9 silver 50 copper", pr = 277029 }, -- Azure Windraveled Armguards
        [1301460] = { k = "vendor", r = "Pattern: Azure Windraveled Strap", v = { -12 }, p = "9 silver 50 copper", pr = 277031 }, -- Azure Windraveled Strap
        [1301430] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Belt", v = { -12 }, p = "9 silver 50 copper", pr = 277001 }, -- Cloudy Gustwoven Belt
        [1301428] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Bracers", v = { -12 }, p = "9 silver 50 copper", pr = 276999 }, -- Cloudy Gustwoven Bracers
        [1301434] = { k = "vendor", r = "Pattern: Cloudy Windraveled Armguards", v = { -12 }, p = "9 silver 50 copper", pr = 277005 }, -- Cloudy Windraveled Armguards
        [1301436] = { k = "vendor", r = "Pattern: Cloudy Windraveled Strap", v = { -12 }, p = "9 silver 50 copper", pr = 277007 }, -- Cloudy Windraveled Strap
        [2164] = { k = "world", i = 2408, r = "Pattern: Fine Leather Gloves", t = { "World drop, mobs level 5–25" }, pr = 2312 }, -- Fine Leather Gloves
        [1301456] = { k = "vendor", r = "Pattern: Azure Gustwoven Boots", v = { -12 }, p = "11 silver", pr = 277027 }, -- Azure Gustwoven Boots
        [1301453] = { k = "vendor", r = "Pattern: Azure Gustwoven Gloves", v = { -12 }, p = "11 silver", pr = 277024 }, -- Azure Gustwoven Gloves
        [1301462] = { k = "vendor", r = "Pattern: Azure Windraveled Footwraps", v = { -12 }, p = "11 silver", pr = 277033 }, -- Azure Windraveled Footwraps
        [1301459] = { k = "vendor", r = "Pattern: Azure Windraveled Mitts", v = { -12 }, p = "11 silver", pr = 277030 }, -- Azure Windraveled Mitts
        [1301432] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Boots", v = { -12 }, p = "11 silver", pr = 277003 }, -- Cloudy Gustwoven Boots
        [1301429] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Gloves", v = { -12 }, p = "11 silver", pr = 277000 }, -- Cloudy Gustwoven Gloves
        [1301438] = { k = "vendor", r = "Pattern: Cloudy Windraveled Footwraps", v = { -12 }, p = "11 silver", pr = 277009 }, -- Cloudy Windraveled Footwraps
        [1301435] = { k = "vendor", r = "Pattern: Cloudy Windraveled Mitts", v = { -12 }, p = "11 silver", pr = 277006 }, -- Cloudy Windraveled Mitts
        [1301451] = { k = "vendor", r = "Pattern: Azure Gustwoven Harness", v = { -12 }, p = "13 silver 15 copper", pr = 277022 }, -- Azure Gustwoven Harness
        [1301455] = { k = "vendor", r = "Pattern: Azure Gustwoven Trousers", v = { -12 }, p = "13 silver 15 copper", pr = 277026 }, -- Azure Gustwoven Trousers
        [1301457] = { k = "vendor", r = "Pattern: Azure Windraveled Jerkin", v = { -12 }, p = "13 silver 15 copper", pr = 277028 }, -- Azure Windraveled Jerkin
        [1301461] = { k = "vendor", r = "Pattern: Azure Windraveled Pants", v = { -12 }, p = "13 silver 15 copper", pr = 277032 }, -- Azure Windraveled Pants
        [1301427] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Harness", v = { -12 }, p = "13 silver 15 copper", pr = 276998 }, -- Cloudy Gustwoven Harness
        [1301431] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Trousers", v = { -12 }, p = "13 silver 15 copper", pr = 277002 }, -- Cloudy Gustwoven Trousers
        [1301433] = { k = "vendor", r = "Pattern: Cloudy Windraveled Jerkin", v = { -12 }, p = "13 silver 15 copper", pr = 277004 }, -- Cloudy Windraveled Jerkin
        [1301437] = { k = "vendor", r = "Pattern: Cloudy Windraveled Pants", v = { -12 }, p = "13 silver 15 copper", pr = 277008 }, -- Cloudy Windraveled Pants
        [1255142] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Belt", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Belt
        [1255140] = { k = "favor,vendor", r = "Pattern: Defender's Leather Belt", v = { -24, -25 }, f = 30 }, -- Defender's Leather Belt
        [1255138] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Belt", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Belt
        [1255139] = { k = "favor,vendor", r = "Pattern: Totemic Leather Belt", v = { -24, -25 }, f = 30 }, -- Totemic Leather Belt
        [1255141] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Belt", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Belt
        [1255137] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Belt", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Belt
        [8322] = { k = "quest", i = 6710, r = "Pattern: Moonglow Vest", t = { "Quest: Moonglow Vest (Alliance)" }, pr = 6709 }, -- Moonglow Vest
        [7953] = { k = "vendor", i = 6474, r = "Pattern: Deviate Scale Cloak", v = { 5783 }, lim = true, p = "5 silver 50 copper", pr = 6466 }, -- Deviate Scale Cloak
        [2158] = { k = "world", i = 2406, r = "Pattern: Fine Leather Boots", t = { "World drop, mobs level 5–25" }, pr = 2307 }, -- Fine Leather Boots
        [6702] = { k = "drop,vendor", i = 5786, r = "Pattern: Murloc Scale Belt", v = { 4186, 3556, 843 }, lim = true, p = "5 silver 50 copper", t = { "Drop: Theramore Marine (The Barrens) 2.06%" }, pr = 5780 }, -- Murloc Scale Belt
        [6703] = { k = "drop,vendor", i = 5787, r = "Pattern: Murloc Scale Breastplate", v = { 4186, 3556, 843 }, lim = true, p = "6 silver", t = { "Drop: Theramore Preserver (The Barrens) 1.94%" }, pr = 5781 }, -- Murloc Scale Breastplate
        [9070] = { k = "vendor", i = 7289, r = "Pattern: Black Whelp Cloak", v = { 2697 }, lim = true, p = "6 silver 50 copper", pr = 7283 }, -- Black Whelp Cloak
        [24940] = { k = "vendor", i = 20576, r = "Pattern: Black Whelp Tunic", v = { 777 }, lim = true, p = "14 silver", pr = 20575 }, -- Black Whelp Tunic
        [1255130] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Gloves", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Gloves
        [2169] = { k = "drop", i = 2409, r = "Pattern: Dark Leather Tunic", t = { "Drop: Apothecary Berard (Silverpine Forest) 0.18%; Dalaran Brewmaster (Silverpine Forest) 0.18% +1 more" }, pr = 2317 }, -- Dark Leather Tunic
        [1255128] = { k = "favor,vendor", r = "Pattern: Defender's Leather Gloves", v = { -24, -25 }, f = 30 }, -- Defender's Leather Gloves
        [3762] = { k = "drop", r = "Pattern: Hillman's Leather Vest", t = { "Drop: Sludge Beast (The Barrens) 0.38%; Digger Flameforge (The Barrens) 0.22% +1 more" }, pr = 4244 }, -- Hillman's Leather Vest
        [1255126] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Gloves", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Gloves
        [1255127] = { k = "favor,vendor", r = "Pattern: Totemic Leather Gloves", v = { -24, -25 }, f = 30 }, -- Totemic Leather Gloves
        [1255129] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Gloves", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Gloves
        [1255125] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Gloves", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Gloves
        [1255123] = { k = "vendor", r = "Pattern: Forceful Medium Armor Kit", t = { "Vendor: Trade supplies vendors (every capital city)" }, pr = 252437 }, -- Forceful Medium Armor Kit
        [1255124] = { k = "vendor", r = "Pattern: Mystic Medium Armor Kit", t = { "Vendor: Trade supplies vendors (every capital city)" }, pr = 252436 }, -- Mystic Medium Armor Kit
        [7954] = { k = "vendor", i = 6475, r = "Pattern: Deviate Scale Gloves", v = { 5783 }, lim = true, p = "15 silver", pr = 6467 }, -- Deviate Scale Gloves
        [7133] = { k = "drop", i = 5972, r = "Pattern: Fine Leather Pants", t = { "Drop: Boulderheart (Redridge Mountains) 0.6%; Swinegart Spearhide (The Barrens) 0.54% +1 more" }, pr = 5958 }, -- Fine Leather Pants
        [1255121] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Boots", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Boots
        [1255119] = { k = "favor,vendor", r = "Pattern: Defender's Leather Boots", v = { -24, -25 }, f = 30 }, -- Defender's Leather Boots
        [1255117] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Boots", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Boots
        [1255118] = { k = "favor,vendor", r = "Pattern: Totemic Leather Boots", v = { -24, -25 }, f = 30 }, -- Totemic Leather Boots
        [1255120] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Boots", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Boots
        [1255116] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Boots", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Boots
        [7955] = { k = "quest", i = 6476, r = "Pattern: Deviate Scale Belt", t = { "Quest: Deviate Eradication" }, pr = 6468 }, -- Deviate Scale Belt
        [9072] = { k = "vendor", i = 7290, r = "Pattern: Red Whelp Gloves", v = { 2679 }, lim = true, p = "16 silver", pr = 7284 }, -- Red Whelp Gloves
        [3767] = { k = "drop", r = "Pattern: Hillman's Belt", t = { "Drop: Thule Ravenclaw (Silverpine Forest) 0.16%; Haren Swifthoof (Loch Modan) 0.14% +1 more" }, pr = 4250 }, -- Hillman's Belt
        [3765] = { k = "drop", i = 7360, r = "Pattern: Dark Leather Gloves", t = { "Drop: Humar the Pridelord (The Barrens) 0.28%; Caverndeep Looter (Dun Morogh) 0.1% +1 more" }, pr = 4248 }, -- Dark Leather Gloves
        [1255109] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Hood", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Hood
        [1255107] = { k = "favor,vendor", r = "Pattern: Defender's Leather Hood", v = { -24, -25 }, f = 30 }, -- Defender's Leather Hood
        [1255105] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Hood", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Hood
        [1255106] = { k = "favor,vendor", r = "Pattern: Totemic Leather Hood", v = { -24, -25 }, f = 30 }, -- Totemic Leather Hood
        [1255108] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Hood", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Hood
        [1255104] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Hood", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Hood
        [1255102] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Tunic", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Tunic
        [1255100] = { k = "favor,vendor", r = "Pattern: Defender's Leather Tunic", v = { -24, -25 }, f = 30 }, -- Defender's Leather Tunic
        [9147] = { k = "vendor", i = 7362, r = "Pattern: Earthen Leather Shoulders", v = { 3537 }, lim = true, p = "20 silver", pr = 7352 }, -- Earthen Leather Shoulders
        [9146] = { k = "vendor", r = "Pattern: Herbalist's Gloves", v = { 6731 }, lim = true, p = "18 silver", pr = 7349 }, -- Herbalist's Gloves
        [1255103] = { k = "drop", r = "Pattern: Hillman's Leather Boots", t = { "Drop: Shadowhorn Stag (Ashenvale)" }, pr = 252449 }, -- Hillman's Leather Boots
        [1255098] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Tunic", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Tunic
        [1255099] = { k = "favor,vendor", r = "Pattern: Totemic Leather Tunic", v = { -24, -25 }, f = 30 }, -- Totemic Leather Tunic
        [1255101] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Tunic", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Tunic
        [1255097] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Tunic", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Tunic
        [3769] = { k = "drop", i = 4296, r = "Pattern: Dark Leather Shoulders", t = { "Drop: Jimmy the Bleeder (Alterac Mountains) 0.82%; Hannah Bladeleaf (The Barrens) 0.1% +1 more" }, pr = 4252 }, -- Dark Leather Shoulders
        [9148] = { k = "drop", r = "Pattern: Pilferer's Gloves", t = { "Drop: Scargil (Hillsbrad Foothills) 0.12%; Chimaera Matriarch (Stonetalon Mountains) 0.06% +1 more" }, pr = 7358 }, -- Pilferer's Gloves
        [9149] = { k = "drop", i = 7364, r = "Pattern: Heavy Earthen Gloves", t = { "Drop: Keeper Ordanus (Ashenvale) 0.06%; Lieutenant Fangore (Redridge Mountains) 0.06% +1 more" }, pr = 7359 }, -- Heavy Earthen Gloves
        [23190] = { k = "vendor", i = 18731, r = "Pattern: Heavy Leather Ball", v = { 5128, 3366 }, lim = true, p = "20 silver", pr = 18662 }, -- Heavy Leather Ball
        [3771] = { k = "drop", i = 4297, r = "Pattern: Barbaric Gloves", t = { "Drop: Wandering Protector (Ashenvale) 0.3%; Lake Thresher (Redridge Mountains) 0.1% +1 more" }, pr = 4254 }, -- Barbaric Gloves
        [1255087] = { k = "favor,vendor", r = "Pattern: Brawler's Leather Legguards", v = { -24, -25 }, f = 30 }, -- Brawler's Leather Legguards
        [1255085] = { k = "favor,vendor", r = "Pattern: Defender's Leather Kilt", v = { -24, -25 }, f = 30 }, -- Defender's Leather Kilt
        [1255083] = { k = "favor,vendor", r = "Pattern: Stormrider's Leather Kilt", v = { -24, -25 }, f = 30 }, -- Stormrider's Leather Kilt
        [1255084] = { k = "favor,vendor", r = "Pattern: Totemic Leather Leggings", v = { -24, -25 }, f = 30 }, -- Totemic Leather Leggings
        [1255086] = { k = "favor,vendor", r = "Pattern: Trapper's Leather Legguards", v = { -24, -25 }, f = 30 }, -- Trapper's Leather Legguards
        [1255082] = { k = "favor,vendor", r = "Pattern: Wisdom's Leather Leggings", v = { -24, -25 }, f = 30 }, -- Wisdom's Leather Leggings
        [7153] = { k = "unknown", i = 4295, r = "Pattern: Double-stitched Leather Gloves OLD" }, -- Guardian Cloak
        [3772] = { k = "vendor", i = 7613, r = "Pattern: Green Leather Armor", v = { 2679, 2698 }, lim = true, p = "20 silver", pr = 4255 }, -- Green Leather Armor
        [23399] = { k = "vendor", i = 18949, r = "Pattern: Barbaric Bracers", v = { 4225, 4589 }, lim = true, p = "20 silver", pr = 18948 }, -- Barbaric Bracers
        [1255095] = { k = "vendor", r = "Pattern: Forceful Heavy Armor Kit", v = { 4225, 3005 }, p = "20 silver", pr = 252453 }, -- Forceful Heavy Armor Kit
        [1255096] = { k = "vendor", r = "Pattern: Mystic Heavy Armor Kit", v = { 4225, 3005 }, p = "20 silver", pr = 252452 }, -- Mystic Heavy Armor Kit
        [1263031] = { k = "vendor", r = "Blueprint: Tanning Rack", v = { -4 }, p = "15 silver", pr = 279941 }, -- Tanning Rack
        [9195] = { k = "drop", i = 7449, r = "Pattern: Dusky Leather Leggings", t = { "Drop: Sleeby (Arathi Highlands) 0.16%; Gazban (Stranglethorn Vale) 0.08% +1 more" }, pr = 7373 }, -- Dusky Leather Leggings
        [4097] = { k = "vendor", i = 13288, r = "Pattern: Raptor Hide Belt", v = { 2816 }, lim = true, p = "25 silver", pr = 4456 }, -- Raptor Hide Belt
        [4096] = { k = "vendor", i = 13287, r = "Pattern: Raptor Hide Harness", v = { 2819 }, lim = true, p = "25 silver", pr = 4455 }, -- Raptor Hide Harness
        [7149] = { k = "vendor", i = 5973, r = "Pattern: Barbaric Leggings", v = { 2810, 2821, 3958, 4877 }, lim = true, p = "6 silver 50 copper", pr = 5963 }, -- Barbaric Leggings
        [3775] = { k = "drop", i = 4298, r = "Pattern: Guardian Belt", t = { "Drop: Bloodscalp Axe Thrower (Stranglethorn Vale) 0.02%; Bloodscalp Scavenger (Stranglethorn Vale) 0.02% +1 more" }, pr = 4258 }, -- Guardian Belt
        [6704] = { k = "drop,vendor", i = 5788, r = "Pattern: Thick Murloc Armor", v = { 2381, 2393, 2846 }, lim = true, p = "6 silver 50 copper", t = { "Drop: Kurzen Commando (Stranglethorn Vale) 2.22%; Captain Halyndor (Wetlands) 1%" }, pr = 5782 }, -- Thick Murloc Armor
        [1255075] = { k = "trainer,vendor", r = "Pattern: Mender's Leather Belt", v = { -23 }, p = "20 silver", pr = 252523 }, -- Mender's Leather Belt
        [1255081] = { k = "trainer,vendor", r = "Pattern: Prowler's Leather Belt", v = { -23 }, p = "20 silver", pr = 252459 }, -- Prowler's Leather Belt
        [1255077] = { k = "trainer,vendor", r = "Pattern: Skirmisher's Leather Belt", v = { -23 }, p = "20 silver", pr = 252461 }, -- Skirmisher's Leather Belt
        [1255080] = { k = "trainer,vendor", r = "Pattern: Skulker's Leather Belt", v = { -23 }, p = "20 silver", pr = 252520 }, -- Skulker's Leather Belt
        [1255076] = { k = "trainer,vendor", r = "Pattern: Skycaller's Leather Belt", v = { -23 }, p = "20 silver", pr = 252522 }, -- Skycaller's Leather Belt
        [1255079] = { k = "trainer,vendor", r = "Pattern: Stalker's Leather Belt", v = { -23 }, p = "20 silver", pr = 252521 }, -- Stalker's Leather Belt
        [1255078] = { k = "trainer,vendor", r = "Pattern: Warden's Leather Belt", v = { -23 }, p = "20 silver", pr = 252460 }, -- Warden's Leather Belt
        [9197] = { k = "drop", i = 7450, r = "Pattern: Green Whelp Armor", t = { "Drop: Furious Stone Spirit (Stonetalon Mountains) 0.12%; Captain Ironhill (Hillsbrad Foothills) 0.1% +1 more" }, pr = 7375 }, -- Green Whelp Armor
        [3773] = { k = "drop", i = 4299, r = "Pattern: Guardian Armor", t = { "Drop: Nefaru (Duskwood) 0.36%; Silithid Ravager (Thousand Needles) 0.34% +1 more" }, pr = 4256 }, -- Guardian Armor
        [3778] = { k = "vendor", i = 14635, r = "Pattern: Gem-studded Leather Belt", v = { 2699 }, lim = true, p = "30 silver", pr = 4262 }, -- Gem-studded Leather Belt
        [21943] = { k = "drop", i = 17722, r = "Pattern: Gloves of the Greatfather", t = { "Drop: Southsea Freebooter (Tanaris) 0.02%" } }, -- Gloves of the Greatfather
        [9202] = { k = "vendor", i = 7451, r = "Pattern: Green Whelp Bracers", v = { 4225, 7854, 4589, 7852 }, lim = true, p = "28 silver", pr = 7386 }, -- Green Whelp Bracers
        [6705] = { k = "drop,vendor", i = 5789, r = "Pattern: Murloc Scale Bracers", v = { 4897, 2846 }, lim = true, p = "28 silver", t = { "Drop: Bloodsail Raider (Stranglethorn Vale) 1.98%; Blackwater Deckhand (Arathi Highlands) 1.68%" }, pr = 5783 }, -- Murloc Scale Bracers
        [3777] = { k = "drop", i = 4300, r = "Pattern: Guardian Leather Bracers", t = { "Drop: Silithid Ravager (Thousand Needles) 0.34%; Darbel Montrose (Arathi Highlands) 0.21% +1 more" }, pr = 4260 }, -- Guardian Leather Bracers
        [1301536] = { k = "vendor", r = "Pattern: Azure Gustwoven Hood", v = { -13 }, p = "10 gold", pr = 277050 }, -- Azure Gustwoven Hood
        [1301537] = { k = "vendor", r = "Pattern: Azure Gustwoven Spaulders", v = { -13 }, p = "10 gold", pr = 277051 }, -- Azure Gustwoven Spaulders
        [1301538] = { k = "vendor", r = "Pattern: Azure Windraveled Cover", v = { -13 }, p = "10 gold", pr = 277052 }, -- Azure Windraveled Cover
        [1301539] = { k = "vendor", r = "Pattern: Azure Windraveled Drapes", v = { -13 }, p = "10 gold", pr = 277053 }, -- Azure Windraveled Drapes
        [1301528] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Hood", v = { -14 }, p = "10 gold", pr = 277042 }, -- Cloudy Gustwoven Hood
        [1301529] = { k = "vendor", r = "Pattern: Cloudy Gustwoven Spaulders", v = { -14 }, p = "10 gold", pr = 277043 }, -- Cloudy Gustwoven Spaulders
        [1301530] = { k = "vendor", r = "Pattern: Cloudy Windraveled Cover", v = { -14 }, p = "10 gold", pr = 277044 }, -- Cloudy Windraveled Cover
        [1301531] = { k = "vendor", r = "Pattern: Cloudy Windraveled Drapes", v = { -14 }, p = "10 gold", pr = 277045 }, -- Cloudy Windraveled Drapes
        [22711] = { k = "vendor", i = 18239, r = "Pattern: Shadowskin Gloves", v = { 2699 }, lim = true, p = "35 silver", pr = 18238 }, -- Shadowskin Gloves
        [3779] = { k = "drop", i = 4301, r = "Pattern: Barbaric Belt", t = { "Drop: Bloodsail Mage (Stranglethorn Vale) 0.02%; Boulderfist Brute (Arathi Highlands) 0.02% +1 more" }, pr = 4264 }, -- Barbaric Belt
        [10490] = { k = "drop", i = 8384, r = "Pattern: Comfortable Leather Hat", t = { "Drop: Dark Iron Shadowcaster (Arathi Highlands) 0.05%; Bloodfen Raptor (Dustwallow Marsh) 0.02% +1 more" }, pr = 8174 }, -- Comfortable Leather Hat
        [9207] = { k = "drop", i = 7452, r = "Pattern: Dusky Boots", t = { "Drop: Khan Jehn (Desolace) 0.06%; Bhag'thera (Stranglethorn Vale) 0.04% +1 more" }, pr = 7390 }, -- Dusky Boots
        [1255065] = { k = "favor,vendor", r = "Pattern: Mender's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Mender's Leather Gloves
        [1255071] = { k = "favor,vendor", r = "Pattern: Prowler's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Prowler's Leather Gloves
        [1255067] = { k = "favor,vendor", r = "Pattern: Skirmisher's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Skirmisher's Leather Gloves
        [1255070] = { k = "favor,vendor", r = "Pattern: Skulker's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Skulker's Leather Gloves
        [1255066] = { k = "favor,vendor", r = "Pattern: Skycaller's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Skycaller's Leather Gloves
        [1255069] = { k = "favor,vendor", r = "Pattern: Stalker's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Stalker's Leather Gloves
        [9208] = { k = "drop", i = 7453, r = "Pattern: Swift Boots", t = { "Drop: Wandering Protector (Ashenvale) 0.3%; Ironeye the Invincible (Thousand Needles) 0.26% +1 more" }, pr = 7391 }, -- Swift Boots
        [1255068] = { k = "favor,vendor", r = "Pattern: Warden's Leather Gloves", v = { -24, -25 }, f = 60 }, -- Warden's Leather Gloves
        [10509] = { k = "drop,vendor", i = 8385, r = "Pattern: Turtle Scale Gloves", v = { 7852, 7854 }, lim = true, p = "35 silver", t = { "Drop: Prince Galen Trollbane (Arathi Highlands) 0.12%; Znort (Arathi Highlands) 0.12% +1 more" }, pr = 8187 }, -- Turtle Scale Gloves
        [1255073] = { k = "favor,vendor", r = "Pattern: Forceful Thick Armor Kit", v = { -24, -25 }, f = 60 }, -- Forceful Thick Armor Kit
        [1255074] = { k = "vendor", r = "Pattern: Mystic Thick Armor Kit", v = { -5 }, p = "35 silver", pr = 252462 }, -- Mystic Thick Armor Kit
        [10516] = { k = "vendor", i = 8409, r = "Pattern: Nightscape Shoulders", v = { 8160, 7854 }, lim = true, p = "40 silver", pr = 8192 }, -- Nightscape Shoulders
        [10520] = { k = "drop", i = 8386, r = "Pattern: Big Voodoo Robe", t = { "Drop: Caretaker Weston (Arathi Highlands) 0.3%; Bubbling Swamp Ooze (Dustwallow Marsh) 0.25% +1 more" }, pr = 8200 }, -- Big Voodoo Robe
        [10531] = { k = "drop", i = 8387, r = "Pattern: Big Voodoo Mask", t = { "Drop: Razortalon (The Hinterlands) 0.94%; Glommus (Alterac Mountains) 0.1% +1 more" }, pr = 8201 }, -- Big Voodoo Mask
        [10533] = { k = "drop", i = 8397, r = "Pattern: Tough Scorpid Bracers", t = { "Drop: Wastewander Shadow Mage (Tanaris) 5.9%" }, pr = 8205 }, -- Tough Scorpid Bracers
        [10525] = { k = "drop", i = 8395, r = "Pattern: Tough Scorpid Breastplate", t = { "Drop: Wastewander Bandit (Tanaris) 5.92%" }, pr = 8203 }, -- Tough Scorpid Breastplate
        [10529] = { k = "quest", i = 8403, r = "Pattern: Wild Leather Shoulders", t = { "Quest: Wild Leather Shoulders (Alliance); Wild Leather Shoulders (Horde)" }, pr = 8210 }, -- Wild Leather Shoulders
        [1255060] = { k = "drop", r = "Pattern: Mender's Leather Shoes", t = { "Drop: Arcanist Doan (Scarlet Monastery)" }, pr = 252533 }, -- Mender's Leather Shoes
        [1255008] = { k = "unknown", r = "Pattern: Mender's Mail Boots", pr = 252565 }, -- Mender's Mail Boots
        [1255064] = { k = "unknown", r = "Pattern: Prowler's Leather Shoes", pr = 252465 }, -- Prowler's Leather Shoes
        [1255009] = { k = "unknown", r = "Pattern: Skirmisher's Mail Boots", pr = 252564 }, -- Skirmisher's Mail Boots
        [1255063] = { k = "unknown", r = "Pattern: Skulker's Leather Shoes", pr = 252531 }, -- Skulker's Leather Shoes
        [1255061] = { k = "drop", r = "Pattern: Skycaller's Leather Shoes", t = { "Drop: Arcanist Doan (Scarlet Monastery)" }, pr = 252532 }, -- Skycaller's Leather Shoes
        [1255010] = { k = "unknown", r = "Pattern: Skycaller's Mail Boots", pr = 252563 }, -- Skycaller's Mail Boots
        [1255011] = { k = "unknown", r = "Pattern: Stalker's Mail Boots", pr = 252562 }, -- Stalker's Mail Boots
        [1255062] = { k = "drop", r = "Pattern: Warden's Leather Shoes", t = { "Drop: Arcanist Doan (Scarlet Monastery)" }, pr = 252466 }, -- Warden's Leather Shoes
        [10542] = { k = "drop", i = 8398, r = "Pattern: Tough Scorpid Gloves", t = { "Drop: Wastewander Thief (Tanaris) 6.1%" }, pr = 8204 }, -- Tough Scorpid Gloves
        [10546] = { k = "quest", i = 8405, r = "Pattern: Wild Leather Helmet", t = { "Quest: Wild Leather Helmet (Alliance); Wild Leather Helmet (Horde)" }, pr = 8214 }, -- Wild Leather Helmet
        [10544] = { k = "quest", i = 8404, r = "Pattern: Wild Leather Vest", t = { "Quest: Wild Leather Vest (Horde); Wild Leather Vest (Alliance)" }, pr = 8211 }, -- Wild Leather Vest
        [10550] = { k = "unknown", i = 8388, r = "Pattern: Nightscape Cloak", pr = 8195 }, -- Nightscape Cloak
        [1255004] = { k = "favor,vendor", r = "Pattern: Mender's Mail Shoulders", v = { -24, -25 }, f = 60 }, -- Mender's Mail Shoulders
        [1255005] = { k = "favor,vendor", r = "Pattern: Skirmisher's Mail Shoulders", v = { -24, -25 }, f = 60 }, -- Skirmisher's Mail Shoulders
        [1255006] = { k = "favor,vendor", r = "Pattern: Skycaller's Mail Shoulders", v = { -24, -25 }, f = 60 }, -- Skycaller's Mail Shoulders
        [1255007] = { k = "favor,vendor", r = "Pattern: Stalker's Mail Shoulders", v = { -24, -25 }, f = 60 }, -- Stalker's Mail Shoulders
        [1255055] = { k = "favor,vendor", r = "Pattern: Mender's Leather Shoulders", v = { -24, -25 }, f = 60 }, -- Mender's Leather Shoulders
        [1255059] = { k = "favor,vendor", r = "Pattern: Prowler's Leather Shoulders", v = { -24, -25 }, f = 60 }, -- Prowler's Leather Shoulders
        [1255058] = { k = "favor,vendor", r = "Pattern: Skulker's Leather Shoulder", v = { -24, -25 }, f = 60 }, -- Skulker's Leather Shoulder
        [1255056] = { k = "favor,vendor", r = "Pattern: Skycaller's Leather Shoulders", v = { -24, -25 }, f = 60 }, -- Skycaller's Leather Shoulders
        [10554] = { k = "drop", i = 8399, r = "Pattern: Tough Scorpid Boots", t = { "Drop: Wastewander Rogue (Tanaris) 6.18%" }, pr = 8209 }, -- Tough Scorpid Boots
        [1255057] = { k = "favor,vendor", r = "Pattern: Warden's Leather Shoulders", v = { -24, -25 }, f = 60 }, -- Warden's Leather Shoulders
        [10560] = { k = "drop", i = 8389, r = "Pattern: Big Voodoo Pants", t = { "Drop: Bloodroar the Stalker (Feralas) 0.29%; Omgorn the Lost (Tanaris) 0.26% +1 more" }, pr = 8202 }, -- Big Voodoo Pants
        [10562] = { k = "drop", i = 8390, r = "Pattern: Big Voodoo Cloak", t = { "Drop: Jin'Zallah the Sandbringer (Tanaris) 1.9%; Death Cultist (Eastern Plaguelands) 0.08% +1 more" }, pr = 8216 }, -- Big Voodoo Cloak
        [10564] = { k = "drop", i = 8400, r = "Pattern: Tough Scorpid Shoulders", t = { "Drop: Wastewander Assassin (Tanaris) 6.26%; Andre Firebeard (Tanaris) 1.94%" }, pr = 8207 }, -- Tough Scorpid Shoulders
        [10568] = { k = "drop", i = 8401, r = "Pattern: Tough Scorpid Leggings", t = { "Drop: Wastewander Rogue (Tanaris) 6.26%" }, pr = 8206 }, -- Tough Scorpid Leggings
        [10566] = { k = "quest", i = 8406, r = "Pattern: Wild Leather Boots", t = { "Quest: Wild Leather Boots (Alliance); Wild Leather Boots (Horde)" }, pr = 8213 }, -- Wild Leather Boots
        [1255000] = { k = "favor,vendor", r = "Pattern: Mender's Mail Bracers", v = { -24, -25 }, f = 90 }, -- Mender's Mail Bracers
        [1255001] = { k = "favor,vendor", r = "Pattern: Skirmisher's Mail Bracers", v = { -24, -25 }, f = 90 }, -- Skirmisher's Mail Bracers
        [1255002] = { k = "favor,vendor", r = "Pattern: Skycaller's Mail Bracers", v = { -24, -25 }, f = 90 }, -- Skycaller's Mail Bracers
        [1255003] = { k = "favor,vendor", r = "Pattern: Stalker's Mail Bracers", v = { -24, -25 }, f = 90 }, -- Stalker's Mail Bracers
        [1255050] = { k = "favor,vendor", r = "Pattern: Mender's Leather Bracers", v = { -24, -25 }, f = 90 }, -- Mender's Leather Bracers
        [1255054] = { k = "favor,vendor", r = "Pattern: Prowler's Leather Bracers", v = { -24, -25 }, f = 90 }, -- Prowler's Leather Bracers
        [1255053] = { k = "favor,vendor", r = "Pattern: Skulker's Leather Bracers", v = { -24, -25 }, f = 90 }, -- Skulker's Leather Bracers
        [1255051] = { k = "favor,vendor", r = "Pattern: Skycaller's Leather Bracers", v = { -24, -25 }, f = 90 }, -- Skycaller's Leather Bracers
        [10570] = { k = "drop", i = 8402, r = "Pattern: Tough Scorpid Helm", t = { "Drop: Wastewander Assassin (Tanaris) 6.16%; Andre Firebeard (Tanaris) 1.64%" }, pr = 8208 }, -- Tough Scorpid Helm
        [1255052] = { k = "favor,vendor", r = "Pattern: Warden's Leather Bracers", v = { -24, -25 }, f = 90 }, -- Warden's Leather Bracers
        [10574] = { k = "quest", i = 8408, r = "Pattern: Wild Leather Cloak", t = { "Quest: Master of the Wild Leather (Horde); Master of the Wild Leather (Alliance)" }, pr = 8215 }, -- Wild Leather Cloak
        [10572] = { k = "quest", i = 8407, r = "Pattern: Wild Leather Leggings", t = { "Quest: Wild Leather Leggings (Alliance); Wild Leather Leggings (Horde)" }, pr = 8212 }, -- Wild Leather Leggings
        [1254998] = { k = "unknown", r = "Pattern: Charged Scorpid Belt", pr = 252575 }, -- Charged Scorpid Belt
        [1254999] = { k = "unknown", r = "Pattern: Supple Scorpid Boots", pr = 252574 }, -- Supple Scorpid Boots
        [1254965] = { k = "unknown", r = "Pattern: Forceful Rugged Armor Kit", pr = 252488 }, -- Forceful Rugged Armor Kit
        [1254966] = { k = "favor,vendor", r = "Pattern: Mystic Rugged Armor Kit", v = { -24, -25 }, f = 90 }, -- Mystic Rugged Armor Kit
        [1255048] = { k = "unknown", r = "Pattern: Blue Suede Shoes", pr = 252467 }, -- Blue Suede Shoes
        [19050] = { k = "vendor", i = 15726, r = "Pattern: Green Dragonscale Breastplate", v = { 11874 }, lim = true, p = "1 gold 20 silver", pr = 15045 }, -- Green Dragonscale Breastplate
        [1255043] = { k = "favor,vendor", r = "Pattern: Mender's Leather Boots", v = { -24, -25 }, f = 90 }, -- Mender's Leather Boots
        [1254994] = { k = "favor,vendor", r = "Pattern: Mender's Mail Sabatons", v = { -24, -25 }, f = 90 }, -- Mender's Mail Sabatons
        [1255047] = { k = "favor,vendor", r = "Pattern: Prowler's Leather Boots", v = { -24, -25 }, f = 90 }, -- Prowler's Leather Boots
        [1254995] = { k = "favor,vendor", r = "Pattern: Skirmisher's Mail Sabatons", v = { -24, -25 }, f = 90 }, -- Skirmisher's Mail Sabatons
        [1255046] = { k = "favor,vendor", r = "Pattern: Skulker's Leather Boots", v = { -24, -25 }, f = 90 }, -- Skulker's Leather Boots
        [1255044] = { k = "favor,vendor", r = "Pattern: Skycaller's Leather Boots", v = { -24, -25 }, f = 90 }, -- Skycaller's Leather Boots
        [1254996] = { k = "favor,vendor", r = "Pattern: Skycaller's Mail Sabatons", v = { -24, -25 }, f = 90 }, -- Skycaller's Mail Sabatons
        [1254997] = { k = "favor,vendor", r = "Pattern: Stalker's Mail Sabatons", v = { -24, -25 }, f = 90 }, -- Stalker's Mail Sabatons
        [1255049] = { k = "unknown", r = "Pattern: Tooled Leather Belt", pr = 252544 }, -- Tooled Leather Belt
        [1255045] = { k = "favor,vendor", r = "Pattern: Warden's Leather Boots", v = { -24, -25 }, f = 90 }, -- Warden's Leather Boots
        [19049] = { k = "vendor", i = 15725, r = "Pattern: Wicked Leather Gauntlets", v = { 12942, 12943 }, lim = true, p = "1 gold 20 silver", pr = 15083 }, -- Wicked Leather Gauntlets
        [1255041] = { k = "unknown", r = "Pattern: Blue Suede Gloves", pr = 252546 }, -- Blue Suede Gloves
        [1254992] = { k = "unknown", r = "Pattern: Charged Scorpid Helm", pr = 252581 }, -- Charged Scorpid Helm
        [19053] = { k = "vendor", i = 15729, r = "Pattern: Chimeric Gloves", v = { 12957 }, lim = true, p = "1 gold 20 silver", pr = 15074 }, -- Chimeric Gloves
        [19051] = { k = "drop", i = 15727, r = "Pattern: Heavy Scorpid Vest", t = { "Drop: Portal Seeker (Blasted Lands) 10.77%" }, pr = 15076 }, -- Heavy Scorpid Vest
        [1254993] = { k = "unknown", r = "Pattern: Supple Scorpid Leggings", pr = 252580 }, -- Supple Scorpid Leggings
        [1255042] = { k = "unknown", r = "Pattern: Tooled Leather Boots", pr = 252545 }, -- Tooled Leather Boots
        [19052] = { k = "drop", i = 15728, r = "Pattern: Wicked Leather Bracers", t = { "Drop: Legashi Rogue (Azshara) 3.86%" }, pr = 15084 }, -- Wicked Leather Bracers
        [19060] = { k = "drop", i = 15733, r = "Pattern: Green Dragonscale Leggings", t = { "Drop: Murk Worm (The Temple of Atal'Hakkar)" }, pr = 15046 }, -- Green Dragonscale Leggings
        [19062] = { k = "vendor", i = 15735, r = "Pattern: Ironfeather Shoulders", v = { 12958 }, lim = true, p = "1 gold 40 silver", pr = 15067 }, -- Ironfeather Shoulders
        [19061] = { k = "vendor", i = 15734, r = "Pattern: Living Shoulders", v = { 7852, 7854 }, lim = true, p = "1 gold 40 silver", pr = 15061 }, -- Living Shoulders
        [19055] = { k = "drop", i = 15731, r = "Pattern: Runic Leather Gauntlets", t = { "Drop: Volchan (Burning Steppes) 0.4%; Blighthound (Eastern Plaguelands) 0.24% +1 more" }, pr = 15091 }, -- Runic Leather Gauntlets
        [19059] = { k = "drop", i = 15732, r = "Pattern: Volcanic Leggings", t = { "Drop: Firegut Brute (Burning Steppes) 3.9%" }, pr = 15054 }, -- Volcanic Leggings
        [16650] = { k = "drop", r = "Pattern: Wildthorn Mail", t = { "Drop: Manahound (Blasted Lands) 1.16%; Manaclaw (Winterspring) 0.16%" }, pr = 12624 }, -- Wildthorn Mail
        [1255036] = { k = "unknown", r = "Pattern: Mender's Leather Gauntlets", pr = 252551 }, -- Mender's Leather Gauntlets
        [1254986] = { k = "unknown", r = "Pattern: Mender's Mail Gauntlets", pr = 252587 }, -- Mender's Mail Gauntlets
        [1255040] = { k = "unknown", r = "Pattern: Prowler's Leather Gauntlets", pr = 252547 }, -- Prowler's Leather Gauntlets
        [1254987] = { k = "unknown", r = "Pattern: Skirmisher's Mail Gauntlets", pr = 252586 }, -- Skirmisher's Mail Gauntlets
        [1255039] = { k = "unknown", r = "Pattern: Skulker's Leather Gauntlets", pr = 252548 }, -- Skulker's Leather Gauntlets
        [1255037] = { k = "unknown", r = "Pattern: Skycaller's Leather Gauntlets", pr = 252550 }, -- Skycaller's Leather Gauntlets
        [1254988] = { k = "unknown", r = "Pattern: Skycaller's Mail Gauntlets", pr = 252585 }, -- Skycaller's Mail Gauntlets
        [1254989] = { k = "unknown", r = "Pattern: Stalker's Mail Gauntlets", pr = 252584 }, -- Stalker's Mail Gauntlets
        [1255038] = { k = "unknown", r = "Pattern: Warden's Leather Gauntlets", pr = 252549 }, -- Warden's Leather Gauntlets
        [1254990] = { k = "unknown", r = "Pattern: Charged Scorpid Shoulders", pr = 252583 }, -- Charged Scorpid Shoulders
        [19063] = { k = "drop", i = 15737, r = "Pattern: Chimeric Boots", t = { "Drop: Jalinde Summerdrake (The Hinterlands) 0.3%; Ravage (Blasted Lands) 0.3%" }, pr = 15073 }, -- Chimeric Boots
        [19066] = { k = "vendor", i = 15740, r = "Pattern: Frostsaber Boots", v = { 11189 }, lim = true, p = "1 gold 60 silver", pr = 15071 }, -- Frostsaber Boots
        [19064] = { k = "drop", i = 15738, r = "Pattern: Heavy Scorpid Gauntlets", t = { "Drop: Blackrock Soldier (Burning Steppes) 3.74%" }, pr = 15078 }, -- Heavy Scorpid Gauntlet
        [1255031] = { k = "favor,vendor", r = "Pattern: Mender's Leather Waistguard", v = { -24, -25 }, f = 90 }, -- Mender's Leather Waistguard
        [1254982] = { k = "favor,vendor", r = "Pattern: Mender's Mail Belt", v = { -24, -25 }, f = 90 }, -- Mender's Mail Belt
        [1255035] = { k = "favor,vendor", r = "Pattern: Prowler's Leather Waistguard", v = { -24, -25 }, f = 90 }, -- Prowler's Leather Waistguard
        [19065] = { k = "drop", i = 15739, r = "Pattern: Runic Leather Bracers", t = { "Drop: Jaedenar Cultist (Felwood) 4.2%" }, pr = 15092 }, -- Runic Leather Bracers
        [1254983] = { k = "favor,vendor", r = "Pattern: Skirmisher's Mail Belt", v = { -24, -25 }, f = 90 }, -- Skirmisher's Mail Belt
        [1255034] = { k = "favor,vendor", r = "Pattern: Skulker's Leather Waistguard", v = { -24, -25 }, f = 90 }, -- Skulker's Leather Waistguard
        [1255032] = { k = "favor,vendor", r = "Pattern: Skycaller's Leather Waistguard", v = { -24, -25 }, f = 90 }, -- Skycaller's Leather Waistguard
        [1254984] = { k = "favor,vendor", r = "Pattern: Skycaller's Mail Belt", v = { -24, -25 }, f = 90 }, -- Skycaller's Mail Belt
        [1254985] = { k = "favor,vendor", r = "Pattern: Stalker's Mail Belt", v = { -24, -25 }, f = 90 }, -- Stalker's Mail Belt
        [19067] = { k = "vendor", i = 15741, r = "Pattern: Stormshroud Pants", v = { 12942, 12943 }, lim = true, p = "1 gold 60 silver", pr = 15057 }, -- Stormshroud Pants
        [1254991] = { k = "unknown", r = "Pattern: Supple Scorpid Bracers", pr = 252582 }, -- Supple Scorpid Bracers
        [19068] = { k = "drop", i = 15742, r = "Pattern: Warbear Harness", t = { "Drop: Teremus the Devourer (Blasted Lands) 0.14%; Devilsaur (Un'Goro Crater) 0.03% +1 more" }, pr = 15064 }, -- Warbear Harness
        [1255033] = { k = "favor,vendor", r = "Pattern: Warden's Leather Waistguard", v = { -24, -25 }, f = 90 }, -- Warden's Leather Waistguard
        [19048] = { k = "vendor", i = 15724, r = "Pattern: Heavy Scorpid Bracers", v = { 12956 }, lim = true, p = "1 gold 20 silver", pr = 15077 }, -- Heavy Scorpid Bracers
        [1255029] = { k = "unknown", r = "Pattern: Blue Suede Pants", pr = 252478 }, -- Blue Suede Pants
        [1254980] = { k = "unknown", r = "Pattern: Charged Scorpid Bracers", pr = 252593 }, -- Charged Scorpid Bracers
        [1254977] = { k = "unknown", r = "Pattern: Charged Scorpid Gauntlets", pr = 252596 }, -- Charged Scorpid Gauntlets
        [19073] = { k = "drop", i = 15746, r = "Pattern: Chimeric Leggings", t = { "Drop: Zora (Silithus) 1.28%; Demetria (Eastern Plaguelands) 0.54% +1 more" }, pr = 15072 }, -- Chimeric Leggings
        [19070] = { k = "drop", i = 15743, r = "Pattern: Heavy Scorpid Belt", t = { "Drop: High General Abbendis (Eastern Plaguelands) 0.76%; Spellmaw (Winterspring) 0.44% +1 more" }, pr = 15082 }, -- Heavy Scorpid Belt
        [1254979] = { k = "unknown", r = "Pattern: Heavy Scorpid Boots", pr = 252594 }, -- Heavy Scorpid Boots
        [19072] = { k = "drop", i = 15745, r = "Pattern: Runic Leather Belt", t = { "Drop: Emeraldon Oracle (Ashenvale) 0.16%; Volchan (Burning Steppes) 0.14% +1 more" }, pr = 15093 }, -- Runic Leather Belt
        [1254978] = { k = "unknown", r = "Pattern: Supple Scorpid Belt", pr = 252595 }, -- Supple Scorpid Belt
        [1254981] = { k = "unknown", r = "Pattern: Supple Scorpid Shoulders", pr = 252592 }, -- Supple Scorpid Shoulders
        [1255030] = { k = "vendor", r = "Pattern: Tooled Leather Armor", v = { -16 }, p = "10 gold", pr = 252552 }, -- Tooled Leather Armor
        [19071] = { k = "drop", i = 15744, r = "Pattern: Wicked Leather Headband", t = { "Drop: Jadefire Trickster (Felwood) 1.94%" }, pr = 15086 }, -- Wicked Leather Headband
        [19077] = { k = "vendor", i = 15751, r = "Pattern: Blue Dragonscale Breastplate", v = { 12957 }, lim = true, p = "2 gold", pr = 15048 }, -- Blue Dragonscale Breastplate
        [1255026] = { k = "unknown", r = "Pattern: Blue Suede Shoulders", pr = 252554 }, -- Blue Suede Shoulders
        [1254975] = { k = "unknown", r = "Pattern: Charged Scorpid Vest", pr = 252598 }, -- Charged Scorpid Vest
        [19074] = { k = "drop", i = 15747, r = "Pattern: Frostsaber Leggings", t = { "Drop: Winterfall Den Watcher (Winterspring) 3.84%" }, pr = 15069 }, -- Frostsaber Leggings
        [19075] = { k = "drop", i = 15748, r = "Pattern: Heavy Scorpid Leggings", t = { "Drop: Blackrock Slayer (Burning Steppes) 3.84%" }, pr = 15079 }, -- Heavy Scorpid Leggings
        [19078] = { k = "drop", i = 15752, r = "Pattern: Living Leggings", t = { "Drop: Deadwood Shaman (Felwood) 2.2%" }, pr = 15060 }, -- Living Leggings
        [19079] = { k = "drop", i = 15753, r = "Pattern: Stormshroud Armor", t = { "Drop: Arkkoran Oracle (Azshara) 2.06%" }, pr = 15056 }, -- Stormshroud Armor
        [1254976] = { k = "unknown", r = "Pattern: Supple Scorpid Helm", pr = 252597 }, -- Supple Scorpid Helm
        [1255027] = { k = "unknown", r = "Pattern: Tooled Leather Gauntlets", pr = 252553 }, -- Tooled Leather Gauntlets
        [19076] = { k = "drop", i = 15749, r = "Pattern: Volcanic Breastplate", t = { "Drop: Firebrand Grunt (Blackrock Spire) 4.94%" }, pr = 15053 }, -- Volcanic Breastplate
        [19080] = { k = "vendor", i = 15754, r = "Pattern: Warbear Woolies", v = { 11557 }, p = "2 gold", pr = 15065 }, -- Warbear Woolies
        [1255028] = { k = "unknown", r = "Pattern: Wicked Leather Boots", pr = 252479 }, -- Wicked Leather Boots
        [19085] = { k = "vendor", i = 15759, r = "Pattern: Black Dragonscale Breastplate", v = { -6 }, p = "2 gold 20 silver", pr = 15050 }, -- Black Dragonscale Breastplate
        [1255024] = { k = "quest", r = "Pattern: Blue Suede Armor", t = { "Quest: Leather Technique (Alliance)" }, pr = 252480 }, -- Blue Suede Armor
        [19081] = { k = "drop", i = 15755, r = "Pattern: Chimeric Vest", t = { "Drop: Scarlet Executioner (Western Plaguelands) 1.4%; Caravan Master Tset (Azshara) 0.18% +1 more" }, pr = 15075 }, -- Chimeric Vest
        [23705] = { k = "vendor", i = 19328, r = "Pattern: Dawn Treaders", v = { 11536, 10856, 10857 }, p = "2 gold 20 silver", pr = 19052 }, -- Dawn Treaders
        [19084] = { k = "vendor", i = 15758, r = "Pattern: Devilsaur Gauntlets", v = { 12959 }, lim = true, p = "2 gold 20 silver", pr = 15063 }, -- Devilsaur Gauntlets
        [23628] = { k = "vendor", r = "Pattern: Heavy Timbermaw Belt", v = { 11557 }, p = "2 gold 20 silver", pr = 19043 }, -- Heavy Timbermaw Belt
        [19086] = { k = "drop", i = 15760, r = "Pattern: Ironfeather Breastplate", t = { "Drop: Vilebranch Hideskinner (The Hinterlands) 4.96%" }, pr = 15066 }, -- Ironfeather Breastplate
        [23703] = { k = "vendor", i = 19326, r = "Pattern: Might of the Timbermaw", v = { 11557 }, p = "2 gold 20 silver", pr = 19044 }, -- Might of the Timbermaw
        [19082] = { k = "vendor", i = 15756, r = "Pattern: Runic Leather Headband", v = { 12941 }, lim = true, p = "2 gold 20 silver", pr = 15094 }, -- Runic Leather Headband
        [1255025] = { k = "unknown", r = "Pattern: Tooled Leather Crown", pr = 252555 }, -- Tooled Leather Crown
        [19083] = { k = "drop", i = 15757, r = "Pattern: Wicked Leather Pants", t = { "Drop: Warlord Thresh'jin (Eastern Plaguelands) 1%; Mith'rethis the Enchanter (The Hinterlands) 0.42% +1 more" }, pr = 15087 }, -- Wicked Leather Pants
        [22815] = { k = "unknown" }, -- Gordok Ogre Suit
        [19089] = { k = "drop", i = 15763, r = "Pattern: Blue Dragonscale Shoulders", t = { "Drop: Cliff Breaker (Azshara) 12.18%" }, pr = 15049 }, -- Blue Dragonscale Shoulders
        [1255021] = { k = "unknown", r = "Pattern: Blue Suede Belt", pr = 252481 }, -- Blue Suede Belt
        [1254973] = { k = "unknown", r = "Pattern: Charged Scorpid Leggings", pr = 252600 }, -- Charged Scorpid Leggings
        [19087] = { k = "drop", i = 15761, r = "Pattern: Frostsaber Gloves", t = { "Drop: Winterfall Totemic (Winterspring) 4%" }, pr = 15070 }, -- Frostsaber Gloves
        [19088] = { k = "vendor", i = 15762, r = "Pattern: Heavy Scorpid Helm", v = { 12956 }, lim = true, p = "2 gold 50 silver", pr = 15080 }, -- Heavy Scorpid Helm
        [16661] = { k = "drop,vendor", r = "Pattern: Storm Gauntlets", v = { 11278 }, p = "4 gold", t = { "Drop: Angerclaw Grizzly (Felwood) 0.02%; Anguished Highborne (Winterspring) 0.02% +1 more" }, pr = 12632 }, -- Storm Gauntlets
        [19090] = { k = "drop", i = 15764, r = "Pattern: Stormshroud Shoulders", t = { "Drop: Son of Arkkoroc (Azshara) 5.09%" }, pr = 15058 }, -- Stormshroud Shoulders
        [1254974] = { k = "vendor", r = "Pattern: Supple Scorpid Vest", v = { -16 }, p = "10 gold", pr = 252599 }, -- Supple Scorpid Vest
        [1255022] = { k = "unknown", r = "Pattern: Tooled Leather Bracers", pr = 252557 }, -- Tooled Leather Bracers
        [1255023] = { k = "unknown", r = "Pattern: Wicked Leather Shoulders", pr = 252556 }, -- Wicked Leather Shoulders
        [19094] = { k = "drop", i = 15770, r = "Pattern: Black Dragonscale Shoulders", t = { "Drop: Anvilrage Marshal (Blackrock Depths) 3.9%" }, pr = 15051 }, -- Black Dragonscale Shoulders
        [1255019] = { k = "unknown", r = "Pattern: Blue Suede Bracers", pr = 252559 }, -- Blue Suede Bracers
        [19091] = { k = "drop", i = 15765, r = "Pattern: Runic Leather Pants", t = { "Drop: Demetria (Eastern Plaguelands) 1.06%; Nathanos Blightcaller (Eastern Plaguelands) 0.56% +1 more" }, pr = 15095 }, -- Runic Leather Pants
        [1255020] = { k = "unknown", r = "Pattern: Tooled Leather Epaulets", pr = 252558 }, -- Tooled Leather Epaulets
        [19092] = { k = "drop", i = 15768, r = "Pattern: Wicked Leather Belt", t = { "Drop: Ghoul Ravener (Stratholme) 2.1%" }, pr = 15088 }, -- Wicked Leather Belt
        [1255017] = { k = "unknown", r = "Pattern: Blue Suede Hat", pr = 252482 }, -- Blue Suede Hat
        [1254971] = { k = "unknown", r = "Pattern: Charged Scorpid Boots", pr = 252602 }, -- Charged Scorpid Boots
        [19100] = { k = "drop", i = 15774, r = "Pattern: Heavy Scorpid Shoulders", t = { "Drop: Blackrock Battlemaster (Burning Steppes) 0.97%" }, pr = 15081 }, -- Heavy Scorpid Shoulders
        [1254972] = { k = "unknown", r = "Pattern: Supple Scorpid Sabatons", pr = 252601 }, -- Supple Scorpid Sabatons
        [1255018] = { k = "unknown", r = "Pattern: Tooled Leather Pants", pr = 252560 }, -- Tooled Leather Pants
        [19101] = { k = "drop", i = 15775, r = "Pattern: Volcanic Shoulders", t = { "Drop: Firebrand Legionnaire (Blackrock Spire) 22.82%" }, pr = 15055 }, -- Volcanic Shoulders
        [19098] = { k = "drop", i = 15773, r = "Pattern: Wicked Leather Armor", t = { "Drop: Spectral Researcher (Scholomance) 7.2%" }, pr = 15085 }, -- Wicked Leather Armor
        [1297126] = { k = "unknown", r = "Pattern: Bileblister Claws" }, -- Bileblister Claws
        [1297135] = { k = "unknown", r = "Pattern: Broodwatcher's Clenchers" }, -- Broodwatcher's Clenchers
        [1297129] = { k = "unknown", r = "Pattern: Hivethrasher's Claws" }, -- Hivethrasher's Claws
        [1297132] = { k = "unknown", r = "Pattern: Scalegut Clenchers" }, -- Scalegut Clenchers
        [19102] = { k = "drop", i = 15776, r = "Pattern: Runic Leather Armor", t = { "Drop: Scholomance Dark Summoner (Scholomance) 3.72%" }, pr = 15090 }, -- Runic Leather Armor
        [19103] = { k = "drop", i = 15777, r = "Pattern: Runic Leather Shoulders", t = { "Drop: Crimson Battle Mage (Stratholme)" }, pr = 15096 }, -- Runic Leather Shoulders
        [1297127] = { k = "unknown", r = "Pattern: Bileblister Girdle" }, -- Bileblister Girdle
        [1297136] = { k = "unknown", r = "Pattern: Broodwatcher's Belt" }, -- Broodwatcher's Belt
        [1297130] = { k = "unknown", r = "Pattern: Hivethrasher's Girdle" }, -- Hivethrasher's Girdle
        [1297133] = { k = "unknown", r = "Pattern: Scalegut Belt" }, -- Scalegut Belt
        [16728] = { k = "drop", r = "Pattern: Helm of the Great Chief", t = { "Drop: Ancient Core Hound (Molten Core) 0.02%; Anubisath Guardian (Ruins of Ahn'Qiraj) 0.02% +5 more" }, pr = 12636 }, -- Helm of the Great Chief
        [24847] = { k = "unknown" }, -- Spitfire Gauntlets
        [19107] = { k = "drop", i = 15781, r = "Pattern: Black Dragonscale Leggings", t = { "Drop: Anvilrage Captain (Blackrock Depths) 3.78%" }, pr = 15052 }, -- Black Dragonscale Leggings
        [19097] = { k = "drop", i = 15772, r = "Pattern: Devilsaur Leggings", t = { "Drop: Glutinous Ooze (Un'Goro Crater) 1.08%; Primal Ooze (Un'Goro Crater) 1.02% +1 more" }, pr = 15062 }, -- Devilsaur Leggings
        [19104] = { k = "drop", i = 15779, r = "Pattern: Frostsaber Tunic", t = { "Drop: Winterfall Ursa (Winterspring) 2.04%" }, pr = 15068 }, -- Frostsaber Tunic
        [22921] = { k = "drop", i = 18514, r = "Pattern: Girdle of Insight", t = { "Drop: Gordok Warlock (Dire Maul) 0.02%" } }, -- Girdle of Insight
        [19095] = { k = "drop", i = 15771, r = "Pattern: Living Breastplate", t = { "Drop: Decaying Horror (Western Plaguelands) 1.16%" }, pr = 15059 }, -- Living Breastplate
        [22922] = { k = "object", i = 18515, r = "Pattern: Mongoose Boots", t = { "Object: Knot Thimblejack's Cache (Dire Maul)" } }, -- Mongoose Boots
        [19054] = { k = "drop", i = 15730, r = "Pattern: Red Dragonscale Breastplate", t = { "Drop: General Drakkisath (Blackrock Spire) 4%" } }, -- Red Dragonscale Breastplate
        [26279] = { k = "drop", i = 21548, r = "Pattern: Stormshroud Gloves", t = { "Drop: The Windreaver (Silithus); Princess Tempestria (Winterspring)" }, pr = 21278 }, -- Stormshroud Gloves
        [22923] = { k = "drop", i = 18516, r = "Pattern: Swift Flight Bracers", t = { "Drop: Gordok Reaver (Dire Maul) 0.02%; Gordok Warlock (Dire Maul) 0.02%" } }, -- Swift Flight Bracers
        [1297128] = { k = "unknown", r = "Pattern: Bileblister Boots" }, -- Bileblister Boots
        [1297137] = { k = "unknown", r = "Pattern: Broodwatcher's Treaders" }, -- Broodwatcher's Treaders
        [1297131] = { k = "unknown", r = "Pattern: Hivethrasher's Boots" }, -- Hivethrasher's Boots
        [1297134] = { k = "unknown", r = "Pattern: Scalegut Treaders" }, -- Scalegut Treaders
        [16746] = { k = "drop", r = "Pattern: Invulnerable Mail", t = { "Drop: Axtroz (Wetlands) 0.02%" }, pr = 12641 }, -- Invulnerable Mail
        [23629] = { k = "vendor", r = "Pattern: Heavy Timbermaw Boots", v = { 11557 }, p = "4 gold", pr = 19048 }, -- Heavy Timbermaw Boots
        [24849] = { k = "unknown" }, -- Sandstalker Bracers
        [24851] = { k = "unknown" }, -- Sandstalker Breastplate
        [24850] = { k = "unknown" }, -- Sandstalker Gauntlets
        [24846] = { k = "unknown" }, -- Spitfire Bracers
        [24848] = { k = "unknown" }, -- Spitfire Breastplate
        [20853] = { k = "vendor", i = 17022, r = "Pattern: Corehound Boots", v = { -8 }, p = "15 gold", pr = 16982 }, -- Corehound Boots
        [23706] = { k = "vendor", i = 19329, r = "Pattern: Golden Mantle of the Dawn", v = { 11536, 10856, 10857 }, p = "4 gold", pr = 19058 }, -- Golden Mantle of the Dawn
        [23704] = { k = "vendor", i = 19327, r = "Pattern: Timbermaw Brawlers", v = { 11557 }, p = "4 gold", pr = 19049 }, -- Timbermaw Brawlers
        [1263079] = { k = "unknown", r = "Blueprint: Sewing Machine", pr = 279945 }, -- Sewing Machine
        [1306528] = { k = "unknown", r = "Pattern: Elderwild Pants" }, -- Elderwild Pants
        [1306526] = { k = "unknown", r = "Pattern: Elderwild Waistcord" }, -- Elderwild Waistcord
        [1306529] = { k = "unknown", r = "Pattern: Eternity Pauldrons" }, -- Eternity Pauldrons
        [1306531] = { k = "unknown", r = "Pattern: Mourning Handguards" }, -- Mourning Handguards
        [1306527] = { k = "unknown", r = "Pattern: Outlaw's Collar" }, -- Outlaw's Collar
        [1306530] = { k = "unknown", r = "Pattern: Tranquil Wristguards" }, -- Tranquil Wristguards
        [1306532] = { k = "unknown", r = "Pattern: Wild Leather Armor Kit" }, -- Wild Leather Armor Kit
        [1292968] = { k = "vendor", r = "Pattern: Grimstitch Boots", v = { -17 } }, -- Grimstitch Boots
        [1292966] = { k = "vendor", r = "Pattern: Grimstitch Gloves", v = { -17 } }, -- Grimstitch Gloves
        [1292965] = { k = "vendor", r = "Pattern: Grimstitch Pants", v = { -17 } }, -- Grimstitch Pants
        [1292967] = { k = "vendor", r = "Pattern: Grimstitch Spaulders", v = { -17 } }, -- Grimstitch Spaulders
        [1292932] = { k = "vendor", r = "Pattern: Grovekeeper Boots", v = { -17 } }, -- Grovekeeper Boots
        [1292934] = { k = "vendor", r = "Pattern: Grovekeeper Gauntlets", v = { -17 } }, -- Grovekeeper Gauntlets
        [1292921] = { k = "vendor", r = "Pattern: Grovekeeper Grips", v = { -17 } }, -- Grovekeeper Grips
        [1292930] = { k = "vendor", r = "Pattern: Grovekeeper Handguards", v = { -17 } }, -- Grovekeeper Handguards
        [1292925] = { k = "vendor", r = "Pattern: Grovekeeper Kilt", v = { -17 } }, -- Grovekeeper Kilt
        [1292933] = { k = "vendor", r = "Pattern: Grovekeeper Leggings", v = { -17 } }, -- Grovekeeper Leggings
        [1292929] = { k = "vendor", r = "Pattern: Grovekeeper Legguards", v = { -17 } }, -- Grovekeeper Legguards
        [1292927] = { k = "vendor", r = "Pattern: Grovekeeper Mantle", v = { -17 } }, -- Grovekeeper Mantle
        [1292926] = { k = "vendor", r = "Pattern: Grovekeeper Mitts", v = { -17 } }, -- Grovekeeper Mitts
        [1292931] = { k = "vendor", r = "Pattern: Grovekeeper Pauldrons", v = { -17 } }, -- Grovekeeper Pauldrons
        [1292928] = { k = "vendor", r = "Pattern: Grovekeeper Sandals", v = { -17 } }, -- Grovekeeper Sandals
        [1292923] = { k = "vendor", r = "Pattern: Grovekeeper Shoulderpads", v = { -17 } }, -- Grovekeeper Shoulderpads
        [1292935] = { k = "vendor", r = "Pattern: Grovekeeper Spaulders", v = { -17 } }, -- Grovekeeper Spaulders
        [1292924] = { k = "vendor", r = "Pattern: Grovekeeper Stompers", v = { -17 } }, -- Grovekeeper Stompers
        [1292936] = { k = "vendor", r = "Pattern: Grovekeeper Treads", v = { -17 } }, -- Grovekeeper Treads
        [1292920] = { k = "vendor", r = "Pattern: Grovekeeper Trousers", v = { -17 } }, -- Grovekeeper Trousers
        [1299917] = { k = "vendor", r = "Pattern: Spiritcaller Boots", v = { -17 } }, -- Spiritcaller Boots
        [1292975] = { k = "vendor", r = "Pattern: Spiritcaller Epaulets", v = { -17 } }, -- Spiritcaller Epaulets
        [1292974] = { k = "vendor", r = "Pattern: Spiritcaller Gauntlets", v = { -17 } }, -- Spiritcaller Gauntlets
        [1299915] = { k = "vendor", r = "Pattern: Spiritcaller Gloves", v = { -17 } }, -- Spiritcaller Gloves
        [1292976] = { k = "vendor", r = "Pattern: Spiritcaller Greaves", v = { -17 } }, -- Spiritcaller Greaves
        [1292970] = { k = "vendor", r = "Pattern: Spiritcaller Grips", v = { -17 } }, -- Spiritcaller Grips
        [1299914] = { k = "vendor", r = "Pattern: Spiritcaller Kilt", v = { -17 } }, -- Spiritcaller Kilt
        [1292969] = { k = "vendor", r = "Pattern: Spiritcaller Leggings", v = { -17 } }, -- Spiritcaller Leggings
        [1299916] = { k = "vendor", r = "Pattern: Spiritcaller Mantle", v = { -17 } }, -- Spiritcaller Mantle
        [1292973] = { k = "vendor", r = "Pattern: Spiritcaller Pants", v = { -17 } }, -- Spiritcaller Pants
        [1292971] = { k = "vendor", r = "Pattern: Spiritcaller Spaulders", v = { -17 } }, -- Spiritcaller Spaulders
        [1292972] = { k = "vendor", r = "Pattern: Spiritcaller Treads", v = { -17 } }, -- Spiritcaller Treads
        [1292938] = { k = "vendor", r = "Pattern: Wildstalker's Gauntlets", v = { -17 } }, -- Wildstalker's Gauntlets
        [1292940] = { k = "vendor", r = "Pattern: Wildstalker's Greaves", v = { -17 } }, -- Wildstalker's Greaves
        [1292937] = { k = "vendor", r = "Pattern: Wildstalker's Legguards", v = { -17 } }, -- Wildstalker's Legguards
        [1292939] = { k = "vendor", r = "Pattern: Wildstalker's Spaulders", v = { -17 } }, -- Wildstalker's Spaulders
        [20855] = { k = "vendor", i = 17025, r = "Pattern: Black Dragonscale Boots", v = { -8 }, p = "16 gold", pr = 16984 }, -- Black Dragonscale Boots
        [1254968] = { k = "unknown", r = "Pattern: Black Dragonscale Helm", pr = 252605 }, -- Black Dragonscale Helm
        [24124] = { k = "vendor", i = 19772, r = "Pattern: Blood Tiger Breastplate", v = { 14921 }, p = "5 gold", pr = 19688 }, -- Blood Tiger Breastplate
        [24125] = { k = "vendor", i = 19773, r = "Pattern: Blood Tiger Shoulders", v = { 14921 }, p = "5 gold", pr = 19689 }, -- Blood Tiger Shoulders
        [1254969] = { k = "unknown", r = "Pattern: Blue Dragonscale Helm", pr = 252604 }, -- Blue Dragonscale Helm
        [22926] = { k = "object", i = 18517, r = "Pattern: Chromatic Cloak", t = { "Object: Knot Thimblejack's Cache (Dire Maul)" }, pr = 18509 }, -- Chromatic Cloak
        [23708] = { k = "vendor", i = 19331, r = "Pattern: Chromatic Gauntlets", v = { -8 }, p = "9 gold", pr = 19157 }, -- Chromatic Gauntlets
        [22727] = { k = "drop", i = 18252, r = "Pattern: Core Armor Kit", t = { "Drops in Molten Core" } }, -- Core Armor Kit
        [23709] = { k = "vendor", i = 19332, r = "Pattern: Corehound Belt", v = { -8 }, p = "9 gold", pr = 19162 }, -- Corehound Belt
        [1255015] = { k = "unknown", r = "Pattern: Dawn Armor", pr = 252483 }, -- Dawn Armor
        [22927] = { k = "drop", i = 18518, r = "Pattern: Hide of the Wild", t = { "Drop: Gordok Warlock (Dire Maul) 0.02%" }, pr = 18510 }, -- Hide of the Wild
        [1255012] = { k = "unknown", r = "Pattern: Ironfeather Leggings", pr = 252486 }, -- Ironfeather Leggings
        [23707] = { k = "vendor", i = 19330, r = "Pattern: Lava Belt", v = { -8 }, p = "6 gold", pr = 19149 }, -- Lava Belt
        [1255016] = { k = "unknown", r = "Pattern: Living Crown", pr = 252561 }, -- Living Crown
        [23710] = { k = "vendor", i = 19333, r = "Pattern: Molten Belt", v = { -8 }, p = "9 gold", pr = 19163 }, -- Molten Belt
        [20854] = { k = "vendor", i = 17023, r = "Pattern: Molten Helm", v = { -8 }, p = "16 gold", pr = 16983 }, -- Molten Helm
        [24123] = { k = "vendor", i = 19771, r = "Pattern: Primal Batskin Bracers", v = { 14921 }, p = "5 gold", pr = 19687 }, -- Primal Batskin Bracers
        [24122] = { k = "vendor", i = 19770, r = "Pattern: Primal Batskin Gloves", v = { 14921 }, p = "5 gold", pr = 19686 }, -- Primal Batskin Gloves
        [24121] = { k = "vendor", i = 19769, r = "Pattern: Primal Batskin Jerkin", v = { 14921 }, p = "5 gold", pr = 19685 }, -- Primal Batskin Jerkin
        [1254967] = { k = "unknown", r = "Pattern: Pristine Scorpid Leggings", pr = 252606 }, -- Pristine Scorpid Leggings
        [1254970] = { k = "unknown", r = "Pattern: Red Dragonscale Leggings", pr = 252603 }, -- Red Dragonscale Leggings
        [22928] = { k = "object", i = 18519, r = "Pattern: Shifting Cloak", t = { "Object: Knot Thimblejack's Cache (Dire Maul)" }, pr = 18511 }, -- Shifting Cloak
        [1255014] = { k = "unknown", r = "Pattern: Timbermaw Tunic", pr = 252484 }, -- Timbermaw Tunic
        [1255013] = { k = "unknown", r = "Pattern: Warbear Helm", pr = 252485 }, -- Warbear Helm
        [28474] = { k = "unknown" }, -- Bramblewood Belt
        [28473] = { k = "unknown" }, -- Bramblewood Boots
        [28472] = { k = "unknown" }, -- Bramblewood Helm
        [24703] = { k = "unknown" }, -- Dreamscale Breastplate
        [28224] = { k = "unknown" }, -- Icy Scale Bracers
        [28222] = { k = "unknown" }, -- Icy Scale Breastplate
        [28223] = { k = "unknown" }, -- Icy Scale Gauntlets
        [19106] = { k = "unknown" }, -- Onyxia Scale Breastplate
        [19093] = { k = "unknown" }, -- Onyxia Scale Cloak
        [28221] = { k = "unknown" }, -- Polar Bracers
        [28220] = { k = "unknown" }, -- Polar Gloves
        [28219] = { k = "unknown" }, -- Polar Tunic
    },
    ["Tailoring"] = {
        [1257013] = { k = "vendor", r = "Pattern: Linen Reagent Bag", v = { -26, 3364 }, p = "1 silver 50 copper", pr = 253664 }, -- Linen Reagent Bag
        [2389] = { k = "world", i = 2598, r = "Pattern: Red Linen Robe", t = { "World drop, mobs level 5–25" }, pr = 2572 }, -- Red Linen Robe
        [7630] = { k = "vendor", i = 6270, r = "Pattern: Blue Linen Vest", v = { 4189, 3364, 66, 3485, 3522 }, lim = true, p = "2 silver", pr = 6240 }, -- Blue Linen Vest
        [7629] = { k = "world", i = 6271, r = "Pattern: Red Linen Vest", t = { "World drop, mobs level 5–25" }, pr = 6239 }, -- Red Linen Vest
        [7633] = { k = "vendor", i = 6272, r = "Pattern: Blue Linen Robe", v = { 4168, 3556, 1250, 3485, 3499 }, lim = true, p = "3 silver", pr = 6242 }, -- Blue Linen Robe
        [1257368] = { k = "unknown", r = "Pattern: Novice Arcanist's Sash" }, -- Novice Arcanist's Sash
        [1257369] = { k = "unknown", r = "Pattern: Novice Ardent's Sash" }, -- Novice Ardent's Sash
        [1301466] = { k = "vendor", r = "Pattern: Azure Stormsewn Cord", v = { -12 }, p = "9 silver 50 copper", pr = 277037 }, -- Azure Stormsewn Cord
        [1301464] = { k = "vendor", r = "Pattern: Azure Stormsewn Cuffs", v = { -12 }, p = "9 silver 50 copper", pr = 277035 }, -- Azure Stormsewn Cuffs
        [1301442] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Cord", v = { -12 }, p = "9 silver 50 copper", pr = 277013 }, -- Cloudy Stormsewn Cord
        [1301440] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Cuffs", v = { -12 }, p = "9 silver 50 copper", pr = 277011 }, -- Cloudy Stormsewn Cuffs
        [6686] = { k = "drop,vendor", i = 5771, r = "Pattern: Red Linen Bag", v = { 4189, 3005, 843, 3556 }, lim = true, p = "2 silver", t = { "Drop: Defias Looter (Westfall) 1.94%; Pyrewood Tailor (Silverpine Forest) 1.1%" }, pr = 5762 }, -- Red Linen Bag
        [1301465] = { k = "vendor", r = "Pattern: Azure Stormsewn Handwraps", v = { -12 }, p = "11 silver", pr = 277036 }, -- Azure Stormsewn Handwraps
        [1301469] = { k = "vendor", r = "Pattern: Azure Stormsewn Shoes", v = { -12 }, p = "11 silver", pr = 277039 }, -- Azure Stormsewn Shoes
        [1301441] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Handwraps", v = { -12 }, p = "11 silver", pr = 277012 }, -- Cloudy Stormsewn Handwraps
        [1301444] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Shoes", v = { -12 }, p = "11 silver", pr = 277015 }, -- Cloudy Stormsewn Shoes
        [1301468] = { k = "vendor", r = "Pattern: Azure Stormsewn Leggings", v = { -12 }, p = "13 silver 15 copper", pr = 277038 }, -- Azure Stormsewn Leggings
        [1301463] = { k = "vendor", r = "Pattern: Azure Stormsewn Vest", v = { -12 }, p = "13 silver 15 copper", pr = 277034 }, -- Azure Stormsewn Vest
        [1301443] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Leggings", v = { -12 }, p = "13 silver 15 copper", pr = 277014 }, -- Cloudy Stormsewn Leggings
        [1301439] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Vest", v = { -12 }, p = "13 silver 15 copper", pr = 277010 }, -- Cloudy Stormsewn Vest
        [1257372] = { k = "favor,vendor", r = "Pattern: Flame Boots", v = { -27, -28 }, f = 30 }, -- Flame Boots
        [1257374] = { k = "favor,vendor", r = "Pattern: Pearly Boots", v = { -27, -28 }, f = 30 }, -- Pearly Boots
        [1257370] = { k = "favor,vendor", r = "Pattern: Pristine Boots", v = { -27, -28 }, f = 30 }, -- Pristine Boots
        [1257373] = { k = "favor,vendor", r = "Pattern: Shadow Boots", v = { -27, -28 }, f = 30 }, -- Shadow Boots
        [1257375] = { k = "favor,vendor", r = "Pattern: Shining Boots", v = { -27, -28 }, f = 30 }, -- Shining Boots
        [1257371] = { k = "favor,vendor", r = "Pattern: Silky Boots", v = { -27, -28 }, f = 30 }, -- Silky Boots
        [1257017] = { k = "vendor", r = "Pattern: Woolen Reagent Bag", v = { -26, 3364 }, p = "2 silver 50 copper", pr = 253667 }, -- Woolen Reagent Bag
        [12047] = { k = "drop", i = 10316, r = "Pattern: Colorful Kilt", t = { "Drop: Azzere the Skyblade (The Barrens) 0.16%; Klaven Mortwake (Westfall) 0.14% +1 more" }, pr = 10048 }, -- Colorful Kilt
        [1257378] = { k = "drop", r = "Pattern: Filigreed Flame Gown", t = { "Drop: Fel Steed (Shadowfang Keep) 0.04%; Rhahk'Zor (The Deadmines) 0.03% +4 more" }, pr = 253905 }, -- Filigreed Flame Gown
        [1257380] = { k = "drop", r = "Pattern: Filigreed Pearly Gown", t = { "Drop: Fel Steed (Shadowfang Keep) 0.06%; Bazzalan (Ragefire Chasm) 0.02% +1 more" }, pr = 253909 }, -- Filigreed Pearly Gown
        [1257376] = { k = "drop", r = "Pattern: Filigreed Pristine Gown", t = { "Drop: Fel Steed (Shadowfang Keep) 0.02%; Sneed (The Deadmines) 0.02%" }, pr = 253901 }, -- Filigreed Pristine Gown
        [1257379] = { k = "drop", r = "Pattern: Filigreed Shadow Gown", t = { "Drop: Fel Steed (Shadowfang Keep) 0.05%; Bazzalan (Ragefire Chasm) 0.04% +2 more" }, pr = 253907 }, -- Filigreed Shadow Gown
        [1257381] = { k = "drop", r = "Pattern: Filigreed Shining Gown", t = { "Drop: Bazzalan (Ragefire Chasm) 0.02%; Fel Steed (Shadowfang Keep) 0.01% +2 more" }, pr = 253911 }, -- Filigreed Shining Gown
        [1257377] = { k = "drop", r = "Pattern: Filigreed Silky Gown", t = { "Drop: Fel Steed (Shadowfang Keep) 0.02%; Gilnid (The Deadmines) 0.01% +3 more" }, pr = 253903 }, -- Filigreed Silky Gown
        [3847] = { k = "drop", i = 4345, r = "Pattern: Red Woolen Boots", t = { "Drop: Rocklance (The Barrens) 0.32%; Brawler (Loch Modan) 0.24% +1 more" }, pr = 4313 }, -- Red Woolen Boots
        [7636] = { k = "unknown" }, -- Green Woolen Robe
        [7639] = { k = "vendor", i = 6274, r = "Pattern: Blue Overalls", v = { 1347, 3364, 843, 2394, 5944 }, lim = true, p = "4 silver", pr = 6263 }, -- Blue Overalls
        [1257384] = { k = "favor,vendor", r = "Pattern: Flame Gloves", v = { -27, -28 }, f = 30 }, -- Flame Gloves
        [3758] = { k = "drop", i = 4292, r = "Pattern: Green Woolen Bag", t = { "Drop: Swinegart Spearhide (The Barrens) 0.54%; Riverpaw Overseer (Westfall) 0.34% +1 more" }, pr = 4241 }, -- Green Woolen Bag
        [1257386] = { k = "favor,vendor", r = "Pattern: Pearly Gloves", v = { -27, -28 }, f = 30 }, -- Pearly Gloves
        [1257382] = { k = "favor,vendor", r = "Pattern: Pristine Gloves", v = { -27, -28 }, f = 30 }, -- Pristine Gloves
        [1257385] = { k = "favor,vendor", r = "Pattern: Shadow Gloves", v = { -27, -28 }, f = 30 }, -- Shadow Gloves
        [1257387] = { k = "favor,vendor", r = "Pattern: Shining Gloves", v = { -27, -28 }, f = 30 }, -- Shining Gloves
        [1257383] = { k = "favor,vendor", r = "Pattern: Silky Gloves", v = { -27, -28 }, f = 30 }, -- Silky Gloves
        [2403] = { k = "drop", i = 2601, r = "Pattern: Gray Woolen Robe", t = { "Drop: Aean Swiftriver (The Barrens) 0.08%; Ardo Dirtpaw (Redridge Mountains) 0.08% +1 more" }, pr = 2585 }, -- Gray Woolen Robe
        [3844] = { k = "drop", i = 4346, r = "Pattern: Heavy Woolen Cloak", t = { "Drop: Mad Magglish (The Barrens) 0.18%; Old Murk-Eye (Westfall) 0.16% +1 more" }, pr = 4311 }, -- Heavy Woolen Cloak
        [1257390] = { k = "favor,vendor", r = "Pattern: Flame Sash", v = { -27, -28 }, f = 30 }, -- Flame Sash
        [1257392] = { k = "favor,vendor", r = "Pattern: Pearly Sash", v = { -27, -28 }, f = 30 }, -- Pearly Sash
        [1257388] = { k = "favor,vendor", r = "Pattern: Pristine Sash", v = { -27, -28 }, f = 30 }, -- Pristine Sash
        [1257391] = { k = "favor,vendor", r = "Pattern: Shadow Sash", v = { -27, -28 }, f = 30 }, -- Shadow Sash
        [1257393] = { k = "favor,vendor", r = "Pattern: Shining Sash", v = { -27, -28 }, f = 30 }, -- Shining Sash
        [1257389] = { k = "favor,vendor", r = "Pattern: Silky Sash", v = { -27, -28 }, f = 30 }, -- Silky Sash
        [7643] = { k = "vendor", r = "Pattern: Greater Adept's Robe", v = { 4168, 4577 }, lim = true, p = "8 silver", pr = 6264 }, -- Greater Adept's Robe
        [6688] = { k = "drop,vendor", i = 5772, r = "Pattern: Red Woolen Bag", v = { 4189, 3364, 777, 1454, 1474, 3005, 3485, 3537, 3683, 4577, 5944 }, lim = true, p = "5 silver", t = { "Drop: Defias Renegade Mage (Westfall) 2.56%; Hillsbrad Tailor (Hillsbrad Foothills) 1.8%" }, pr = 5763 }, -- Red Woolen Bag
        [3849] = { k = "drop", i = 4347, r = "Pattern: Reinforced Woolen Shoulders", t = { "Drop: Galak Packhound (Thousand Needles) 0.24%; Gesharahan (The Barrens) 0.22% +1 more" }, pr = 4315 }, -- Reinforced Woolen Shoulders
        [7892] = { k = "drop", i = 6390, r = "Pattern: Stylish Blue Shirt", t = { "Drop: Galak Packhound (Thousand Needles) 0.36%; Lake Thresher (Redridge Mountains) 0.28% +1 more" }, pr = 6384 }, -- Stylish Blue Shirt
        [7893] = { k = "drop", i = 6391, r = "Pattern: Stylish Green Shirt", t = { "Drop: Blackrock Hunter (Redridge Mountains) 0.1%; Thora Feathermoon (The Barrens) 0.1% +1 more" }, pr = 6385 }, -- Stylish Green Shirt
        [1257396] = { k = "drop", r = "Pattern: Filigreed Flame Leggings", t = { "Drop: Lady Sarevess (Blackfathom Deeps) 0.04%; Ghamoo-ra (Blackfathom Deeps) 0.03% +1 more" }, pr = 253941 }, -- Filigreed Flame Leggings
        [1257398] = { k = "drop", r = "Pattern: Filigreed Pearly Leggings", t = { "Drop: Shadow Charger (Shadowfang Keep) 0.04%; Ghamoo-ra (Blackfathom Deeps)" }, pr = 253945 }, -- Filigreed Pearly Leggings
        [1257394] = { k = "drop", r = "Pattern: Filigreed Pristine Leggings", t = { "Drop: Ghamoo-ra (Blackfathom Deeps) 0.03%; Edwin VanCleef (The Deadmines) 0.02% +2 more" }, pr = 253937 }, -- Filigreed Pristine Leggings
        [1257397] = { k = "drop", r = "Pattern: Filigreed Shadow Leggings", t = { "Drop: Lady Sarevess (Blackfathom Deeps) 0.04%; Ghamoo-ra (Blackfathom Deeps) 0.02% +2 more" }, pr = 253943 }, -- Filigreed Shadow Leggings
        [1257399] = { k = "drop", r = "Pattern: Filigreed Shining Leggings", t = { "Drop: Shadow Charger (Shadowfang Keep) 0.04%; Lady Sarevess (Blackfathom Deeps) 0.02% +1 more" }, pr = 253947 }, -- Filigreed Shining Leggings
        [1257395] = { k = "drop", r = "Pattern: Filigreed Silky Leggings", t = { "Drop: Ghamoo-ra (Blackfathom Deeps) 0.03%; Shadow Charger (Shadowfang Keep) 0.02% +1 more" }, pr = 253939 }, -- Filigreed Silky Leggings
        [1257402] = { k = "favor,vendor", r = "Pattern: Flame Circlet", v = { -27, -28 }, f = 30 }, -- Flame Circlet
        [1257404] = { k = "favor,vendor", r = "Pattern: Pearly Circlet", v = { -27, -28 }, f = 30 }, -- Pearly Circlet
        [3868] = { k = "drop", i = 4348, r = "Pattern: Phoenix Gloves", t = { "Drop: Thragomm (Loch Modan) 0.16%; Sarilus Foulborne (The Barrens) 0.14% +1 more" }, pr = 4331 }, -- Phoenix Gloves
        [3851] = { k = "drop", i = 4349, r = "Pattern: Phoenix Pants", t = { "Drop: Trigore the Lasher (The Barrens) 0.64%; Swinegart Spearhide (The Barrens) 0.54% +1 more" }, pr = 4317 }, -- Phoenix Pants
        [1257400] = { k = "favor,vendor", r = "Pattern: Pristine Circlet", v = { -27, -28 }, f = 30 }, -- Pristine Circlet
        [1257403] = { k = "favor,vendor", r = "Pattern: Shadow Circlet", v = { -27, -28 }, f = 30 }, -- Shadow Circlet
        [1257405] = { k = "favor,vendor", r = "Pattern: Shining Circlet", v = { -27, -28 }, f = 30 }, -- Shining Circlet
        [1257401] = { k = "favor,vendor", r = "Pattern: Silky Circlet", v = { -27, -28 }, f = 30 }, -- Silky Circlet
        [3869] = { k = "vendor", i = 14627, r = "Pattern: Bright Yellow Shirt", v = { 2668 }, lim = true, p = "8 silver", pr = 4332 }, -- Bright Yellow Shirt
        [1257408] = { k = "favor,vendor", r = "Pattern: Flame Gown", v = { -27, -28 }, f = 30 }, -- Flame Gown
        [1257410] = { k = "favor,vendor", r = "Pattern: Pearly Gown", v = { -27, -28 }, f = 30 }, -- Pearly Gown
        [1257406] = { k = "favor,vendor", r = "Pattern: Pristine Gown", v = { -27, -28 }, f = 30 }, -- Pristine Gown
        [1257409] = { k = "favor,vendor", r = "Pattern: Shadow Gown", v = { -27, -28 }, f = 30 }, -- Shadow Gown
        [1257411] = { k = "favor,vendor", r = "Pattern: Shining Gown", v = { -27, -28 }, f = 30 }, -- Shining Gown
        [1257407] = { k = "favor,vendor", r = "Pattern: Silky Gown", v = { -27, -28 }, f = 30 }, -- Silky Gown
        [3856] = { k = "drop", i = 4350, r = "Pattern: Spider Silk Slippers", t = { "Drop: Tor'gan (Arathi Highlands) 37.9%; Zaruk (Arathi Highlands) 27.9% +1 more" }, pr = 4321 }, -- Spider Silk Slippers
        [3870] = { k = "vendor", i = 6401, r = "Pattern: Dark Silk Shirt", v = { 2669, 2394 }, lim = true, p = "11 silver", pr = 4333 }, -- Dark Silk Shirt
        [8778] = { k = "unknown" }, -- Boots of Darkness
        [3854] = { k = "vendor", i = 7114, r = "Pattern: Azure Silk Gloves", v = { 2679, 9636 }, lim = true, p = "10 silver", pr = 4319 }, -- Azure Silk Gloves
        [8780] = { k = "drop", i = 7092, r = "Pattern: Hands of Darkness", t = { "Drop: Rot Hide Bruiser (Silverpine Forest) 0.5%; Hannah Bladeleaf (The Barrens) 0.22% +1 more" }, pr = 7047 }, -- Hands of Darkness
        [1257415] = { k = "drop", r = "Pattern: Filigreed Flame Circlet", t = { "Drop: Lorgus Jett (Blackfathom Deeps) 0.08%; Baron Aquanis (Blackfathom Deeps) 0.04% +6 more" }, pr = 253979 }, -- Filigreed Flame Circlet
        [1257417] = { k = "drop", r = "Pattern: Filigreed Pearly Circlet", t = { "Drop: Lorgus Jett (Blackfathom Deeps) 0.08%; Aku'mai (Blackfathom Deeps) 0.06% +3 more" }, pr = 253983 }, -- Filigreed Pearly Circlet
        [1257413] = { k = "drop", r = "Pattern: Filigreed Pristine Circlet", t = { "Drop: Blind Hunter (Razorfen Kraul) 0.12%; Charlga Razorflank (Razorfen Kraul) 0.02% +3 more" }, pr = 253975 }, -- Filigreed Pristine Circlet
        [1257416] = { k = "drop", r = "Pattern: Filigreed Shadow Circlet", t = { "Drop: Lorgus Jett (Blackfathom Deeps) 0.08%; Old Serra'kis (Blackfathom Deeps) 0.03% +5 more" }, pr = 253981 }, -- Filigreed Shadow Circlet
        [1257418] = { k = "drop", r = "Pattern: Filigreed Shining Circlet", t = { "Drop: Death Speaker Jargba (Razorfen Kraul) 0.02%; Overlord Ramtusk (Razorfen Kraul) 0.02% +3 more" }, pr = 253985 }, -- Filigreed Shining Circlet
        [1257414] = { k = "drop", r = "Pattern: Filigreed Silky Circlet", t = { "Drop: Dark Iron Ambassador (Gnomeregan) 0.34%; Lorgus Jett (Blackfathom Deeps) 0.16% +5 more" }, pr = 253977 }, -- Filigreed Silky Circlet
        [1257412] = { k = "vendor", r = "Pattern: Silk Reagent Bag", v = { -5 }, p = "10 silver", pr = 253973 }, -- Silk Reagent Bag
        [1257421] = { k = "favor,vendor", r = "Pattern: Flame Leggings", v = { -27, -28 }, f = 30 }, -- Flame Leggings
        [1257423] = { k = "favor,vendor", r = "Pattern: Pearly Leggings", v = { -27, -28 }, f = 30 }, -- Pearly Leggings
        [1257419] = { k = "favor,vendor", r = "Pattern: Pristine Leggings", v = { -27, -28 }, f = 30 }, -- Pristine Leggings
        [6692] = { k = "drop", i = 5773, r = "Pattern: Robes of Arcana", t = { "Drop: Dark Strand Voidcaller (Darkshore) 1.88%; Defias Enchanter (Duskwood) 1.78% +1 more" }, pr = 5770 }, -- Robes of Arcana
        [1257422] = { k = "favor,vendor", r = "Pattern: Shadow Leggings", v = { -27, -28 }, f = 30 }, -- Shadow Leggings
        [1257424] = { k = "favor,vendor", r = "Pattern: Shining Leggings", v = { -27, -28 }, f = 30 }, -- Shining Leggings
        [1257420] = { k = "favor,vendor", r = "Pattern: Silky Leggings", v = { -27, -28 }, f = 30 }, -- Silky Leggings
        [8782] = { k = "drop", i = 7091, r = "Pattern: Truefaith Gloves", t = { "Drop: Swinegart Spearhide (The Barrens) 0.54%; Taskmaster Whipfang (Stonetalon Mountains) 0.28% +1 more" }, pr = 7049 }, -- Truefaith Gloves
        [3857] = { k = "vendor", r = "Pattern: Enchanter's Cowl", v = { 2670 }, lim = true, p = "10 silver", pr = 4322 }, -- Enchanter's Cowl
        [8784] = { k = "drop", i = 7090, r = "Pattern: Green Silk Armor", t = { "Drop: Scorpashi Lasher (Desolace) 5%; Murkgill Oracle (Stranglethorn Vale) 0.12% +1 more" }, pr = 7065 }, -- Green Silk Armor
        [3858] = { k = "drop", i = 4351, r = "Pattern: Shadow Hood", t = { "Drop: Otto (Arathi Highlands) 0.04%; Bleakheart Hellcaller (Ashenvale) 0.02% +1 more" }, pr = 4323 }, -- Shadow Hood
        [1263032] = { k = "vendor", r = "Blueprint: Spinning Wheel", v = { -4 }, p = "15 silver", pr = 279943 }, -- Spinning Wheel
        [12091] = { k = "vendor", i = 10325, r = "Pattern: White Wedding Dress", v = { 1347, 3005 }, lim = true, p = "1 gold", pr = 10040 }, -- White Wedding Dress
        [12093] = { k = "vendor", i = 10326, r = "Pattern: Tuxedo Jacket", v = { 8681, 4577 }, lim = true, p = "50 silver", pr = 10036 }, -- Tuxedo Jacket
        [8786] = { k = "vendor", i = 7089, r = "Pattern: Azure Silk Cloak", v = { 6576, 6574 }, lim = true, p = "15 silver", pr = 7053 }, -- Azure Silk Cloak
        [3860] = { k = "drop", i = 4352, r = "Pattern: Boots of the Enchanter", t = { "Drop: Terrowulf Packlord (Ashenvale) 1.14%; Caverndeep Looter (Dun Morogh) 0.32% +1 more" }, pr = 4325 }, -- Boots of the Enchanter
        [1257425] = { k = "drop", r = "Pattern: Earthen Leggings", t = { "Drop: Gravelsnout Surveyor (Thousand Needles)" }, pr = 253999 }, -- Earthen Leggings
        [6693] = { k = "drop", i = 5774, r = "Pattern: Green Silk Pack", t = { "Drop: Saltscale Forager (Stranglethorn Vale) 0.12%; Captain Ironhill (Hillsbrad Foothills) 0.1% +1 more" }, pr = 5764 }, -- Green Silk Pack
        [12089] = { k = "vendor", i = 10323, r = "Pattern: Tuxedo Pants", v = { 8681, 4577 }, lim = true, p = "45 silver", pr = 10035 }, -- Tuxedo Pants
        [8789] = { k = "vendor", i = 7087, r = "Pattern: Crimson Silk Cloak", v = { 2670 }, lim = true, p = "12 silver", pr = 7056 }, -- Crimson Silk Cloak
        [1257432] = { k = "unknown", r = "Pattern: Earthen Silk Slippers", pr = 254013 }, -- Earthen Silk Slippers
        [3863] = { k = "drop", i = 4353, r = "Pattern: Spider Belt", t = { "Drop: Morbent Fel (Duskwood) 0.14%; Granistad (Hillsbrad Foothills) 0.08% +1 more" }, pr = 4328 }, -- Spider Belt
        [3872] = { k = "drop", i = 4354, r = "Pattern: Rich Purple Silk Shirt", t = { "Drop: Daggerspine Raider (Arathi Highlands) 0.02%; Elder Crag Coyote (Badlands) 0.02% +1 more" }, pr = 4335 }, -- Rich Purple Silk Shirt
        [6695] = { k = "drop", i = 5775, r = "Pattern: Black Silk Pack", t = { "Drop: Syndicate Spy (Alterac Mountains) 2.16%; Theramore Infiltrator (Dustwallow Marsh) 0.92%" }, pr = 5765 }, -- Black Silk Pack
        [1257433] = { k = "unknown", r = "Pattern: Earthen Silk Hood", pr = 254015 }, -- Earthen Silk Hood
        [21945] = { k = "unknown", i = 17724, r = "Pattern: Green Holiday Shirt" }, -- Green Holiday Shirt
        [8795] = { k = "drop", i = 7085, r = "Pattern: Azure Shoulders", t = { "Drop: Deepstrider Giant (Desolace) 0.14%; Giant Darkfang Spider (Dustwallow Marsh) 0.08% +1 more" }, pr = 7060 }, -- Azure Shoulders
        [8793] = { k = "drop", i = 7084, r = "Pattern: Crimson Silk Shoulders", t = { "Drop: Magregan Deepshadow (Loch Modan) 0.08%; Rabid Bonepaw (Desolace) 0.08% +1 more" }, pr = 7059 }, -- Crimson Silk Shoulders
        [8797] = { k = "drop", i = 7086, r = "Pattern: Earthen Silk Belt", t = { "Drop: Saltscale Oracle (Stranglethorn Vale) 0.18%; Lord Falconcrest (Arathi Highlands) 0.08% +1 more" }, pr = 7061 }, -- Earthen Silk Belt
        [1257434] = { k = "unknown", r = "Pattern: Earthen Silk Gloves", pr = 254017 }, -- Earthen Silk Gloves
        [3873] = { k = "vendor", r = "Pattern: Black Swashbuckler's Shirt", v = { 2663 }, lim = true, p = "15 silver", pr = 4336 }, -- Black Swashbuckler's Shirt
        [1257439] = { k = "favor,vendor", r = "Pattern: Black Handwraps", v = { -27, -28 }, f = 60 }, -- Black Handwraps
        [1257435] = { k = "drop", r = "Pattern: Earthen Silk Cuffs", t = { "Drop: Mirefin Murloc (Dustwallow Marsh)" }, pr = 254019 }, -- Earthen Silk Cuffs
        [1257438] = { k = "favor,vendor", r = "Pattern: Fiery Handwraps", v = { -27, -28 }, f = 60 }, -- Fiery Handwraps
        [1257437] = { k = "favor,vendor", r = "Pattern: Frothing Handwraps", v = { -27, -28 }, f = 60 }, -- Frothing Handwraps
        [1257436] = { k = "drop", r = "Pattern: Gilded Handwraps", t = { "Drop: Saltscale Oracle (Stranglethorn Vale)" }, pr = 254021 }, -- Gilded Handwraps
        [1257440] = { k = "favor,vendor", r = "Pattern: Golden Handwraps", v = { -27, -28 }, f = 60 }, -- Golden Handwraps
        [3862] = { k = "vendor", i = 4355, r = "Pattern: Icy Cloak", v = { 2381, 6567 }, lim = true, p = "15 silver", pr = 4327 }, -- Icy Cloak
        [1257441] = { k = "favor,vendor", r = "Pattern: Radiant Handwraps", v = { -27, -28 }, f = 60 }, -- Radiant Handwraps
        [3864] = { k = "drop", i = 4356, r = "Pattern: Star Belt", t = { "Drop: Lord Sakrasis (Stranglethorn Vale) 0.12%; Mosh'Ogg Spellcrafter (Stranglethorn Vale) 0.02% +1 more" }, pr = 4329 }, -- Star Belt
        [8802] = { k = "vendor", i = 7088, r = "Pattern: Crimson Silk Robe", v = { 6568 }, lim = true, p = "50 silver", pr = 7063 }, -- Crimson Silk Robe
        [1257442] = { k = "drop", r = "Pattern: Earthen Silk Shoulders", t = { "Drop: Dustbelcher Mystic (Badlands)" }, pr = 254033 }, -- Earthen Silk Shoulders
        [1301540] = { k = "vendor", r = "Pattern: Azure Stormsewn Cowl", v = { -13 }, p = "10 gold", pr = 277054 }, -- Azure Stormsewn Cowl
        [1301541] = { k = "vendor", r = "Pattern: Azure Stormsewn Epaulets", v = { -13 }, p = "10 gold", pr = 277055 }, -- Azure Stormsewn Epaulets
        [1301532] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Cowl", v = { -14 }, p = "10 gold", pr = 277046 }, -- Cloudy Stormsewn Cowl
        [1301533] = { k = "vendor", r = "Pattern: Cloudy Stormsewn Epaulets", v = { -14 }, p = "10 gold", pr = 277047 }, -- Cloudy Stormsewn Epaulets
        [12059] = { k = "drop", i = 10301, r = "Pattern: White Bandit Mask", t = { "Drop: Molt Thorn (Swamp of Sorrows) 0.96%; Rock Worm (Desolace) 0.14% +1 more" }, pr = 10008 }, -- White Bandit Mask
        [12060] = { k = "drop", i = 10302, r = "Pattern: Red Mageweave Pants", t = { "Drop: Caretaker Nevlin (Arathi Highlands) 0.26%; Snarler (Feralas) 0.24% +1 more" }, pr = 10009 }, -- Red Mageweave Pants
        [12056] = { k = "drop", i = 10300, r = "Pattern: Red Mageweave Vest", t = { "Drop: Anathemus (Badlands) 0.18%; Highland Thrasher (Arathi Highlands) 0.08% +1 more" }, pr = 10007 }, -- Red Mageweave Vest
        [12064] = { k = "vendor", i = 10311, r = "Pattern: Orange Martial Shirt", v = { 4168, 3005 }, lim = true, p = "30 silver", pr = 10052 }, -- Orange Martial Shirt
        [12063] = { k = "vendor", i = 10304, r = "Pattern: Stormcloth Gloves", v = { -5 }, p = "68 silver 75 copper", pr = 10011 }, -- Stormcloth Gloves
        [12062] = { k = "unknown", i = 10303, r = "Pattern: Stormcloth Pants", pr = 10010 }, -- Stormcloth Pants
        [1257447] = { k = "unknown", r = "Pattern: Black Cord", pr = 254043 }, -- Black Cord
        [1257446] = { k = "unknown", r = "Pattern: Fiery Cord", pr = 254041 }, -- Fiery Cord
        [1257445] = { k = "unknown", r = "Pattern: Frothing Cord", pr = 254039 }, -- Frothing Cord
        [1257444] = { k = "unknown", r = "Pattern: Gilded Cord", pr = 254037 }, -- Gilded Cord
        [1257448] = { k = "drop", r = "Pattern: Golden Cord", t = { "Drop: Amnennar the Coldbringer (Razorfen Downs)" }, pr = 254045 }, -- Golden Cord
        [1257449] = { k = "unknown", r = "Pattern: Radiant Cord", pr = 254047 }, -- Radiant Cord
        [12075] = { k = "vendor", i = 10314, r = "Pattern: Lavender Mageweave Shirt", v = { 8681, 3364 }, lim = true, p = "40 silver", pr = 10054 }, -- Lavender Mageweave Shirt
        [1257443] = { k = "favor,vendor", r = "Pattern: Mageweave Reagent Bag", v = { -27, -28 }, f = 60 }, -- Mageweave Reagent Bag
        [27658] = { k = "vendor", i = 22307, r = "Pattern: Enchanted Mageweave Pouch", v = { 4228, 3346, 1318, 3012, 4617, 5158, 5757, 5758, 15419 }, p = "60 silver", pr = 22246 }, -- Enchanted Mageweave Pouch
        [12066] = { k = "drop", i = 10312, r = "Pattern: Red Mageweave Gloves", t = { "Drop: Warleader Krazzilak (Tanaris) 0.24%; Emerald Ooze (The Hinterlands) 0.11% +1 more" }, pr = 10018 }, -- Red Mageweave Gloves
        [12068] = { k = "unknown", i = 10313, r = "Pattern: Stormcloth Vest" }, -- Stormcloth Vest
        [12080] = { k = "vendor", i = 10317, r = "Pattern: Pink Mageweave Shirt", v = { 8681, 3364 }, lim = true, p = "40 silver", pr = 10055 }, -- Pink Mageweave Shirt
        [1257452] = { k = "favor,vendor", r = "Pattern: Netherflame Shoulders", v = { -27, -28 }, f = 60 }, -- Netherflame Shoulders
        [1257451] = { k = "favor,vendor", r = "Pattern: Netherfroth Shoulders", v = { -27, -28 }, f = 60 }, -- Netherfroth Shoulders
        [1257450] = { k = "favor,vendor", r = "Pattern: Nethergeld Shoulders", v = { -27, -28 }, f = 60 }, -- Nethergeld Shoulders
        [1257455] = { k = "favor,vendor", r = "Pattern: Netherlight Shoulders", v = { -27, -28 }, f = 60 }, -- Netherlight Shoulders
        [1257453] = { k = "favor,vendor", r = "Pattern: Netherpearl Shoulders", v = { -27, -28 }, f = 60 }, -- Netherpearl Shoulders
        [1257454] = { k = "favor,vendor", r = "Pattern: Nethershine Shoulders", v = { -27, -28 }, f = 60 }, -- Nethershine Shoulders
        [12078] = { k = "drop", i = 10315, r = "Pattern: Red Mageweave Shoulders", t = { "Drop: Caretaker Weston (Arathi Highlands) 0.58%; Mojo the Twisted (Blasted Lands) 0.28%" }, pr = 10029 }, -- Red Mageweave Shoulders
        [12085] = { k = "vendor", i = 10321, r = "Pattern: Tuxedo Shirt", v = { 8681, 4577 }, lim = true, p = "45 silver", pr = 10034 }, -- Tuxedo Shirt
        [12081] = { k = "vendor", r = "Pattern: Admiral's Hat", v = { 2672 }, lim = true, p = "70 silver", pr = 10030 }, -- Admiral's Hat
        [12084] = { k = "drop", i = 10320, r = "Pattern: Red Mageweave Headband", t = { "Drop: Grimungous (The Hinterlands) 1%; Deatheye (Blasted Lands) 0.19% +1 more" }, pr = 10033 }, -- Red Mageweave Headband
        [12086] = { k = "quest", i = 10463, r = "Pattern: Shadoweave Mask", t = { "Quest: The Undermarket" }, pr = 10025 }, -- Shadoweave Mask
        [12083] = { k = "unknown", i = 10319, r = "Pattern: Stormcloth Headband", pr = 10032 }, -- Stormcloth Headband
        [12087] = { k = "unknown", i = 10322, r = "Pattern: Stormcloth Shoulders", pr = 10038 }, -- Stormcloth Shoulders
        [26403] = { k = "quest", i = 21722, r = "Pattern: Festival Dress", t = { "Quest: Festive Recipes" }, pr = 21154 }, -- Festival Dress
        [26407] = { k = "quest", i = 21723, r = "Pattern: Festival Suit", t = { "Quest: Festive Recipes" }, pr = 21542 }, -- Festival Suit
        [1257458] = { k = "favor,vendor", r = "Pattern: Netherflame Cuffs", v = { -27, -28 }, f = 60 }, -- Netherflame Cuffs
        [1257457] = { k = "favor,vendor", r = "Pattern: Netherfroth Cuffs", v = { -27, -28 }, f = 60 }, -- Netherfroth Cuffs
        [1257456] = { k = "favor,vendor", r = "Pattern: Nethergeld Cuffs", v = { -27, -28 }, f = 60 }, -- Nethergeld Cuffs
        [1257461] = { k = "favor,vendor", r = "Pattern: Netherlight Cuffs", v = { -27, -28 }, f = 60 }, -- Netherlight Cuffs
        [1257459] = { k = "favor,vendor", r = "Pattern: Netherpearl Cuffs", v = { -27, -28 }, f = 60 }, -- Netherpearl Cuffs
        [1257460] = { k = "favor,vendor", r = "Pattern: Nethershine Cuffs", v = { -27, -28 }, f = 60 }, -- Nethershine Cuffs
        [12090] = { k = "unknown", i = 10324, r = "Pattern: Stormcloth Boots", pr = 10039 }, -- Stormcloth Boots
        [18404] = { k = "drop", i = 14467, r = "Pattern: Frostweave Robe", t = { "Drop: Master Feardred (Azshara) 0.59%; Strashaz Hydra (Dustwallow Marsh) 0.29% +1 more" }, pr = 13868 }, -- Frostweave Robe
        [18403] = { k = "drop", i = 14466, r = "Pattern: Frostweave Tunic", t = { "Drop: Veyzhak the Cannibal (Swamp of Sorrows) 1.84%; High General Abbendis (Eastern Plaguelands) 0.76% +1 more" }, pr = 13869 }, -- Frostweave Tunic
        [1257469] = { k = "favor,vendor", r = "Pattern: Black Waistcord", v = { -27, -28 }, f = 60 }, -- Black Waistcord
        [18408] = { k = "drop", i = 14471, r = "Pattern: Cindercloth Vest", t = { "Drop: Twilight Fire Guard (Searing Gorge) 2.04%" }, pr = 14042 }, -- Cindercloth Vest
        [1257464] = { k = "unknown", r = "Pattern: Earthenweave Cord", pr = 254077 }, -- Earthenweave Cord
        [1257463] = { k = "unknown", r = "Pattern: Earthenweave Gloves", pr = 254075 }, -- Earthenweave Gloves
        [1257468] = { k = "favor,vendor", r = "Pattern: Fiery Waistcord", v = { -27, -28 }, f = 60 }, -- Fiery Waistcord
        [18411] = { k = "drop", i = 14474, r = "Pattern: Frostweave Gloves", t = { "Drop: High Priestess Hai'watna (Stranglethorn Vale) 0.45%; Tick (Tanaris) 0.16% +1 more" }, pr = 13870 }, -- Frostweave Gloves
        [1257467] = { k = "favor,vendor", r = "Pattern: Frothing Waistcord", v = { -27, -28 }, f = 60 }, -- Frothing Waistcord
        [1257462] = { k = "unknown", r = "Pattern: Ghostweave Cord", pr = 254073 }, -- Ghostweave Cord
        [1257466] = { k = "favor,vendor", r = "Pattern: Gilded Waistcord", v = { -27, -28 }, f = 60 }, -- Gilded Waistcord
        [1257470] = { k = "favor,vendor", r = "Pattern: Golden Waistcord", v = { -27, -28 }, f = 60 }, -- Golden Waistcord
        [1257471] = { k = "favor,vendor", r = "Pattern: Radiant Waistcord", v = { -27, -28 }, f = 60 }, -- Radiant Waistcord
        [18405] = { k = "vendor", i = 14468, r = "Pattern: Runecloth Bag", v = { 11189 }, lim = true, p = "1 gold 20 silver", pr = 14046 }, -- Runecloth Bag
        [1257465] = { k = "favor,vendor", r = "Pattern: Runecloth Reagent Bag", v = { -27, -28 }, f = 60 }, -- Runecloth Reagent Bag
        [18406] = { k = "vendor", i = 14469, r = "Pattern: Runecloth Robe", v = { 7940 }, lim = true, p = "1 gold 20 silver", pr = 13858 }, -- Runecloth Robe
        [18407] = { k = "drop", i = 14470, r = "Pattern: Runecloth Tunic", t = { "Drop: Emerald Ooze (The Hinterlands) 0.12%; Gordok Enforcer (Feralas) 0.1% +1 more" }, pr = 13857 }, -- Runecloth Tunic
        [26085] = { k = "vendor", i = 21358, r = "Pattern: Soul Pouch", v = { 6568 }, p = "1 gold 20 silver", pr = 21340 }, -- Soul Pouch
        [18410] = { k = "drop", i = 14473, r = "Pattern: Ghostweave Belt", t = { "Drop: Lingering Highborne (Azshara) 1.88%" }, pr = 14143 }, -- Ghostweave Belt
        [18409] = { k = "vendor", i = 14472, r = "Pattern: Runecloth Cloak", v = { 7940 }, lim = true, p = "1 gold 20 silver", pr = 13860 }, -- Runecloth Cloak
        [18415] = { k = "drop", i = 14479, r = "Pattern: Brightcloth Gloves", t = { "Drop: Spellmaw (Winterspring) 0.22%; Gurubashi Warrior (Stranglethorn Vale) 0.1% +1 more" }, pr = 14101 }, -- Brightcloth Gloves
        [18414] = { k = "drop", i = 14478, r = "Pattern: Brightcloth Robe", t = { "Drop: Zul'Brin Warpbranch (Eastern Plaguelands) 0.66%; Scarshield Grunt (Burning Steppes) 0.14% +1 more" }, pr = 14100 }, -- Brightcloth Robe
        [18412] = { k = "drop", i = 14476, r = "Pattern: Cindercloth Gloves", t = { "Drop: Twilight Fire Guard (Searing Gorge) 2.06%" }, pr = 14043 }, -- Cindercloth Gloves
        [1257472] = { k = "unknown", r = "Pattern: Earthenweave Boots", pr = 254093 }, -- Earthenweave Boots
        [18413] = { k = "drop", i = 14477, r = "Pattern: Ghostweave Gloves", t = { "Drop: Lingering Highborne (Azshara) 2.4%; Unseen Servant (Eastern Plaguelands) 2.1%" }, pr = 14142 }, -- Ghostweave Gloves
        [18416] = { k = "drop", i = 14480, r = "Pattern: Ghostweave Vest", t = { "Drop: Unseen Servant (Eastern Plaguelands) 1.96%" }, pr = 14141 }, -- Ghostweave Vest
        [18420] = { k = "drop", i = 14484, r = "Pattern: Brightcloth Cloak", t = { "Drop: Uhk'loc (Un'Goro Crater) 0.38%; Cyclone Warrior (Silithus) 0.17% +1 more" }, pr = 14103 }, -- Brightcloth Cloak
        [27724] = { k = "vendor", i = 22310, r = "Pattern: Cenarion Herb Bag", v = { 15179 }, p = "2 gold", pr = 22251 }, -- Cenarion Herb Bag
        [18418] = { k = "drop", i = 14482, r = "Pattern: Cindercloth Cloak", t = { "Drop: Thaurissan Firewalker (Burning Steppes) 1.78%" }, pr = 14044 }, -- Cindercloth Cloak
        [27659] = { k = "vendor", i = 22308, r = "Pattern: Enchanted Runecloth Bag", v = { 15419 }, p = "2 gold", pr = 22248 }, -- Enchanted Runecloth Bag
        [18419] = { k = "vendor", i = 14483, r = "Pattern: Felcloth Pants", v = { 12022 }, lim = true, p = "1 gold 60 silver", pr = 14107 }, -- Felcloth Pants
        [18417] = { k = "vendor", i = 14481, r = "Pattern: Runecloth Gloves", v = { 11189 }, lim = true, p = "1 gold 60 silver", pr = 13863 }, -- Runecloth Gloves
        [18421] = { k = "drop", i = 14485, r = "Pattern: Wizardweave Leggings", t = { "Drop: Dark Summoner (Eastern Plaguelands) 2.1%" }, pr = 14132 }, -- Wizardweave Leggings
        [18560] = { k = "vendor", r = "Pattern: Mooncloth", v = { 11189 }, p = "2 gold", cd = 96, pr = 14342 }, -- Mooncloth
        [1257476] = { k = "unknown", r = "Pattern: Black Gloves", pr = 254101 }, -- Black Gloves
        [1257475] = { k = "unknown", r = "Pattern: Fiery Gloves", pr = 254099 }, -- Fiery Gloves
        [1257474] = { k = "unknown", r = "Pattern: Frothing Gloves", pr = 254097 }, -- Frothing Gloves
        [1257473] = { k = "unknown", r = "Pattern: Gilded Gloves", pr = 254095 }, -- Gilded Gloves
        [1257477] = { k = "unknown", r = "Pattern: Golden Gloves", pr = 254103 }, -- Golden Gloves
        [1257478] = { k = "unknown", r = "Pattern: Radiant Gloves", pr = 254105 }, -- Radiant Gloves
        [1257482] = { k = "favor,vendor", r = "Pattern: Black Sandals", v = { -27, -28 }, f = 90 }, -- Black Sandals
        [18434] = { k = "drop", i = 14490, r = "Pattern: Cindercloth Pants", t = { "Drop: Thaurissan Firewalker (Burning Steppes) 1.96%" }, pr = 14045 }, -- Cindercloth Pants
        [18422] = { k = "drop", i = 14486, r = "Pattern: Cloak of Fire", t = { "Drop: Overmaster Pyron (Searing Gorge) 25%" } }, -- Cloak of Fire
        [1257481] = { k = "favor,vendor", r = "Pattern: Fiery Sandals", v = { -27, -28 }, f = 90 }, -- Fiery Sandals
        [18424] = { k = "drop", i = 14489, r = "Pattern: Frostweave Pants", t = { "Drop: Malfunctioning Reaver (Burning Steppes) 0.42%; Scarlet Judge (Western Plaguelands) 0.4% +1 more" }, pr = 13871 }, -- Frostweave Pants
        [1257480] = { k = "favor,vendor", r = "Pattern: Frothing Sandals", v = { -27, -28 }, f = 90 }, -- Frothing Sandals
        [1257479] = { k = "favor,vendor", r = "Pattern: Gilded Sandals", v = { -27, -28 }, f = 90 }, -- Gilded Sandals
        [1257483] = { k = "favor,vendor", r = "Pattern: Golden Sandals", v = { -27, -28 }, f = 90 }, -- Golden Sandals
        [1257484] = { k = "favor,vendor", r = "Pattern: Radiant Sandals", v = { -27, -28 }, f = 90 }, -- Radiant Sandals
        [18423] = { k = "vendor", i = 14488, r = "Pattern: Runecloth Boots", v = { 7940 }, lim = true, p = "2 gold", pr = 13864 }, -- Runecloth Boots
        [1257485] = { k = "unknown", r = "Pattern: Earthenweave Mantle", pr = 254119 }, -- Earthenweave Mantle
        [18437] = { k = "drop", i = 14492, r = "Pattern: Felcloth Boots", t = { "Drop: Demetria (Eastern Plaguelands) 0.54%; Cyclone Warrior (Silithus) 0.09%" }, pr = 14108 }, -- Felcloth Boots
        [18438] = { k = "drop", i = 14491, r = "Pattern: Runecloth Pants", t = { "Drop: Immolatus (Felwood) 0.66%; Strashaz Siren (Dustwallow Marsh) 0.2% +1 more" }, pr = 13865 }, -- Runecloth Pants
        [18439] = { k = "drop", i = 14494, r = "Pattern: Brightcloth Pants", t = { "Drop: Verdantine Tree Warder (The Hinterlands) 0.78%; Rex Ashil (Silithus) 0.4% +1 more" }, pr = 14104 }, -- Brightcloth Pants
        [1257488] = { k = "unknown", r = "Pattern: Earthenweave Leggings", pr = 254125 }, -- Earthenweave Leggings
        [18442] = { k = "drop", i = 14496, r = "Pattern: Felcloth Hood", t = { "Drop: Zora (Silithus) 0.19%; Manahound (Blasted Lands) 0.15% +1 more" }, pr = 14111 }, -- Felcloth Hood
        [18441] = { k = "drop", i = 14495, r = "Pattern: Ghostweave Pants", t = { "Drop: Spectral Citizen (Stratholme) 2.13%" }, pr = 14144 }, -- Ghostweave Pants
        [18436] = { k = "drop", i = 14493, r = "Pattern: Robe of Winter Night", t = { "Drop: Cobalt Mageweaver (Winterspring) 3%" } }, -- Robe of Winter Night
        [26086] = { k = "unknown" }, -- Felcloth Bag
        [18440] = { k = "drop", i = 14497, r = "Pattern: Mooncloth Leggings", t = { "Drop: Black Wyrmkin (Burning Steppes) 0.02%; Blackrock Slayer (Burning Steppes) 0.02% +1 more" }, pr = 14137 }, -- Mooncloth Leggings
        [44950] = { k = "unknown", r = "Pattern: Green Winter Clothes" }, -- Green Winter Clothes
        [44958] = { k = "unknown", r = "Pattern: Red Winter Clothes" }, -- Red Winter Clothes
        [1257486] = { k = "unknown", r = "Pattern: Earthenweave Vest", pr = 254121 }, -- Earthenweave Vest
        [1257489] = { k = "unknown", r = "Pattern: Ghostweave Mantle", pr = 254127 }, -- Ghostweave Mantle
        [1257487] = { k = "vendor", r = "Pattern: Runecloth Cuffs", v = { -16 }, p = "10 gold", pr = 254123 }, -- Runecloth Cuffs
        [18444] = { k = "drop", i = 14498, r = "Pattern: Runecloth Headband", t = { "Drop: Dreadlord (Blasted Lands) 0.2%; Emeraldon Tree Warder (Ashenvale) 0.14% +1 more" }, pr = 13866 }, -- Runecloth Headband
        [1257490] = { k = "unknown", r = "Pattern: Ghostweave Boots", pr = 254129 }, -- Ghostweave Boots
        [23664] = { k = "vendor", i = 19216, r = "Pattern: Argent Boots", v = { 11536, 10856, 10857 }, p = "2 gold 20 silver", pr = 19056 }, -- Argent Boots
        [27660] = { k = "drop", i = 22309, r = "Pattern: Big Bag of Enchantment", t = { "Drop: Magister Kalendris (Dire Maul) 15%" }, pr = 22249 }, -- Big Bag of Enchantment
        [1257491] = { k = "unknown", r = "Pattern: Earthenweave Cuffs", pr = 254131 }, -- Earthenweave Cuffs
        [18445] = { k = "drop", i = 14499, r = "Pattern: Mooncloth Bag", t = { "Drop: Hive'Regal Burrower (Silithus) 0.7%; General Colbatann (Winterspring) 0.22% +1 more" }, pr = 14155 }, -- Mooncloth Bag
        [1257492] = { k = "vendor", r = "Pattern: Mooncloth Reagent Bag", v = { -7 } }, -- Mooncloth Reagent Bag
        [27725] = { k = "vendor", i = 22312, r = "Pattern: Satchel of Cenarius", v = { 15179 }, p = "5 gold", pr = 22252 }, -- Satchel of Cenarius
        [23662] = { k = "vendor", i = 19215, r = "Pattern: Wisdom of the Timbermaw", v = { 11557 }, p = "2 gold 20 silver", pr = 19047 }, -- Wisdom of the Timbermaw
        [18446] = { k = "drop", i = 14500, r = "Pattern: Wizardweave Robe", t = { "Drop: Dark Caster (Eastern Plaguelands) 2.26%" }, pr = 14128 }, -- Wizardweave Robe
        [1257494] = { k = "unknown", r = "Pattern: Earthenweave Crown", pr = 254137 }, -- Earthenweave Crown
        [18451] = { k = "drop", i = 14506, r = "Pattern: Felcloth Robe", t = { "Drop: Dreamtracker (The Hinterlands) 1.2%; Felguard Elite (Blasted Lands) 0.42% +1 more" }, pr = 14106 }, -- Felcloth Robe
        [1257493] = { k = "unknown", r = "Pattern: Ghostweave Hood", pr = 254135 }, -- Ghostweave Hood
        [18449] = { k = "drop", i = 14504, r = "Pattern: Runecloth Shoulders", t = { "Drop: Nathanos Blightcaller (Eastern Plaguelands) 1.7%; Blighthound (Eastern Plaguelands) 0.72% +1 more" }, pr = 13867 }, -- Runecloth Shoulders
        [18450] = { k = "drop", i = 14505, r = "Pattern: Wizardweave Turban", t = { "Drop: Dark Caster (Eastern Plaguelands) 2.12%" }, pr = 14130 }, -- Wizardweave Turban
        [18453] = { k = "drop", i = 14508, r = "Pattern: Felcloth Shoulders", t = { "Drop: Scarlet Interrogator (Western Plaguelands) 0.42%; Dreamstalker (Ashenvale) 0.36% +1 more" }, pr = 14112 }, -- Felcloth Shoulders
        [22813] = { k = "unknown" }, -- Gordok Ogre Suit
        [18447] = { k = "drop", i = 14501, r = "Pattern: Mooncloth Vest", t = { "Drop: Black Dragonspawn (Burning Steppes) 0.02%; Blackrock Warlock (Burning Steppes) 0.02% +1 more" }, pr = 14138 }, -- Mooncloth Vest
        [19435] = { k = "quest", t = { "Quest: Sacred Cloth" }, pr = 15802 }, -- Mooncloth Boots
        [22902] = { k = "vendor", i = 18487, r = "Pattern: Mooncloth Robe", v = { -29 }, p = "4 gold", pr = 18486 }, -- Mooncloth Robe
        [18448] = { k = "drop", i = 14507, r = "Pattern: Mooncloth Shoulders", t = { "Drop: Huntsman Radley (Western Plaguelands) 0.06%; Necromancer (Eastern Plaguelands) 0.06% +1 more" }, pr = 14139 }, -- Mooncloth Shoulders
        [22870] = { k = "drop", i = 18418, r = "Pattern: Cloak of Warding", t = { "Drop: Gordok Reaver (Dire Maul) 0.02%; Gordok Warlock (Dire Maul) 0.02%" } }, -- Cloak of Warding
        [22867] = { k = "drop", i = 18415, r = "Pattern: Felcloth Gloves", t = { "Drop: Gordok Reaver (Dire Maul) 0.02%" } }, -- Felcloth Gloves
        [22868] = { k = "drop", i = 18416, r = "Pattern: Inferno Gloves", t = { "Drop: Gordok Reaver (Dire Maul) 0.02%; Gordok Warlock (Dire Maul) 0.02%" } }, -- Inferno Gloves
        [18452] = { k = "drop", i = 14509, r = "Pattern: Mooncloth Circlet", t = { "Drop: Vilebranch Speaker (Zul'Gurub) 0.15%; Soulflayer (Zul'Gurub) 0.04% +6 more" }, pr = 14140 }, -- Mooncloth Circlet
        [22869] = { k = "object", i = 18417, r = "Pattern: Mooncloth Gloves", t = { "Object: Knot Thimblejack's Cache (Dire Maul)" } }, -- Mooncloth Gloves
        [1297123] = { k = "vendor", r = "Pattern: Swarmtender's Gloves", v = { 15179 }, p = "7 gold 50 silver", pr = 275607 }, -- Swarmtender's Gloves
        [1297120] = { k = "vendor", r = "Pattern: Venomspew Gloves", v = { 15179 }, p = "7 gold 50 silver", pr = 275604 }, -- Venomspew Gloves
        [24902] = { k = "object", i = 20548, r = "Pattern: Runed Stygian Belt", t = { "Object: Decoded True Believer Clippings" }, pr = 20539 }, -- Runed Stygian Belt
        [24903] = { k = "object", i = 20547, r = "Pattern: Runed Stygian Boots", t = { "Object: Decoded True Believer Clippings" }, pr = 20537 }, -- Runed Stygian Boots
        [24901] = { k = "drop", i = 20546, r = "Pattern: Runed Stygian Leggings", t = { "Drop: Twilight Geolord (Silithus) 0.02%" }, pr = 20538 }, -- Runed Stygian Leggings
        [1297124] = { k = "vendor", r = "Pattern: Swarmtender's Cord", v = { 15179 }, p = "7 gold 50 silver", pr = 275608 }, -- Swarmtender's Cord
        [1297121] = { k = "vendor", r = "Pattern: Venomspew Cord", v = { 15179 }, p = "7 gold 50 silver", pr = 275605 }, -- Venomspew Cord
        [23663] = { k = "vendor", i = 19218, r = "Pattern: Mantle of the Timbermaw", v = { 11557 }, p = "4 gold", pr = 19050 }, -- Mantle of the Timbermaw
        [23665] = { k = "vendor", i = 19217, r = "Pattern: Argent Shoulders", v = { 11536, 10856, 10857 }, p = "4 gold", pr = 19059 }, -- Argent Shoulders
        [1297125] = { k = "vendor", r = "Pattern: Swarmtender's Footpads", v = { 15179 }, p = "7 gold 50 silver", pr = 275609 }, -- Swarmtender's Footpads
        [1297122] = { k = "vendor", r = "Pattern: Venomspew Footpads", v = { 15179 }, p = "7 gold 50 silver", pr = 275606 }, -- Venomspew Footpads
        [22866] = { k = "drop", i = 18414, r = "Pattern: Belt of the Archmage", t = { "Drop: Gordok Reaver (Dire Maul) 0.02%; Gordok Warlock (Dire Maul) 0.02%" }, pr = 18405 }, -- Belt of the Archmage
        [18454] = { k = "drop", i = 14511, r = "Pattern: Gloves of Spell Mastery", t = { "Drop: Tomb Horror (Naxxramas) 0.25%; Blackhand Assassin (Blackrock Spire) 0.02% +5 more" }, pr = 14146 }, -- Gloves of Spell Mastery
        [18457] = { k = "drop", i = 14513, r = "Pattern: Robe of the Archmage", t = { "Drop: Firebrand Pyromancer (Blackrock Spire) 17.98%" }, pr = 14152 }, -- Robe of the Archmage
        [18458] = { k = "drop", i = 14514, r = "Pattern: Robe of the Void", t = { "Drop: Darkmaster Gandling (Scholomance)" }, pr = 14153 }, -- Robe of the Void
        [18456] = { k = "drop", i = 14512, r = "Pattern: Truefaith Vestments", t = { "Drops in Stratholme" }, pr = 14154 }, -- Truefaith Vestments
        [1263080] = { k = "unknown", r = "Blueprint: Loom", pr = 279959 }, -- Loom
        [1306544] = { k = "unknown", r = "Pattern: Cloak of Earth and Sky" }, -- Cloak of Earth and Sky
        [1306543] = { k = "unknown", r = "Pattern: Fel Cape" }, -- Fel Cape
        [1306545] = { k = "unknown", r = "Pattern: Felblood Soul Bag" }, -- Felblood Soul Bag
        [1306541] = { k = "unknown", r = "Pattern: Mana-infused Cord" }, -- Mana-infused Cord
        [1306542] = { k = "unknown", r = "Pattern: Rime-encrusted Boots" }, -- Rime-encrusted Boots
        [1306540] = { k = "unknown", r = "Pattern: Robes of Fiery Devastation" }, -- Robes of Fiery Devastation
        [1292964] = { k = "vendor", r = "Pattern: Boots of Conviction", v = { -17 } }, -- Boots of Conviction
        [1292980] = { k = "vendor", r = "Pattern: Demonheart Boots", v = { -17 } }, -- Demonheart Boots
        [1292978] = { k = "vendor", r = "Pattern: Demonheart Gloves", v = { -17 } }, -- Demonheart Gloves
        [1292977] = { k = "vendor", r = "Pattern: Demonheart Leggings", v = { -17 } }, -- Demonheart Leggings
        [1292979] = { k = "vendor", r = "Pattern: Demonheart Spaulders", v = { -17 } }, -- Demonheart Spaulders
        [1292958] = { k = "vendor", r = "Pattern: Gloves of Conviction", v = { -17 } }, -- Gloves of Conviction
        [1292962] = { k = "vendor", r = "Pattern: Handguards of Conviction", v = { -17 } }, -- Handguards of Conviction
        [1292961] = { k = "vendor", r = "Pattern: Leggings of Conviction", v = { -17 } }, -- Leggings of Conviction
        [1292944] = { k = "vendor", r = "Pattern: Manaflare Boots", v = { -17 } }, -- Manaflare Boots
        [1292942] = { k = "vendor", r = "Pattern: Manaflare Gloves", v = { -17 } }, -- Manaflare Gloves
        [1292943] = { k = "vendor", r = "Pattern: Manaflare Mantle", v = { -17 } }, -- Manaflare Mantle
        [1292941] = { k = "vendor", r = "Pattern: Manaflare Pants", v = { -17 } }, -- Manaflare Pants
        [1292959] = { k = "vendor", r = "Pattern: Mantle of Conviction", v = { -17 } }, -- Mantle of Conviction
        [1292957] = { k = "vendor", r = "Pattern: Pants of Conviction", v = { -17 } }, -- Pants of Conviction
        [1292963] = { k = "vendor", r = "Pattern: Pauldrons of Conviction", v = { -17 } }, -- Pauldrons of Conviction
        [1292960] = { k = "vendor", r = "Pattern: Treads of Conviction", v = { -17 } }, -- Treads of Conviction
        [24093] = { k = "vendor", i = 19766, r = "Pattern: Bloodvine Boots", v = { 14921 }, p = "5 gold", pr = 19684 }, -- Bloodvine Boots
        [24092] = { k = "vendor", i = 19765, r = "Pattern: Bloodvine Leggings", v = { 14921 }, p = "5 gold", pr = 19683 }, -- Bloodvine Leggings
        [24091] = { k = "vendor", i = 19764, r = "Pattern: Bloodvine Vest", v = { 14921 }, p = "5 gold", pr = 19682 }, -- Bloodvine Vest
        [18455] = { k = "drop", i = 14510, r = "Pattern: Bottomless Bag", t = { "Drop: Dreamroarer (Feralas) 0.1%; Hive'Regal Hive Lord (Silithus) 0.02%" }, pr = 14156 }, -- Bottomless Bag
        [1257495] = { k = "unknown", r = "Pattern: Bottomless Reagent Bag", pr = 254139 }, -- Bottomless Reagent Bag
        [26087] = { k = "drop", i = 21371, r = "Pattern: Core Felcloth Bag", t = { "Drops in Molten Core" } }, -- Core Felcloth Bag
        [20849] = { k = "vendor", i = 17018, r = "Pattern: Flarecore Gloves", v = { -8 }, p = "8 gold", pr = 16979 }, -- Flarecore Gloves
        [23667] = { k = "vendor", i = 19220, r = "Pattern: Flarecore Leggings", v = { -8 }, p = "9 gold", pr = 19165 }, -- Flarecore Leggings
        [20848] = { k = "vendor", i = 17017, r = "Pattern: Flarecore Mantle", v = { -8 }, p = "18 gold", pr = 16980 }, -- Flarecore Mantle
        [23666] = { k = "vendor", i = 19219, r = "Pattern: Flarecore Robe", v = { -8 }, p = "6 gold", pr = 19156 }, -- Flarecore Robe
        [28210] = { k = "vendor", r = "Pattern: Gaea's Embrace", v = { 15179 }, p = "9 gold", pr = 22660 }, -- Gaea's Embrace
        [28481] = { k = "vendor", i = 22773, r = "Pattern: Sylvan Crown", v = { 15179 }, p = "5 gold", pr = 22757 }, -- Sylvan Crown
        [28482] = { k = "vendor", i = 22772, r = "Pattern: Sylvan Shoulders", v = { 15179 }, p = "5 gold", pr = 22758 }, -- Sylvan Shoulders
        [28480] = { k = "vendor", i = 22774, r = "Pattern: Sylvan Vest", v = { 15179 }, p = "5 gold", pr = 22756 }, -- Sylvan Vest
        [28208] = { k = "unknown" }, -- Glacial Cloak
        [28205] = { k = "unknown" }, -- Glacial Gloves
        [28207] = { k = "unknown" }, -- Glacial Vest
        [28209] = { k = "unknown" }, -- Glacial Wrists
        [22759] = { k = "drop", i = 18265, r = "Pattern: Flarecore Wraps", t = { "Drops in Molten Core" } }, -- Flarecore Wraps
    },
    ["Cooking"] = {
        [7751] = { k = "vendor", i = 6325, r = "Recipe: Brilliant Smallfish", v = { 5494, 3029, 66, 1684, 3550, 4265, 4574, 5940, 8508 }, p = "40 copper", pr = 6290 }, -- Brilliant Smallfish
        [15935] = { k = "vendor", i = 12226, r = "Recipe: Crispy Bat Wing", v = { 2118 }, p = "25 copper", pr = 12224 }, -- Crispy Bat Wing
        [21143] = { k = "vendor", i = 17200, r = "Recipe: Gingerbread Cookie", v = { 13433, 13420, 13429, 13432, 13435 }, p = "25 copper", pr = 17197 }, -- Gingerbread Cookie
        [7752] = { k = "vendor", i = 6326, r = "Recipe: Slitherskin Mackerel", v = { 5162, 5942, 3550, 4305, 10118 }, p = "40 copper", pr = 787 }, -- Slitherskin Mackerel
        [6412] = { k = "quest", i = 5482, r = "Recipe: Kaldorei Spider Kabob", t = { "Quest: Recipe of the Kaldorei (Alliance)" }, pr = 5472 }, -- Kaldorei Spider Kabob
        [6413] = { k = "vendor", i = 5483, r = "Recipe: Scorpid Surprise", v = { 3881 }, p = "1 silver 40 copper", pr = 5473 }, -- Scorpid Surprise
        [1249957] = { k = "drop", r = "Recipe: Peace Tea", t = { "Drop: Frostmane Seer (Dun Morogh)" } }, -- Peace Tea
        [1270633] = { k = "quest", r = "Recipe: Skywall Souffle", t = { "Quest: Restocking the Larders" }, pr = 263509 }, -- Skywall Souffle
        [1249963] = { k = "favor,vendor", r = "Recipe: Venomous Smoothie", v = { -30, -31 }, f = 30 }, -- Venomous Smoothie
        [1250156] = { k = "drop", r = "Recipe: Tasty Raptor Bites", t = { "Drop: Sunscale Screecher (The Barrens)" } }, -- Tasty Raptor Bites
        [2795] = { k = "quest,vendor", i = 2889, r = "Recipe: Beer Basted Boar Ribs", v = { 340 }, p = "2 silver 40 copper", t = { "Quest: Beer Basted Boar Ribs (Alliance)" }, pr = 2888 }, -- Beer Basted Boar Ribs
        [1270635] = { k = "quest", r = "Recipe: Pincer Bites", t = { "Quest: Crab Season" }, pr = 263512 }, -- Pincer Bites
        [21144] = { k = "vendor", i = 17201, r = "Recipe: Egg Nog", v = { 13433, 13420, 13429, 13432, 13435 }, p = "2 silver 40 copper", pr = 17198 }, -- Egg Nog
        [6414] = { k = "vendor", i = 5484, r = "Recipe: Roasted Kodo Meat", v = { 3081 }, p = "2 silver 40 copper", pr = 5474 }, -- Roasted Kodo Meat
        [8607] = { k = "vendor", i = 6892, r = "Recipe: Smoked Bear Meat", v = { 1465, 3556 }, p = "2 silver 50 copper", pr = 6890 }, -- Smoked Bear Meat
        [6415] = { k = "vendor", i = 5485, r = "Recipe: Fillet of Frenzy", v = { 4200 }, p = "4 silver", pr = 5476 }, -- Fillet of Frenzy
        [2542] = { k = "quest,vendor", i = 2697, r = "Recipe: Goretusk Liver Pie", v = { 340 }, p = "4 silver", t = { "Quest: Goretusk Liver Pie (Alliance)" }, pr = 724 }, -- Goretusk Liver Pie
        [7754] = { k = "vendor", i = 6329, r = "Recipe: Loch Frenzy Delight", v = { 1684 }, p = "4 silver", pr = 6316 }, -- Loch Frenzy Delight
        [7753] = { k = "vendor", i = 6328, r = "Recipe: Longjaw Mud Snapper", v = { 5162, 3027, 66, 1684, 4265, 4574, 5748, 5940 }, p = "4 silver", pr = 4592 }, -- Longjaw Mud Snapper
        [7827] = { k = "vendor", i = 6368, r = "Recipe: Rainbow Fin Albacore", v = { 5494, 3333, 3178, 3497, 4305, 4307, 4553, 5748, 5942, 10118 }, p = "4 silver", pr = 5095 }, -- Rainbow Fin Albacore
        [6416] = { k = "quest,vendor", i = 5486, r = "Recipe: Strider Stew", v = { 3482 }, p = "4 silver 40 copper", t = { "Quest: Easy Strider Living (Alliance)" }, pr = 5477 }, -- Strider Stew
        [3371] = { k = "quest,vendor", i = 3679, r = "Recipe: Blood Sausage", v = { 340 }, p = "4 silver", t = { "Quest: Thelsamar Blood Sausages (Alliance)" }, pr = 3220 }, -- Blood Sausage
        [9513] = { k = "vendor", i = 7678, r = "Recipe: Thistle Tea", v = { 6779 } }, -- Thistle Tea
        [1250157] = { k = "drop", r = "Recipe: Breakfast Omelette", t = { "Drop: Dire Condor (Redridge Mountains)" } }, -- Breakfast Omelette
        [1250154] = { k = "drop,quest", r = "Recipe: Twice-Spiced Raptor Slice", t = { "Quest: Changing Tastes (Horde)", "Drop: Young Stranglethorn Raptor (Stranglethorn Vale)" }, pr = 250077 }, -- Twice-Spiced Raptor Slice
        [2543] = { k = "quest,vendor", i = 728, r = "Recipe: Westfall Stew", v = { 340 }, p = "2 silver", t = { "Quest: Westfall Stew (Alliance)" }, pr = 733 }, -- Westfall Stew
        [3370] = { k = "quest,vendor", i = 3678, r = "Recipe: Crocolisk Steak", v = { 340 }, p = "4 silver", t = { "Quest: Crocolisk Hunting (Alliance)" }, pr = 3662 }, -- Crocolisk Steak
        [25704] = { k = "vendor", i = 21099, r = "Recipe: Smoked Sagefish", v = { 4223, 3400, 2381, 2397, 2664, 3027, 3085, 4265, 4553, 5160, 5483, 8307, 12033, 14738 }, p = "5 silver", pr = 21072 }, -- Smoked Sagefish
        [2545] = { k = "drop,vendor", i = 2698, r = "Recipe: Cooked Crab Claw", v = { 340 }, p = "4 silver", t = { "Drop: Lord Sinslayer (Darkshore) 0.82%; Reef Frenzy (Silverpine Forest) 0.66% +1 more" }, pr = 2682 }, -- Cooked Crab Claw
        [8238] = { k = "drop", i = 6661, r = "Recipe: Savory Deviate Delight", t = { "Drop: Brontus (The Barrens) 0.1%; Captain Fairmount (The Barrens) 0.1% +1 more" }, pr = 6657 }, -- Savory Deviate Delight
        [1252566] = { k = "unknown", r = "Recipe: Savory Whimsyfin Delight", pr = 251525 }, -- Savory Whimsyfin Delight
        [1283400] = { k = "vendor", r = "Blueprint: Journeyman Campfire", v = { -4 }, p = "15 silver", pr = 279961 }, -- Journeyman Campfire Kit
        [6501] = { k = "vendor", i = 5528, r = "Recipe: Clam Chowder", v = { 4307, 4305 }, p = "8 silver", pr = 5526 }, -- Clam Chowder
        [6417] = { k = "quest", i = 5487, r = "Recipe: Dig Rat Stew", t = { "Quest: Dig Rat Stew (Horde)" }, pr = 5478 }, -- Dig Rat Stew
        [3372] = { k = "quest,vendor", i = 3680, r = "Recipe: Murloc Fin Soup", v = { 340 }, p = "16 silver", t = { "Quest: Selling Fish (Alliance)" }, pr = 3663 }, -- Murloc Fin Soup
        [1249964] = { k = "favor,vendor", r = "Recipe: Slimy Smoothie", v = { -30, -31 }, f = 30 }, -- Slimy Smoothie
        [1249958] = { k = "drop", r = "Recipe: Royal Tea", t = { "Drop: Windshear Geomancer (Stonetalon Mountains) 0.05%" } }, -- Royal Tea
        [2547] = { k = "quest,vendor", i = 2699, r = "Recipe: Redridge Goulash", v = { 340 }, p = "8 silver", t = { "Quest: Redridge Goulash (Alliance)" }, pr = 1082 }, -- Redridge Goulash
        [7755] = { k = "vendor", i = 6330, r = "Recipe: Bristle Whisker Catfish", v = { 5494, 3027, 2383, 2397, 3029, 3497, 4553 }, p = "12 silver", pr = 4593 }, -- Bristle Whisker Catfish
        [6418] = { k = "vendor", i = 5488, r = "Recipe: Crispy Lizard Tail", v = { 3482 }, p = "4 silver", pr = 5479 }, -- Crispy Lizard Tail
        [2549] = { k = "quest,vendor", i = 2701, r = "Recipe: Seasoned Wolf Kabob", v = { 340 }, p = "16 silver", t = { "Quest: Seasoned Wolf Kabobs (Alliance)" }, pr = 1017 }, -- Seasoned Wolf Kabob
        [2548] = { k = "drop,vendor", i = 2700, r = "Recipe: Succulent Pork Ribs", v = { 340 }, p = "4 silver", t = { "Drop: Shanda the Spinner (Loch Modan) 0.84%; Lord Condar (Loch Modan) 0.78% +1 more" }, pr = 2685 }, -- Succulent Pork Ribs
        [3397] = { k = "quest,vendor", i = 3734, r = "Recipe: Big Bear Steak", v = { 3960, 12246 }, p = "16 silver", t = { "Quest: The Rescue (Horde)" }, pr = 3726 }, -- Big Bear Steak
        [3377] = { k = "quest,vendor", i = 3683, r = "Recipe: Gooey Spider Cake", v = { 340 }, p = "16 silver", t = { "Quest: Dusky Crab Cakes (Alliance)" }, pr = 3666 }, -- Gooey Spider Cake
        [6419] = { k = "vendor", i = 5489, r = "Recipe: Lean Venison", v = { 3960, 12245 }, p = "12 silver", pr = 5480 }, -- Lean Venison
        [3373] = { k = "quest,vendor", i = 3681, r = "Recipe: Crocolisk Gumbo", v = { 340 }, p = "16 silver", t = { "Quest: Apprentice's Duties (Alliance)" }, pr = 3664 }, -- Crocolisk Gumbo
        [1249965] = { k = "favor,vendor", r = "Recipe: Mrrggl Smrrthle", v = { -30, -31 }, f = 30 }, -- Mrrggl Smrrthle
        [1249959] = { k = "drop", r = "Recipe: Root Tea", t = { "Drop: Torn Fin Oracle (Hillsbrad Foothills)" } }, -- Root Tea
        [15853] = { k = "vendor", i = 12227, r = "Recipe: Lean Wolf Steak", v = { 12246 }, p = "16 silver", pr = 12209 }, -- Lean Wolf Steak
        [3398] = { k = "quest,vendor", i = 3735, r = "Recipe: Hot Lion Chops", v = { 3489, 12245 }, p = "18 silver", t = { "Quest: Elixir of Pain (Horde)" }, pr = 3727 }, -- Hot Lion Chops
        [3376] = { k = "quest,vendor", i = 3682, r = "Recipe: Curiously Tasty Omelet", v = { 340, 2821, 1148 }, p = "16 silver", t = { "Quest: Ormer's Revenge (Alliance)" }, pr = 3665 }, -- Curiously Tasty Omelet
        [1262978] = { k = "vendor", r = "Blueprint: Cookie's Feast", v = { -4 }, p = "15 silver", pr = 279957 }, -- Cookie's Feast
        [24418] = { k = "vendor", i = 20075, r = "Recipe: Heavy Crocolisk Stew", v = { 4879 }, p = "20 silver", pr = 20074 }, -- Heavy Crocolisk Stew
        [3399] = { k = "quest", i = 3736, r = "Recipe: Tasty Lion Steak", t = { "Quest: Costly Menace (Alliance)" }, pr = 3728 }, -- Tasty Lion Steak
        [1250155] = { k = "drop", r = "Recipe: Giant Scrambled Eggs", t = { "Drop: Lost One Cook (Swamp of Sorrows) 100%" } }, -- Giant Scrambled Eggs
        [1250151] = { k = "drop", r = "Recipe: Bear Brisket", t = { "Drop: Ashenvale Bear (Ashenvale) 0.15%" } }, -- Bear Brisket
        [7828] = { k = "vendor", i = 6369, r = "Recipe: Rockscale Cod", v = { 4307, 3333, 2383, 2664, 3178, 4574, 5162, 12033, 12962 }, p = "22 silver", pr = 4594 }, -- Rockscale Cod
        [4094] = { k = "quest,vendor", i = 4609, r = "Recipe: Barbecued Buzzard Wing", v = { 2814, 12246 }, p = "10 silver", t = { "Quest: Barbecued Buzzard Wings" }, pr = 4457 }, -- Barbecued Buzzard Wing
        [15863] = { k = "vendor", i = 12232, r = "Recipe: Carrion Surprise", v = { 9636, 4879, 989, 12245 }, p = "50 silver", pr = 12213 }, -- Carrion Surprise
        [7213] = { k = "vendor", i = 6039, r = "Recipe: Giant Clam Scorcho", v = { 2664 }, p = "50 silver", pr = 6038 }, -- Giant Clam Scorcho
        [15856] = { k = "vendor", i = 12229, r = "Recipe: Hot Wolf Ribs", v = { 7947, 8145, 12246 }, p = "50 silver", pr = 13851 }, -- Hot Wolf Ribs
        [15861] = { k = "vendor", i = 12231, r = "Recipe: Jungle Stew", v = { 734, 1148, 12245 }, p = "30 silver", pr = 12212 }, -- Jungle Stew
        [20916] = { k = "vendor", i = 17062, r = "Recipe: Mithril Head Trout", v = { 4307, 3333, 2383, 2664, 3178, 4574, 5162, 12033, 12962 }, p = "22 silver", pr = 8364 }, -- Mithril Head Trout
        [15865] = { k = "vendor", i = 12233, r = "Recipe: Mystery Stew", v = { 8150, 4897, 12246 }, p = "30 silver", pr = 12214 }, -- Mystery Stew
        [15855] = { k = "vendor", i = 12228, r = "Recipe: Roast Raptor", v = { 2810, 2821, 734, 1148, 4879, 4897, 12245 }, p = "50 silver", pr = 12210 }, -- Roast Raptor
        [25954] = { k = "vendor", i = 21219, r = "Recipe: Sagefish Delight", v = { 4223, 3400, 2381, 2397, 2664, 3027, 3085, 4265, 4553, 5160, 5483, 8307, 12033, 14738 }, p = "50 silver", pr = 21217 }, -- Sagefish Delight
        [3400] = { k = "quest", i = 3737, r = "Recipe: Soothing Turtle Bisque", t = { "Quest: Soothing Turtle Bisque (Alliance); Soothing Turtle Bisque (Horde)" }, pr = 3729 }, -- Soothing Turtle Bisque
        [1249966] = { k = "favor,vendor", r = "Recipe: Calcified Smoothie", v = { -30, -31 }, f = 60 }, -- Calcified Smoothie
        [1249960] = { k = "unknown", r = "Recipe: Triage Tea" }, -- Triage Tea
        [1250150] = { k = "unknown", r = "Recipe: Raging Raptor Ribs" }, -- Raging Raptor Ribs
        [1295834] = { k = "vendor", r = "Recipe: Plain Ol' Paletusk", v = { -15 }, p = "20 silver", pr = 274976 }, -- Plain Ol' Paletusk
        [1291341] = { k = "unknown", r = "Blueprint: Expert Campfire", pr = 279974 }, -- Expert Campfire Kit
        [1249967] = { k = "favor,vendor", r = "Recipe: Spicy Smoothie", v = { -30, -31 }, f = 60 }, -- Spicy Smoothie
        [1295805] = { k = "quest", r = "Recipe: Briny Seafood Stew", t = { "Quest: A Taste of the Sea" }, pr = 274971 }, -- Briny Seafood Stew
        [1249961] = { k = "unknown", r = "Recipe: Sunny Tea" }, -- Sunny Tea
        [15906] = { k = "vendor", i = 12239, r = "Recipe: Dragonbreath Chili", v = { 4897, 4879, 12246 }, p = "70 silver", pr = 12217 }, -- Dragonbreath Chili
        [15910] = { k = "vendor", i = 12240, r = "Recipe: Heavy Kodo Stew", v = { 8150, 9636, 12245 }, p = "70 silver", pr = 12215 }, -- Heavy Kodo Stew
        [1250153] = { k = "drop", r = "Recipe: Raptor Rouladen", t = { "Drop: Bloodfen Lashtail (Dustwallow Marsh)" } }, -- Raptor Rouladen
        [1250142] = { k = "unknown", r = "Recipe: Savory Stag Sliders" }, -- Savory Stag Sliders
        [1319313] = { k = "unknown", r = "Recipe: Plated Armorfish" }, -- Plated Armorfish
        [18239] = { k = "vendor", i = 13940, r = "Recipe: Cooked Glossy Mightfish", v = { 2664 }, p = "1 gold 60 silver", pr = 13927 }, -- Cooked Glossy Mightfish
        [18241] = { k = "vendor", i = 13941, r = "Recipe: Filet of Redgill", v = { 2664 }, p = "1 gold 60 silver", pr = 13930 }, -- Filet of Redgill
        [15933] = { k = "vendor", i = 16110, r = "Recipe: Monster Omelet", v = { 2803, 2806, 11187 }, p = "1 gold 20 silver", pr = 12218 }, -- Monster Omelet
        [15915] = { k = "vendor", i = 16111, r = "Recipe: Spiced Chili Crab", v = { 4305, 1149, 989 }, p = "1 gold 20 silver", pr = 12216 }, -- Spiced Chili Crab
        [18238] = { k = "vendor", i = 13939, r = "Recipe: Spotted Yellowtail", v = { 8137 }, p = "1 gold 60 silver", pr = 6887 }, -- Spotted Yellowtail
        [22480] = { k = "vendor", i = 18046, r = "Recipe: Tender Wolf Steak", v = { 4782, 8125, 7733 }, p = "1 gold 20 silver", pr = 18045 }, -- Tender Wolf Steak
        [20626] = { k = "vendor", i = 16767, r = "Recipe: Undermine Clam Chowder", v = { 8139 }, lim = true, p = "30 silver", pr = 16766 }, -- Undermine Clam Chowder
        [18240] = { k = "vendor", i = 13942, r = "Recipe: Grilled Squid", v = { 8137 }, p = "1 gold 60 silver", pr = 13928 }, -- Grilled Squid
        [18242] = { k = "vendor", i = 13943, r = "Recipe: Hot Smoked Bass", v = { 2664 }, p = "1 gold 60 silver", pr = 13929 }, -- Hot Smoked Bass
        [1249968] = { k = "favor,vendor", r = "Recipe: Wicked Smoothie", v = { -30, -31 }, f = 90 }, -- Wicked Smoothie
        [1249962] = { k = "unknown", r = "Recipe: Sage's Tea" }, -- Sage's Tea
        [18243] = { k = "vendor", i = 13945, r = "Recipe: Nightfin Soup", v = { 8137 }, p = "2 gold", pr = 13931 }, -- Nightfin Soup
        [18244] = { k = "vendor", i = 13946, r = "Recipe: Poached Sunscale Salmon", v = { 8137 }, p = "2 gold", pr = 13932 }, -- Poached Sunscale Salmon
        [1294014] = { k = "vendor", r = "Recipe: Sweetpaw Jam", v = { -7 } }, -- Sweetpaw Jam
        [1250144] = { k = "unknown", r = "Recipe: Bat Hachee" }, -- Bat Hachee
        [1250147] = { k = "unknown", r = "Recipe: Bear Bruscitti" }, -- Bear Bruscitti
        [1250158] = { k = "unknown", r = "Recipe: Clam Linguine" }, -- Clam Linguine
        [1250152] = { k = "unknown", r = "Recipe: Prehistoric Pulled Raptor" }, -- Prehistoric Pulled Raptor
        [1250145] = { k = "unknown", r = "Recipe: Savory Turtle Stew" }, -- Savory Turtle Stew
        [1250143] = { k = "unknown", r = "Recipe: Soaring Pamplona" }, -- Soaring Pamplona
        [1250148] = { k = "unknown", r = "Recipe: Steaming Stag Steak" }, -- Steaming Stag Steak
        [1250149] = { k = "unknown", r = "Recipe: Swiftstrike Steak" }, -- Swiftstrike Steak
        [1250146] = { k = "unknown", r = "Recipe: Flank au Poivre" }, -- Flank au Poivre
        [18247] = { k = "vendor", i = 13949, r = "Recipe: Baked Salmon", v = { 7947, 8145 }, p = "2 gold", pr = 13935 }, -- Baked Salmon
        [18245] = { k = "vendor", i = 13947, r = "Recipe: Lobster Stew", v = { 7947, 8145 }, p = "2 gold", pr = 13933 }, -- Lobster Stew
        [18246] = { k = "vendor", i = 13948, r = "Recipe: Mightfish Steak", v = { 7947, 8145 }, p = "2 gold", pr = 13934 }, -- Mightfish Steak
        [22761] = { k = "drop", i = 18267, r = "Recipe: Runn Tum Tuber Surprise", t = { "Drop: Pusillin (Dire Maul) 100%" } }, -- Runn Tum Tuber Surprise
        [1263067] = { k = "unknown", r = "Blueprint: Iron Oven", pr = 279982 }, -- Iron Oven
        [25659] = { k = "quest", r = "Recipe: Dirge's Kickin' Chimaerok Chops", t = { "Quest: Dirge's Kickin' Chimaerok Chops" }, pr = 21023 }, -- Dirge's Kickin' Chimaerok Chops
        [24801] = { k = "unknown" }, -- Smoked Desert Dumplings
    },
    ["First Aid"] = {
        [7935] = { k = "drop", i = 6454, r = "Manual: Strong Anti-Venom", t = { "Drop: Captain Halyndor (Wetlands) 0.8%; Caverndeep Looter (Dun Morogh) 0.32% +1 more" }, pr = 6453 }, -- Strong Anti-Venom
        [1262996] = { k = "vendor", r = "Blueprint: Toxin Study", v = { -4 }, p = "15 silver", pr = 279940 }, -- Toxin Study
        [1259343] = { k = "drop", r = "Manual: Clever Poultice", t = { "Drop: Defias Enchanter (Duskwood)" }, pr = 255717 }, -- Clever Poultice
        [1244434] = { k = "drop", r = "Manual: Greater Healing Potion", t = { "Drop: Syndicate Mercenary (Arathi Highlands)" }, pr = 1710 }, -- Greater Healing Potion
        [7929] = { k = "vendor", i = 16112, r = "Manual: Heavy Silk Bandage", v = { 2805, 13476 }, p = "22 silver", pr = 6451 }, -- Heavy Silk Bandage
        [1259348] = { k = "unknown", r = "Manual: Leather Tourniquet", pr = 255721 }, -- Leather Tourniquet
        [10840] = { k = "vendor", i = 16113, r = "Manual: Mageweave Bandage", v = { 2805, 13476 }, p = "50 silver", pr = 8544 }, -- Mageweave Bandage
        [1259344] = { k = "drop", r = "Manual: Superior Poultice", t = { "Drop: Syndicate Sentry (Alterac Mountains)" }, pr = 255718 }, -- Superior Poultice
        [1244435] = { k = "unknown", r = "Manual: Superior Healing Potion", pr = 3928 }, -- Superior Healing Potion
        [1259341] = { k = "drop", r = "Manual: Potent Anti-Venom", t = { "Drop: Lost One Muckdweller (Swamp of Sorrows)" }, pr = 255715 }, -- Potent Anti-Venom
        [1259349] = { k = "unknown", r = "Manual: Surgical Tourniquet", pr = 255722 }, -- Surgical Tourniquet
        [1244436] = { k = "vendor", r = "Manual: Major Healing Potion", v = { -16 }, p = "8 gold", pr = 13446 }, -- Major Healing Potion
        [1259345] = { k = "unknown", r = "Manual: Powerful Poultice", pr = 255719 }, -- Powerful Poultice
        [30021] = { k = "unknown" }, -- Crystal Infused Bandage
        [1263001] = { k = "unknown", r = "Blueprint: Plague Doctor's Laboratory", pr = 279951 }, -- Plague Doctor's Laboratory
        [23787] = { k = "vendor", i = 19442, r = "Formula: Powerful Anti-Venom", v = { 11536, 10856, 10857 }, p = "10 gold", pr = 19440 }, -- Powerful Anti-Venom
    },
}

ns.ProfNPC = {
    [2818] = { "Slagg", 45, 74, 33.8, "H" },
    [12939] = { "Doctor Gustaf VanHowzen", 15, 67.6, 48.8, "A" },
    [12920] = { "Doctor Gregory Victor", 45, 73.4, 36.8, "H" },
    [3955] = { "Shandrina", 331, 49.4, 67, "A" },
    [2836] = { "Brikk Keencraft", 33, 29, 75.4, "" },
    [-31] = { "Aza'bek", 17, 0, 0, "H" },
    [-30] = { "Kalsey Sanden", 44, 0, 0, "A" },
    [-29] = { "Shen'dralar Provisioner", 2557, 0, 0, "" },
    [-28] = { "Jim'bek", 17, 0, 0, "H" },
    [-27] = { "Mivin Shadowweave", 44, 0, 0, "A" },
    [-26] = { "Dani'ill", 1657, 0, 0, "A" },
    [-25] = { "Pawani", 17, 0, 0, "H" },
    [-24] = { "Daniel Stitchsong", 44, 0, 0, "A" },
    [-23] = { "Granny Finespindle", 1537, 0, 0, "A" },
    [-22] = { "Fizzlefuse", 17, 0, 0, "H" },
    [-21] = { "Fritz Fizzle", 44, 0, 0, "A" },
    [-20] = { "Beneris", 17, 0, 0, "H" },
    [-19] = { "Alynsia", 44, 0, 0, "A" },
    [-18] = { "Lieutenant General Andorov", 90050, 0, 0, "" },
    [-17] = { "Aisarra Nightmeadow", 616, 0, 0, "" },
    [-16] = { "Pexmit", 616, 0, 0, "" },
    [-15] = { "Martha Wellsworth", 16591, 0, 0, "" },
    [-14] = { "Sutara Plainstalker", 215, 0, 0, "H" },
    [-13] = { "Archmage Alvareaux", 36, 0, 0, "A" },
    [-12] = { "Vayn Moongaze", 16593, 0, 0, "" },
    [-11] = { "Gor'mak", 17, 0, 0, "H" },
    [-10] = { "Stondry Darkhammer", 44, 0, 0, "A" },
    [-9] = { "Pix Xizzix", 33, 0, 0, "" },
    [-8] = { "Lokhtos Darkbargainer", 1584, 0, 0, "" },
    [-7] = { "Dala Fairmaw", 616, 0, 0, "" },
    [-6] = { "Plugger Spazzring", 1584, 0, 0, "" },
    [-5] = { "Gorhak", 405, 0, 0, "" },
    [-4] = { "Happy Camper", 1, 0, 0, "" },
    [-3] = { "Apothecary Durelle", 17, 0, 0, "H" },
    [-2] = { "Nina Surefire", 44, 0, 0, "A" },
    [66] = { "Tharynn Bouden", 12, 41.8, 67.2, "A" },
    [223] = { "Dan Golthas", 1497, 70.8, 58.6, "H" },
    [340] = { "Kendor Kabonka", 1519, 74.7, 36.5, "A" },
    [514] = { "Smith Argus", 12, 41.6, 65.4, "A" },
    [734] = { "Corporal Bluth", 33, 38, 3, "A" },
    [777] = { "Amy Davenport", 44, 29.1, 47.3, "A" },
    [843] = { "Gina MacGregor", 40, 57.6, 54.1, "A" },
    [957] = { "Dane Lindgren", 1519, 64, 37.2, "A" },
    [989] = { "Banalash", 8, 44.8, 56.6, "H" },
    [1103] = { "Eldrin", 12, 79.3, 69, "A" },
    [1146] = { "Vharr", 33, 32.4, 27.9, "H" },
    [1148] = { "Nerrist", 33, 32.7, 29.2, "H" },
    [1149] = { "Uthok", 33, 31.6, 28, "H" },
    [1215] = { "Alchemist Mallory", 12, 39.9, 48.3, "A" },
    [1241] = { "Tognus Flintfire", 1, 45.2, 52, "A" },
    [1246] = { "Vosur Brakthel", 1537, 66.5, 55.4, "A" },
    [1250] = { "Drake Lindgren", 12, 83.3, 66.7, "A" },
    [1300] = { "Lawrence Schneider", 1519, 53.5, 81.7, "A" },
    [1304] = { "Darian Singh", 1519, 29.4, 67.8, "A" },
    [1313] = { "Maria Lumere", 1519, 46.8, 79.1, "A" },
    [1317] = { "Lucan Cordell", 1519, 53.1, 74.3, "A" },
    [1318] = { "Jessara Cordell", 1519, 42.8, 64.4, "A" },
    [1346] = { "Georgio Bolero", 1519, 53.3, 81.5, "A" },
    [1347] = { "Alexandra Bolero", 1519, 43.3, 74.1, "A" },
    [1355] = { "Cook Ghilm", 1, 68.5, 54.5, "A" },
    [1382] = { "Mudduk", 33, 31.4, 28, "H" },
    [1383] = { "Snarl", 1637, 79.2, 22.4, "H" },
    [1385] = { "Brawn", 33, 31.8, 28.9, "H" },
    [1386] = { "Rogvar", 8, 48.5, 55.8, "H" },
    [1430] = { "Tomas", 12, 44.3, 66, "A" },
    [1454] = { "Jennabink Powerseam", 11, 8.1, 55.8, "A" },
    [1465] = { "Drac Roughcut", 38, 35.6, 49.2, "A" },
    [1466] = { "Gretta Finespindle", 1537, 39, 32.7, "A" },
    [1470] = { "Ghak Healtouch", 38, 37, 49.3, "A" },
    [1471] = { "Jannos Ironwill", 45, 46, 47.7, "A" },
    [1474] = { "Rann Flamespinner", 38, 35.9, 45.9, "A" },
    [1632] = { "Adele Fielder", 12, 46.4, 62.1, "A" },
    [1669] = { "Defias Profiteer", 40, 43.5, 66.8, "" },
    [1676] = { "Finbus Geargrind", 10, 77.4, 48.5, "A" },
    [1684] = { "Khara Deepwater", 38, 40.3, 39.3, "A" },
    [1685] = { "Xandar Goodbeard", 38, 82.5, 63.4, "A" },
    [1699] = { "Gremlock Pilsnor", 1, 47.6, 52.3, "A" },
    [1702] = { "Bronk Guzzlegear", 1, 50.2, 50.4, "A" },
    [1703] = { "Uthrar Threx", 1537, 43.7, 28.2, "A" },
    [2118] = { "Abigail Shiel", 85, 61, 52.4, "H" },
    [2132] = { "Carolai Anise", 85, 59.5, 52.2, "H" },
    [2326] = { "Thamner Pol", 1, 47.2, 52.5, "A" },
    [2327] = { "Shaina Fuller", 1519, 53, 44.7, "A" },
    [2329] = { "Michelle Belle", 12, 43.4, 65.6, "A" },
    [2380] = { "Nandar Branson", 267, 50.9, 57.1, "A" },
    [2381] = { "Micha Yance", 267, 48.9, 55, "A" },
    [2383] = { "Lindea Rabonne", 267, 50.6, 60.9, "A" },
    [2391] = { "Serge Hinott", 267, 61.6, 19.2, "H" },
    [2393] = { "Christoph Jeffcoat", 267, 62.3, 19, "H" },
    [2394] = { "Mallen Swain", 36, 60.6, 82.9, "H" },
    [2397] = { "Derak Nightfall", 36, 62, 81.1, "H" },
    [2399] = { "Daryl Stack", 267, 63.7, 20.8, "H" },
    [2480] = { "Bro'kin", 36, 38.2, 38.9, "" },
    [2481] = { "Bliztik", 10, 18, 54.4, "" },
    [2482] = { "Zarena Cromwind", 33, 28.3, 75.5, "" },
    [2483] = { "Jaquilina Dramet", 33, 35.8, 10.7, "" },
    [2627] = { "Grarnik Goodstitch", 33, 28.7, 76.8, "" },
    [2663] = { "Narkk", 33, 28.1, 74.4, "" },
    [2664] = { "Kelsey Yance", 33, 28.2, 74.3, "" },
    [2668] = { "Danielle Zipstitch", 10, 75.9, 45.6, "A" },
    [2669] = { "Sheri Zipstitch", 10, 75.7, 45.6, "A" },
    [2670] = { "Xizk Goodstitch", 33, 28.7, 76.9, "" },
    [2672] = { "Cowardly Crosby", 33, 27, 82.5, "" },
    [2679] = { "Wenna Silkbeard", 11, 25.6, 25.8, "A" },
    [2682] = { "Fradd Swiftgear", 11, 26.4, 25.8, "A" },
    [2683] = { "Namdo Bizzfizzle", 1, 21.9, 31.9, "A" },
    [2684] = { "Rizz Loosebolt", 36, 47.3, 35.2, "" },
    [2685] = { "Mazk Snipeshot", 33, 28.5, 75.1, "" },
    [2687] = { "Gnaz Blunderflame", 33, 51, 35.2, "" },
    [2688] = { "Ruppo Zipcoil", 47, 34.3, 37.8, "" },
    [2697] = { "Clyde Ranthal", 44, 89, 70.9, "A" },
    [2698] = { "George Candarte", 267, 92, 38.2, "H" },
    [2699] = { "Rikqiz", 33, 28.5, 76, "" },
    [2798] = { "Pand Stonebinder", 1638, 29.6, 21.3, "H" },
    [2803] = { "Malygen", 361, 62.3, 25.6, "A" },
    [2805] = { "Deneb Walker", 45, 27, 58.8, "A" },
    [2806] = { "Bale", 361, 34.8, 53.2, "H" },
    [2810] = { "Hammon Karwn", 45, 46.5, 47.4, "A" },
    [2812] = { "Drovnar Strongbrew", 45, 46.3, 47, "A" },
    [2814] = { "Narj Deepslice", 45, 45.5, 47.6, "A" },
    [2816] = { "Androd Fadran", 45, 45.1, 46.8, "A" },
    [2819] = { "Tunkk", 45, 74.8, 34.6, "H" },
    [2821] = { "Keena", 45, 74.1, 32.7, "H" },
    [2837] = { "Jaxin Chong", 33, 28.1, 78, "" },
    [2838] = { "Crazk Sparks", 33, 28.4, 76.7, "" },
    [2843] = { "Jutak", 33, 27.5, 77.5, "" },
    [2846] = { "Blixrez Goodstitch", 33, 28.2, 77.5, "" },
    [2848] = { "Glyx Brewright", 33, 28.1, 78.1, "" },
    [2855] = { "Snang", 1637, 62.9, 49.4, "H" },
    [2857] = { "Thund", 1637, 75.8, 24.4, "H" },
    [2998] = { "Karn Stonehoof", 1638, 38.8, 54, "H" },
    [3004] = { "Tepa", 1638, 44.4, 45.1, "H" },
    [3005] = { "Mahu", 1638, 43.8, 45.1, "H" },
    [3007] = { "Una", 1638, 41.7, 42.7, "H" },
    [3008] = { "Mak", 1638, 42.2, 43.1, "H" },
    [3009] = { "Bena Winterhoof", 1638, 46.6, 33.2, "H" },
    [3011] = { "Teg Dawnstrider", 1638, 44.9, 37.7, "H" },
    [3012] = { "Nata Dawnstrider", 1638, 45, 38.8, "H" },
    [3026] = { "Aska Mistrunner", 1638, 50.8, 52.7, "H" },
    [3027] = { "Naal Mistrunner", 1638, 51, 52.5, "H" },
    [3029] = { "Sewa Mistrunner", 1638, 55.8, 47, "H" },
    [3067] = { "Pyall Silentstride", 215, 45, 61.7, "H" },
    [3069] = { "Chaw Stronghide", 215, 45, 61.5, "H" },
    [3081] = { "Wunna Darkmane", 215, 46.2, 58.2, "H" },
    [3085] = { "Gloria Femmel", 44, 26.6, 43.5, "A" },
    [3087] = { "Crystal Boughman", 44, 17.7, 43.7, "A" },
    [3134] = { "Kzixx", 10, 81.8, 19.8, "" },
    [3136] = { "Clarise Gnarltree", 10, 73.8, 48.6, "A" },
    [3174] = { "Dwukk", 14, 52, 40.6, "H" },
    [3178] = { "Stuart Fleming", 11, 8, 58.3, "A" },
    [3181] = { "Fremal Doohickey", 11, 10.8, 61.3, "A" },
    [3184] = { "Miao'zan", 14, 55.4, 74, "H" },
    [3191] = { "Cook Torka", 14, 51.1, 42.5, "H" },
    [3290] = { "Deek Fizzlebizz", 38, 45.8, 13.5, "A" },
    [3333] = { "Shankys", 1637, 70, 29.8, "H" },
    [3335] = { "Hagrus", 1637, 46, 45.7, "H" },
    [3345] = { "Godan", 1637, 53.8, 38.5, "H" },
    [3346] = { "Kithas", 1637, 53.9, 38, "H" },
    [3347] = { "Yelmak", 1637, 56.7, 33.2, "H" },
    [3348] = { "Kor'geld", 1637, 56.1, 34.1, "H" },
    [3355] = { "Saru Steelfury", 1637, 82.2, 23, "H" },
    [3356] = { "Sumi", 1637, 82.6, 24, "H" },
    [3363] = { "Magar", 1637, 63.5, 50, "H" },
    [3364] = { "Borya", 1637, 63.1, 51.4, "H" },
    [3365] = { "Karolek", 1637, 62.7, 44.4, "H" },
    [3366] = { "Tamar", 1637, 63, 45.5, "H" },
    [3373] = { "Arnok", 1637, 34.2, 84.5, "H" },
    [3399] = { "Zamja", 1637, 57.5, 53.9, "H" },
    [3400] = { "Xen'to", 1637, 57.6, 52.9, "H" },
    [3412] = { "Nogg", 1637, 75.8, 25.4, "H" },
    [3413] = { "Sovik", 1637, 75.5, 25.4, "H" },
    [3478] = { "Traugh", 17, 51.2, 28.8, "H" },
    [3482] = { "Tari'qa", 17, 51.7, 30, "H" },
    [3484] = { "Kil'hala", 17, 52.2, 31.7, "H" },
    [3485] = { "Wrahk", 17, 52.2, 31.7, "H" },
    [3489] = { "Zargh", 17, 52.6, 29.8, "H" },
    [3490] = { "Hula'mahi", 17, 51.4, 30.2, "H" },
    [3494] = { "Tinkerwiz", 17, 62.7, 36.3, "" },
    [3495] = { "Gagsprocket", 17, 62.6, 36.3, "" },
    [3497] = { "Kilxx", 17, 62.8, 38.2, "" },
    [3499] = { "Ranik", 17, 61.9, 38.7, "" },
    [3522] = { "Constance Brisboise", 85, 52.6, 55.8, "H" },
    [3523] = { "Bowen Brisboise", 85, 52.6, 55.6, "H" },
    [3537] = { "Zixil", 267, 55.7, 34.8, "" },
    [3549] = { "Shelene Rhobart", 85, 65.4, 60.1, "H" },
    [3550] = { "Martine Tramblay", 85, 65.9, 59.6, "H" },
    [3556] = { "Andrew Hilbert", 130, 43.2, 40.7, "H" },
    [3557] = { "Guillaume Sorouy", 130, 43.2, 41, "H" },
    [3603] = { "Cyndra Kindwhisper", 141, 57.6, 60.7, "A" },
    [3605] = { "Nadyia Maneweaver", 141, 41.8, 49.4, "A" },
    [3606] = { "Alanna Raveneye", 141, 36.8, 34.2, "A" },
    [3683] = { "Kiknikle", 17, 41.8, 38.7, "" },
    [3703] = { "Krulmoo Fullmoon", 17, 44.8, 59.4, "H" },
    [3704] = { "Mahani", 17, 44.9, 59.4, "H" },
    [3881] = { "Grimtak", 14, 51.1, 42.6, "H" },
    [3954] = { "Dalria", 331, 35.1, 52.1, "A" },
    [3956] = { "Harklan Moongrove", 331, 50.8, 67, "A" },
    [3958] = { "Lardan", 331, 34.8, 49.8, "A" },
    [3960] = { "Ulthaan", 331, 50, 66.6, "A" },
    [3964] = { "Kylanna", 331, 50.8, 67.1, "" },
    [3967] = { "Aayndia Floralwind", 331, 36, 52.1, "A" },
    [4083] = { "Jeeda", 406, 47.6, 61.6, "H" },
    [4086] = { "Veenix", 406, 58.2, 51.7, "" },
    [4159] = { "Me'lynn", 1657, 63.2, 22.3, "A" },
    [4160] = { "Ainethil", 1657, 54.9, 24, "A" },
    [4168] = { "Elynna", 1657, 64.6, 21.6, "A" },
    [4186] = { "Mavralyn", 148, 37, 41.2, "A" },
    [4189] = { "Valdaron", 148, 38.2, 40.6, "A" },
    [4193] = { "Grondal Moonbreeze", 148, 38.2, 40.5, "A" },
    [4200] = { "Laird", 148, 36.8, 44.3, "A" },
    [4210] = { "Alegorn", 1657, 48.9, 21.2, "A" },
    [4211] = { "Dannelor", 1657, 51.7, 12.5, "A" },
    [4212] = { "Telonis", 1657, 64.4, 21.5, "A" },
    [4213] = { "Taladan", 1657, 58.6, 13.2, "A" },
    [4223] = { "Fyldan", 1657, 48.5, 21.6, "A" },
    [4225] = { "Saenorion", 1657, 63.7, 22.3, "A" },
    [4226] = { "Ulthir", 1657, 55.8, 24.5, "A" },
    [4228] = { "Vaean", 1657, 58.6, 14.7, "A" },
    [4229] = { "Mythrin'dir", 1657, 61, 17.7, "A" },
    [4258] = { "Bengus Deepforge", 1537, 52.6, 40.8, "A" },
    [4265] = { "Nyoma", 141, 57.2, 61.3, "A" },
    [4305] = { "Kriggon Talsone", 40, 36.2, 90.2, "A" },
    [4307] = { "Heldan Galesong", 148, 37, 56.4, "A" },
    [4552] = { "Eunice Burch", 1497, 62.3, 44.7, "H" },
    [4553] = { "Ronald Burch", 1497, 62.3, 43.1, "H" },
    [4561] = { "Daniel Bartlett", 1497, 64, 37.4, "H" },
    [4574] = { "Lizbeth Cromwell", 1497, 81, 30.8, "H" },
    [4576] = { "Josef Gregorian", 1497, 70.6, 30.4, "H" },
    [4577] = { "Millie Gregorian", 1497, 70.6, 30.1, "H" },
    [4586] = { "Graham Van Talen", 1497, 75.3, 72.7, "H" },
    [4588] = { "Arthur Moore", 1497, 70.2, 57.6, "H" },
    [4589] = { "Joseph Moore", 1497, 70.1, 58.4, "H" },
    [4591] = { "Mary Edras", 1497, 73.4, 55.7, "H" },
    [4596] = { "James Van Brunt", 1497, 61.2, 29.2, "H" },
    [4605] = { "Basil Frye", 1497, 59.2, 29.4, "H" },
    [4609] = { "Doctor Marsh", 1497, 51.3, 74.2, "H" },
    [4610] = { "Algernon", 130, 73.2, 9.5, "H" },
    [4611] = { "Doctor Herbert Halsey", 1497, 47.8, 73.2, "H" },
    [4616] = { "Lavinia Crowe", 1497, 62.4, 61.6, "H" },
    [4617] = { "Thaddeus Webb", 1497, 62.4, 61, "H" },
    [4782] = { "Truk Wildbeard", 47, 14.4, 42.3, "A" },
    [4877] = { "Jandia", 400, 46.2, 51.5, "H" },
    [4878] = { "Montarr", 400, 45.1, 50.8, "H" },
    [4879] = { "Ogg'marr", 15, 36.7, 31, "H" },
    [4897] = { "Helenia Olden", 15, 66.4, 51.5, "A" },
    [4900] = { "Alchemist Narett", 15, 64, 47.7, "A" },
    [5127] = { "Fimble Finespindle", 1537, 40.2, 33.7, "A" },
    [5128] = { "Bombus Finespindle", 1537, 39.6, 34.5, "A" },
    [5150] = { "Nissa Firestone", 1537, 54.9, 58.5, "A" },
    [5153] = { "Jormund Stonebrow", 1537, 43.3, 28.9, "A" },
    [5157] = { "Gimble Thistlefuzz", 1537, 59.8, 45.5, "A" },
    [5158] = { "Tilli Thistlefuzz", 1537, 61, 44, "A" },
    [5159] = { "Daryl Riknussun", 1537, 60, 36.7, "A" },
    [5160] = { "Emrul Riknussun", 1537, 59.9, 37.4, "A" },
    [5162] = { "Tansy Puddlefizz", 1537, 48.2, 6.5, "A" },
    [5174] = { "Springspindle Fizzlegear", 1537, 68.5, 43.5, "A" },
    [5175] = { "Gearcutter Cogspinner", 1537, 67.8, 42.5, "A" },
    [5177] = { "Tally Berryfizz", 1537, 66.6, 55.3, "A" },
    [5178] = { "Soolie Berryfizz", 1537, 66.2, 54.5, "A" },
    [5411] = { "Krinkle Goodsteel", 440, 51.5, 28.8, "" },
    [5482] = { "Stephen Ryback", 1519, 78.2, 53.2, "A" },
    [5483] = { "Erika Tate", 1519, 76.1, 36.8, "A" },
    [5494] = { "Catherine Leland", 1519, 45.8, 58.6, "A" },
    [5499] = { "Lilyssia Nightbreeze", 1519, 55.7, 86.1, "A" },
    [5500] = { "Tel'Athir", 1519, 55.6, 85.7, "A" },
    [5511] = { "Therum Deepforge", 1519, 63.8, 37.2, "A" },
    [5512] = { "Kaita Deepforge", 1519, 56.3, 17.2, "A" },
    [5513] = { "Gelman Stonehand", 1519, 59, 37.6, "A" },
    [5518] = { "Lilliam Sparkspindle", 1519, 62.2, 30.4, "A" },
    [5564] = { "Simon Tanner", 1519, 71.7, 62.9, "A" },
    [5567] = { "Sellandus", 1519, 52.3, 83.4, "A" },
    [5594] = { "Alchemist Pestlezugg", 440, 50.9, 27, "" },
    [5695] = { "Vance Undergloom", 85, 61.8, 51.6, "H" },
    [5748] = { "Killian Sanatha", 130, 33, 17.8, "H" },
    [5757] = { "Lilly", 130, 43, 50.8, "H" },
    [5758] = { "Leo Sarn", 130, 53.9, 82.2, "H" },
    [5759] = { "Nurse Neela", 85, 61.8, 52.8, "H" },
    [5783] = { "Kalldan Felmoon", 17, 45.9, 35.7, "" },
    [5784] = { "Waldor", 90063, 46, 35.9, "" },
    [5811] = { "Kamari", 1637, 63.2, 44.6, "H" },
    [5939] = { "Vira Younghoof", 215, 46.1, 63.9, "H" },
    [5940] = { "Harn Longcast", 215, 47.5, 55.1, "H" },
    [5942] = { "Zansoa", 14, 56.1, 73.4, "H" },
    [5943] = { "Rawrk", 14, 54.2, 42, "H" },
    [5944] = { "Yonada", 17, 45, 59.3, "H" },
    [6094] = { "Byancie", 141, 55.3, 56.8, "A" },
    [6286] = { "Zarrin", 141, 57.1, 61.3, "A" },
    [6299] = { "Delfrum Flintbeard", 148, 38.2, 41, "A" },
    [6567] = { "Ghok'kah", 15, 35.1, 30.8, "H" },
    [6568] = { "Vizzklick", 440, 51, 27.4, "" },
    [6574] = { "Jun'ha", 45, 72.7, 36.5, "H" },
    [6576] = { "Brienna Starglow", 357, 89, 46, "A" },
    [6730] = { "Jinky Twizzlefixxit", 400, 77.7, 77.9, "" },
    [6731] = { "Harlown Darkweave", 331, 18.2, 60, "A" },
    [6777] = { "Zan Shivsproket", 36, 86, 80, "" },
    [6779] = { "Smudge Thunderwood", 36, 86.1, 79.6, "" },
    [7088] = { "Thuwd", 1637, 63.2, 45.4, "H" },
    [7733] = { "Innkeeper Fizzgrimble", 440, 52.5, 27.9, "" },
    [7852] = { "Pratt McGrubben", 357, 30.6, 42.7, "A" },
    [7854] = { "Jangdor Swiftstrider", 357, 74.4, 42.9, "H" },
    [7940] = { "Darnall", 493, 51.5, 33.3, "" },
    [7947] = { "Vivianna", 357, 31.3, 43.5, "A" },
    [7948] = { "Kylanna Windwhisper", 357, 32.6, 43.8, "A" },
    [7949] = { "Xylinnia Starshine", 357, 31.5, 44.2, "A" },
    [8125] = { "Dirge Quikcleave", 440, 52.6, 28.1, "" },
    [8131] = { "Blizrik Buckshot", 440, 50.7, 27.5, "" },
    [8137] = { "Gikkix", 440, 66.6, 22.1, "" },
    [8139] = { "Jabbey", 440, 67, 22, "" },
    [8145] = { "Sheendra Tallgrass", 357, 74.5, 42.7, "H" },
    [8150] = { "Janet Hommers", 405, 66.2, 6.6, "A" },
    [8153] = { "Narv Hidecrafter", 405, 55.2, 56.2, "H" },
    [8157] = { "Logannas", 357, 32.7, 44, "A" },
    [8158] = { "Bronk", 357, 76.1, 43.3, "H" },
    [8160] = { "Nioma", 47, 13.3, 43.4, "A" },
    [8161] = { "Harggan", 47, 13.4, 44.1, "A" },
    [8176] = { "Gharash", 8, 45.5, 51.4, "H" },
    [8177] = { "Rartar", 8, 45.4, 56.9, "H" },
    [8178] = { "Nina Lightbrew", 4, 66.9, 18.2, "A" },
    [8306] = { "Duhng", 17, 55.3, 31.8, "H" },
    [8307] = { "Tarban Hearthgrain", 17, 55.2, 32.1, "H" },
    [8508] = { "Gretta Ganter", 1, 31.5, 44.7, "A" },
    [8678] = { "Jubie Gadgetspring", 16, 45.3, 90.9, "" },
    [8679] = { "Knaz Blunderflame", 33, 51.1, 35.2, "" },
    [8681] = { "Outfitter Eric", 1537, 43.4, 29.3, "A" },
    [8736] = { "Buzzek Bracketswing", 440, 52.3, 27.7, "" },
    [8878] = { "Muuran", 405, 55.6, 56.5, "H" },
    [9179] = { "Jazzrik", 3, 42.5, 52.5, "" },
    [9544] = { "Yuka Screwspigot", 46, 66.1, 22, "" },
    [9636] = { "Kireena", 405, 51, 53.6, "H" },
    [10118] = { "Nessa Shadowsong", 141, 56.3, 92.4, "A" },
    [10266] = { "Ug'thok", 1637, 80.4, 23.4, "H" },
    [10276] = { "Rotgath Stonebeard", 1537, 51.2, 42.4, "A" },
    [10277] = { "Groum Stonebeard", 1537, 51.2, 42.4, "A" },
    [10278] = { "Thrag Stonehoof", 1638, 39, 57.8, "H" },
    [10856] = { "Argent Quartermaster Hasana", 85, 83.3, 68.1, "" },
    [10857] = { "Argent Quartermaster Lightspark", 28, 42.8, 83.7, "" },
    [10993] = { "Twizwick Sprocketgrind", 215, 58.7, 39.5, "H" },
    [11017] = { "Roxxik", 1637, 76, 25.1, "H" },
    [11025] = { "Mukdrak", 14, 52.2, 40.8, "H" },
    [11026] = { "Sprite Jumpsprocket", 1519, 61.9, 30.7, "A" },
    [11028] = { "Jemma Quikswitch", 1537, 67.8, 44.2, "A" },
    [11029] = { "Trixie Quikswitch", 1537, 67.6, 43.1, "A" },
    [11031] = { "Franklin Lloyd", 1497, 76.3, 73.3, "H" },
    [11037] = { "Jenna Lemkenilli", 148, 38.3, 41.1, "A" },
    [11041] = { "Milla Fairancora", 1657, 55.3, 22.8, "A" },
    [11042] = { "Sylvanna Forestmoon", 1657, 56.1, 24.1, "A" },
    [11044] = { "Doctor Martin Felben", 1497, 46.4, 74.1, "H" },
    [11046] = { "Whuut", 1637, 55.9, 33.1, "H" },
    [11047] = { "Kray", 1638, 46.8, 34.4, "H" },
    [11048] = { "Victor Ward", 1497, 70.2, 29.7, "H" },
    [11049] = { "Rhiannon Davis", 1497, 70.1, 30.1, "H" },
    [11050] = { "Trianna", 1657, 63.6, 21.3, "A" },
    [11051] = { "Vhan", 1638, 44, 44.6, "H" },
    [11052] = { "Timothy Worthington", 15, 66.2, 51.8, "A" },
    [11065] = { "Thonys Pillarstone", 1537, 60.4, 44.9, "A" },
    [11066] = { "Jhag", 1637, 53.5, 38.4, "H" },
    [11067] = { "Malcomb Wynn", 1497, 62.4, 60.8, "H" },
    [11068] = { "Betty Quin", 1519, 53.1, 73.8, "A" },
    [11070] = { "Lalina Summermoon", 1657, 58.9, 12.8, "A" },
    [11071] = { "Mot Dawnstrider", 1638, 44.9, 39, "H" },
    [11072] = { "Kitta Firewind", 12, 64.9, 70.6, "A" },
    [11073] = { "Annora", 1337, 66, 43, "" },
    [11074] = { "Hgarth", 406, 49.2, 57.1, "H" },
    [11081] = { "Faldron", 1657, 64.9, 21.6, "A" },
    [11083] = { "Darianna", 1657, 64.5, 21, "A" },
    [11084] = { "Tarn", 1638, 42.5, 42.9, "H" },
    [11096] = { "Randal Worth", 1519, 72.2, 62.8, "A" },
    [11097] = { "Drakk Stonehand", 47, 13.4, 43.3, "A" },
    [11098] = { "Hahrana Ironhide", 357, 74.4, 43.1, "H" },
    [11185] = { "Xizzer Fizzbolt", 618, 60.8, 38.6, "" },
    [11187] = { "Himmik", 618, 61.3, 39.2, "" },
    [11189] = { "Qia", 618, 61.2, 37.2, "" },
    [11278] = { "Magnus Frostwake", 28, 68.1, 77.5, "" },
    [11536] = { "Quartermaster Miranda Breechlock", 139, 81.6, 60, "" },
    [11557] = { "Meilosh", 361, 65.7, 2.8, "" },
    [11874] = { "Masat T'andr", 8, 26.5, 31.5, "" },
    [12022] = { "Lorelae Wintersong", 493, 48.2, 40.1, "" },
    [12033] = { "Wulan", 405, 26.2, 69.6, "H" },
    [12043] = { "Kulwia", 406, 45.4, 59.3, "H" },
    [12245] = { "Vendor-Tron 1000", 405, 60.3, 38.2, "" },
    [12246] = { "Super-Seller 680", 405, 40.5, 79.3, "" },
    [12941] = { "Jase Farlane", 139, 80.6, 57.6, "" },
    [12942] = { "Leonard Porter", 28, 43.1, 84.3, "A" },
    [12943] = { "Werg Thickblade", 85, 83.3, 69.7, "H" },
    [12956] = { "Zannok Hidepiercer", 1377, 82, 17.7, "" },
    [12957] = { "Blimo Gadgetspring", 16, 45.2, 90.8, "" },
    [12958] = { "Gigget Zipcoil", 47, 34.5, 38.6, "" },
    [12959] = { "Nergal", 490, 43.3, 7.7, "" },
    [12962] = { "Wik'Tar", 331, 11.7, 34.1, "H" },
    [13420] = { "Penney Copperpinch", 1637, 53.2, 65.9, "H" },
    [13429] = { "Nardstrum Copperpinch", 1497, 68.2, 38.9, "" },
    [13432] = { "Seersa Copperpinch", 215, 38.7, 28.9, "" },
    [13433] = { "Wulmort Jinglepocket", 1537, 33.7, 67.2, "A" },
    [13435] = { "Khole Jinglepocket", 1519, 55, 59, "" },
    [13476] = { "Balai Lok'Wein", 15, 36.5, 30.4, "H" },
    [14637] = { "Zorbin Fandazzle", 357, 44.8, 43.4, "" },
    [14738] = { "Otho Moji'ko", 47, 79.4, 79.1, "H" },
    [14921] = { "Rin'wosho the Trader", 33, 15.1, 16, "" },
    [15176] = { "Vargus", 1377, 51.2, 38.9, "" },
    [15179] = { "Mishta", 1377, 49.9, 36.3, "" },
    [15419] = { "Kania", 1377, 52, 39.7, "" },
    [28694] = { "Alard Schmied", 36, 19.6, 63.2, "A" },
    [244512] = { "Ortak Lomgok", 616, 13, 52.8, "H" },
    [246795] = { "Linzy Blackbolt", 36, 18.5, 62.4, "A" },
    [249235] = { "Kaylaena Springwhisper", 616, 60.2, 61.4, "" },
    [249968] = { "Hnaz Blunderflame", 616, 15.6, 50.2, "A" },
    [251684] = { "Strange Hermit", 16593, 54, 38.9, "" },
    [251905] = { "Zerril Softbreeze", 16593, 43.8, 43.9, "" },
    [251913] = { "Aedi Thriceforged", 16593, 44.9, 44.3, "" },
    [251972] = { "Charles Worth", 36, 17.7, 60.2, "A" },
    [251977] = { "Angelique Butler", 36, 17.2, 61.1, "A" },
    [251978] = { "Vanessa Sellers", 36, 16.8, 62.2, "A" },
    [251991] = { "Taleen Shimmerthread", 16593, 44.9, 44.2, "" },
    [251993] = { "Indari Sunseam", 16593, 44.7, 44.5, "" },
    [252084] = { "Katherine Lee", 36, 12.6, 65.8, "A" },
    [252376] = { "Emerii Tallgust", 16593, 63.8, 80.6, "" },
    [252380] = { "Othesia Evengale", 16593, 64.3, 81.1, "" },
    [252479] = { "Daeann Steelwind", 16593, 65.4, 80.1, "" },
    [253004] = { "Iaadaria Bitterwind", 16593, 66.3, 79.5, "" },
    [256655] = { "Gorg", 16591, 58.7, 44.6, "H" },
    [256658] = { "Gur'dok", 16591, 60, 46.3, "H" },
    [257004] = { "Eaysaa Brightgust", 16593, 59.2, 76.3, "" },
    [257005] = { "Valiena Swiftgale", 16593, 59.2, 76.2, "" },
    [257006] = { "Nyalah Brightfire", 16593, 60.6, 72.7, "" },
    [257007] = { "Melasa Fairmend", 16593, 63.1, 72.6, "" },
    [257018] = { "Naleeia Tattermend", 16593, 43.1, 46.3, "" },
    [257019] = { "Nyassa Swiftdraught", 16593, 43.7, 43.4, "" },
    [257020] = { "Nasalanna Windsinger", 16593, 43.2, 43.2, "" },
    [259250] = { "Alphonse Dumas", 16591, 64.4, 82, "A" },
    [259287] = { "Melanie Sable", 16591, 66.2, 83.3, "A" },
    [259585] = { "Master Mycologist Shurome", 361, 51.4, 82, "" },
    [265944] = { "William Pickman", 85, 61.8, 51.5, "H" },
    [266881] = { "Pa'zula", 14, 56.7, 73.7, "H" },
    [275322] = { "Patricia Egan", 36, 18.4, 62.4, "A" },
    [276067] = { "Angus Hammerhand", 85, 21.2, 45.8, "H" },
}

ns.ProfZone = {
    [616] = "Mount Hyjal",
    [16591] = "Riverglades",
    [16593] = "Zephras Isle",
    [1] = "Dun Morogh",
    [3] = "Badlands",
    [4] = "Blasted Lands",
    [8] = "Swamp of Sorrows",
    [10] = "Duskwood",
    [11] = "Wetlands",
    [12] = "Elwynn Forest",
    [14] = "Durotar",
    [15] = "Dustwallow Marsh",
    [16] = "Azshara",
    [17] = "The Barrens",
    [28] = "Western Plaguelands",
    [33] = "Stranglethorn Vale",
    [36] = "Alterac Mountains",
    [38] = "Loch Modan",
    [40] = "Westfall",
    [44] = "Redridge Mountains",
    [45] = "Arathi Highlands",
    [46] = "Burning Steppes",
    [47] = "The Hinterlands",
    [85] = "Tirisfal Glades",
    [130] = "Silverpine Forest",
    [139] = "Eastern Plaguelands",
    [141] = "Teldrassil",
    [148] = "Darkshore",
    [215] = "Mulgore",
    [267] = "Hillsbrad Foothills",
    [331] = "Ashenvale",
    [357] = "Feralas",
    [361] = "Felwood",
    [400] = "Thousand Needles",
    [405] = "Desolace",
    [406] = "Stonetalon Mountains",
    [440] = "Tanaris",
    [490] = "Un'Goro Crater",
    [493] = "Moonglade",
    [618] = "Winterspring",
    [1337] = "Uldaman",
    [1377] = "Silithus",
    [1497] = "Undercity",
    [1519] = "Stormwind City",
    [1537] = "Ironforge",
    [1584] = "Blackrock Depths",
    [1637] = "Orgrimmar",
    [1638] = "Thunder Bluff",
    [1657] = "Darnassus",
    [2557] = "Dire Maul",
    [90043] = "",
    [90050] = "Ruins of Ahn'Qiraj",
    [90058] = "The",
    [90063] = "Kalimdor",
}

ns.ProfTrainers = {
    ["Alchemy"] = { { 1215, 75 }, { 1246, 75 }, { 1470, 75 }, { 11041, 75 }, { 5500, 75 }, { 3603, 75 }, { 11046, 75 }, { 11044, 75 }, { 2132, 75 }, { 11047, 75 }, { 3184, 75 }, { 257005, 75 }, { 253004, 75 }, { 257019, 75 }, { 4900, 150 }, { 5499, 150 }, { 5177, 150 }, { 3009, 150 }, { 4609, 150 }, { 3347, 150 }, { 2391, 150 }, { 2837, 150 }, { 3964, 150 }, { 4160, 225 }, { 246795, 225 }, { 275322, 225 }, { 11042, 225 }, { 4611, 225 }, { 7948, 300 }, { 1386, 300 }, { 259585, 300 } },
    ["Blacksmithing"] = { { 259250, 75 }, { 5513, 75 }, { 10277, 75 }, { 957, 75 }, { 6299, 75 }, { 514, 75 }, { 1241, 75 }, { 4605, 75 }, { 3557, 75 }, { 3174, 75 }, { 10278, 75 }, { 10266, 75 }, { 256658, 75 }, { 251913, 75 }, { 3136, 150 }, { 10276, 150 }, { 5511, 150 }, { 276067, 150 }, { 4596, 150 }, { 2998, 150 }, { 1383, 150 }, { 3478, 150 }, { 252479, 150 }, { 28694, 225 }, { 4258, 225 }, { 3355, 225 }, { 2836, 300 } },
    ["Enchanting"] = { { 3606, 75 }, { 11068, 75 }, { 11070, 75 }, { 11065, 75 }, { 5695, 75 }, { 11066, 75 }, { 11067, 75 }, { 11071, 75 }, { 266881, 75 }, { 257020, 75 }, { 257004, 75 }, { 5157, 150 }, { 7949, 150 }, { 1317, 150 }, { 4213, 150 }, { 3345, 150 }, { 4616, 150 }, { 3011, 150 }, { 251978, 225 }, { 11072, 225 }, { 259287, 225 }, { 11074, 225 }, { 11073, 300 } },
    ["Engineering"] = { { 1702, 75 }, { 11028, 75 }, { 11037, 75 }, { 11026, 75 }, { 4586, 75 }, { 11025, 75 }, { 10993, 75 }, { 2857, 75 }, { 3494, 75 }, { 251684, 75 }, { 3290, 75 }, { 5518, 150 }, { 11029, 150 }, { 1676, 150 }, { 3412, 150 }, { 11031, 150 }, { 5174, 225 }, { 11017, 225 }, { 8736, 300 }, { 249235, 300 } },
    ["Leatherworking"] = { { 1632, 75 }, { 1466, 75 }, { 11083, 75 }, { 3605, 75 }, { 11096, 75 }, { 223, 75 }, { 5811, 75 }, { 3008, 75 }, { 7088, 75 }, { 3069, 75 }, { 5784, 75 }, { 251993, 75 }, { 3549, 75 }, { 3967, 150 }, { 5564, 150 }, { 11081, 150 }, { 5127, 150 }, { 4588, 150 }, { 1385, 150 }, { 3365, 150 }, { 3703, 150 }, { 8153, 150 }, { 11084, 150 }, { 252376, 150 }, { 4212, 225 }, { 3007, 225 }, { 11097, 300 }, { 11098, 300 } },
    ["Tailoring"] = { { 4193, 75 }, { 11050, 75 }, { 1703, 75 }, { 1103, 75 }, { 3523, 75 }, { 11048, 75 }, { 11051, 75 }, { 2855, 75 }, { 3484, 75 }, { 5153, 150 }, { 4159, 150 }, { 5567, 150 }, { 3363, 150 }, { 3704, 150 }, { 11049, 150 }, { 3004, 150 }, { 2627, 150 }, { 252380, 150 }, { 251991, 150 }, { 1346, 225 }, { 1300, 225 }, { 251972, 225 }, { 4576, 225 }, { 11052, 300 }, { 2399, 300 } },
    ["Cooking"] = { { 1699, 150 }, { 5159, 150 }, { 6286, 150 }, { 252084, 150 }, { 3087, 150 }, { 1355, 150 }, { 5482, 150 }, { 1430, 150 }, { 249968, 150 }, { 4210, 150 }, { 3026, 150 }, { 265944, 150 }, { 3399, 150 }, { 1382, 150 }, { 3067, 150 }, { 3191, 150 }, { 244512, 150 }, { 256655, 150 }, { 4552, 150 }, { 8306, 150 }, { 251905, 150 }, { 257006, 150 }, { 2818, 150 }, { 3955, 225, "book" }, { 12033, 225, "book" }, { 8125, 300, "quest" } },
    ["First Aid"] = { { 6094, 150 }, { 4211, 150 }, { 2329, 150 }, { 5150, 150 }, { 2326, 150 }, { 3181, 150 }, { 2327, 150 }, { 3373, 150 }, { 5939, 150 }, { 4591, 150 }, { 2798, 150 }, { 5943, 150 }, { 5759, 150 }, { 251977, 150 }, { 257007, 150 }, { 257018, 150 }, { 2805, 225, "book" }, { 13476, 225, "book" }, { 12920, 300, "teacher" }, { 12939, 300, "teacher" } },
}
