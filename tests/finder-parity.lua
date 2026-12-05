-- Abgleich mit Blizzards Gruppensuche: niemand, den Blizzard zeigt, fehlt bei uns (außer bewusst Gesperrten).
unpack = unpack or table.unpack; math.atan2 = math.atan2 or math.atan; tinsert = table.insert
strmatch = string.match; strfind = string.find; strsub = string.sub; strlen = string.len; strrep = string.rep; securecallfunction = securecallfunction or function(f, ...) return f(...) end
GetSubZoneText = GetSubZoneText or function() return "" end; IsInInstance = IsInInstance or function() return false, "none" end
hooksecurefunc = function(t, k, f) if type(t) == "string" then t, k, f = _G, t, k end local o = t[k]; rawset(t, k, function(...) local r = { o(...) }; f(...); return unpack(r) end) end
strsplit = function(sep, s) local t = {} for part in (s .. sep):gmatch("(.-)" .. sep) do t[#t + 1] = part end return (unpack or table.unpack)(t) end
GetRealZoneText = function() return ZONE or "Ironforge" end
date = os.date; GetInstanceInfo = function() return INSTANCE or "Scarlet Library" end; UnitClass = function() return "Mage", "MAGE" end; IsInInstance = function() return INSTANCE ~= nil, INSTANCE and "party" or "none" end; UnitLevel = UnitLevel or function() return 34 end
time = os.time
local now = 100
local NUM = { GetStringHeight = 14, GetFrameLevel = 1, GetWidth = 140, GetHeight = 140, GetStringWidth = 50, GetEffectiveScale = 1, GetVerticalScrollRange = 0, GetVerticalScroll = 0 }
local dummy
function menuRoot(owner)
  return setmetatable({}, { __index = function(_, k)
    if k == "CreateRadio" then
      return function(_, text, isSelected, _, data) if isSelected(data) then rawset(owner, "_text", text) end return dummy() end
    end
    return function() return dummy() end
  end })
end
function dummy()
  return setmetatable({}, { __index = function(t, k)
    if ({ checkButton = 1, Icon = 1, ScrollBar = 1, CloseButton = 1, SetCustomOnMouseUpHandler = 1, cycle = 1, SetChecked = (rawget(t, "_isTab") and 1 or nil) })[k] then return nil end
    if NUM[k] then return function() return NUM[k] end end
    if k == "IsShown" then return function() return rawget(t, "_shown") end end
    -- Wie Blizzards DropdownButton: Menü sofort aufbauen, wenn der Knopf gezeigt ist; der angezeigte Text ist
    -- der gewählte Eintrag und wird nur beim Aufbau des Menüs berechnet
    if k == "SetupMenu" then return function(self, gen) rawset(self, "_menu", gen); if rawget(self, "_shown") then gen(self, menuRoot(self)) end end end
    if k == "GenerateMenu" then return function(self) local g = rawget(self, "_menu"); if g then g(self, menuRoot(self)) end end end
    if k == "Show" then return function() rawset(t, "_shown", true); local s = rawget(t, "_scripts"); if s and s.OnShow then s.OnShow(t) end end end
    if k == "Hide" then return function() local was = rawget(t, "_shown"); rawset(t, "_shown", false); local s = rawget(t, "_scripts"); if was and s and s.OnHide then s.OnHide(t) end end end
    if k == "SetShown" then return function(_, v) if v then t:Show() else t:Hide() end end end
    if k == "SetScript" then return function(_, n, f) local s = rawget(t, "_scripts") or {}; rawset(t, "_scripts", s); s[n] = f end end
    -- Wie im Spiel: HookScript hängt sich an, statt zu ersetzen
    if k == "HookScript" then return function(_, n, f) local s = rawget(t, "_scripts") or {}; rawset(t, "_scripts", s); local o = s[n]; s[n] = o and function(...) o(...); f(...) end or f end end
    if k == "GetScript" then return function(_, n) local s = rawget(t, "_scripts"); return s and s[n] end end
    if k == "SetText" then return function(_, v) rawset(t, "_text", v) end end
    if k == "SetChecked" then return function(_, v) rawset(t, "_checked", v) end end
    if k == "SetDesaturated" then return function(_, v) rawset(t, "_desat", v) end end
    if k == "GetChecked" then return function() return rawget(t, "_checked") end end
    if k == "GetCenter" then return function() return 0, 0 end end
    if k == "GetPropagateKeyboardInput" then return function() return true end end
    if k == "EnableKeyboard" then return function(_, v) rawset(t, "_kb", v) end end
    if k:match("^Create") then return function() return dummy() end end
    return function() return nil end
  end })
end
frames = {}
function CreateFrame(_, name, _, tmpl) local f = dummy(); frames[#frames+1] = f; rawset(f, "_shown", true); if name then _G[name] = f end; return f end
UIParent, Minimap, WorldFrame, GameTooltip = dummy(), dummy(), dummy(), dummy()
UISpecialFrames = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("CHAT", (m:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end }
function GetTime() return now end
function GetLocale() return LOCALE or "deDE" end
function IsInRaid() return false end
function UnitIsUnit() return false end
function GetBuildInfo() return "1.60.1", "x", "y", 16001 end
function Ambiguate(n) return n end
function UnitName() return "Me" end
function UnitLevel() return 34 end
local party = {}
local roleOf = {} -- Blizzards Rollenzuweisung je Name ("Me" = du)
function GetUnitName(u) if u == "player" then return "Me" end return party[tonumber(u:match("%d+"))] end
function GetNumGroupMembers() return #party > 0 and #party + 1 or 0 end
function IsInGroup() return #party > 0 end
function UnitIsGroupLeader() return true end
function UnitIsGroupAssistant() return false end
function UnitGroupRolesAssigned(u) return roleOf[GetUnitName(u)] or "NONE" end
local setCalls, SETROLE_OK = {}, true
function UnitSetRole(u, r)
  local n = GetUnitName(u)
  setCalls[#setCalls + 1] = n .. "=" .. r
  if SETROLE_OK then roleOf[n] = r end
  return SETROLE_OK
end
COMBAT = false
function InCombatLockdown() return COMBAT end
function IsShiftKeyDown() return false end
function GetCursorPosition() return 0, 0 end
function PlaySound() print("SOUND") end
function CopyTable(t) local c = {} for k, v in pairs(t) do c[k] = type(v) == "table" and CopyTable(v) or v end return c end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
strlower = string.lower; wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
SlashCmdList = {}; SOUNDKIT = { READY_CHECK = 1 }; RAID_CLASS_COLORS = {}
function GameTooltip_Hide() end
Vector2DMixin = {}
-- Wie im Spiel: Blizzards C-Funktionen suchen Mixins roh im Namensraum des Aufrufers.
C_Texture = { GetAtlasInfo = function(a) if not rawget(getfenv(2), "Vector2DMixin") then error("unable to find mixin or metatable (Vector2DMixin)") end return {} end }
ERR_INVITE_PLAYER_S = "You have invited %s to join your group."
ERR_DECLINE_GROUP_S = "%s declines your group invitation."
ERR_ALREADY_IN_GROUP_S = "%s is already in a group."
local ticker
local timers = {}
C_Timer = { NewTicker = function(_, f) ticker = f end, After = function(d, f) timers[#timers+1] = { t = now + d, f = f } end }
function Screenshot() print("SCREENSHOT @" .. now) end
function advance(sec) local stop = now + sec while true do table.sort(timers, function(a, b) return a.t < b.t end) local nxt = timers[1] local nextTick = math.floor(now) + 1 if nxt and nxt.t <= stop and nxt.t <= nextTick then table.remove(timers, 1) now = nxt.t nxt.f() elseif nextTick <= stop then now = nextTick ticker() else now = stop break end end end
local results, invites = {}, {}
C_LFGList = {
  Search = function(...) local a = { ... }; print("SEARCH cat=" .. a[1], "nargs=" .. select("#", ...), "acts=" .. table.concat(a[7], ",")) end,
  GetSearchResults = function() local ids = {} for id in pairs(results) do ids[#ids+1] = id end table.sort(ids) return #ids, ids end,
  GetSearchResultInfo = function(id) return results[id] end,
  GetSearchResultLeaderInfo = function(id) return results[id].p end,
  GetAvailableCategories = function() return { 1, 2 } end,
  GetLfgCategoryInfo = function(c) return { name = c == 2 and "Dungeons" or "Questing" } end,
  GetAvailableActivities = function(_, gid) if gid == 0 then return { 13 } end if gid == 100 then return { 10, 11, 12 } end return { 10, 11, 12, 13 } end,
  GetAvailableActivityGroups = function() return { 100 } end,
  HasActiveEntryInfo = function() return LISTED end,
  CreateListing = function(d) LISTED = true; print("LIST playstyle=" .. tostring(d.generalPlaystyle) .. " voice=" .. tostring(d.voiceMode) .. " npf=" .. tostring(d.newPlayerFriendly) .. " acts=" .. #d.activityIDs) return true end,
  UpdateListing = function() print("UPDATE LISTING") return true end,
  RemoveListing = function() LISTED = false; print("UNLIST") end,
  GetActivityGroupInfo = function() return "Scarlet Monastery", 1 end,
  GetActivityInfoTable = function(id)
    local r = { [10] = { "Scarlet Library", 33, 41 }, [11] = { "Gnomeregan", 29, 38 }, [12] = { "Deadmines", 17, 26 }, [13] = { "Razorfen Kraul", 29, 38 } }
    if not r[id] then return nil end
    return { fullName = r[id][1], shortName = "", minLevelSuggestion = r[id][2], maxLevelSuggestion = r[id][3], maxNumPlayers = 5, orderIndex = 0 }
  end,
}
C_PartyInfo = { InviteUnit = function(n) invites[#invites+1] = n; print("INVITE", n) end }
local function fire(e, ...) for _, f in ipairs(frames) do local s = rawget(f, "_scripts"); if s and s.OnEvent then s.OnEvent(f, e, ...) end end end
local function sys(m) fire("CHAT_MSG_SYSTEM", m) end
local chat = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m)
  m = m:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|A.-|a", "[icon]"):gsub("|T.-|t", "[icon]")
  chat[#chat + 1] = m
  print("CHAT", m)
end }
local function said(pat) for _, m in ipairs(chat) do if m:find(pat, 1, true) then return true end end return false end
local function check(label, ok)
  print(label, ok and "ok" or "FEHLER")
  if not ok then error(label) end
end
local function res(id, name, roles)
  results[id] = { leaderName = name, numMembers = 1, age = 5 + id, activityIDs = { 10 }, isDelisted = false, hasSelf = false,
    generalPlaystyle = 2, p = { lfgRoles = roles, level = 34, classFilename = "MAGE" } }
end
local function click() rawget(WorldFrame, "_scripts").OnMouseDown() end

-- Jedes Szenario mit frisch geladenem Add-on und leerer Gruppe
local ns, E, db
local function fresh()
  for i = #frames, 1, -1 do frames[i] = nil end
  _G.AutoGroupFinderDB, _G.AutoGroupFinderCharDB = nil, nil
  _G.LibStub = nil -- Bibliotheken wie beim ersten Laden (Broker-Datenquelle neu anlegen)
  for k in pairs(results) do results[k] = nil end
  for k in pairs(roleOf) do roleOf[k] = nil end
  for i = #invites, 1, -1 do invites[i] = nil end
  for i = #setCalls, 1, -1 do setCalls[i] = nil end
  for i = #chat, 1, -1 do chat[i] = nil end
  for i = #party, 1, -1 do party[i] = nil end
  SETROLE_OK, LISTED = true, false
  ns = {}
  for line in io.lines(arg[1] .. "/AutoGroupFinder.toc") do
    local file = line:match("^%s*([^#%s][^%s]*%.lua)%s*$")
    if file then assert(loadfile(arg[1] .. "/" .. (file:gsub("\\", "/"))))("AutoGroupFinder", ns) end
  end
  fire("ADDON_LOADED", "AutoGroupFinder"); fire("PLAYER_LOGIN")
  E, db = ns.env, AutoGroupFinderDB
  db.playstyle, db.view, db.onboarded = 2, "activities", 99
  AutoGroupFinderCharDB.myRoles = { HEALER = true, DAMAGER = true }
end



-- Grundsatz: Das Add-on zeigt mindestens, was Blizzards Gruppensuche zeigt. Rollenbedarf, Spielweise und Stufe
-- bestimmen Reihenfolge und automatische Einladungen, verstecken aber niemanden. Ausgeblendet werden nur bewusst
-- Gesperrte (gesperrt, „nie wieder“, ignoriert, Abkühlzeit), wer schon in der Gruppe ist und offene Einladungen.
-- Quests & Zones (116) mit einer Aktivität wie im Spiel: „Hinterlands“, Stufe 38–54, ohne feste Größe
local origAvail, origInfo, origCats = C_LFGList.GetAvailableActivities, C_LFGList.GetActivityInfoTable, C_LFGList.GetAvailableCategories
C_LFGList.GetAvailableCategories = function() return { 2, 116 } end
C_LFGList.GetAvailableActivities = function(cat, gid) if cat == 116 then return gid == 0 and { 20 } or (gid and {} or { 20 }) end return origAvail(cat, gid) end
C_LFGList.GetAvailableActivityGroups = function(cat) if cat == 116 then return {} end return { 100 } end
C_LFGList.GetActivityInfoTable = function(id)
  if id == 20 then return { fullName = "Hinterlands", shortName = "Hinterlands", minLevelSuggestion = 38, maxLevelSuggestion = 54, maxNumPlayers = 0, orderIndex = 0 } end
  return origInfo(id)
end
local function resA(id, name, roles, act, extra)
  res(id, name, roles)
  results[id].activityIDs = { act or 10 }
  for k, v in pairs(extra or {}) do if k == "level" then results[id].p.level = v else results[id][k] = v end end
end
-- Was Blizzards Liste für die gesuchten Aktivitäten an Einzelspielern zeigt (ohne dich, ohne Abgemeldete)
local function blizzard(act)
  local t = {}
  for _, r in pairs(results) do
    if not r.isDelisted and not r.hasSelf and r.numMembers == 1 and r.activityIDs[1] == act then t[#t + 1] = r.leaderName end
  end
  table.sort(t)
  return t
end
local function ours()
  local t = {}
  for _, c in ipairs(E.candidates) do t[c.name] = c end
  return t
end
local function parity(label, act, except)
  local have, missing = ours(), {}
  -- offene Einladungen stehen bei „Eingeladen“, nicht in der Liste (gewollt)
  for _, n in ipairs(blizzard(act)) do if not have[n] and not (except or {})[n] and not E.pending[n] then missing[#missing + 1] = n end end
  check(label .. (#missing > 0 and (" – fehlt: " .. table.concat(missing, ",")) or ""), #missing == 0)
end
local function search()
  click(); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
end
local function invited(n) for _, x in ipairs(invites) do if x == n then return true end end return false end

print("== Volle Gruppe (Dungeon): Blizzard zeigt weiter Spieler, wir auch – eingeladen wird niemand")
fresh()
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
party[1], party[2], party[3], party[4] = "T", "H", "D1", "D2"
roleOf.T, roleOf.H, roleOf.D1, roleOf.D2 = "TANK", "HEALER", "DAMAGER", "DAMAGER"
fire("GROUP_ROSTER_UPDATE")
resA(1, "Dps1", { dps = true }); resA(2, "Dps2", { dps = true }); resA(3, "Heal1", { healer = true })
db.page = 2; E.Rebuild()
C_LFGList.Search(2, 0, 0, nil, false, nil, { 10 }); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
parity("alle Einzelspieler wie bei Blizzard", 10)
check("niemand eingeladen", #invites == 0)

print("== Andere Spielweise und zu niedrige Stufe: sichtbar, aber nicht automatisch eingeladen")
fresh()
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
db.samePlaystyle, db.levelCheck = true, true -- beide Optionen an (Standard: Spielweise aus, Stufe an)
resA(1, "Style", { dps = true }, 10, { generalPlaystyle = 1 })
resA(2, "Low", { dps = true }, 10, { level = 20 })
resA(3, "Good", { dps = true }, 10)
resA(4, "Bad", { dps = true }, 10); db.blocked.Bad = true
E.StartQueue(); search()
parity("alle außer dem Gesperrten wie bei Blizzard", 10, { Bad = true })
check("Gesperrter bleibt ausgeblendet (gewollt)", not ours().Bad)
check("passender Schaden eingeladen", invited("Good"))
check("andere Spielweise nicht automatisch eingeladen", not invited("Style"))
check("zu niedrige Stufe nicht automatisch eingeladen", not invited("Low"))

print("== Quests & Zones mit bestehender Gruppe: Spieler sichtbar (Fall „ZF-Hammer“, Hinterlands)")
fresh()
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
db.category, db.view = 116, "activities"
AutoGroupFinderCharDB.activities[20] = true
party[1] = "Ena"; roleOf.Ena = "DAMAGER"; fire("GROUP_ROSTER_UPDATE")
resA(1, "QuestTank", { tank = true }, 20, { level = 45 }); resA(2, "QuestDps", { dps = true }, 20, { level = 47 })
db.page = 2
C_LFGList.Search(116, 0, 0, nil, false, nil, { 20 }); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
parity("alle Einzelspieler wie bei Blizzard", 20)

-- Gruppen-Einträge (mehr als 1 Spieler): Blizzard listet sie mit; bei uns in einem eigenen, einklappbaren Bereich,
-- getrennt von den Einzelspielern und unabhängig von deiner Rolle und davon, ob du schon in einer Gruppe bist.
local function blizzardGroups(act)
  local t = {}
  for _, r in pairs(results) do
    if not r.isDelisted and not r.hasSelf and r.numMembers > 1 and r.activityIDs[1] == act then t[#t + 1] = r.leaderName end
  end
  table.sort(t)
  return t
end
local function groupParity(label, act)
  local have, missing = {}, {}
  for _, o in ipairs(E.groupOffers) do have[o.name] = true end
  for _, o in ipairs(E.groupListings or {}) do have[o.name] = true end
  for _, n in ipairs(blizzardGroups(act)) do if not have[n] then missing[#missing + 1] = n end end
  check(label .. (#missing > 0 and (" – fehlt: " .. table.concat(missing, ",")) or ""), #missing == 0)
end
local function shownRow(key)
  for _, r in ipairs(E.listRows) do if r.key == key and rawget(r, "_shown") then return r end end
end

print("== Gruppen-Einträge: alle wie bei Blizzard, auch als Schaden in einer Gruppe")
fresh()
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
party[1] = "Ena"; roleOf.Ena = "DAMAGER"; fire("GROUP_ROSTER_UPDATE")
resA(1, "Solo", { dps = true })
resA(2, "GroupLead", { dps = true }, 10, { numMembers = 3 })
resA(3, "BigGroup", { tank = true }, 10, { numMembers = 4 })
resA(4, "Gone", { dps = true }, 10, { numMembers = 2, isDelisted = true })
db.page = 2
C_LFGList.Search(2, 0, 0, nil, false, nil, { 10 }); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
groupParity("alle Gruppen-Einträge wie bei Blizzard", 10)
check("Gruppen stehen nicht bei den Einzelspielern", not ours().GroupLead and not ours().BigGroup)
check("abgemeldete Gruppe fehlt (wie bei Blizzard)", not shownRow("group:Gone"))
check("Bereich ist standardmäßig eingeklappt", db.foldGroups ~= false)
E.win:Show(); E.UpdateFound()
local head = shownRow("head:allgroups")
check("Überschrift des Bereichs ist da", head ~= nil)
check("eingeklappt: keine Gruppenzeilen", not shownRow("group:GroupLead"))
check("Kopfzeile zeigt auch eingeklappt die Anzahl", (rawget(head.head, "_text") or ""):find("(2)", 1, true))
rawget(head, "_scripts").OnClick(head, "LeftButton")
check("Klick klappt auf und wird gemerkt", db.foldGroups == false)
check("aufgeklappt: Gruppenzeilen sichtbar", shownRow("group:GroupLead") and shownRow("group:BigGroup"))

print("== Allein als Heiler: Gruppe ohne Heiler bleibt oben („brauchen dich“), die anderen im Bereich, keine doppelt")
fresh()
AutoGroupFinderCharDB.myRoles = { HEALER = true }
resA(1, "NeedsHeal", { tank = true }, 10, { numMembers = 3 })
resA(2, "HasHeal", { dps = true }, 10, { numMembers = 2 })
C_LFGList.GetSearchResultMemberCounts = function(id) return id == 2 and { TANK = 0, HEALER = 1, DAMAGER = 1 } or { TANK = 1, HEALER = 0, DAMAGER = 2 } end
db.page = 2
C_LFGList.Search(2, 0, 0, nil, false, nil, { 10 }); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
groupParity("alle Gruppen-Einträge wie bei Blizzard", 10)
local offered, listed = {}, {}
for _, o in ipairs(E.groupOffers) do offered[o.name] = true end
for _, o in ipairs(E.groupListings or {}) do listed[o.name] = true end
check("Gruppe ohne Heiler bei „brauchen dich“", offered.NeedsHeal)
check("… und nicht doppelt im Bereich", not listed.NeedsHeal)
check("Gruppe mit Heiler im Bereich", listed.HasHeal and not offered.HasHeal)
C_LFGList.GetSearchResultMemberCounts = nil

-- Gruppengröße außerhalb von Dungeons (Quests & Zones): Standard 5, oben im Fenster einstellbar. Ist die Gruppe
-- schon so groß, startet keine Suche – das muss sichtbar sein und auf die Einstellung zeigen.
print("== Quests & Zones: Standardgröße 5, einstellbar, Hinweis bei schon voller Gruppe")
fresh()
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
db.category, db.view = 116, "activities"
AutoGroupFinderCharDB.activities[20] = true
check("Standardgröße 5 (aus der Aktivität abgeleitet, ohne eigene Angabe)", (E.Target()) == 5 and E.GroupSetup(116).auto)
E.SetGroupSetup(116, "size", 2)
check("Größe einstellbar (2) und gespeichert, nicht mehr „Auto“", (E.Target()) == 2 and db.groupSetup[116].size == 2 and not E.GroupSetup(116).auto)
party[1] = "Ena"; roleOf.Ena = "DAMAGER"; fire("GROUP_ROSTER_UPDATE")
E.UpdateHereBar()
check("Hinweis an der Größe: Gruppe schon voll", E.groupBar.warn and rawget(E.groupBar.warn, "_shown") and (rawget(E.groupBar.warn.text, "_text") or ""):find("2/2", 1, true))
E.StartQueue()
check("Chat zeigt auf die Größe statt „keine Rolle mehr“", said(E.T.GROUP_LABEL) and not said(E.T.CHAT_NO_ROLE))
E.SetGroupSetup(116, "size", 4)
E.UpdateHereBar()
check("Hinweis weg, sobald die Größe reicht", not rawget(E.groupBar.warn, "_shown"))
E.SetGroupSetup(116, "size", nil)
check("zurück auf „Auto“: wieder 5", (E.Target()) == 5 and E.GroupSetup(116).auto)

-- Der Text im Größen-Feld folgt der tatsächlichen Größe, auch wenn sie sich ohne das Menü ändert:
-- beim Wechsel der Kategorie und wenn eine andere Aktivitätsauswahl die Auto-Größe ändert.
print("== Größen-Feld zeigt immer die gültige Größe")
fresh()
C_LFGList.GetAvailableCategories = function() return { 2, 116, 120 } end
local avail116 = C_LFGList.GetAvailableActivities
C_LFGList.GetAvailableActivities = function(cat, gid) if cat == 120 then return (gid or 0) == 0 and { 30, 31 } or {} end return avail116(cat, gid) end
C_LFGList.GetAvailableActivityGroups = function(cat) if cat == 116 or cat == 120 then return {} end return { 100 } end
local info116 = C_LFGList.GetActivityInfoTable
C_LFGList.GetActivityInfoTable = function(id)
  if id == 30 then return { fullName = "Zul'Gurub", shortName = "Zul'Gurub", minLevelSuggestion = 0, maxLevelSuggestion = 0, maxNumPlayers = 20, orderIndex = 0 } end
  if id == 31 then return { fullName = "Molten Core", shortName = "Molten Core", minLevelSuggestion = 0, maxLevelSuggestion = 0, maxNumPlayers = 40, orderIndex = 0 } end
  return info116(id)
end
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
AutoGroupFinderCharDB.activities[20], AutoGroupFinderCharDB.activities[30], AutoGroupFinderCharDB.activities[31] = true, true, true
db.category, db.view = 116, "activities"
E.OpenWindow(); E.ShowPage(1)
local function sizeText() return ((rawget(E.groupBar.size, "_text") or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
E.SetGroupSetup(116, "size", 3); E.groupBar.size:GenerateMenu() -- Auswahl im Menü
check("Quests: gewählte Größe 3 angezeigt", sizeText() == E.T.N_PLAYERS:format(3))
db.category = 120; E.Rebuild() -- Klick auf die Karte „Schlachtzüge“
check("Schlachtzüge: Feld zeigt „40 (Auto)“ statt der 3 aus Quests (" .. sizeText() .. ")",
  sizeText() == E.T.N_PLAYERS:format(40) .. " (" .. E.T.SIZE_AUTO .. ")")
E.SetPicked({ { id = 31 } }, false) -- Molten Core abgewählt: Auto-Größe sinkt auf 20
check("Auto-Größe folgt der Auswahl: „20 (Auto)“ (" .. sizeText() .. ")",
  (E.Target()) == 20 and sizeText() == E.T.N_PLAYERS:format(20) .. " (" .. E.T.SIZE_AUTO .. ")")
db.category = 116; E.Rebuild()
check("zurück bei Quests: wieder die gespeicherte 3 (" .. sizeText() .. ")", sizeText() == E.T.N_PLAYERS:format(3))
C_LFGList.GetAvailableActivities, C_LFGList.GetActivityInfoTable = avail116, info116
print("finder-parity: alles ok")
