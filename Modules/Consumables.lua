-- Consumables: the bag scanner behind the consumables bar (UI/ConsumablesBar.lua).
--
-- Every bag item gets a kind (or none):
--   health · mana · healthstone · food · buffFood · water · bandage · elixir · oil
-- Known classic-era item IDs are matched first. Anything else is read from its
-- tooltip ("Use: Restores ... health over", "Well Fed", the name), so new
-- Forever items still show up. Raw meat and fish, crafting materials and the
-- Hearthstone never get a kind.
--
-- Nothing here uses an item. The bar's buttons are secure buttons and every
-- use is your own click or key press.
--
-- Off means off: when the bar is turned off in Settings, nothing scans.
local _, ns = ...

local Cons = {}
ns.Consumables = Cons

Cons.KINDS = { "health", "mana", "healthstone", "food", "buffFood", "water", "bandage", "elixir", "oil" }
Cons.LABELS = {
    health = "Healing Potion", mana = "Mana Potion", healthstone = "Healthstone", food = "Food", buffFood = "Buff Food",
    water = "Drink", bandage = "Bandage", elixir = "Elixir", oil = "Weapon Oil or Stone",
}
Cons.ICONS = {
    health = "Interface\\Icons\\INV_Potion_51", mana = "Interface\\Icons\\INV_Potion_76",
    healthstone = "Interface\\Icons\\INV_Stone_04", food = "Interface\\Icons\\INV_Misc_Food_15",
    buffFood = "Interface\\Icons\\INV_Misc_Food_65", water = "Interface\\Icons\\INV_Drink_07",
    bandage = "Interface\\Icons\\INV_Misc_Bandage_15", elixir = "Interface\\Icons\\INV_Potion_45",
    oil = "Interface\\Icons\\INV_Stone_02", ankh = "Interface\\Icons\\INV_Jewelry_Talisman_06",
}

Cons.HEARTHSTONE = 6948
Cons.ANKH = 17030 -- Reincarnation's reagent (Data/Shaman.lua Reagents; Icy Veins)

-- Known items: id -> tier (higher = stronger) per kind (classic-era IDs).
Cons.KNOWN = {
    health = { [118] = 1, [858] = 2, [4596] = 2, [929] = 3, [1710] = 4, [3928] = 5, [18839] = 5, [13446] = 6 },
    mana = { [2455] = 1, [3385] = 2, [3827] = 3, [6149] = 4, [13443] = 5, [18841] = 5, [13444] = 6 },
    healthstone = { [5512] = 1, [19004] = 1, [19005] = 1, [5511] = 2, [19006] = 2, [19007] = 2, [5509] = 3, [19008] = 3,
        [19009] = 3, [5510] = 4, [19010] = 4, [19011] = 4, [9421] = 5, [19012] = 5, [19013] = 5 },
    bandage = { [1251] = 1, [2581] = 2, [3530] = 3, [3531] = 4, [6450] = 5, [6451] = 6, [8544] = 7, [8545] = 8, [14529] = 9, [14530] = 10 },
    -- Drinks (Wowhead Classic and Forever item pages). All the same tier: the
    -- best one is picked by required level, item level and the amount restored.
    water = { [159] = 1, [1179] = 1, [1205] = 1, [1708] = 1, [1645] = 1, [8766] = 1, [19300] = 1,
        [5350] = 1, [2288] = 1, [2136] = 1, [3772] = 1, [8077] = 1, [8078] = 1, [8079] = 1 },
}

