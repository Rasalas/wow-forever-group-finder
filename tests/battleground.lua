-- Schlachtfelder gehören nicht in den Verlauf. Nachgestellt nach dem Fall vom 03.12.: Rasa ging aus Darnassus
-- in Arathi Basin; der Verlauf zeigte danach vier „Darnassus“-Gruppen mit 14–29 Spielern.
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
-- Gruppen wie im Client: Heimgruppe (party) und Instanzgruppe (Schlachtfeld-Schlachtzug) getrennt
LE_PARTY_CATEGORY_HOME, LE_PARTY_CATEGORY_INSTANCE = 1, 2
local raid = {}
RAID, INST, KIND = false, false, "none"
ZONE = "Darnassus"
function IsInRaid() return RAID end
function IsInInstance() return INST, KIND end
function GetRealZoneText() return ZONE end
function GetUnitName(u, _)
  if u == "player" then return "Me" end
  local n = tonumber(u:match("%d+"))
  if u:find("^raid") then return raid[n] end
  return party[n]
end
function GetNumGroupMembers() if RAID then return #raid + 1 end return #party > 0 and #party + 1 or 0 end
function IsInGroup(cat)
  if cat == LE_PARTY_CATEGORY_HOME then return #party > 0 end
  if cat == LE_PARTY_CATEGORY_INSTANCE then return #raid > 0 end
  return #party > 0 or #raid > 0
end
local function check(label, ok)
  print(label, ok and "ok" or "FEHLER")
  if not ok then error(label) end
end
local ns, E, char
local function bg(n, prefix) for i = 1, 40 do raid[i] = i <= n and (prefix or "Bg") .. i or nil end end
local function load(history)
  for i = #frames, 1, -1 do frames[i] = nil end
  for i = #party, 1, -1 do party[i] = nil end
  bg(0); RAID, INST, KIND, ZONE = false, false, "none", "Darnassus"
  _G.LibStub = nil
  _G.AutoGroupFinderDB, _G.AutoGroupFinderCharDB = nil, history and { history = history } or nil
  ns = {}
  for line in io.lines(arg[1] .. "/AutoGroupFinder.toc") do
    local file = line:match("^%s*([^#%s][^%s]*%.lua)%s*$")
    if file then assert(loadfile(arg[1] .. "/" .. (file:gsub("\\", "/"))))("AutoGroupFinder", ns) end
  end
  fire("ADDON_LOADED", "AutoGroupFinder"); fire("PLAYER_LOGIN")
  E, char = ns.env, AutoGroupFinderCharDB
end

print("== Schlachtfeld allein aus Darnassus: kein Eintrag")
load()
-- Anmeldung angenommen: Instanzgruppe steht, du bist noch in Darnassus
RAID = true; bg(14); fire("GROUP_ROSTER_UPDATE")
check("in Darnassus mit Schlachtfeld-Gruppe: kein Eintrag", #char.history == 0)
-- drin in Arathi Basin
INST, KIND, ZONE = true, "pvp", "Arathi Basin"; fire("PLAYER_ENTERING_WORLD"); bg(15); fire("GROUP_ROSTER_UPDATE")
now = now + 900; bg(14, "Other"); fire("GROUP_ROSTER_UPDATE")
check("im Schlachtfeld: kein Eintrag", #char.history == 0)
-- zurück in Darnassus, kurz noch in der Instanzgruppe, dann raus
INST, KIND, ZONE = false, "none", "Darnassus"; fire("PLAYER_ENTERING_WORLD"); fire("GROUP_ROSTER_UPDATE")
now = now + 10; RAID = false; bg(0); fire("GROUP_ROSTER_UPDATE")
check("danach: kein Eintrag", #char.history == 0)

print("== Mit Freunden (Heimgruppe) ins Schlachtfeld: Eintrag bleibt bei den Freunden")
party[1], party[2] = "Friend1", "Friend2"; fire("GROUP_ROSTER_UPDATE")
check("Gruppe mit Freunden aufgezeichnet", #char.history == 1 and #char.history[1].members == 2)
RAID = true; bg(14); INST, KIND, ZONE = true, "pvp", "Arathi Basin"; fire("PLAYER_ENTERING_WORLD"); fire("GROUP_ROSTER_UPDATE")
now = now + 600; fire("GROUP_ROSTER_UPDATE")
RAID = false; bg(0); INST, KIND, ZONE = false, "none", "Darnassus"; fire("PLAYER_ENTERING_WORLD"); fire("GROUP_ROSTER_UPDATE")
check("Schlachtfeld-Spieler nicht im Eintrag", #char.history == 1 and #char.history[1].members == 2)

print("== Aufräumen beim Laden: Schlachtfeld-Einträge weg, echte Gruppen bleiben")
local function m(name, j, l) return { name = name, role = "DAMAGER", joined = j, left = l } end
local function bgEntry(t)
  local e = { t = t, ended = t + 1800, name = "Darnassus", members = {}, runs = { { name = "Darnassus", world = true, enter = t, exit = t + 1800, kills = 0, wipes = 0, bosses = {} } } }
  for i = 1, 14 do e.members[i] = m("Bg" .. i, t) end
  return e
end
local quest = { t = 1000, ended = 4000, name = "Stranglethorn Vale", members = {
  m("A", 1000, 1500), m("B", 1000, 1600), m("C", 1100, 1700), m("D", 1200, 2000), m("E", 1600, nil), m("F", 1700, nil) },
  runs = { { name = "Stranglethorn Vale", world = true, enter = 1000, exit = 4000, kills = 0, wipes = 0, bosses = {} } } }
local dungeon = { t = 500, ended = 900, name = "Zul'Farrak", instance = true, kind = "party", members = {
  m("T", 500), m("H", 500), m("D1", 500), m("D2", 500, 600), m("D3", 600) }, runs = {} }
load({ bgEntry(9000), quest, bgEntry(5000), dungeon })
check("zwei Schlachtfeld-Einträge entfernt", #char.history == 2)
check("Questgruppe (6 nacheinander, nie mehr als 4 gleichzeitig) bleibt", char.history[1].name == "Stranglethorn Vale")
check("Dungeon bleibt", char.history[2].name == "Zul'Farrak")
print("battleground: alles ok")
