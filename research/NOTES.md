# WoW Forever Shaman – research notes for Tazu's Addon (checked 2026-11-14, America/Chicago)

Raw copies of every page are in `raw/` (HTML + extracted .md). These notes are a starting summary, NOT a finished data.json.
Claude should build `research/data.json` (same shape as the priest/mage/paladin research: meta, spells, quests, builds, gear brackets,
consumables, reagents, riding, gaps, change_sources), every fact with `source_url` + `checked`, from these raw pages.

## Who: Tazu (facts from TUF, 2026-11-14)

Tazu is **not** in `~/Projects/my-azeroth-life-shows/characters/` and is not named in the My Azeroth Life blog. Tim's Forever Characters note (2026-10-17) only lists "Troll - Shaman" as a candidate, with no character name.

Game SavedVariables on TUF (`StoryTracker.lua`, WTF folder `_forever_/WTF/Account/980903219#1/91/Tazu-Ganj/`, session this morning):

- **Tazu**, **Troll Shaman**, **Horde**. Realm display name **Ganj**, internal id `CAMWOWUS2Realm1PvE` (same Normal/PvE realm as Andric and Parzelle, not Tristan Ludlowe's PvP realm).
- Character folder and first StoryTracker session: created **2026-11-14 around 7:04 AM CT**. One session of about 34 minutes; login level 1 in Durotar, logout level 4 still in Durotar (Valley of Trials / The Den). About 9–10 quests turned in. Gender is not recorded in the SavedVariables we read.
- First quests include "Your Place in the World" (quest 4641) and "Cutting Teeth" (788). He also accepted "Wayward Weapons" (97279, Forever-specific; not researched further here).
- Profession started this session: **Herbalism** (Herb Gathering, Find Herbs, Gardening / spell IDs in StoryTracker). Icy Veins recommends Leatherworking + Skinning for Shaman; do not tell him to drop Herbalism — just note the research recommendation.
- Pawn last class = SHAMAN; `EJLootClass` 7.

## WoW Forever now (Nov 14, 2026)

- Launched Nov 4, 2026. Level cap 60. Raids open Dec 9 (from earlier priest/mage research).
- `omaforge clients` on TUF, 2026-11-14: **Forever 1.60.1.70938, Interface 16001** (build is newer than the 70888 recorded in the paladin brief; interface is unchanged). WOW_PROJECT_ID 18 (`WOW_PROJECT_CAMELOT`).
- Addon API limits are the same as Andric's / Parzelle's / Tristan's: no combat log for addons; other units' health/casts/aura contents can be secret in combat; secure buttons use `type=macro` + `/cast` macrotext; no `/click`; no Bindings.xml; re-aim out of combat. See the paladin NOTES for the full list.

## Races and Troll racials

- Horde Shamans: Orc, Tauren, Troll, and Windshaper Skyborne. Alliance: Dwarf (new in Forever). (foreverguide, official race tables.)
- Troll racials in Forever (Icy Veins race-guide, 2026-11-09 copy in raw/):
  - **Berserking** (20554): +10% melee, ranged and spell haste for 12 s, 3 min cooldown.
  - **Rapid Regeneration** (1260270, new active): regenerate 50% of maximum health over time, 3 min cooldown.
  - **Beast Slaying** (20557): +5% damage to Beasts.
  - **Regeneration** (20555): 20% of total health regeneration continues in combat.
- Hide Alliance-only (Dwarf) quest text for a Horde character. Skyborne Shaman quests are a different path; Tazu is a Troll.

## Baseline Shaman in Forever (Blizzard deep dive + Nov 2 launch notes + later hotfixes)

### Totems (the class signature)

- All totems: **1.0 s GCD** (was 1.5). Persistent-buff totems last **5 minutes** (was 2). Shorter totems unchanged.
- Blizzard added a **built-in totem tracking UI** (active totems + remaining time; right-click dismisses one). **Do not fight this UI**, the same way Paladin addons must not fight the Aura flyout.
- **Call of the Elements** (level 20) unlocks the totem bar: preset four totems (one per element) and drop them all with a **3 s cast**. **Call of the Spirits** (30) and **Call of the Ancestors** (40) add a second and third preset.
- **Totemic Recall** (new, level 20): destroys your totems and refunds 25% of their mana. A beta bug (refund missing) was noted; verify in-game.
- **Totemic Call** (new, level 22; called Totemic Projection in the deep dive / beta): teleports your totems to you. **CD CONFLICT:** foreverguide launch notes say **30 s**; Wowhead Restoration overview says **1 minute**. Do not hard-code the cooldown; flag and verify.
- Resistance totems now affect the whole raid.
- **Fire Nova Totem is removed.** New baseline **Fire Nova** spell erupts at your current Fire totem, and can be triggered repeatedly.
- **Tranquil Air Totem is removed.**
- Windfury Totem and Flametongue Totem are now **party-wide buffs**, not weapon enchants. Deep dive said a Shaman with the matching weapon imbue could not benefit, and that Windfury Totem does not stack with Grace of Air or Flametongue Totem for the party.
- **HOTFIX Nov 10/11 (live Nov 11 ~12:45 PM CT / 19:45 CET):** "Weapon imbues and Weapon totems can now be used at the same time." Developer note: a Shaman can benefit from **Windfury Weapon and Windfury Totem at the same time**. This **overrides** the deep-dive "cannot benefit" rule. The party-totem exclusivity (Windfury vs Grace of Air vs Flametongue Totem) was not clearly restated — verify.
- **HOTFIX Nov 13:** Windfury Totem is now correctly activated by all melee abilities even if they don't involve the main-hand weapon. Off-hand-only strikes (examples given: Whirlwind, Mutilate) still do not proc it; the main-hand strike from those abilities does.
- **HOTFIX Nov 11:** Flametongue Totem Rank 2 works again.

### Weapon imbues

- Frostbrand, Flametongue, Rockbiter and Windfury Weapon last **60 minutes** (was 5) and can be active at the same time as temporary enchants (sharpening stones, weightstones, wizard oil).
- Icy Veins Enhancement leveling still says: Rockbiter when solo, Flametongue in groups, "Windfury Weapon always" once known (level 30). That advice may predate the Nov 10/11 hotfix, which Blizzard said was meant to put **Windfury back at the heart** of Enhancement and walk the spec off a spell-power/Intellect gear path. **Treat imbue choice as a conflict; prefer the hotfix intent and verify in-game / against post-hotfix guides.**

### Other baseline

- Lightning Bolt ranks 4+ and Chain Lightning had cast-time changes in the deep dive; Nov 2 launch notes then changed them again (LB damage up at every rank; CL 2.5 s and hits harder; Shock damage back to Classic Era). Use **launch notes + later hotfixes**, not the deep dive alone, for numbers.
- Training costs evened across classes (~206–207 g for all ranks 1–60) (foreverguide summary of Blizzard notes).
- Talents from 10; gold medals at 11 / 16 / 21 / 31; respec at a class trainer in a major city; **Dual Spec at 40**.
- **No dual wield** for Enhancement. The skill is removed; Enhancement is a **two-handed** spec. Two-Handed Axes and Maces, Enhancing Totems, Weapon Mastery and Improved Weapon Totems are baseline (foreverguide). Shield Specialization is removed.
- There is **no group Bloodlust / Heroism**. Rage of the Farseer is a **personal** 30% attack-speed cooldown (25 s, 3 min), "inspired by Heroism and Bloodlust" but explicitly not raid/party-wide (Blizzard deep dive).
- Blizzard's stated weakness: lack of effective crowd control.
- Ghost Wolf at 20 (Icy Veins; spell 2645). Water Walking (546) needs Fish Oil (17058).

## Talents (launch, then check Nov 10–13)

### Elemental Combat

- **Lightning Mastery** (31-pt gold medal, formerly Elemental Mastery): 15 s, Lightning Bolt 0.5 s faster, Chain Lightning has no cooldown.
- **Call of Thunder** (21-pt gold medal): +5% crit for Lightning Bolt and Chain Lightning. **Replaced Lava Burst, which was removed before launch.** Do not import Lava Burst.
- **Lightning Overload**: 10/20/30% chance LB/CL recast a free half-damage copy. Nov 9 hotfix: overload now deals the correct damage for Lightning Bolt. Nov 9: Lightning Mastery visual updated.
- **Earthbound** (new 16-pt gold medal): Earthbind Totem roots nearby enemies for 5 s on drop.
- **Elemental Alacrity** (row 2): up to 0.5 s off LB and CL. Eye of the Storm now always protects LB/CL from pushback.

### Enhancement

- **Shamanistic Focus** (11-pt gold medal): cheaper Shocks and Lightning Shield.
- **Stormstrike**: foreverguide says it moved to the **16-pt gold medal**. Icy Veins Enhancement leveling says it can be reached at **level 25**, with Improved Stormstrike later. Icy Veins DB (spell 17364, fetched 2026-11-14) currently shows **100% weapon damage, 8 s cooldown**, +20% damage on the next LB/CL/Earth Shock for 12 s, and a **level 40** requirement — that level field conflicts with the "reachable at 25" talent claim. **Do not hard-code the trainable/talent level; validate from Forever's talent tree JSON.**
- **Nov 10/11 hotfix (live Nov 11):** Stormstrike damage **100%** weapon damage (was 150%), cooldown **8 s** (was 6 s). Mental Dexterity Int-to-AP **33/66/100%** (was 50/100/150%).
- **Maelstrom Weapon** (new): melee attacks build charges that shorten Lightning Bolt (up to instant). **Nov 10/11 hotfix:** 20% reduced cast time and mana cost **per stack at all ranks** (was 4/8/12/16/20% by rank); proc rate now **6/7/8/9/10 times per minute by rank** (was 20/min regardless of rank). Tooltip shows % chance from main-hand weapon speed (example: 5/5 and 3.6 speed ≈ 60%; 2.0 speed ≈ 33%). Can be tracked in the Cooldown Manager (Nov 10).
- Blizzard's reason for the Nov 10 Enhancement pass: beta + Elemental-oriented Shock/LB changes pushed Enhancement onto spell-power/Intellect gear and away from Windfury. They want this fixed **before raids open Dec 9**. Any pre-Nov 10 gear or rotation guide that favors Flametongue/spell power over Windfury is **stale**.
- **Rage of the Farseer** (31-pt gold medal): personal 30% attack speed, 25 s, 3 min.
- Spirit Weapons (formerly Parry, 21 pts): threat down normally, up with Rockbiter (off-tank small groups). Improved Ghost Wolf: rank 1 works indoors and casts faster; rank 2 instant. Nov 9 hotfix: Improved Ghost Wolf holds the Night Watchman's Torch in its mouth correctly.
- Mental Quickness: Intellect as spell power. Improved Stormstrike: mana regen and cooldown resets.

### Restoration

- **Water Shield** (11-pt gold medal): mana when hit or on a critical heal. Icy Veins: also a strong default shield in end-game for Resto, and useful for Elemental/Enhance mana.
- **Mana Tide Totem** moves to the 16-pt gold medal.
- **Mindfulness** (new): 17/33/50% of mana regen continues while casting. Early enough that Elemental can dip for it.
- **Riptide** is the 31-pt gold medal. **CONFLICT — do not pick a number, flag it:**
  - Nov 2 launch notes (via foreverguide): costs ~40% less mana, **12 s cooldown, no initial heal**.
  - Icy Veins / Wowhead / foreverguide's own Restoration talent blurb: instant heal + 15 s HoT, Chain Heal +25% on that target, **6 s cooldown**.
- Healing Way is now a baseline percent buff to Healing Wave (no longer a 3-stack). Restorative Totems doubles the Healing Stream bonus. Nature's Guidance is removed. Natural Grace lowers threat from all spells.

## Class quests (Horde Orc & Troll — Tazu's path)

Icy Veins shaman-class-quests (Wordup / Seksixeny). IDs below are from that page's db.icy-veins links; confirm ranks/rewards in-game. Post-30 classic-style quests are explicitly **not yet documented** by Icy Veins (beta was capped at 30).

- **Level 4 – Call of Earth** (quest **1516**), Canaga Earthcaller, Valley of Trials. Two Felstalker Hooves from the Burning Blade Cave; Earth Sapta (6635); hidden path starts at **44, 76**; drink at the Spirit Rock; return Rough Quartz. Rewards **Earth Totem** (5175) and **Stoneskin Totem** (IV links spell 10408 — that looks like a high rank; do not assume it is rank 1). **Tazu is level 4 today, so this quest is immediately relevant.**
- **Level 10 – Call of Fire** (1522), any trainer → Kranal Fiss in the Barrens → Telf Joolan, hidden path on the southern edge of Durotar starting at **36, 56**. Reagent Pouch from Burning Blade Cultists north of Razor Hill; Fire Tar from Razormane Thornweavers; Fire Sapta (6636); defeat the Fire Elemental, use the brazier, return to Kranal. Rewards **Fire Totem** (5176), **Totem of Charged Flames** (263412), and **Searing Totem** (IV links 10438 — again, verify rank).
- **Level 20 – Call of Water** (IV links quest **63**). Icy Veins says: don't rush; none of the water totems are huge. Path: Ratchet → Brine in the Southern Barrens → fetch trips (nearby, then Tarren Mill, then Ashenvale, back to Brine each time) → Silverpine to defeat the Manifestation of Water → Brine again. Rewards **Water Totem** (5177) and **Healing Stream Totem** (IV links 10463). A Nov 2026 quest bug-fix list mentioned the Call of Water chain; assume the current live path and verify steps.
- **Level 30 – Call of Air** (1531), any trainer → Prate Cloudseer, Thousand Needles. Short. Rewards **Air Totem** (5178). Unlocks the follow-up.
- **Level 30 – The Tempest's Weapons** (79442). Icy Veins: realistic later (35–40) or with a group. Prate → Rau Cliffrunner at Freewind Post → Razorfen Kraul (Tattered Note from Charlga) → four sets of five Twisted Totems (Desolace / Swamp of Sorrows / Badlands / Dustwallow) → gauntlet at the hot springs under Darkcloud Pinnacle (some elites **immune to Nature**) → Eye of the Tempest (212792) → Bath'rah the Windwatcher in the Alterac Mountains. Rewards **Elementalist's Guard** (280696) and a weapon choice: Lightning's Grasp (280607) / Tidebringer's Claw (280605) / **Rage of the Storm** (280604).
- **HOTFIX (listed under Nov 10 notes on the Nov 13 hotfix article):** Rage of the Storm now has **16 Strength** (was 16 Intellect) and **3.6** weapon speed (was 3.2). That matches the "Windfury-friendly" Enhancement pass.

Hide the Dwarf and Skyborne versions of these chains from Tazu.

## Leveling and rotation (advice only; known spells at current level)

- First-run spec picker must handle **level 1–9, no talents**. Default recommendation from this research: **Enhancement for leveling** (Stormstrike / Windfury spikes; Ghost Wolf at 20), with a note that Elemental is also a solid caster leveler and Restoration is for groups, not solo. Dual spec at 40: **Enhancement (A) + Restoration (B)** unless Tim says otherwise.
- Horde zone path (Icy Veins Enhancement leveling): start Durotar / Valley of Trials, then Barrens, etc. Dungeons: Ragefire Chasm, Ruins of Lordaeron, Wailing Caverns, Shadowfang Keep, Blackfathom Deeps, later RFK (needed for Tempest's Weapons), and so on. Late-level dungeon recs are still TBD on Icy Veins.
- Enhancement leveling rotation (Icy Veins, pre- or mid-hotfix — re-check numbers): keep a weapon imbue up; shocks on cooldown; Fire Nova when a Fire totem is down; Lightning Bolt with Maelstrom stacks later; Ghost Wolf between fights.
- Elemental: Flame Shock, Lightning Bolt filler, Chain Lightning and Fire Nova for AoE, Lightning Mastery as a burst window (Icy Veins).
- Restoration: not recommended for solo leveling. In groups: Water Shield, Riptide (once known), Chain Heal / Healing Wave, help with Fire Nova / Lightning Bolt when healing is quiet.

## Gear and stats

- **2026-12-08:** Pre-raid BiS lists are now published for all three specs on Icy Veins (Nov 23 for Elemental/Restoration, Dec 7 for Enhancement) and Wowhead; raid BiS lists are still empty until raid items drop. See the 2026-12-08 change-log entry.
- Phase 1 raid BiS is still a placeholder until raids open Dec 9. Use "For my level / Best overall / By bracket" like the sister addons, and hook later lists.
- Post-Nov 10 Enhancement: Blizzard wants **Windfury-friendly gearing** (weapon DPS / slow 2H around 3.3–3.8 plus Strength/AP), not a pure spell-power Intellect set. Icy Veins still mentions slow 2H 3.3–3.8 as the first priority while leveling.
- Icy Veins `*-enchants-consumables` pages were **not found** on 2026-11-14. Wowhead enchants-consumables pages were fetched; treat numbers carefully.

## Data warnings / gaps

- Never invent spell, item, quest or currency IDs. Several Icy Veins "ability learned" links point at high ranks (10408, 10438, 10463).
- Do not import **Lava Burst**, **Fire Nova Totem**, **Tranquil Air Totem**, or **dual wield**.
- Do not import group **Bloodlust / Heroism**.
- Riptide numbers conflict (see above).
- Totemic Call cooldown conflicts (30 s vs 1 min).
- Stormstrike talent row / required level conflicts with Icy Veins DB "level 40".
- Weapon imbue vs totem stacking: use the **Nov 10/11 hotfix**, not the deep dive.
- Pre-Nov 10 Enhancement guides (spell-power / Flametongue meta, Stormstrike 150% / 6 s, Maelstrom 20 PPM) are stale.
- Icy Veins has not listed post-30 class quests yet (other than Tempest's Weapons). **Resolved 2026-12-08:** the Icy Veins class-quests page (changelog Nov 16) now lists Level 50 Elemental Mastery (quest 8410) and Level 60 The Darkreaver Menace for Orc & Troll; see the 2026-12-08 change-log entry.
- Mount / riding quests at 40 and 60: reuse priest/mage riding research where race-independent; Troll / Horde vendor and trainer — research or flag as a gap.
- Talent calculator page on Icy Veins is JS-only (830 chars in raw). Build `research/talents_shaman.json` the same way as priest/mage/paladin, from the calculator data / client trees. Validate 51-point level-60 builds.
- Reagent: Fish Oil for Water Walking; Ankh for Reincarnation — verify they exist and their IDs in Forever before showing counts.

## Change detection

Same feeds as the other class addons. The official hotfix article is updated in place (current title Nov 13, 2026). The poller should filter Shaman, totem, weapon-imbue, Maelstrom, Stormstrike and related PvE changes.

## Change log

### 2026-11-17 recheck (America/Chicago)
Pages read this run: Blizzard hotfix article https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-november-16-2026 (same article id, now retitled Nov 16); Gethe/wow-ui-source forever.atom; web-search snippets from Wowhead, Icy Veins and wowforever.news (secondary).
- **HOTFIX Nov 16 (Shaman):** Windfury Totem attacks no longer ignore armor and now have an internal cooldown; Windfury Totem extra attacks now generate Rage; Mutilate and Execute no longer get an extra Windfury Totem attempt; Shield Slam, Shield Bash and Shieldworn-empowered Holy Strikes can no longer trigger it.
- **HOTFIX Nov 16 (Enhancement):** Maelstrom Weapon could benefit two casts (fixed); Thundering Strikes no longer requires a weapon equipped to grant its crit chance (fixed).
- **Build:** forever.atom updated 2026-11-17 15:31 UTC; newest commit is 1.60.1 (70959), up from 70938. Interface number not re-verified (last known 16001; the toc URL I tried was 404).
- Secondary (wowforever.news, not primary): datamined Stormstrike 150% -> 100% weapon damage; Mental Dexterity 150% -> 100% of Intellect as AP; Windfury Weapon rank 4 text drops "disables Windfury Totem benefit". Verify in game before using.
- Icy Veins shaman pages: 'Last Updated' value is script-rendered, not readable. Wowhead RSS URL tried was 404.
- Not found / no change: no new phase or raid info, class quest changes, gear lists or leveling-zone changes seen this run. The Nov 13 hotfix list is otherwise unchanged.
- Tazus-addon repo is on TUF; not reachable from this box, so research/ was not updated.

### 2026-11-24 recheck (America/Chicago)
Pages read this run: Blizzard hotfix article https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-november-16-2026 (same article id, now retitled Nov 23, covers Nov 5-23); Gethe/wow-ui-source forever.atom https://github.com/Gethe/wow-ui-source/commits/forever.atom; Blizzard WoW news index https://news.blizzard.com/en-us/world-of-warcraft.
- **HOTFIX Nov 17 (Shaman):** Fixed Flurry incorrectly losing stacks when Windfury Totem attacks landed. (Missed in the Nov 17 recheck, which read the article before this entry.)
- **Nov 20 and Nov 23 hotfixes:** no Shaman entries. Nov 20 had Stormshroud Armor 3-piece bonus nerf (3% chance, 18 energy; Rogue-oriented set) and dungeon lockout cut to 5 per hour (was 10).
- **Build:** forever.atom newest commit 1.60.1 (71091) on 2026-11-24 15:31 UTC; also 71037 (Nov 20 18:31 UTC), up from 70959. Interface number not re-verified.
- Not found / no change: no new phase or raid info, class quest changes, gear lists or leveling-zone changes seen. Icy Veins/Wowhead pages not re-read this run.
- Tazus-addon repo not present on this box (/home/tim/Projects/tazus-addon missing), so research/ was not updated.

### 2026-12-01 recheck (America/Chicago)
Pages read this run: Blizzard hotfix article https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-1-2026 (same article id, now retitled Dec 1; fetched in full); Gethe/wow-ui-source forever.atom https://github.com/Gethe/wow-ui-source/commits/forever.atom.
- **HOTFIX Nov 25 (Shaman):** Chain Lightning now consumes Clearcasting when the Shaman has both Clearcasting and 5 stacks of Maelstrom Weapon.
- **Nov 25 (items):** Totem of the Storm renamed Totem of the Maelstrom.
- **HOTFIX Dec 1 (Shaman):** Windfury Totem now grants its attack power increase on the attack (previously not granted).
- **Dec 1 (global):** Stamina gives 15 health per point above 20 (was 10); bandages/food/healing potions +25% health, drinks +25% mana; high-level (50+) dungeon enemy damage +10%; outdoor enemy damage +20%. Affects Shaman survivability and leveling pacing.
- Nov 23 and Nov 20 entries: no Shaman changes (as noted 2026-11-24).
- **Build:** forever.atom newest commit 1.60.1 (71139) on 2026-11-25 19:16 UTC, up from 71091. No newer commit seen as of this run. Interface number not re-verified.
- Not found / no change: no new phase or raid info, class quest changes, gear lists or leveling-zone changes seen. Icy Veins/Wowhead pages not re-read this run.
- Tazus-addon repo not present on this box (/home/tim/Projects/tazus-addon missing), so research/ was not updated.

### 2026-12-08 recheck (America/Chicago)
Pages read this run: Blizzard blue tracker RSS https://us.forums.blizzard.com/en/wow/groups/blizzard-tracker/posts.rss; Forever hotfix thread (retitled "WoW: Forever Hotfixes - December 7, 2026") posts 17-20 via JSON https://us.forums.blizzard.com/en/wow/t/2403040/20.json; Class Tuning Incoming thread https://us.forums.blizzard.com/en/wow/t/class-tuning-incoming-%E2%80%93-december-4-7/2438971/1; Forever dev-notes thread RSS (newest post still Nov 4); Blizzard raids article https://worldofwarcraft.blizzard.com/en-us/news/24320506; Wowhead Forever news RSS https://www.wowhead.com/news/rss/forever; Wowhead tier-set article https://www.wowhead.com/news=384092/tier-set-bonuses-updated-for-wow-forevers-first-raid-tier; Wowhead shaman BiS pages (Elemental, Enhancement, Restoration), Enhancement leveling tips, and Elemental/Enhancement/Restoration overviews; Icy Veins shaman guide, gear, stat, rotation, talent, leveling and class-quests pages; Gethe/wow-ui-source forever.atom and version.txt. Raw copies in raw/r2026-12-08/.

- **HOTFIX Dec 7 (Shaman, Elemental), announced Dec 4:** Call of Thunder talent now also reduces the mana cost of Lightning Bolt and Chain Lightning by 50%. Lightning Mastery cooldown reduced to 2 minutes (was 3 minutes). Source: https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-7-2026/2403040/20 (same text in the Dec 4 tuning thread). Icy Veins Elemental guide (changelog Dec 5, "large buff hotfixes before raids release") calls these massive mana-economy buffs and a large cooldown reduction. Wowhead Elemental overview (modified Dec 5) tooltip: Call of Thunder "Increases your Critical Strike Chance by 5% and reduces the Mana cost of Lightning Bolt and Chain Lightning by 50%."
- **HOTFIX Dec 7 (Shaman, Enhancement):** Maelstrom Weapon now also increases Spell Hit chance by 1/3/5/7/9% and increases damage done by Lightning Bolt per stack of Maelstrom by 3/6/9/12/15%. Icy Veins Enhancement guide adds "per stack consumed" and says Lightning Bolt at 5 stacks is now "a high damage finisher"; Icy Veins talents page (Dec 7): solo build includes Maelstrom Weapon at all times, endgame build moves slightly away from 3/3 Elemental Weapons. Icy Veins stat priority (Dec 7): goal is exactly 8% Hit and no more, which caps both melee and spells; Critical Strike moved up; Strength and Intellect "neck-and-neck" (Strength better single-target, Intellect in AoE). Sources: https://www.icy-veins.com/wow-forever/enhancement-shaman-melee-dps-pve-stat-priority , https://www.icy-veins.com/wow-forever/enhancement-shaman-melee-dps-pve-spec-builds-talents
- **NEW CONFLICT - Enhancement Hit after Dec 7:** Icy Veins stat priority (Dec 7): with Maelstrom Weapon's Spell Hit, aim for exactly 8% Hit for both melee and spells. Wowhead Enhancement BiS (modified Dec 8): "we will be forced to achieve 8% melee hit from gear alone, due to changes in the talents"; Horde "will have just sit at 7% hit". Icy Veins Enhancement gear page: "Horde Players need 1% more Hit!" because the list is built for Dwarf (7%). Not picking; verify in game.
- **Restoration:** no Restoration Shaman entries in the Dec 3, Dec 4 or Dec 7 hotfix posts. Icy Veins Restoration guide/rotation/talents/stats pages last updated Dec 1 or earlier.
- **Dec 3 and Dec 4 hotfix posts:** no Shaman entries (Dec 4 = Hunter nerfs, Blackmaw Hold Purge).
- **Tier set (Wowhead, Dec 3):** Elemental 5-piece (The Spiritcaller's Storm) changed from "Reduces the cooldown of your Lava Burst spell by 1 sec." to "Reduces the cooldown of your Lightning Mastery spell by 30 sec." (Wowhead markup shows Lava Burst struck through, Lightning Mastery inserted). This resolves the earlier note that the Elemental 5-piece referenced removed Lava Burst. No Enhancement or Restoration Shaman set-bonus change listed. Source: https://www.wowhead.com/news=384092/tier-set-bonuses-updated-for-wow-forevers-first-raid-tier
- **Raids (Blizzard, Dec 3):** Barrow Deeps (10 players, 8 bosses), Hyjal Summit (20 players, 13 bosses) and Onyxia's Lair (40 players, Drakefire Amulet attunement required for each raider) unlock Dec 9 at 3:00 pm PST (5:00 pm CT). Weekly resets: NA/LatAm Tuesdays 7:00 am PST. Source: https://worldofwarcraft.blizzard.com/en-us/news/24320506
- **Pre-raid gear (newly captured; published Nov 22-23, not recorded in earlier rechecks):**
  - Icy Veins Enhancement gear (changelog Nov 22 pre-raid BiS; Dec 7 "heavier Intellect leaning and Hit cap goals"). Complete pre-raid: Face/Gauntlets/Girdle/Pauldrons/Chain/Bands of The Five Thunders (T0.5 questline), Nacreous Shell Necklace, Ironfeather Leggings (LW), Arcanoweave Cloak and Channeler's Ring and Totem of the Maelstrom (Pix Xizzix), Premier Knight-Champion's Scalemail Boots (PvP), Don Julio's Band (AV Exalted), Blackhand's Breadth (UBRS quests), Heart of Wyrmthalak, The Unstoppable Force (AV Exalted). Affordable list: Skyfury Helm (The Darkreaver Menace), Bloodmail Gauntlets/Legguards/Boots (Scholomance), Clutch of Andros, Soulstealer Mantle, Ogre Forged Hauberk, Blackstone Ring, Blackmist Armguards, The Blackrock Slicer. Source: https://www.icy-veins.com/wow-forever/enhancement-shaman-melee-dps-pve-gear-best-in-slot
  - Icy Veins Elemental gear (Nov 23): complete pre-raid leans on The Five Thunders T0.5 set (Coif, Gauntlets, Cord, Pauldrons, Slippers, Bindings), Ironfeather Leggings, Robes of Dark Summons, Mindfang (AB Exalted), Therazane's Touch (AV Exalted), Totem of the Storm (world drop, item 23199 - a different item from Totem of the Maelstrom 272432). Source: https://www.icy-veins.com/wow-forever/elemental-shaman-ranged-dps-pve-gear-best-in-slot
  - Icy Veins Restoration gear (Nov 23): complete pre-raid: Living Crown (LW), Hands of the Exalted Herald, Animated Chain Necklace, Sash of Mercy, Premier Linkmail Pauldrons/Walkers (PvP), Padre's Trousers, Hide of the Wild, Robes of the Exalted, Fordring's Seal, Band of Mending, Serenity Field, Loomguard Armbraces, Second Wind, Gift of the Elven Magi, Lei of the Lifegiver, Polished Driftwood Icon. Source: https://www.icy-veins.com/wow-forever/restoration-shaman-healer-pve-gear-best-in-slot
  - Wowhead BiS pages now have slot-by-slot pre-raid rankings too (Elemental modified Dec 5, Enhancement Dec 8, Restoration Nov 29); all three Icy Veins "Full Raid Best in Slot" lists are still empty.
- **Class quests (newly captured; Icy Veins changelog Nov 16 "Updated for Level 50 and 60 Quests"):** Orc & Troll Level 50 "Elemental Mastery" (quest 8410): any capital Shaman trainer -> Bath'rah in Alterac Mountains, hand in one Elemental Air/Earth/Water/Fire, Western Plaguelands spiders/bears, Sunken Temple feathers; rewards Azurite Fists (20369), Enamored Water Spirit (20503), Wildstaff (20556); Icy Veins says only worth it if running Sunken Temple. Level 60 "The Darkreaver Menace": starts from Material Assistance (7667) at the Orgrimmar Shaman trainer (Azerothian Diamond + Pristine Black Diamond), then Scholomance to summon Death Knight Darkreaver; reward Skyfury Helm (20134) or Skyfury Gauntlets (20133). The Darkreaver Menace quest ID is not linked on the page. The Dwarf Level 50 quest is titled "Mastering the Elements" (Alliance only). Source: https://www.icy-veins.com/wow-forever/shaman-class-quests
- **Leveling zones:** Icy Veins Enhancement leveling (Dec 7) Horde recommended quest zones differ from the Nov 14 archived copy in the last brackets: "... Western Plaguelands, Felwood, and Azshara" (was Blasted Lands), "Mount Hyjal, Burning Steppes, and Winterspring" (was Mount Hyjal and Winterspring), "Mount Hyjal, Eastern Plaguelands, and Silithus" (was ... Burning Steppes). Level-bracket labels are not in the fetched text. Elemental and Restoration leveling pages (Nov 20 / Nov 16) now include the 30-60 Horde zone groups too. Milestone: "Sunken Temple Class Quest becomes available - only complete if running the dungeon."
- **Build:** forever.atom newest commit 1.60.1 (71309) on 2026-12-05 01:01 UTC (Dec 4, 7:01 PM CT), up from 71139. version.txt on the forever branch reads 1.60.1.71309. Interface number: the TazusAddon_Forever.toc on TUF still says 16001; no Blizzard TOC interface line was checked.
- **Other:** Wowhead (Dec 8): NA Forever maintenance on Dec 8 extended to 9:00 AM PST. Not Shaman-specific.
- Unchanged/unresolved: Riptide numbers, Totemic Call cooldown, Stormstrike level conflicts not addressed by anything read this run.
- Tazus-addon repo found on TUF this run (/home/tim/Projects/tazus-addon/research). Its NOTES.md matched this file except it lacked the Nov 24 and Dec 1 recheck entries, so this updated NOTES.md (Nov 24, Dec 1 and Dec 8 entries) and sources.md were copied into research/ there. sources.md on TUF also has a v0.2 (Nov 25) section that the box copy lacks; it was kept.