-- Weapon items. kind: "spell" oils (spell power or mana regen), "sharp" stones
-- for axes and other blades, "blunt" stones for maces and staves.
Cons.WEAPON_ITEMS = {
    [20744] = { kind = "spell", tier = 1 }, [20746] = { kind = "spell", tier = 3 }, [20750] = { kind = "spell", tier = 5 },
    [20749] = { kind = "spell", tier = 7 }, [20745] = { kind = "spell", tier = 0 }, [20747] = { kind = "spell", tier = 2 },
    [20748] = { kind = "spell", tier = 6 },
    [2862] = { kind = "sharp", tier = 1 }, [2863] = { kind = "sharp", tier = 2 }, [2871] = { kind = "sharp", tier = 3 },
    [7964] = { kind = "sharp", tier = 4 }, [12404] = { kind = "sharp", tier = 5 }, [18262] = { kind = "sharp", tier = 6 },
    [3239] = { kind = "blunt", tier = 1 }, [3240] = { kind = "blunt", tier = 2 }, [3241] = { kind = "blunt", tier = 3 },
    [7965] = { kind = "blunt", tier = 4 }, [12643] = { kind = "blunt", tier = 5 },
}
-- Weapon subclasses (item class 2): axes are sharp, maces and staves blunt.
Cons.SHARP = { [0] = true, [1] = true, [13] = true, [15] = true }
Cons.BLUNT = { [4] = true, [5] = true, [10] = true }

-- ---------------------------------------------------------------------------
-- Pure helpers (tested headless)

