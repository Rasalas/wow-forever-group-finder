local _, ns = ...
setfenv(1, ns.env) -- gemeinsamer, privater Namensraum aller Module (siehe Core.lua)

-- Rollenwahl für Spieler, die ohne Einladung des Add-ons dazukommen (/inv, Anfrage, Blizzards Liste).
-- Wer so kommt, hat keine Rolle von uns; ohne Nachfrage zählte er nach Blizzards Zuweisung (meist Schaden)
-- und konnte den letzten Platz eines fehlenden Tanks belegen. Das Fenster fragt kurz nach: die noch fehlende
-- Rolle ist vorausgewählt, ohne Antwort gilt sie nach PICK_TIMEOUT Sekunden. Der Klick im Fenster ist der
-- Tastendruck, den Blizzard zum Rollensetzen verlangt; sonst setzt der nächste Klick die Rolle.
-------------------------------------------------------------------------
PICK_TIMEOUT = 20
local asks = {} -- { k, unit, choice, open, last, t }

-- Solange gefragt wird, zählt der Spieler in der vorausgewählten Rolle (Group.lua: MemberRole)
function AskingRole(k)
  for _, a in ipairs(asks) do if a.k == k then return a.choice end end
end
function RolePickBusy() return #asks > 0 end

-- Vorauswahl: eine fehlende Rolle, die der Spieler laut Eintrag spielt; sonst die seltenste fehlende
local function Preselect(k, hint)
  local rem = Slots(k)
  local open, left = {}, 0
  for _, r in ipairs(ROLES) do
    open[r] = rem.any and rem.any > 0 or rem[r] > 0
    left = left + (rem.any or rem[r])
  end
  if rem.any then left = rem.any end
  local c
  for _, x in ipairs(candidates) do if x.key == k then c = x break end end
  local choice
  for _, r in ipairs(ROLES) do
    if open[r] and ((c and c.roles[r]) or hint == r) then choice = r break end
  end
  if not choice then for _, r in ipairs(ROLES) do if open[r] then choice = r break end end end
  choice = choice or hint or "DAMAGER"
  -- Hinweis nur, wenn genau ein Platz frei ist und der eine bestimmte Rolle braucht
  local last = left == 1 and not rem.any and choice or nil
  return choice, open, last
end

local picker
local function Build()
  picker = CreateFrame("Frame", "AutoGroupFinderRolePick", UIParent, "BackdropTemplate")
  picker:SetSize(250, 150)
  picker:SetPoint("TOP", UIParent, "TOP", 0, -170) -- unter „Bin noch da“
  picker:SetFrameStrata("DIALOG")
  picker:EnableMouse(true)
  if picker.SetBackdrop and BACKDROP_DARK_DIALOG_32_32 then
    picker:SetBackdrop(BACKDROP_DARK_DIALOG_32_32)
  else
    local bg = picker:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.05, 0.04, 0.95)
  end
  picker.title = Label(picker, "", "GameFontNormalLarge", "TOP", picker, "TOP", 0, -18)
  Tooltip(picker, T.PICK_TITLE, T.PICK_TIP:format(PICK_TIMEOUT))
  picker.buttons = {}
  for i, role in ipairs(ROLES) do
    local b = CreateFrame("Button", nil, picker)
    b:SetSize(48, 48)
    b:SetPoint("TOP", picker, "TOP", (i - 2) * 66, -42)
    b.glow = b:CreateTexture(nil, "BACKGROUND")
    b.glow:SetPoint("CENTER")
    b.glow:SetSize(62, 62)
    if not Atlas(b.glow, ROLE_BIG[role] .. "-Background") then b.glow:SetColorTexture(1, 0.82, 0, 0.15) end
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("CENTER")
    b.icon:SetSize(48, 48)
    SetRoleTexture(b.icon, role, true)
    b.check = BlizzCheck(b, 20)
    b.check:SetPoint("BOTTOMLEFT", -4, -4)
    b.check:EnableMouse(false)
    b:SetScript("OnClick", function() RolePickChoose(role, true) end)
    Tooltip(b, ROLE_NAME[role])
    RoleButtonFeel(b)
    b.role = role
    picker.buttons[role] = b
  end
  -- „Letzter freier Platz: [Tank]“ mit Warnsymbol
  picker.warn = CreateFrame("Frame", nil, picker)
  picker.warn:SetSize(220, 16)
  picker.warn:SetPoint("BOTTOM", picker, "BOTTOM", 0, 24)
  picker.warn.icon = picker.warn:CreateTexture(nil, "ARTWORK")
  picker.warn.icon:SetSize(14, 14)
  if not Atlas(picker.warn.icon, "services-icon-warning") then
    picker.warn.icon:SetTexture("Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew")
  end
  picker.warn.text = Label(picker.warn, "", "GameFontNormalSmall", "CENTER", picker.warn, "CENTER", 8, 0)
  picker.warn.text:SetTextColor(1, 0.5, 0.25)
  picker.warn.icon:SetPoint("RIGHT", picker.warn.text, "LEFT", -4, 0)
  -- läuft ab wie Blizzards Bereitschaftscheck
  picker.timer = CreateFrame("StatusBar", nil, picker)
  picker.timer:SetSize(206, 4)
  picker.timer:SetPoint("BOTTOM", picker, "BOTTOM", 0, 15)
  picker.timer:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  picker.timer:SetStatusBarColor(1, 0.82, 0)
  picker.timer:SetMinMaxValues(0, PICK_TIMEOUT)
  picker:Hide()
