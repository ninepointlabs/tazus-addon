# WoW Forever Shaman – Sources (checked 2026-11-14, hotfix article rechecked 2026-12-01, full recheck 2026-12-08, America/Chicago). Raw copies in raw/.

## Blizzard (primary)
- https://news.blizzard.com/en-us/article/24302097/world-of-warcraft-forever-class-deep-dives-mage-and-shaman (Mage and Shaman deep dive, Oct 7/8)
- https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696 (dev notes thread incl. Nov 2 launch changes)
- https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-1-2026 (hotfix list, updated in place; Shaman entries Nov 9, 10/11 and 13)

## Icy Veins (wow-forever)
- shaman-class-overview, shaman-class-quests, shaman-talent-calculator (JS only, as with other classes)
- elemental|enhancement|restoration-shaman-leveling
- elemental-shaman-ranged-dps-pve-guide, -rotation-cooldowns-abilities, -spec-builds-talents, -stat-priority, -gear-best-in-slot
- enhancement-shaman-melee-dps-pve-guide, -rotation-cooldowns-abilities, -spec-builds-talents, -stat-priority, -gear-best-in-slot
- restoration-shaman-healer-pve-guide, -rotation-cooldowns-abilities, -spec-builds-talents, -stat-priority, -gear-best-in-slot
- Icy Veins `*-enchants-consumables` URLs returned a generic page (not found) on 2026-11-14
- race-guide / racial-tier-list, wow-forever-overview, roadmap, legacy-system (copied from earlier priest research; originally checked 2026-11-09)
- db.icy-veins.com/wow-forever/quests|items|spells/<id> for totem quests and a few spell IDs

## Wowhead
- forever/guides/classes/shaman (index stub)
- forever/guide/classes/shaman/elemental|enhancement|restoration overviews, talent-builds, leveling-tips, rotation, abilities, stat-priority, bis-gear, enchants-consumables
- forever/news/mage-and-shaman-class-deep-dive-for-world-of-warcraft-forever-383305
- forever/news/how-does-elemental-shaman-look-in-wow-forever-383356
- forever/guide/unlocking-riding-skill-mounts (copied from earlier priest research)

## Community summaries (secondary)
- https://foreverguide.net/classes/shaman/ and https://foreverguide.net/tools/talent-calculator/shaman/
- https://bindonforever.com/notes/deep-dive-mage-shaman (deep-dive notes; check against launch + Nov 10–13 hotfixes)
- https://wow-forever.gg/classes/shaman/feed/ (hotfix excerpts)
- https://www.foreverwisp.com/guides/wow-forever-shaman-call-of-earth-quest
- https://dailyrespawn.com/article/how-to-get-all-four-totems-as-a-horde-shaman-in-wow-forever-earth-fire-water-air
- https://www.warcrafttavern.com/forever/guides/dwarf-shaman-totem-quests/ (Alliance Dwarf path; useful only as a contrast, not for Tazu)

## Change detection feeds
- Same as priest/mage/paladin: Blizzard blue tracker RSS, Forever dev-notes thread, Wowhead Forever news RSS, Gethe/wow-ui-source forever.atom

## v0.2 (checked 2026-11-25): Dwarf/Alliance, PvP, Stoneform
Findings with per-fact sources: `research/v0.2_findings.json` (merged into `parts/core.json`: `leveling_paths`, `pvp`, `class_trainers.alliance_*`, Dwarf quest notes, totem/Stoneform fixes, gaps).
- Icy Veins: https://www.icy-veins.com/wow-forever/news/not-sure-where-to-level-in-wow-forever-heres-every-zone-from-1-to-60/ (zone levels 1-60), https://www.icy-veins.com/wow-forever/pvp-overview, https://www.icy-veins.com/wow-forever/racial-tier-list, https://www.icy-veins.com/wow-classic/classic-shaman-pvp-guide (Classic, flagged)
- Icy Veins DB (Forever): spells 20594 (Stoneform), 8177, 8143, 2484, 3600, 5730, 8166, 8170, 8042, 8056, 331, 8004, 370
- Wowhead Forever (read via WebFetch; curl got 403, summaries in raw/wowhead_forever_webfetch_extracts.md): spell=20594, 8177, 8143, 2484; npc=257446 (Teo Hammerstorm), 258113 (Ingrid Dunwald), 258098 (Eldrun Stormbreaker), 270263 (Farseer Maret Firetend)
- warcraft.wiki.gg: Coldridge Valley, Dun Morogh, Loch Modan, Wetlands, Stoneform, Grounding/Tremor/Earthbind Totem, API GetRealmName, API C_GameRules.GetActiveGameMode
- Secondary: https://www.warcrafttavern.com/forever/guides/class-trainers/ and .../dwarf-shaman-totem-quests/ (trainer subzones/coords, Dwarf quest steps), https://www.skill-capped.com/wowarticles/forever/guides/enhancement-shaman-pvp-guide/ (PvP tips; third party)
- Ruleset: no documented API. GetRealmName() ids observed in StoryTracker SavedVariables on TUF: CAMWOWUS2Realm1PvE (Normal), CAMWOWUS2Realm6PvP (PvP ruleset).
- Fetch note: Icy Veins and warcraft.wiki.gg now block fetch.py's short "Mozilla/5.0" user agent (Cloudflare); a full Chrome UA string works.

