-- "Learn the Shaman": lesson unlocks and first-time spell hints.
-- All text lives in content/learn.json -> Data/Learn.lua (generated).
local _, ns = ...

local Learn = {}
ns.Learn = Learn

function Learn.Content()
    return ns.Data.Learn
end

local function specOk(entrySpec, spec)
    return entrySpec == nil or entrySpec == "any" or entrySpec == spec
end
Learn.SpecOk = specOk

-- Race/faction-specific entries (the Troll path, the Dwarf path, racials...)
-- carry "races" ("Orc/Troll", "Dwarf") and/or "faction"; others are for everyone.
-- race/faction default to the player's.
function Learn.ForPlayer(e, race, faction)
    if not e then return false end
    race = race or ns.Progress.PlayerRace()
    if faction == nil and UnitFactionGroup then faction = UnitFactionGroup("player") end
    if e.faction and faction and e.faction ~= faction then return false end
    if e.races and race and not ns.Progress.RaceMatches(e.races, race) then return false end
    return true
end

-- Lessons for a spec split into unlocked / upcoming by level.
function Learn.Lessons(level, spec)
    local c = Learn.Content()
    local unlocked, upcoming = {}, {}
    for _, l in ipairs(c and c.lessons or {}) do
        if specOk(l.spec, spec) and Learn.ForPlayer(l) then
            table.insert(l.level <= level and unlocked or upcoming, l)
        end
    end
    table.sort(unlocked, function(a, b) return a.level > b.level end)
    table.sort(upcoming, function(a, b) return a.level < b.level end)
    return unlocked, upcoming
end

function Learn.NewLessonsAt(level, spec)
    local out = {}
    local c = Learn.Content()
    for _, l in ipairs(c and c.lessons or {}) do
        if l.level == level and specOk(l.spec, spec) and Learn.ForPlayer(l) then table.insert(out, l) end
    end
    return out
end

function Learn.UnreadLessonCount(level, spec)
    local unlocked = Learn.Lessons(level, spec)
    local n = 0
    for _, l in ipairs(unlocked) do
        if not ns.db.char.learn.readLessons[l.id] then n = n + 1 end
    end
    return n
end

-- Spells with a first-learn hint. Detection goes by name through
-- Progress.Knows (many ranked Shaman spells have no confirmed rank-1 id).
local function hintIds()
    local out = {}
    local c = Learn.Content()
    for name, hint in pairs(c and c.first_learn_hints or {}) do
        out[name] = { hint = hint }
    end
    return out
end

-- On login with an empty seen-list, record what's already known silently.
function Learn.ScanSpells(silent)
    local learn = ns.db.char.learn
    local fresh = next(learn.seenSpells) == nil
    for name, e in pairs(hintIds()) do
        if not learn.seenSpells[name] and ns.Progress.Knows(name) then
            learn.seenSpells[name] = true
            if not silent and not fresh and learn.hints then
                ns.Print("|cff3fdc5aNew spell: " .. name .. "|r - " .. e.hint)
                ns.Fire("TOAST", "New spell: " .. name, e.hint, ns.Rotation.Icon(name))
            end
        end
    end
end

-- Find the teaching entry for a spell or talent name.
function Learn.Entry(name)
    local c = Learn.Content()
    if not c then return nil end
    return (c.spells and c.spells[name]) or (c.talents and c.talents[name])
end

-- Guides switches (Settings > General). Off = the guide isn't shown at all.
function Learn.GuideOn(which)
    local g = ns.db and ns.db.char.guides
    return g and g[which] and true or false
end

-- "Totems made simple": totems grouped by element, in learn-level order, with
-- the hand-written "when to drop it" line and the "most useful" flag.
-- Returns { { element, blurb, totems = { { name, level, what, when, best, flag } } } }.
function Learn.TotemGuide()
    local c = Learn.Content()
    local guide = c and c.totem_guide
    if not guide then return {} end
    local out, byElement = {}, {}
    for _, e in ipairs(ns.Shaman.ELEMENTS) do
        local g = { element = e, blurb = guide.elements and guide.elements[e], totems = {} }
        byElement[e] = g
        table.insert(out, g)
    end
    for _, t in ipairs(ns.Data.Totems or {}) do
        local g = byElement[t.element]
        local w = guide.when and guide.when[t.name]
        if g and w then
            table.insert(g.totems, { name = t.name, level = t.level, what = t.what, when = w.when, best = w.best == true, flag = w.flag })
        end
    end
    for _, g in ipairs(out) do table.sort(g.totems, function(a, b) return (a.level or 0) < (b.level or 0) end) end
    return out
end