local function clean(line)
    return tostring(line or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower()
end
local function num(s) return tonumber((tostring(s or ""):gsub(",", ""))) end

-- Kind for one item. info = { id, name, lines, classID }. Returns a kind or nil.
function Cons.Classify(info)
    local id, name = info.id, info.name or (info.lines and info.lines[1]) or ""
    if id == Cons.HEARTHSTONE or name:find("Hearthstone", 1, true) then return nil end
    for kind, list in pairs(Cons.KNOWN) do
        if id and list[id] then return kind end
    end
    if id and Cons.WEAPON_ITEMS[id] then return "oil" end
    if name:find("^Raw ") then return nil end
    if info.classID ~= nil and info.classID ~= 0 then return nil end -- consumables only
    local conjured, wellFed, water, food, heal, mana, bandage, applied = false, false, false, false, false, false, false, false
    for _, line in ipairs(info.lines or {}) do
        local t = clean(line)
        if t == "conjured item" then conjured = true end
        if t:find("well fed", 1, true) then wellFed = true end
        if t:find("^use: restores [%d%.,]+%%? mana over") or t:find("^use: restores [%d%.,]+%%? health and [%d%.,]+%%? mana over")
            or t:find("while drinking", 1, true) then water = true end
        if t:find("^use: restores [%d%.,]+ health over") then food = true end
        if t:find("^use: restores [%d%.,]+ to [%d%.,]+ health") then heal = true end
        if t:find("^use: restores [%d%.,]+ to [%d%.,]+ mana") then mana = true end
        if t:find("^use: heals [%d%.,]+ damage over") then bandage = true end
        if t:find("applied to a [%a%s]*weapon") or t:find("^use: when applied to") then applied = true end
    end
    if wellFed then return "buffFood" end
    if water then return "water" end
    if food then return "food" end
    if heal then return (conjured or name:find("Healthstone", 1, true)) and "healthstone" or "health" end
    if mana then return (not conjured) and "mana" or nil end
    if bandage then return "bandage" end
    if name:find("Elixir", 1, true) or name:find("Flask", 1, true) then return "elixir" end
    if applied or name:find("Oil$") or name:find("Sharpening Stone", 1, true) or name:find("Weightstone", 1, true) then return "oil" end
    return nil
end

-- Biggest number in the "Use:" line (what it restores), for comparing unknown items.
function Cons.Amount(lines)
    local best
    for _, line in ipairs(lines or {}) do
        local t = clean(line)
        if t:find("^use:") then
            for n in t:gmatch("([%d,]+)") do
                local v = num(n)
                if v and (not best or v > best) then best = v end
            end
        end
    end
    return best
end

-- Well Fed effects in a buff food tooltip: { stats = { key = value }, xp = percent }.
Cons.STAT_WORDS = {
    { key = "spell", words = { "damage and healing done by magical spells", "spell damage", "spell power" } },
    { key = "healing", words = { "healing" } },
    { key = "mp5", words = { "mana every 5 seconds", "mana per 5", "mana every five seconds" } },
    { key = "ap", words = { "attack power" } },
    { key = "crit", words = { "critical strike" } },
    { key = "Stamina", words = { "stamina" } }, { key = "Spirit", words = { "spirit" } },
    { key = "Intellect", words = { "intellect" } }, { key = "Agility", words = { "agility" } },
    { key = "Strength", words = { "strength" } },
}
function Cons.ParseWellFed(lines)
    local stats, xp = {}, nil
    for _, line in ipairs(lines or {}) do
        local t = clean(line)
        local x = t:match("(%d+)%%[^%d]-experience") or t:match("experience[^%d]-(%d+)%%")
        if x then xp = math.max(xp or 0, num(x)) end
        if t:find("well fed", 1, true) or t:find("^use:") then
            local n, a, b = t:match("(%d+) (%a+) and (%a+)") -- "6 stamina and spirit"
            for _, sw in ipairs(Cons.STAT_WORDS) do
                for _, word in ipairs(sw.words) do
                    local v = t:match("(%d+) " .. word) or t:match(word .. "[%a%s]-by up to (%d+)") or t:match(word .. "[%a%s]-by (%d+)")
                    if not v and n and (a == word or b == word) then v = n end
                    if v then stats[sw.key] = math.max(stats[sw.key] or 0, num(v)) end
                end
            end
        end
    end
    return { stats = stats, xp = xp }
end

-- Buff food stat order per spec (earlier = more wanted). Follows each spec's
-- stat priority in Data/Gear.lua (Icy Veins), in broad strokes.
function Cons.StatOrder(spec)
    if spec == "Enhancement" then return { "Strength", "Intellect", "ap", "crit", "Agility", "Stamina", "Spirit" } end
    if spec == "Restoration" then return { "healing", "mp5", "Intellect", "Spirit", "spell", "Stamina" } end
    return { "spell", "Intellect", "crit", "mp5", "Spirit", "Stamina" }
end

function Cons.FoodScore(effect, order)
    local score, n = 0, #order
    for i, key in ipairs(order) do
        local v = effect.stats[key]
        if v then score = score + v * (n - i + 1) ^ 2 end
    end
    return score
end

-- Is a a better pick than b within one kind? (strength, then stacks)
function Cons.Better(a, b, smallFirst)
    if a.tier and b.tier and a.tier ~= b.tier then return a.tier > b.tier end
    if (a.minLevel or 0) ~= (b.minLevel or 0) then return (a.minLevel or 0) > (b.minLevel or 0) end
    if (a.itemLevel or 0) ~= (b.itemLevel or 0) then return (a.itemLevel or 0) > (b.itemLevel or 0) end
    if (a.amount or 0) ~= (b.amount or 0) then return (a.amount or 0) > (b.amount or 0) end
    if (a.count or 0) ~= (b.count or 0) then
        if smallFirst then return (a.count or 0) < (b.count or 0) end
        return (a.count or 0) > (b.count or 0)
    end
    return (a.bag * 100 + a.slot) < (b.bag * 100 + b.slot)
end

-- Best entry you can use at this level (nil level = ignore levels).
function Cons.BestOf(list, level, smallFirst)
    local best
    for _, e in ipairs(list or {}) do
        if (not level or not e.minLevel or e.minLevel <= level) and (not best or Cons.Better(e, best, smallFirst)) then best = e end
    end
    return best
end

-- Buff food: while leveling, the biggest experience bonus first (Wowhead: even
-- the weakest buff food gives 5% more experience); then your spec's stats.
function Cons.BestFood(list, opts)
    local xpBest, statBest, sBest
    for _, e in ipairs(list or {}) do
        if not opts.level or not e.minLevel or e.minLevel <= opts.level then
            local eff = e.effect or { stats = {} }
            if opts.leveling and eff.xp and (not xpBest or eff.xp > xpBest.effect.xp) then xpBest = e end
            local s = Cons.FoodScore(eff, opts.order)
            if s > 0 and (not statBest or s > sBest or (s == sBest and Cons.Better(e, statBest, opts.smallFirst))) then statBest, sBest = e, s end
        end
    end
    return xpBest or statBest or Cons.BestOf(list, opts.level, opts.smallFirst)
end

-- Weapon oil or stone for your main hand. weapon = { subclass } or nil (no weapon).
-- Enhancement wants stones (melee); Elemental and Restoration want spell oils.
function Cons.BestWeaponItem(items, weapon, opts)
    opts = opts or {}
    if not weapon then return nil end
    local best
    for _, e in ipairs(items or {}) do
        local w = e.weapon
        local fits = w and (w.kind == "spell" or (w.kind == "sharp" and Cons.SHARP[weapon.subclass]) or (w.kind == "blunt" and Cons.BLUNT[weapon.subclass]))
        if fits and (not opts.level or not e.minLevel or e.minLevel <= opts.level) then
            local preferStones = opts.spec == "Enhancement"
            local bonus = ((w.kind == "spell") ~= preferStones) and 100 or 0
            local rank = bonus + (w.tier or 0)
            if not best or rank > best.rank then best = { entry = e, rank = rank } end
        end
    end
    return best and best.entry
end

-- ---------------------------------------------------------------------------
-- Client: bag scan (queued; one pass per burst of bag events)

local function safe(fn, ...)
    local ok, a, b, c, d, e, f, g = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g end
    return nil
end

local cache = {} -- itemID -> info (cat = false: not a consumable)
local scan = { items = {}, byKind = {}, at = 0 }

Cons.unsure = {} -- itemID -> what we saw, for /tazu consumables debug

function Cons.ClearCache() cache = {} end

function Cons.Enabled()
    return ns.db and ns.db.char.consumables and ns.db.char.consumables.enabled and true or false
end

local function itemInfo(itemID, link)
    local c = cache[itemID]
    if c then return c end
    local known
    for _, list in pairs(Cons.KNOWN) do if list[itemID] then known = true end end
    local lines = ns.Stats.LinesForLink(link)
    if not lines or #lines < 1 then -- tooltip not cached yet: next scan (known items need no tooltip)
        if not known and not Cons.WEAPON_ITEMS[itemID] then return nil end
        lines = {}
    end
    local getInfo = (C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo")
    local name, itemLevel, minLevel
    if getInfo then
        local n, _, _, il, ml = safe(getInfo, link)
        name, itemLevel, minLevel = n, il, ml
    end
    local classID
    if C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, _, cid = safe(C_Item.GetItemInfoInstant, link)
        classID = cid
    end
    if type(name) ~= "string" or name == "Item" then name = lines[1] end
    local kind = Cons.Classify({ id = itemID, name = name, lines = lines, classID = classID })
    c = { kind = kind or false, name = name, itemLevel = type(itemLevel) == "number" and itemLevel or nil,
        minLevel = type(minLevel) == "number" and minLevel or nil, amount = Cons.Amount(lines) }
    for _, list in pairs(Cons.KNOWN) do if list[itemID] then c.tier = list[itemID] end end
    -- A consumable we could not place may just not be loaded yet (no name, or
    -- its "Use:" line still missing): try again on the next scan, don't cache it.
    if not kind and (classID == nil or classID == 0) then
        Cons.unsure[itemID] = { name = name, lines = lines, classID = classID }
        return c
    end
    Cons.unsure[itemID] = nil
    if kind == "buffFood" then c.effect = Cons.ParseWellFed(lines) end
    local w = Cons.WEAPON_ITEMS[itemID]
    if w then c.weapon, c.tier = w, w.tier
    elseif kind == "oil" then
        local lname = tostring(name):lower()
        c.weapon = { kind = (lname:find("weightstone") and "blunt") or (lname:find("sharpening") and "sharp") or "spell", tier = 0 }
    end
    cache[itemID] = c
    return c
end

-- Scan the bags now. Returns { items, byKind, at }. Does nothing while the bar is off.
local retries = 0
function Cons.Scan()
    if not Cons.Enabled() then return scan end
    local items, byKind = {}, {}
    for _, k in ipairs(Cons.KINDS) do byKind[k] = {} end
    Cons.unsure = {}
    if C_Container then
        for bag = 0, (NUM_BAG_SLOTS or 4) do
            local n = safe(C_Container.GetContainerNumSlots, bag) or 0
            for slot = 1, n do
                local info = safe(C_Container.GetContainerItemInfo, bag, slot)
                if info and info.hyperlink and info.itemID then
                    local c = itemInfo(info.itemID, info.hyperlink)
                    if c and c.kind then
                        local e = { bag = bag, slot = slot, itemID = info.itemID, link = info.hyperlink, count = info.stackCount or 1,
                            kind = c.kind, name = c.name, minLevel = c.minLevel, itemLevel = c.itemLevel, tier = c.tier,
                            amount = c.amount, effect = c.effect, weapon = c.weapon }
                        table.insert(items, e)
                        table.insert(byKind[e.kind], e)
                    end
                end
            end
        end
    end
    scan = { items = items, byKind = byKind, at = GetTime() }
    ns.Fire("CONSUMABLES_SCANNED")
    -- Items still loading: look again shortly, a few times at most.
    if next(Cons.unsure) and retries < 5 then
        retries = retries + 1
        C_Timer.After(3, function() Cons.QueueScan() end)
    elseif not next(Cons.unsure) then
        retries = 0
    end
    return scan
end

function Cons.Last() return scan end

-- Lines for /tazu consumables debug: what each kind found, and the
-- consumables it could not place (with their "Use:" line, if any).
function Cons.DebugLines()
    local out = {}
    if not Cons.Enabled() then return { "The consumables bar is off." } end
    Cons.Scan()
    for _, k in ipairs(Cons.KINDS) do
        local names = {}
        for _, e in ipairs(scan.byKind[k] or {}) do
            table.insert(names, tostring(e.name or e.itemID) .. " x" .. tostring(e.count or 1)
                .. (e.minLevel and e.minLevel > 1 and (" (level " .. e.minLevel .. ")") or ""))
        end
        table.insert(out, Cons.LABELS[k] .. ": " .. (#names > 0 and table.concat(names, ", ") or "none"))
    end
    for id, u in pairs(Cons.unsure) do
        local use = "no Use: line yet"
        for _, line in ipairs(u.lines or {}) do
            if clean(line):find("^use:") then use = line end
        end
        table.insert(out, "Not placed: " .. tostring(u.name or id) .. " (item " .. id .. "): " .. use)
    end
    return out
end

local pending
function Cons.QueueScan()
    if pending or not Cons.Enabled() then return end
    pending = true
    C_Timer.After(0.4, function()
        pending = false
        pcall(Cons.Scan)
    end)
end

-- Total count of one kind.
function Cons.Count(kind)
    local n = 0
    for _, e in ipairs(scan.byKind[kind] or {}) do n = n + (e.count or 0) end
    return n
end

-- How many of one item (all stacks).
function Cons.ItemCount(itemID)
    local n = 0
    for _, e in ipairs(scan.items or {}) do if e.itemID == itemID then n = n + (e.count or 0) end end
    return n
end

-- Ankhs in your bags (GetItemCount; nil = can't tell).
function Cons.Ankhs()
    local fn = (C_Item and C_Item.GetItemCount) or rawget(_G, "GetItemCount")
    if not fn then return nil end
    local n = safe(fn, Cons.ANKH)
    if type(n) ~= "number" or (ns.Auras.IsSecret and ns.Auras.IsSecret(n)) then return nil end
    return n
end

-- Main-hand weapon subclass, or nil with no weapon.
function Cons.MainHand()
    local link = GetInventoryItemLink and GetInventoryItemLink("player", 16)
    if not link or not (C_Item and C_Item.GetItemInfoInstant) then return nil end
    local _, _, _, _, _, classID, subclass = safe(C_Item.GetItemInfoInstant, link)
    if classID ~= 2 then return nil end
    return { subclass = subclass }
end

local function cfg() return ns.db.char.consumables end

-- What the bar uses for one kind right now.
function Cons.BestFor(kind)
    local level = UnitLevel("player")
    local small = cfg().smallFirst
    if kind == "buffFood" then
        local maxLevel = (ns.Data.Meta and ns.Data.Meta.max_level) or 60
        return Cons.BestFood(scan.byKind.buffFood, { level = level, smallFirst = small, order = Cons.StatOrder(ns.DB.ActiveSpec()),
            leveling = (level or 1) < maxLevel })
    end
    if kind == "oil" then
        return Cons.BestWeaponItem(scan.byKind.oil, Cons.MainHand(), { level = level, spec = ns.DB.ActiveSpec() })
    end
    return Cons.BestOf(scan.byKind[kind], level, small)
end