end

local function Show()
  local a = asks[1]
  if not a then if picker then picker:Hide() end return end
  if not picker then Build() end
  a.t = a.t or GetTime()
  local _, class = UnitClass(a.unit)
  local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  picker.title:SetText(color and color.WrapTextInColorCode and color:WrapTextInColorCode(Short(a.k)) or Short(a.k))
  picker.key, picker.choice = a.k, a.choice
  for role, b in pairs(picker.buttons) do
    b.check:SetChecked(role == a.choice)
    b.icon:SetDesaturated(not a.open[role] and role ~= a.choice)
    b.glow:SetShown(role == a.choice)
  end
  picker.warn:SetShown(a.last ~= nil)
  if a.last then picker.warn.text:SetText(T.PICK_LAST:format(RoleIconText(a.last, 14))) end
  picker.timer:SetValue(PICK_TIMEOUT - (GetTime() - a.t))
  if not picker:IsShown() then
    picker:Show()
    if db.sound then PlaySound(SOUNDKIT.UI_GROUP_FINDER_RECEIVE_APPLICATION or SOUNDKIT.IG_PLAYER_INVITE or 880, "SFX") end
  end
end

-- hint = Rolle, für die er beim eigenen /inv eingeplant wurde (aus seinem Eintrag), sonst nil
function AskRole(k, unit, hint)
  for _, a in ipairs(asks) do if a.k == k then return end end
  local choice, open, last = Preselect(k, hint)
  asks[#asks + 1] = { k = k, unit = unit, choice = choice, open = open, last = last }
  Show()
end

-- byClick: im Fenster gewählt (echter Klick); sonst abgelaufen und die Vorauswahl gilt
function RolePickChoose(role, byClick)
  local a = table.remove(asks, 1)
  if not a then return end
  role = role or a.choice
  joined[a.k] = role
  roleQueue[a.k], roleTries[a.k] = role, 0
  if byClick and IsInGroup() and UnitIsGroupLeader("player") and not InCombatLockdown() then
    local unit = MemberKeys()[a.k]
    if unit and api.unitRole(unit) ~= role then
      roleTries[a.k] = 1
      SetGroupRole(unit, a.k, role)
    end
  end
  if byClick then
    Print(T.CHAT_JOINED:format(Short(a.k), ROLE_NAME[role]))
  else
    Print(T.CHAT_PICK_DEFAULT:format(Short(a.k), ROLE_NAME[role]))
  end
  Show()
  Rebuild()
  CheckQueueDone()
end

-- Spieler ist wieder weg: nicht mehr fragen
function RolePickPrune(members)
  local changed = false
  for i = #asks, 1, -1 do
    if not members[asks[i].k] then table.remove(asks, i) changed = true end
  end
  if changed then Show() end
end

function RolePickTick()
  local a = asks[1]
  if not a or not a.t then return end
  local left = PICK_TIMEOUT - (GetTime() - a.t)
  if left <= 0 then RolePickChoose(nil, false) elseif picker then picker.timer:SetValue(left) end
end