## Recheck 2026-12-08 (America/Chicago)
- Forever hotfix thread, posts 17-20: https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-7-2026/2403040/20 (JSON: https://us.forums.blizzard.com/en/wow/t/2403040/20.json)
- Class Tuning Incoming – December 4, 7: https://us.forums.blizzard.com/en/wow/t/class-tuning-incoming-%E2%80%93-december-4-7/2438971/1
- Blizzard raids article: https://worldofwarcraft.blizzard.com/en-us/news/24320506
- Wowhead tier-set bonuses: https://www.wowhead.com/news=384092/tier-set-bonuses-updated-for-wow-forevers-first-raid-tier
- Wowhead shaman BiS / overview / leveling pages (read with browser-style Accept headers; plain curl got 403)
- Icy Veins shaman pages (Last Updated read from page metadata); raw copies in raw/r2026-12-08/

## Specs guide, totem guide and consumables bar (2026-12-12, America/Chicago)
Text lives in `content/learn.json` (`spec_guides`, `totem_guide`), with its sources on every entry. Pages already in `raw/` (Nov 14 copies) were re-read for weapon advice; nothing new was fetched for the game facts.
- Weapons by level: Icy Veins Elemental, Enhancement and Restoration leveling pages ("visit a weapon trainer in Orgrimmar or Ironforge to unlock 2-handed Maces and Axes as early as possible"; Elemental adds "many have strong caster stats"; weapon tables mostly staves for casters). Wowhead Enhancement overview and Icy Veins Enhancement guide (dual wield removed, two-handed spec). foreverguide (Two-Handed Axes and Maces baseline; Shield Specialization removed; "mail armor and a shield"). Data/Gear.lua OtherWeapons note (slow 2H 3.3-3.8; Wowhead pre-raid lists use one-hand + off-hand).
- Key buttons and learn levels: Data/Spells.lua (Icy Veins DB / research). Talent levels from the gold-medal milestones (11th point = level 20, 16th = 25, 31st = 40).
- Totem "when to drop it" lines: Data/Shaman.lua TotemAdvice and TotemRules (Icy Veins leveling and rotation pages, Blizzard deep dive and hotfixes), Wowhead Elemental leveling tips (Stoneclaw, Grounding, Earthbind), Data/PvP.lua picks (Skill Capped, third party).
- Buff food XP rule for the consumables bar: https://www.wowhead.com/forever/guide/classes/shaman/elemental/dps-leveling-tips ("Even the weakest food still grants 5% increased experience"); Enhancement page: "Any selfmade food for the 5% XP buff".
- Ankh (17030) for Reincarnation: Data/Shaman.lua Reagents (Icy Veins). Reincarnation at 30: Data/Spells.lua.
- Totem addon survey (pages read 2026-12-12; descriptions paraphrased, no code read or copied): https://www.curseforge.com/wow/addons/totemtimers (TotemTimers Forever, "for World of Warcraft: Forever", updated Dec 9), https://www.curseforge.com/wow/addons/shamanpower (ShamanPower, "Now on WoW: Forever", updated Dec 7; says the game draws its timers in combat on Forever), https://www.curseforge.com/wow/addons/forevertotems (ForeverTotems, Interface 16001, updated Dec 11; set management out of combat), https://www.curseforge.com/wow/addons/flototembar-forever (FloTotemBar Forever, project 1787236, "Designed for World of Warcraft Forever 1.60.1", updated Nov 26; some settings blocked in combat). `omaforge search -c forever totem` lists these plus about 20 smaller ones. None were installed or tested.
- Where sources disagree (flagged in game, not picked): Stormstrike level (talent tree 25 vs Icy Veins DB 40); Riptide numbers; Grace of Air vs Windfury Totem stacking; Strength of Earth first level.

## 2026-12-12: consumables bar drink fix

- Drink item IDs for the consumables bar (`Cons.KNOWN.water`): names checked on Wowhead Classic item pages https://www.wowhead.com/classic/item=<id> for 159 Refreshing Spring Water, 1179 Ice Cold Milk, 1205 Melon Juice, 1708 Sweet Nectar, 1645 Moonberry Juice, 8766 Morning Glory Dew, 19300 Bottled Winterspring Water, 5350 Conjured Water, 2288 Conjured Fresh Water, 2136 Conjured Purified Water, 3772 Conjured Spring Water, 8077 Conjured Mineral Water, 8078 Conjured Sparkling Water, 8079 Conjured Crystal Water. Those pages did not show the tooltip, so no amounts or levels are taken from them; the bar ranks drinks by the game's own required level, item level and tooltip amount.
- Forever tooltip text: https://nether.wowhead.com/forever/tooltip/item/159 (Refreshing Spring Water: "Use: Restores 191 mana over 18 sec. Must remain seated while drinking.", no level) and https://nether.wowhead.com/forever/tooltip/item/1179 (Ice Cold Milk: "Use: Restores 546 mana over 21 sec. ...", Requires Level 5). These differ from the classic-era amounts, so the addon never hardcodes amounts.
