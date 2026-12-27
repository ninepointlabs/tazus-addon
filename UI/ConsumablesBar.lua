-- Consumables bar: one small movable bar with a button per kind of consumable,
-- each showing the best one in your bags for your level, with a count.
--
--   Rest:          left-click eat, right-click drink, middle-click both.
--   Potions, Healthstone, Bandage, Buff food, Elixir: click to use.
--   Weapon oil or stone: click to put it on your main-hand weapon.
--   Ankh:          a count only (Reincarnation uses it; never clicked).
--
-- Each button runs "/use <bag> <slot>" so it uses exactly the stack it shows.
-- Secure buttons: what each one uses, the layout and show/hide only change out
-- of combat (Blizzard rule). In combat the counts still update; a new pick
-- waits until combat ends. One press is one use. Settings > Consumables.
local _, ns = ...
local UI = ns.UI

local CB = {}
ns.ConsumablesBar = CB
CB.SIZE, CB.GAP = 34, 4
CB.NAME = "TazusConsumablesBar"
CB.ORDER = { "rest", "health", "mana", "healthstone", "bandage", "buffFood", "elixir", "oil" }
CB.LABELS = {
    rest = "Eat & drink", health = "Healing Potion", mana = "Mana Potion", healthstone = "Healthstone", bandage = "Bandage",
    buffFood = "Buff Food", elixir = "Elixir", oil = "Weapon Oil or Stone", ankh = "Ankh",
}

local frame, toggle, ankh
local buttons = {} -- kind -> button
local picks = {}   -- kind -> bag entry (rest: { food, water })
local pending

local function cfg() return ns.db.char.consumables end

local function useLine(e) return ("/use %d %d"):format(e.bag, e.slot) end

-- Macro text per click for the Rest button (pure, for tests).
function CB.RestActions(food, water)
    local both
    if food and water then both = useLine(food) .. "\n" .. useLine(water)
    else both = (food and useLine(food)) or (water and useLine(water)) or nil end
    return { left = food and useLine(food) or nil, right = water and useLine(water) or nil, both = both }
end

-- Macro text for one kind's pick (oil also applies it to the main hand, slot 16).
function CB.UseText(kind, e)
    if not e then return nil end
    if kind == "oil" then return useLine(e) .. "\n/use 16" end
    return useLine(e)
end

local function itemIcon(e, fallback)
    local icon = e and C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(e.itemID)
    return icon or fallback
end

local function tooltip(b)
    local kind = b.kind
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if kind == "rest" then
        local p = picks.rest or {}
        GameTooltip:SetText("Eat & drink", 1, 0.82, 0)
        local function line(e, k, none) return e and ((e.name or "?") .. " (" .. ns.Consumables.Count(k) .. ")") or none end
        GameTooltip:AddDoubleLine("Left-click: eat", line(p.food, "food", "no food"), 0.6, 0.8, 1, 1, 1, 1)
        GameTooltip:AddDoubleLine("Right-click: drink", line(p.water, "water", "no drink"), 0.6, 0.8, 1, 1, 1, 1)
        GameTooltip:AddDoubleLine("Middle-click", "both", 0.6, 0.8, 1, 1, 1, 1)
        GameTooltip:AddLine("The best you can use from your bags. Buff food has its own button.", 0.6, 0.6, 0.6, true)
    else
        local e = picks[kind]
        if e and e.link then
            GameTooltip:SetHyperlink(e.link)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(kind == "oil" and "Click to put it on your main-hand weapon." or "Click to use this stack.", 0.6, 0.6, 0.6, true)
        else
            GameTooltip:SetText(CB.LABELS[kind], 1, 0.82, 0)
            GameTooltip:AddLine(kind == "oil" and "None in your bags that fits your weapon." or "None in your bags.", 0.7, 0.7, 0.7)
        end
    end
    if InCombatLockdown() then GameTooltip:AddLine("In combat the button keeps its item until combat ends.", 1, 0.5, 0.3, true) end
    GameTooltip:Show()
end

