local _, ns = ...
local UI = ns.UI

local section = "lessons"
local SECTIONS = {
    { "lessons", "Lessons" }, { "specs", "Your specs", guide = "specs" }, { "spells", "Spells" }, { "talents", "Talents" }, { "mechanics", "How the class works" },
    { "totems", "Totems & imbues" }, { "roles", "In a group" }, { "pvp", "PvP" }, { "leveling", "Leveling" }, { "mistakes", "Common mistakes" },
}

local function flagText(e)
    if e and e.unconfirmed then
        return "\n" .. UI.FLAG_ICON .. " " .. UI.Hex(UI.C.warn) .. ((e.flag and e.flag ~= "") and e.flag or "Unconfirmed") .. "|r"
    end
    return ""
end

local function sources(L, e)
    for _, s in ipairs(e and e.sources or {}) do L:Source({ source_url = s }) end
end

local function article(L, e)
    L:Text((e.title and (UI.Hex(UI.Accent()) .. e.title .. "|r\n") or "") .. (e.body or "") .. flagText(e))
    sources(L, e)
    L:Space(4)
end

local render = {}

function render.lessons(L, c, content)
    local unlocked, upcoming = ns.Learn.Lessons(c.level, c.spec)
    local read = ns.db.char.learn.readLessons
    L:Buttons({ { label = "Mark all read", onClick = function()
        for _, l in ipairs(unlocked) do read[l.id] = true end
        UI.Refresh()
    end } }, 120)
    L:Label("Unlocked (" .. #unlocked .. ")")
    for _, l in ipairs(unlocked) do
        local new = not read[l.id]
        local row = L:Row({ icon = "Interface\\Icons\\INV_Misc_Book_07", title = (new and (UI.Hex(UI.C.good) .. "NEW|r  ") or "") .. l.title,
            sub = (l.body or "") .. flagText(l), right = "lvl " .. l.level .. (l.spec ~= "any" and (" · " .. l.spec) or ""),
            onClick = function() read[l.id] = true UI.Refresh() end })
        row.tint = nil
    end
    if #upcoming > 0 then
        L:Label("Coming up")
        for _, l in ipairs(upcoming) do
            L:Row({ icon = "Interface\\Icons\\INV_Misc_Lock_01", title = UI.Hex(UI.C.dim) .. l.title .. "|r", right = "unlocks at " .. l.level })
        end
    end
end

function render.spells(L, c, content)
    L:Text(UI.Hex(UI.C.dim) .. "Every Shaman spell: what it does, when to use it, which rank, and how your spec uses it. Hover for the in-game tooltip.|r", { size = 11 })
    local list = {}
    for _, s in ipairs(ns.Data.Spells) do
        if not (s.faction and c.faction and s.faction ~= c.faction) then
            table.insert(list, { name = s.name, display = s.display, id = s.wowhead_base_spell_id, spell = s })
        end
    end
    for _, it in ipairs(list) do
        local e = content.spells and (content.spells[it.name] or content.spells[it.display])
        local rank = it.spell and ns.Training.RankAt(it.spell, c.level) or nil
        local right = rank > 0 and ("rank %d/%d"):format(rank, #it.spell.rank_learn_levels) or (it.spell.rank_learn_levels[1] and ("at level " .. it.spell.rank_learn_levels[1]) or "level not in research")
        if it.spell.talent then right = it.spell.talent_tree and (it.spell.talent_tree .. " talent") or "talent" end
        local sub = ""
        if e then
            sub = (e.what or "")
            if e.when and e.when ~= "" then sub = sub .. "\n|cffd0d0d0When:|r " .. e.when end
            if e.rank_tip and e.rank_tip ~= "" then sub = sub .. "\n|cffd0d0d0Rank:|r " .. e.rank_tip end
            local ps = e.per_spec and c.spec and e.per_spec[c.spec]
            if ps and ps ~= "" then sub = sub .. "\n" .. UI.Hex(UI.Accent()) .. (c.spec or "") .. ":|r " .. ps end
            sub = sub .. flagText(e)
        else
            sub = UI.FLAG_ICON .. " No teaching text yet."
        end
        if it.spell and it.spell.notes then sub = sub .. "\n|cff9a9a9aResearch: " .. it.spell.notes .. "|r" end
        local key = c.spec and it.spell and ns.Training.IsKey(it.spell, c.spec)
        L:Spell(it.id, (key and (UI.Hex(UI.Accent()) .. "Key|r ") or "") .. it.display, sub, right)
    end
end

function render.talents(L, c, content)
    local tree = c.spec -- learn.json talent trees use the spec names
    local entries = {}
    for name, e in pairs(content.talents or {}) do table.insert(entries, { name = name, e = e }) end
    table.sort(entries, function(a, b)
        local at, bt = a.e.tree == tree and 0 or 1, b.e.tree == tree and 0 or 1
        if at ~= bt then return at < bt end
        if a.e.tree ~= b.e.tree then return (a.e.tree or "") < (b.e.tree or "") end
        return a.name < b.name
    end)
    L:Text(UI.Hex(UI.C.dim) .. "Talents in your spec's tree first. Milestones: " .. (ns.Data.Milestones.talent_milestones or "") .. "|r", { size = 11 })
    local lastTree
    for _, it in ipairs(entries) do
        if it.e.tree ~= lastTree then
            L:Label((it.e.tree or "Other") .. " tree")
            lastTree = it.e.tree
        end
        local id = ns.Rotation.SpellId(it.name)
        L:Spell(id, it.name, (it.e.what or "") .. ((it.e.why and it.e.why ~= "") and ("\n|cffd0d0d0Why:|r " .. it.e.why) or "") .. flagText(it.e))
    end
end

local function articles(key)
    return function(L, c, content)
        for _, e in ipairs(content[key] or {}) do
            if ns.Learn.SpecOk(e.spec, c.spec) and ns.Learn.ForPlayer(e, c.race, c.faction) then article(L, e) end
        end
    end
end
render.mechanics = articles("mechanics")
render.roles = articles("roles")
render.mistakes = articles("mistakes")

local function srcList(L, list)
    for _, u in ipairs(list or {}) do L:Source({ source_url = u }) end
end

-- "Your specs": one short card per spec, yours first (Settings > General can turn it off).
function render.specs(L, c, content)
    local g = content.spec_guides
    if not g then L:Text(UI.Hex(UI.C.dim) .. "The spec guide is missing from the teaching content.|r") return end
    if g.intro then L:Text(g.intro, { size = 12 }) srcList(L, g.intro_sources) end
    local order = {}
    if c.spec then table.insert(order, c.spec) end
    for _, spec in ipairs(ns.SPEC_ORDER) do if spec ~= c.spec then table.insert(order, spec) end end
    for _, spec in ipairs(order) do
        local e = g[spec]
        if e then
            L:Label(spec)
            L:Text((spec == c.spec and (UI.Hex(UI.C.good) .. "Your spec.|r ") or "") .. UI.Hex(UI.Accent()) .. "Role:|r " .. (e.role or "") .. "\n" .. UI.Hex(UI.Accent()) .. "Shines in:|r " .. (e.shines or ""), { size = 12 })
            L:Text(table.concat(e.how or {}, " "), { size = 12 })
            local w = {}
            for _, x in ipairs(e.weapons or {}) do table.insert(w, UI.Hex(UI.C.dim) .. (x.when or "") .. ":|r " .. (x.text or "")) end
            if #w > 0 then L:Text(UI.Hex(UI.Accent()) .. "Weapons|r\n" .. table.concat(w, "\n"), { size = 12 }) end
            if e.keys then L:Text(UI.Hex(UI.Accent()) .. "Key buttons:|r " .. table.concat(e.keys, " · "), { size = 12 }) end
            if e.flag then L:Text(UI.FLAG_ICON .. " " .. UI.Hex(UI.C.warn) .. e.flag .. "|r", { size = 11 }) end
            srcList(L, e.sources)
            L:Space(4)
        end
    end
    L:Text(UI.Hex(UI.C.dim) .. "Pick or change your spec in Settings > General. Talent builds are under Talents.|r", { size = 11 })
end

-- "Totems made simple" on top of the Totems & imbues articles.
local function totemGuide(L, c, content)
    local g = content.totem_guide
    if not g then return end
    L:Label("Totems made simple")
    L:Text(table.concat(g.intro or {}, " "), { size = 12 })
    srcList(L, g.intro_sources)
    L:Text(UI.Hex(UI.C.good) .. "*|r = the ones worth using most. " .. UI.Hex(UI.C.dim) .. "Grey = not learned yet.|r", { size = 11 })
    for _, el in ipairs(ns.Learn.TotemGuide()) do
        L:Label(el.element .. " totems")
        if el.blurb then L:Text(UI.Hex(UI.C.dim) .. el.blurb .. "|r", { size = 11 }) end
        for _, t in ipairs(el.totems) do
            local known = ns.Progress.Knows(t.name)
            local title = (t.best and (UI.Hex(UI.C.good) .. "* |r") or "") .. (known and t.name or (UI.Hex(UI.C.dim) .. t.name .. "|r"))
            local sub = (t.what or "") .. "\n" .. UI.Hex(UI.Accent()) .. "Drop it:|r " .. (t.when or "")
            if t.flag then sub = sub .. "\n" .. UI.FLAG_ICON .. " " .. UI.Hex(UI.C.warn) .. t.flag .. "|r" end
            L:Spell(ns.Rotation.SpellId(t.name), title, sub, known and (UI.Hex(UI.C.good) .. "known|r") or ("level " .. tostring(t.level or "?")))
        end
    end
    srcList(L, g.when_sources)
    L:Label("Totem class quests")
    L:Text(g.quests_text or "", { size = 12 })
    for _, q in ipairs(ns.Progress.ClassQuests(c.race, c.faction)) do
        if (q.name or ""):find("^Call of") then
            local done = ns.Progress.ClassQuestDone(q)
            L:Text((done and (UI.Hex(UI.C.good) .. "Done|r  ") or (UI.Hex(UI.C.dim) .. "Level " .. tostring(q.level or "?") .. "|r  ")) .. q.name
                .. (q.reward and (UI.Hex(UI.C.dim) .. "  · " .. q.reward .. "|r") or ""), { size = 12, indent = 10 })
            L:Source(q)
        end
    end
    L:Buttons({ { label = "Open Class quests", onClick = function() UI.Open("leveling", "Class quests") end } }, 140)
    L:Label("Tools to manage them")
    for _, t in ipairs(g.tools or {}) do L:Text(t, { size = 12 }) end
    srcList(L, g.tools_sources)
    if g.addons and #g.addons > 0 then
        L:Text(UI.Hex(UI.C.dim) .. (g.addons_intro or "") .. "|r", { size = 12 })
        for _, a in ipairs(g.addons) do L:Text(UI.Hex(UI.Accent()) .. a.name .. ":|r " .. (a.what or ""), { size = 12, indent = 10 }) end
        if g.addons_note then L:Text(UI.Hex(UI.C.dim) .. g.addons_note .. "|r", { size = 11 }) end
        srcList(L, g.addons_sources)
    end
    L:Label("More about totems and imbues")
end

-- Totems, weapon imbues, shields and Maelstrom Weapon in Forever.
local totemArticles = articles("totems")
function render.totems(L, c, content)
    if ns.Learn.GuideOn("totems") then totemGuide(L, c, content) end
    totemArticles(L, c, content)
end

-- World PvP: the totem picks and tips (research "pvp"), plus the PvP mode switch.
function render.pvp(L, c, content)
    L:Check("PvP mode for profile " .. ns.DB.ActiveId(), ns.DB.PvP(), function(v) ns.PvP.Set(v) UI.Refresh() end,
        "World PvP rotation, your PvP totem set and these tips. /tazu pvp toggles it.")
    local data = ns.PvP.Data()
    if data.summary then L:Text(data.summary, { size = 12 }) L:Source(data) end
    L:Label("Totems that win fights")
    local any = false
    for _, t in ipairs(data.totem_picks or {}) do
        any = true
        local lvl = ns.Rotation.SpellRecord(t.name)
        local first = lvl and lvl.rank_learn_levels and lvl.rank_learn_levels[1]
        L:Spell(ns.Rotation.SpellId(t.name), t.name, (t.pvp_use or "") .. (t.what and ("\n" .. UI.Hex(UI.C.dim) .. t.what .. "|r") or "") .. flagText(t),
            ns.Progress.Knows(t.name) and (UI.Hex(UI.C.good) .. "known|r") or (first and ("at level " .. first) or nil))
        L:Source(t)
    end
    if not any then L:Text(UI.Hex(UI.C.dim) .. "No PvP totem picks in the research yet.|r", { size = 12 }) end
    L:Label("World PvP tips")
    local tips = ns.PvP.Tips(c.race, c.faction)
    for _, t in ipairs(tips) do
        L:Text(UI.Hex(UI.Accent()) .. (t.title or "") .. "|r\n" .. (t.body or "") .. flagText(t), { size = 12 })
        L:Source(t)
        L:Space(4)
    end
    if #tips == 0 then L:Text(UI.Hex(UI.C.dim) .. "No PvP tips in the research yet.|r", { size = 12 }) end
    L:Text("The World PvP priority list is under Rotation > World PvP.", { color = UI.C.dim, size = 11 })
end

function render.leveling(L, c, content)
    for _, spec in ipairs(ns.SPEC_ORDER) do
        local list = content.leveling and content.leveling[spec]
        if list and (spec == c.spec or not c.spec) then
            L:Label("Leveling as " .. spec)
            for _, e in ipairs(list) do
                if ns.Learn.ForPlayer(e, c.race, c.faction) then article(L, e) end
            end
        end
    end
    L:Label("Other specs")
    for _, spec in ipairs(ns.SPEC_ORDER) do
        if spec ~= c.spec and content.leveling and content.leveling[spec] then
            L:Text(UI.Hex(UI.C.dim) .. spec .. ": " .. #content.leveling[spec] .. " tips (switch spec to read them in full).|r", { size = 11 })
        end
    end
    L:Text("Class quests are under Leveling > Class quests.", { color = UI.C.dim, size = 11 })
end

UI.RegisterPanel({
    key = "learn", label = "Learn the Shaman",
    setSub = function(sub)
        for _, s in ipairs(SECTIONS) do if s[2] == sub or s[1] == (sub or ""):lower() then section = s[1] end end
    end,
    badge = function()
        if not ns.DB.HasChosenSpec() then return 0 end
        return ns.Learn.UnreadLessonCount(UnitLevel("player"), ns.DB.ActiveSpec())
    end,
    render = function(L, c)
        L:Title("Learn the Shaman", "Everything about the class, unlocked as you level")
        local content = ns.Learn.Content()
        if not content then
            L:Flag("Teaching content missing: run tools/build_data.py with content/learn.json present.")
            return
        end
        local items = {}
        local current = false
        for _, s in ipairs(SECTIONS) do
            if not s.guide or ns.Learn.GuideOn(s.guide) then
                if s[1] == section then current = true end
                table.insert(items, { label = s[2], active = section == s[1], onClick = function() section = s[1] UI.Refresh() end })
            end
        end
        if not current then section = "lessons" items[1].active = true end -- a guide turned off while open
        L:Tabs(items)
        L:Note("Teaching content checked " .. (content.checked or "?") .. ". Entries marked with ! are facts the research couldn't confirm.")
        render[section](L, c, content)
    end,
})
