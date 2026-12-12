-- Events, slash commands, startup. Loaded last.
local ADDON, ns = ...

local f = CreateFrame("Frame")
ns.EventFrame = f

-- Shaman bar: imbue, Smart Shock, Smart Heal and Fire Nova buttons, shield, totem
-- and Stoneform hints (out of combat only).
function ns.RefreshBars()
    pcall(ns.Imbue.Refresh)
    ns.Smart.Refresh()
    pcall(ns.FireNova.Refresh)
    pcall(ns.Hints.Refresh)
end

local function OnLogin()
    if ns.disabled then
        ns.Print(("This addon is for WoW Forever only (needs WOW_PROJECT_ID %d, this client reports %s). It will stay off."):format(
            ns.FOREVER_PROJECT_ID, tostring(WOW_PROJECT_ID)))
        return
    end
    TazusAddonDB, TazusAddonCharDB = ns.DB.Init(TazusAddonDB, TazusAddonCharDB)
    local _, class = UnitClass("player")
    ns.isShaman = (class == "SHAMAN")

    ns.UI.MinimapButton()
    ns.UI.RegisterSettings()
    ns.Tooltip.Install() -- gear tips follow the active profile's spec
    pcall(ns.Bags.Install)
    ns.RefreshBars()
    if ns.Consumables.Enabled() then pcall(ns.Consumables.Scan) end
    pcall(ns.ConsumablesBar.Refresh)
    ns.DualSpec.Register(f)

    for _, ev in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_AURA",
        "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_TARGET_CHANGED", "GET_ITEM_INFO_RECEIVED", "GROUP_ROSTER_UPDATE",
        "UI_ERROR_MESSAGE", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN",
        "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_TOTEM_UPDATE", "UNIT_INVENTORY_CHANGED" }) do
        pcall(f.RegisterEvent, f, ev)
    end
    pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_SUCCEEDED", "player")
    pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_SENT", "player")
    pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_FAILED", "player")

    if not ns.isShaman then
        ns.Print("You're not a Shaman; the window still works for reading. Tooltip tips use the active profile's spec.")
    end
    ns.Learn.ScanSpells(true)
    ns.db.char.lastLevel = UnitLevel("player")

    if ns.isShaman and not ns.DB.HasChosenSpec() then
        C_Timer.After(3, function()
            local lvl = UnitLevel("player") or 1
            if lvl < 10 then
                ns.Print(("Welcome! Talents start at level 10. Pick Elemental, Enhancement or Restoration any time; for leveling the plan is %s, then dual spec at 40: Enhancement + Restoration for groups. (/tazu)"):format(ns.RECOMMENDED_LEVELING_SPEC))
            else
                ns.Print("Welcome! Pick Elemental, Enhancement or Restoration to tailor everything. (/tazu)")
            end
            ns.UI.ShowPicker()
        end)
    end
    if ns.isShaman then C_Timer.After(4, function() pcall(ns.PvP.MaybeSuggest) end) end
    local unread = ns.Changes.UnreadCount()
    if unread > 0 then
        C_Timer.After(5, function() ns.Print(("%d unread in What's new. /tazu news"):format(unread)) end)
    end
    ns.Hud.Refresh()
    -- Upgrades already sitting in the bags: one summary line, no toast spam.
    C_Timer.After(6, function()
        local found = ns.Bags.Scan(true)
        if #found > 0 then
            ns.Print(("|cff3fdc5a%d upgrade(s) in your bags|r for %s, highlighted in your bags: %s"):format(#found, ns.DB.ActiveSpec(), found[1].link .. (#found > 1 and " ..." or "")))
        end
        ns.Bags.RefreshAll()
    end)
end

-- Reminder toast, throttled; out of combat only.
local lastReminder = 0
local function CheckReminders(force)
    if InCombatLockdown() or not ns.db then return end
    local now = GetTime()
    if not force and now - lastReminder < 60 then return end
    local miss = ns.Reminders.Missing()
    if #miss > 0 then
        lastReminder = now
        local names = {}
        for _, r in ipairs(miss) do table.insert(names, r.label) end
        ns.Hud.Toast("Reminder", "Missing: " .. table.concat(names, ", "), miss[1].icon)
    end
end
ns.CheckReminders = CheckReminders

local refreshPending
local function SoftRefresh()
    if refreshPending then return end
    refreshPending = true
    C_Timer.After(0.5, function()
        refreshPending = false
        ns.UI.Refresh()
        ns.UI.UpdateMinimap()
    end)
end

-- Bags: re-check highlights and announce new upgrades (throttled, out of combat).
local bagPending
local function BagRefresh()
    if bagPending then return end
    bagPending = true
    C_Timer.After(0.7, function()
        bagPending = false
        pcall(ns.Bags.RefreshAll)
        if not InCombatLockdown() then pcall(ns.Bags.Scan, false) end
    end)
end
ns.BagRefresh = BagRefresh

f:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... == ADDON then f:UnregisterEvent("ADDON_LOADED") end
        return
    end
    if event == "PLAYER_LOGIN" then
        OnLogin()
        return
    end
    if ns.disabled or not ns.db then return end
    ns.Fire("WOW_" .. event, ...)
    if event == "PLAYER_LEVEL_UP" then
        local level = ...
        ns.Training.OnLevelUp(level)
        for _, l in ipairs(ns.Learn.NewLessonsAt(level, ns.DB.ActiveSpec())) do
            ns.Hud.Toast("New lesson: " .. l.title, "Open Learn the Shaman (/tazu learn).", "Interface\\Icons\\INV_Misc_Book_07")
        end
        ns.db.char.lastLevel = level
        ns.Consumables.QueueScan()
        SoftRefresh()
        BagRefresh()
    elseif event == "PLAYER_REGEN_DISABLED" then
        if ns.db.char.summary.enabled then ns.Summary.Start(GetTime(), ns.Auras.PowerPct("player")) end
        ns.Hud.Refresh()
    elseif event == "PLAYER_REGEN_ENABLED" then
        local fight = ns.Summary.Finish(GetTime(), ns.Auras.PowerPct("player"))
        if fight and ns.db.char.summary.enabled then
            ns.Print(("Fight %ds: %s"):format(fight.duration, ns.Summary.Text(fight)))
            for _, t in ipairs(fight.tips) do print("  |cffffd200>|r " .. t) end
        end
        ns.Hud.Refresh()
        ns.RefreshBars()
        C_Timer.After(2, function() CheckReminders(false) end)
        SoftRefresh()
        BagRefresh()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, spellID = ...
        if unit == "player" then
            ns.Summary.OnCast(spellID)
            if not ns.Auras.IsSecret(spellID) then pcall(ns.Cooldowns.OnCast, spellID) end
        end
    elseif event == "SPELLS_CHANGED" then
        ns.Learn.ScanSpells(false)
        if not InCombatLockdown() then ns.RefreshBars() end
        ns.Consumables.QueueScan() -- the Ankh count shows once Reincarnation is known
    elseif event == "PLAYER_TARGET_CHANGED" then
        pcall(ns.Hints.Update)
    elseif event == "UNIT_AURA" then
        local unit = ...
        if unit == "player" then SoftRefresh() pcall(ns.Hints.Update) pcall(ns.Imbue.Update) end
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        if not InCombatLockdown() then ns.RefreshBars() end
        SoftRefresh()
    elseif event == "PLAYER_TOTEM_UPDATE" then
        pcall(ns.Hints.Update)
        pcall(ns.FireNova.Update)
        SoftRefresh()
    elseif event == "UNIT_INVENTORY_CHANGED" then
        local unit = ...
        if unit == "player" then pcall(ns.Imbue.Update) pcall(ns.Hints.Update) end
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        ns.Stats.ClearCache()
        ns.Consumables.QueueScan() -- the weapon oil or stone has to fit the new weapon
        SoftRefresh()
        BagRefresh()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        SoftRefresh() -- uncached items were never stored in the stat cache, so no clear needed
        BagRefresh()
        ns.Consumables.QueueScan() -- items whose tooltip wasn't ready get a kind now
    elseif event == "BAG_UPDATE_DELAYED" then
        SoftRefresh()
        BagRefresh()
        ns.Consumables.QueueScan()
    elseif event == "GROUP_ROSTER_UPDATE" then
        if not InCombatLockdown() then ns.RefreshBars() end
    end
end)
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")

ns.On("SPEC_CHANGED", function()
    ns.Consumables.QueueScan() -- buff food and weapon oil follow the spec
    ns.Stats.ClearCache()
    ns.Bags.Reset()
    BagRefresh()
    if ns.UI.UpdateMinimap then ns.UI.UpdateMinimap() end
    ns.Hud.Refresh()
end)
ns.On("PVP_MODE_CHANGED", function()
    ns.Hud.Refresh()
    pcall(ns.Hints.Update)
    if not InCombatLockdown() then ns.RefreshBars() end
    if ns.UI.Refresh then ns.UI.Refresh() end
end)
ns.On("TOTEM_SET_CHANGED", function() pcall(ns.Hints.Update) end)
ns.On("HUD_TOGGLE", function() ns.Hud.Refresh() end)
ns.On("HUD_RESET", function() ns.Hud.Place() end)
ns.On("MINIMAP_TOGGLE", function() ns.UI.MinimapButton() end)
ns.On("CHANGES_READ", function() ns.UI.UpdateMinimap() end)
ns.On("TOAST", function(title, text, icon) ns.Hud.Toast(title, text, icon) end)
ns.On("KEY_CHANGED", function() ns.UI.Refresh() end)
ns.On("REMINDERS_CHANGED", function() CheckReminders(true) end)

local function Slash(msg)
    if ns.disabled then
        ns.Print("Disabled: WoW Forever only.")
        return
    end
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    local cmd, arg = msg:match("^(%S*)%s*(.*)$")
    local tabs = { home = "home", overview = "home", rotation = "rotation", learn = "learn", leveling = "leveling", talents = "talents",
        gear = "gear", quests = "quests", trainer = "trainer", riding = "riding", training = "training", spells = "training", mounts = "mounts", gold = "mounts",
        reminders = "reminders", news = "news", changes = "news", sources = "sources", about = "about", settings = "settings", options = "settings", config = "settings",
        mana = "mana", specs = "specs", consumables = "consumables", totems = "totems", totem = "totems", imbues = "totems", cooldowns = "cooldowns", cds = "cooldowns" }
    if cmd == "" then
        ns.UI.Toggle()
    elseif cmd == "spec" then
        local aliases = { ele = "Elemental", elemental = "Elemental", enh = "Enhancement", enhance = "Enhancement",
            enhancement = "Enhancement", resto = "Restoration", restoration = "Restoration" }
        local want = aliases[arg]
        if want and ns.Specs[want] then
            ns.DB.SetSpec(want)
            ns.Print("Profile " .. ns.DB.ActiveId() .. " is now " .. want .. ".")
        else
            ns.UI.ShowPicker()
        end
    elseif cmd == "profile" or cmd == "swap" then
        local id = arg ~= "" and arg:upper() or ns.DB.OtherProfileId()
        if ns.DB.SwitchProfile(id) then ns.Print("Switched to profile " .. id .. " (" .. (ns.DB.ActiveSpec() or "no spec") .. ").") end
    elseif cmd == "hud" then
        ns.db.char.rotation.enabled = not ns.db.char.rotation.enabled
        ns.Hud.Refresh()
    elseif cmd == "reset-hud" then
        ns.db.char.rotation.point = nil
        ns.Hud.Place()
    elseif cmd == "imbue" then
        if arg == "key" then ns.Imbue.StartKeyCapture()
        elseif arg == "debug" then ns.Imbue.Debug()
        else
            if InCombatLockdown() then ns.Print("Can't show or hide the imbue button in combat.") return end
            local cfg = ns.db.char.imbue
            cfg.enabled = not cfg.enabled
            ns.Imbue.Refresh()
            ns.Print("Imbue button " .. (cfg.enabled and "shown" or "hidden") .. ".")
        end
    elseif cmd == "nova" or cmd == "firenova" then
        if arg == "key" then ns.FireNova.StartKeyCapture()
        else
            if InCombatLockdown() then ns.Print("Can't show or hide the Fire Nova button in combat.") return end
            local cfg = ns.db.char.fireNova
            cfg.enabled = not cfg.enabled
            ns.FireNova.Refresh()
            ns.Print("Fire Nova button " .. (cfg.enabled and "shown" or "hidden") .. ".")
        end
    elseif cmd == "pvp" then
        if arg == "on" then ns.PvP.Set(true)
        elseif arg == "off" then ns.PvP.Set(false)
        else ns.PvP.Toggle() end
    elseif cmd == "shock" or cmd == "heal" then
        local b = cmd == "shock" and ns.Shock or ns.Heal
        if arg == "key" then b.StartKeyCapture()
        elseif cmd == "shock" and ns.Smart.MOD_LABEL[arg] then ns.Shock.SetMod(arg) ns.Print("Smart Shock: Frost Shock on " .. ns.Smart.MOD_LABEL[arg] .. ".")
        else b.Toggle() end
    elseif cmd == "bar" then
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        ns.ShamanBar.ResetPosition()
        ns.Print("Shaman bar moved back to its default spot.")
    elseif cmd == "consumables" or cmd == "food" then
        if arg == "reset" then ns.ConsumablesBar.ResetPosition() ns.Print("Consumables bar moved back to its default spot.") return end
        if arg == "debug" then
            for _, line in ipairs(ns.Consumables.DebugLines()) do ns.Print(line) end
            return
        end
        if ns.ConsumablesBar.SetEnabled(not ns.db.char.consumables.enabled) then
            ns.Print("Consumables bar " .. (ns.db.char.consumables.enabled and "on" or "off") .. ".")
        end
    elseif cmd == "remind" then
        CheckReminders(true)
    elseif tabs[cmd] then
        ns.UI.Open(tabs[cmd])
    else
        ns.Print("/tazu [home|rotation|gear|leveling|talents|learn|news|settings] · also: totems cooldowns mana trainer quests riding reminders sources about")
        ns.Print("/tazu spec [ele|enh|resto] · /tazu profile [A|B] · /tazu hud · /tazu reset-hud · /tazu remind")
        ns.Print("/tazu imbue [key|debug] · /tazu shock [key|shift|ctrl|alt] · /tazu heal [key] · /tazu nova [key] · /tazu bar (reset position)")
        ns.Print("/tazu pvp [on|off] (PvP mode for this profile) · /tazu consumables [reset|debug] (turn the consumables bar on or off)")
    end
end

SLASH_TAZUSADDON1 = "/tazu"
SLASH_TAZUSADDON2 = "/shaman"
SlashCmdList.TAZUSADDON = Slash