local function makeButton(kind)
    local b = CreateFrame("Button", CB.NAME .. "_" .. kind, frame, "SecureActionButtonTemplate, BackdropTemplate")
    b:SetSize(CB.SIZE, CB.SIZE)
    UI.Backdrop(b, { 0, 0, 0, 0.7 }, UI.C.border)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 1, -1)
    b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.icon:SetTexture(ns.Consumables.ICONS[kind == "rest" and "food" or kind])
    if kind == "rest" then
        -- Split icon: food on the left half (left-click), drink on the right (right-click).
        b.icon:ClearAllPoints()
        b.icon:SetPoint("TOPLEFT", 1, -1)
        b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOM", 0, 1)
        b.icon:SetTexCoord(0.25, 0.75, 0.07, 0.93)
        b.icon2 = b:CreateTexture(nil, "ARTWORK")
        b.icon2:SetPoint("TOPLEFT", b, "TOP", 0, -1)
        b.icon2:SetPoint("BOTTOMRIGHT", -1, 1)
        b.icon2:SetTexCoord(0.25, 0.75, 0.07, 0.93)
        b.icon2:SetTexture(ns.Consumables.ICONS.water)
    end
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b.count = UI.Text(b, 11)
    UI.Font(b.count, 11, "OUTLINE")
    b.count:SetPoint("BOTTOMRIGHT", -2, 2)
    b.count:SetJustifyH("RIGHT")
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints()
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("useOnKeyDown", false)
    b.kind = kind
    b:SetScript("OnEnter", tooltip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:HookScript("PostClick", function(_, _, down) if not down then ns.Consumables.QueueScan() end end)
    return b
end

function CB.Build()
    if frame then return frame end
    frame = CreateFrame("Frame", CB.NAME, UIParent, "BackdropTemplate")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    UI.Backdrop(frame, { 0.05, 0.05, 0.08, 0.85 }, UI.C.softBorder)
    frame:SetScript("OnDragStart", function() if not InCombatLockdown() and not cfg().locked then frame:StartMoving() end end)
    frame:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, rel, x, y = frame:GetPoint()
        cfg().point = { point, rel, x, y }
    end)
    for _, kind in ipairs(CB.ORDER) do buttons[kind] = makeButton(kind) end
    -- Ankh: a plain count cell, not a button.
    ankh = CreateFrame("Frame", CB.NAME .. "_ankh", frame, "BackdropTemplate")
    ankh:SetSize(CB.SIZE, CB.SIZE)
    UI.Backdrop(ankh, { 0, 0, 0, 0.7 }, UI.C.border)
    ankh.icon = ankh:CreateTexture(nil, "ARTWORK")
    ankh.icon:SetPoint("TOPLEFT", 1, -1)
    ankh.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    ankh.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    ankh.icon:SetTexture(ns.Consumables.ICONS.ankh)
    ankh.count = UI.Text(ankh, 11)
    UI.Font(ankh.count, 11, "OUTLINE")
    ankh.count:SetPoint("BOTTOMRIGHT", -2, 2)
    ankh.count:SetJustifyH("RIGHT")
    ankh:EnableMouse(true)
    ankh:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText("Ankh", 1, 0.82, 0)
        local n = ns.Consumables.Ankhs()
        GameTooltip:AddLine(n and (n .. " in your bags. Reincarnation uses one each time.") or "Count hidden by the game right now.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    ankh:SetScript("OnLeave", function() GameTooltip:Hide() end)
    toggle = CreateFrame("Button", nil, frame, "BackdropTemplate")
    UI.Backdrop(toggle, { 0.15, 0.15, 0.2, 0.9 }, { 0, 0, 0, 0 })
    toggle.text = UI.Text(toggle, 11, UI.C.dim)
    toggle.text:SetPoint("CENTER")
    toggle:SetScript("OnClick", function()
        if InCombatLockdown() then ns.Print("The consumables bar can't change in combat.") return end
        cfg().collapsed = not cfg().collapsed
        CB.Refresh()
    end)
    toggle:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText("Consumables bar", 1, 1, 1)
        GameTooltip:AddLine((cfg().collapsed and "Expand" or "Collapse") .. ". " .. (cfg().locked and "Unlock in Settings > Consumables to move it." or "Drag the bar to move it."), 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    toggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
    CB.Place()
    frame:Hide()
    return frame
end

function CB.Place()
    if not frame then return end
    frame:ClearAllPoints()
    local p = cfg().point
    if p then frame:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else frame:SetPoint("CENTER", UIParent, "CENTER", 0, -250) end
end

function CB.ResetPosition()
    cfg().point = nil
    CB.Place()
end

-- Should the Ankh count show? (Reincarnation known, setting on.)
function CB.ShowAnkh()
    return cfg().ankh and ns.Progress.Knows("Reincarnation") and true or false
end

-- Which kinds get a button right now (reads the last scan).
function CB.Visible()
    local c, out = cfg(), {}
    if c.collapsed then return out end
    for _, kind in ipairs(CB.ORDER) do
        if c.show[kind] then
            local entry
            if kind == "rest" then
                local food, water = ns.Consumables.BestFor("food"), ns.Consumables.BestFor("water")
                if food or water then entry = { food = food, water = water } end
            else
                entry = ns.Consumables.BestFor(kind)
            end
            if entry or c.keepEmpty then table.insert(out, { kind = kind, entry = entry }) end
        end
    end
    return out
end

local function countText(n)
    if n == nil then return UI.Hex(UI.C.dim) .. "hidden|r" end
    if n == 0 then return UI.Hex(UI.C.bad) .. "0|r" end
    return tostring(n)
end

-- Counts (safe in combat: text only).
function CB.Update()
    if not frame or not frame:IsShown() then return end
    for kind, b in pairs(buttons) do
        local e = picks[kind]
        if kind == "rest" then
            local f, w = ns.Consumables.Count("food"), ns.Consumables.Count("water")
            b.count:SetText(((f > 0 or w > 0) and (f .. "/" .. w)) or "")
        elseif e then
            local n = ns.Consumables.ItemCount(e.itemID)
            b.count:SetText(n > 1 and tostring(n) or (n == 1 and "" or countText(0)))
            if C_Container and C_Container.GetContainerItemCooldown then
                local ok, start, dur, enable = pcall(C_Container.GetContainerItemCooldown, e.bag, e.slot)
                if ok and type(start) == "number" and not ns.Auras.IsSecret(start) and enable ~= 0 and b.cd.SetCooldown then
                    b.cd:SetCooldown(start, dur or 0)
                end
            end
        else
            b.count:SetText("")
        end
    end
    if ankh and ankh:IsShown() then ankh.count:SetText(countText(ns.Consumables.Ankhs())) end
end

local function arm(b, suffix, text)
    b:SetAttribute("type" .. suffix, text and "macro" or nil)
    b:SetAttribute("macrotext" .. suffix, text)
end

-- Layout, picks and show/hide (out of combat; deferred otherwise). Returns the visible list.
function CB.Refresh()
    if not ns.db then return end
    if InCombatLockdown() then pending = true CB.Update() return end
    pending = false
    local c = cfg()
    if not c.enabled then
        if frame then frame:Hide() end -- never built while off
        return
    end
    CB.Build()
    frame:SetScale(math.max(0.6, math.min(2, c.scale or 1)))
    local list = CB.Visible()
    for _, b in pairs(buttons) do b:Hide() end
    picks = {}
    local step = CB.SIZE + CB.GAP
    local cells = {}
    for _, v in ipairs(list) do
        local b = buttons[v.kind]
        picks[v.kind] = v.entry
        if v.kind == "rest" then
            local act = CB.RestActions(v.entry and v.entry.food, v.entry and v.entry.water)
            arm(b, "", nil)
            arm(b, "1", act.left)
            arm(b, "2", act.right)
            arm(b, "3", act.both)
            b.icon:SetTexture(itemIcon(v.entry and v.entry.food, ns.Consumables.ICONS.food))
            b.icon2:SetTexture(itemIcon(v.entry and v.entry.water, ns.Consumables.ICONS.water))
            b.icon:SetDesaturated(not (v.entry and v.entry.food))
            b.icon2:SetDesaturated(not (v.entry and v.entry.water))
        else
            arm(b, "", CB.UseText(v.kind, v.entry))
            b.icon:SetTexture(itemIcon(v.entry, ns.Consumables.ICONS[v.kind]))
            b.icon:SetDesaturated(v.entry == nil)
        end
        table.insert(cells, b)
    end
    if not c.collapsed and CB.ShowAnkh() then table.insert(cells, ankh) ankh:Show() else ankh:Hide() end
    for i, b in ipairs(cells) do
        b:ClearAllPoints()
        if c.vertical then b:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4 - (i - 1) * step)
        else b:SetPoint("TOPLEFT", frame, "TOPLEFT", 4 + (i - 1) * step, -4) end
        b:Show()
    end
    local n = #cells
    toggle:ClearAllPoints()
    toggle.text:SetText(c.collapsed and "+" or "-")
    if c.vertical then
        toggle:SetSize(CB.SIZE, 12)
        toggle:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4 - n * step)
        frame:SetSize(CB.SIZE + 8, n * step + 12 + 8)
    else
        toggle:SetSize(12, CB.SIZE)
        toggle:SetPoint("TOPLEFT", frame, "TOPLEFT", 4 + n * step, -4)
        frame:SetSize(n * step + 12 + 8, CB.SIZE + 8)
    end
    frame:Show()
    CB.Update()
    return list
end

-- Turn the whole feature on or off (out of combat).
function CB.SetEnabled(on)
    if InCombatLockdown() then ns.Print("The consumables bar can only be turned on or off out of combat.") return false end
    cfg().enabled = on and true or false
    if on then ns.Consumables.Scan() end
    CB.Refresh()
    return true
end

function CB.Frame() return frame end
function CB.Pick(kind) return picks[kind] end

ns.On("CONSUMABLES_SCANNED", function() if ns.db and cfg().enabled then CB.Refresh() end end)
ns.On("WOW_PLAYER_REGEN_ENABLED", function() if pending and cfg().enabled then CB.Refresh() end end)
