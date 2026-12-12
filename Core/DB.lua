-- SavedVariables and the dual-spec-ready profile model.
--
-- TazusAddonDB      (account)        minimap, read "What's changed" ids, global toggles
-- TazusAddonCharDB  (per character)  two spec profiles A/B + active pointer, reminders,
--                                      teaching progress
--
-- Every spec-aware feature asks ns.DB.ActiveSpec(); switching profile (manually
-- now, automatically later via Core/DualSpec.lua) re-fires "SPEC_CHANGED".
local _, ns = ...

local DB = {}
ns.DB = DB

DB.SCHEMA = 1
DB.PROFILE_IDS = { "A", "B" }

local function deepDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            deepDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end
DB.deepDefaults = deepDefaults

function DB.NewProfile()
    return {
        spec = nil,               -- "Elemental" | "Enhancement" | "Restoration"; nil until picked
        levelingWeights = nil,    -- nil = spec default (see Modules/Stats.lua)
        weights = {},             -- per-stat overrides of the derived weights
        rotationContext = "solo", -- "solo" | "dungeon" | "raid" (the PvE situation)
        pvp = false,              -- PvP mode: world-PvP rotation, PvP totem set, PvP tips
        -- Saved totem sets, one per mode. Per element: a totem name, or nil = the guide pick.
        totemSets = { pve = {}, pvp = {} },
    }
end

DB.accountDefaults = {
    schema = DB.SCHEMA,
    minimap = { angle = 215, hide = false },
    changesRead = {},
    tooltip = { enabled = true, showStats = true },
    bags = { highlight = true, toast = true },
    percentScale = 10, -- points per 1% hit/crit: addon assumption, editable, flagged in-game
    debug = false,
}

DB.charDefaults = {
    schema = DB.SCHEMA,
    active = "A",
    profiles = {},
    autoSwitch = true, -- follow the active talent spec (Core/DualSpec.lua): group 1 = A, group 2 = B
    reminders = {
        enabled = true, imbue = true, shield = true, totems = true, reagents = true,
        classQuests = true, ghostWolf = true,
    },
    rotation = { enabled = true, showInCombatOnly = false, scale = 1, point = nil },
    learn = { hints = true, seenSpells = {}, readLessons = {} },
    summary = { enabled = true },
    -- Shaman bar: imbue button (secure, casts), Fire Nova button (secure, casts),
    -- shield and totem hints (plain frames, never cast). Keys default to none.
    imbue = { enabled = true, key = nil, override = nil },   -- override: imbue spell name pinned by the player
    fireNova = { enabled = true, key = nil },
    -- Smart Shock (Earth Shock; Frost Shock with the modifier) and Smart Heal
    -- (friendly target, else you; Alt for Lesser Healing Wave): secure, unbound by default.
    shock = { enabled = true, key = nil, mod = "shift" },   -- mod: "shift" | "ctrl" | "alt"
    heal = { enabled = true, key = nil },
    shieldHint = { enabled = true },
    stoneformHint = { enabled = true },                      -- Dwarves only
    pvpSuggested = nil,                                      -- realm id we already suggested PvP mode on
    totemHint = { enabled = true },
    -- Learn the Shaman guides: "Your specs" and "Totems made simple" (on by default).
    guides = { specs = true, totems = true },
    -- Consumables bar (UI/ConsumablesBar.lua): secure /use buttons, one press = one use.
    -- Off = no scan, no frame, no updates.
    consumables = {
        enabled = true, locked = true, vertical = false, collapsed = false, scale = 1, point = nil,
        keepEmpty = false, smallFirst = true, ankh = true,
        show = { rest = true, health = true, mana = true, healthstone = true, bandage = true, buffFood = true, elixir = true, oil = true },
    },
    shamanBar = { point = nil },
    window = { tab = "overview" },
    lastLevel = nil,
}

-- Wire up (or create) the saved tables. Pure function of its inputs so tests can
-- drive it without a client.
function DB.Init(account, char)
    account = deepDefaults(account or {}, DB.accountDefaults)
    char = deepDefaults(char or {}, DB.charDefaults)
    for _, id in ipairs(DB.PROFILE_IDS) do
        char.profiles[id] = deepDefaults(char.profiles[id] or {}, DB.NewProfile())
    end
    if not char.profiles[char.active] then char.active = "A" end
    DB.global, DB.char = account, char
    ns.db = { global = account, char = char }
    return account, char
end

function DB.Profile(id)
    return DB.char.profiles[id or DB.char.active]
end

function DB.ActiveId()
    return DB.char.active
end

function DB.ActiveSpec()
    local p = DB.Profile()
    return p and p.spec
end

function DB.HasChosenSpec()
    return DB.ActiveSpec() ~= nil
end

function DB.SetSpec(spec, id)
    assert(ns.Specs[spec], "unknown spec " .. tostring(spec))
    local p = DB.Profile(id)
    local changed = p.spec ~= spec
    p.spec = spec
    if changed and (id == nil or id == DB.char.active) then ns.Fire("SPEC_CHANGED", spec) end
end

function DB.SwitchProfile(id)
    if not DB.char.profiles[id] or DB.char.active == id then return false end
    DB.char.active = id
    ns.Fire("SPEC_CHANGED", DB.ActiveSpec())
    return true
end

function DB.OtherProfileId()
    return DB.char.active == "A" and "B" or "A"
end

-- PvP mode is per profile (so A can be your PvE spec and B your PvP one).
function DB.PvP(id)
    local p = DB.Profile(id)
    return p and p.pvp == true or false
end

function DB.SetPvP(on, id)
    local p = DB.Profile(id)
    on = on and true or false
    if p.pvp == on then return false end
    p.pvp = on
    if id == nil or id == DB.char.active then ns.Fire("PVP_MODE_CHANGED", on) end
    return true
end

-- The situation everything follows: "pvp" in PvP mode, else Solo/Dungeon/Raid.
function DB.Context(id)
    local p = DB.Profile(id)
    if not p then return "solo" end
    if p.pvp then return "pvp" end
    return p.rotationContext or "solo"
end
