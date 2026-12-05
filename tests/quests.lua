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
local function dummy()
  return setmetatable({}, { __index = function(t, k)
    if ({ checkButton = 1, Icon = 1, ScrollBar = 1, CloseButton = 1, SetCustomOnMouseUpHandler = 1, cycle = 1, SetChecked = (rawget(t, "_isTab") and 1 or nil) })[k] then return nil end
    if NUM[k] then return function() return NUM[k] end end
    if k == "IsShown" then return function() return rawget(t, "_shown") end end
    -- Wie Blizzards DropdownButton: Menü sofort aufbauen, wenn der Knopf gezeigt ist
    if k == "SetupMenu" then return function(self, gen) rawset(self, "_menu", gen); if rawget(self, "_shown") then gen(self, dummy()) end end end
    if k == "GenerateMenu" then return function(self) local g = rawget(self, "_menu"); if g then g(self, dummy()) end end end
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
function GetUnitName(u) return party[tonumber(u:match("%d+"))] end
function GetNumGroupMembers() return #party > 0 and #party + 1 or 0 end
function IsInGroup() return #party > 0 end
function UnitIsGroupLeader() return true end
function UnitIsGroupAssistant() return false end
function UnitGroupRolesAssigned() return "NONE" end
function InCombatLockdown() return false end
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

local function res(id, name, roles, age, extra)
  local r = { leaderName = name, numMembers = 1, age = age, activityIDs = { 10 }, isDelisted = false, hasSelf = false,
    p = { lfgRoles = roles, level = 34, classFilename = "MAGE" } }
  for k, v in pairs(extra or {}) do r[k] = v end
  results[id] = r
end
local ns = {}
-- Dateien in der Reihenfolge der .toc laden, wie WoW es tut
for line in io.lines(arg[1] .. "/AutoGroupFinder.toc") do
  local file = line:match("^%s*([^#%s][^%s]*%.lua)%s*$")
  if file then assert(loadfile(arg[1] .. "/" .. (file:gsub("\\", "/"))))("AutoGroupFinder", ns) end
end
fire("ADDON_LOADED", "AutoGroupFinder"); fire("PLAYER_LOGIN")
-- Seltene Rollen zuerst: Schaden wartet, bis Tank und Heiler beigetreten sind
local db = AutoGroupFinderDB
local E = ns.env
db.playstyle, db.view = 2, "activities"
local seenInv = 0
local function newInvites()
  local t = {}
  for i = seenInv + 1, #invites do t[#t + 1] = invites[i] end
  seenInv = #invites
  return #t > 0 and table.concat(t, ",") or "-"
end
local function check(label, got, want)
  print(label, got, got == want and "ok" or ("FEHLER, erwartet " .. want))
  if got ~= want then error(label .. ": " .. got .. " statt " .. want) end
end

-- Kategorien wie in WoW Forever: Quests & Zones (Zonen ohne Größe), Custom (eine Aktivität)
local ACTS = { [856] = { "Dun Morogh", 1, 14, 116 }, [857] = { "Loch Modan", 8, 24, 116 }, [862] = { "Redridge Mountains", 13, 30, 116 },
  [859] = { "Stranglethorn Vale", 28, 50, 116 }, [1064] = { "Custom", 0, 0, 120 } }
C_LFGList.GetAvailableCategories = function() return { 2, 116, 120 } end
C_LFGList.GetLfgCategoryInfo = function(c) return { name = ({ [2] = "Dungeons", [116] = "Quests & Zones", [120] = "Custom" })[c], autoChooseActivity = c == 120 or nil } end
C_LFGList.GetAvailableActivityGroups = function(c) return c == 116 and { 295 } or (c == 2 and { 100 } or {}) end
C_LFGList.GetAvailableActivities = function(c, gid)
  if c == 2 then if gid == 0 then return { 13 } end if gid == 100 then return { 10, 11, 12 } end return { 10, 11, 12, 13 } end
  local out = {}
  for id, a in pairs(ACTS) do if a[4] == c and (gid == nil or (c == 116 and gid == 295) or (c == 120 and gid == 0)) then out[#out + 1] = id end end
  table.sort(out)
  return out
end
local dungeonInfo = C_LFGList.GetActivityInfoTable
C_LFGList.GetActivityInfoTable = function(id)
  local a = ACTS[id]
  if not a then return dungeonInfo(id) end
  return { fullName = a[1], shortName = a[1], minLevelSuggestion = a[2], maxLevelSuggestion = a[3], maxNumPlayers = 0, orderIndex = 0 }
end
local function quest(id, name, roles) res(id, name, roles, 10 + id, { generalPlaystyle = 2, activityIDs = { 859 } }) end

print("== Quests: zu zweit, Rolle egal")
db.category = 116
E.Rebuild()
local size, need = E.Target()
check("1) Standard fünf Spieler (Auto, wie Dungeons; bis 05.12. zwei):", size, 5)
E.SetGroupSetup(116, "size", 2) -- von Hand zu zweit
size, need = E.Target()
check("2) Rolle egal:", need.any, 2)
E.StartQueue()
for k in pairs(results) do results[k] = nil end
quest(1, "Dd1", { dps = true }); quest(2, "Dd2", { dps = true }); quest(3, "Tank1", { tank = true })
fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
check("3) Genau einer eingeladen, egal welche Rolle:", select(2, newInvites():gsub(",", ",")) + 1, 1)
check("4) Kein weiterer Platz:", E.Slots().any, 1)
check("4b) Offen nichts mehr:", select(2, E.Slots()).any, 0)
E.StopQueue()
SlashCmdList.AUTOGROUPFINDER("reset")
newInvites()

print("== Quests: drei Spieler mit Tank und Heiler")
E.SetGroupSetup(116, "size", 3)
E.SetGroupSetup(116, "any", false)
size, need = E.Target()
check("5) drei Spieler:", size, 3)
check("6) feste Rollen:", need.TANK .. need.HEALER .. need.DAMAGER, "111")
E.SetGroupSetup(116, "size", nil)
E.SetGroupSetup(116, "any", nil)

print("== Custom: eine Aktivität, immer gewählt")
db.category = 120
AutoGroupFinderCharDB.activities[1064] = false -- früher abgewählt: zählt trotzdem
E.Rebuild()
local _, ids = E.SearchActivities()
check("7) Custom gesucht:", table.concat(ids, ","), "1064")
check("8) fünf Spieler, Rolle egal:", (E.Target()) .. "," .. tostring(select(2, E.Target()).any), "5,5")
AutoGroupFinderFrame:Show(); E.UpdateUI()
check("9) Leiste Gruppe sichtbar:", E.groupBar:IsShown(), true)
check("10) kein Leerhinweis:", rawget(E.emptyText, "_text"), "")
db.category = 116
check("10b) Menüs bauen ohne Fehler:", pcall(E.RefreshMenus), true)
db.category = 2
E.Rebuild(); E.UpdateUI()
check("11) Dungeons: keine Leiste:", E.groupBar:IsShown(), false)

print("== Quests im Log wählen die Zone vor")
local LOG = { { title = "Loch Modan", isHeader = true }, { title = "Ironband's Excavation" }, { title = "Excavation Progress Report" },
  { title = "Gnomeregan", isHeader = true }, { title = "Data Rescue" } }
C_QuestLog = { GetNumQuestLogEntries = function() return #LOG end, GetInfo = function(i) return LOG[i] end }
for k in pairs(AutoGroupFinderCharDB.activities) do AutoGroupFinderCharDB.activities[k] = nil end
db.category = 116
fire("QUEST_LOG_UPDATE")
E.Rebuild()
local _, qids = E.SearchActivities()
check("12) Nur die Zone mit Quests (auch unter der Stufe):", table.concat(qids, ","), "857")
local loch
for _, e in ipairs(E.ActivityTree().all) do if e.id == 857 then loch = e end end
check("13) Quests der Zone bekannt:", loch and #loch.quests, 2)
LOG = {}
fire("QUEST_LOG_UPDATE")
E.Rebuild()
_, qids = E.SearchActivities()
check("14) Ohne Quests wieder nach Stufe:", table.concat(qids, ","), "859")


print("== Journal: Forevers Dungeons per Name")
local tier = 1 -- würde sich ändern, wenn das Add-on das Journal umschaltet
C_EncounterJournal = { GetInstanceForGameMap = function(m) return m == 90 and 231 or nil end }
EJ_GetNumTiers = function() return 2 end
EJ_GetCurrentTier = function() return tier end
EJ_SelectTier = function(t) tier = t end
EJ_GetInstanceByIndex = function(i, raid)
  local list = tier == 2 and not raid and { { 1301, "Dalaran" }, { 1302, "Hall of Thanes" } } or (tier == 1 and not raid and { { 231, "Gnomeregan" } }) or {}
  local e = list[i]
  if e then return e[1], e[2] end
end
check("17) bekannte Karte direkt:", E.JournalInstance(90), 231)
check("18) Forever-Dungeon: nichts, kein Umschalten:", E.JournalInstance(2959), nil)
check("19) Stufe unberührt:", tier, 1)

print("== Endboss aus den Spieldaten")
check("21) City of Dalaran:", E.ENCOUNTERS[2959][#E.ENCOUNTERS[2959]], 3303)
GetInstanceInfo = function() return "City of Dalaran", "party", 1, "Normal", 5, 0, false, 2959 end
check("22) LastBossID im Dungeon:", E.LastBossID(), 3303)
