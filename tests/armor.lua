-- Gleiche Rüstungstypen und Klassen nach hinten sortieren (weniger Streit um Beute), ohne zu warten.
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


-- Klassen und Stufen je Spieler; du bist Druide (Leder) auf Stufe 38 (Test-Dungeons: Stufe 33–41)
local classOf, levelOf = { Me = "DRUID" }, { Me = 38 }
function UnitClass(u) local n = GetUnitName(u) local c = classOf[n] or "MAGE" return c, c end
function UnitLevel(u) return levelOf[GetUnitName(u)] or 50 end
local function resC(id, name, roles, class, level)
  res(id, name, roles)
  results[id].p.classFilename, results[id].p.level = class, level
  classOf[name], levelOf[name] = class, level
end
local function invited(n) for _, x in ipairs(invites) do if x == n then return true end end return false end
-- Reihenfolge der Schaden-Kandidaten, ohne einzuladen
local function order()
  db.autoInvite = false
  AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
  E.StartQueue()
  click()
  fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
  local t = {}
  for _, c in ipairs(E.candidates) do if c.role == "DAMAGER" then t[#t + 1] = c.name end end
  return table.concat(t, ",")
end
local function eq(label, got, want)
  print(label, got, got == want and "ok" or ("FEHLER, erwartet " .. want))
  if got ~= want then error(label) end
end

print("== Rüstungstyp und Klasse wie du (Druide, Leder) kommen nach hinten, auch wenn der Eintrag neuer ist")
fresh()
-- id klein = Eintrag neuer (sonst gilt: Neueste zuerst)
resC(1, "Druid", { dps = true }, "DRUID", 38)   -- gleiche Klasse: Abzug 3
resC(2, "Rogue", { dps = true }, "ROGUE", 38)   -- gleiche Rüstung: Abzug 1
resC(3, "Hunter", { dps = true }, "HUNTER", 45) -- Schwere Rüstung (ab 40): kein Abzug
eq("Reihenfolge:", order(), "Hunter,Rogue,Druid")

print("== Rüstungstyp nach Stufe: Schamane unter 40 trägt Leder, ab 40 Schwere Rüstung")
fresh()
resC(1, "Sham35", { dps = true }, "SHAMAN", 35); resC(2, "Sham45", { dps = true }, "SHAMAN", 45)
eq("Reihenfolge:", order(), "Sham45,Sham35")

print("== Offene Einladungen zählen mit: zweiter Stoffträger hinter einem Leder- oder Platten-Spieler")
fresh()
resC(1, "Tank", { tank = true }, "WARRIOR", 40); resC(2, "Heal", { healer = true }, "PRIEST", 38)
resC(3, "Mage", { dps = true }, "MAGE", 38); resC(4, "Lock", { dps = true }, "WARLOCK", 38)
resC(5, "Pala", { dps = true }, "PALADIN", 38) -- Schwere Rüstung unter 40
AutoGroupFinderCharDB.myRoles = { DAMAGER = true }
E.StartQueue(); click(); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
eq("Einladungen der Reihe nach, sofort:", table.concat(invites, ","), "Tank,Heal,Pala,Mage")

print("== Freunde gehen vor")
fresh()
resC(1, "Rogue", { dps = true }, "ROGUE", 38); resC(2, "Hunter", { dps = true }, "HUNTER", 45)
results[1].numCharFriends = 1
eq("Reihenfolge:", order(), "Rogue,Hunter")

print("== Ohne „Klassen mischen“ nur nach Alter des Eintrags")
fresh()
db.mixClasses = false
resC(1, "Druid", { dps = true }, "DRUID", 38); resC(2, "Hunter", { dps = true }, "HUNTER", 45)
eq("Reihenfolge:", order(), "Druid,Hunter")
-- Du (Druide, Leder) als Heiler: drei Schaden-Plätze frei; eingeladen wird in einem Durchgang
local function healerRun()
  AutoGroupFinderCharDB.myRoles = { HEALER = true }
  E.StartQueue(); click(); fire("LFG_LIST_SEARCH_RESULTS_RECEIVED")
  return table.concat(invites, ",")
end

print("== Drei Schaden in einem Durchgang: verschiedene Rüstung statt drei Stoffträger")
fresh()
-- die Stoffträger haben die neuesten Einträge, nach Alter allein kämen alle drei zuerst
resC(1, "Mage1", { dps = true }, "MAGE", 38); resC(2, "Lock", { dps = true }, "WARLOCK", 38); resC(3, "Mage2", { dps = true }, "MAGE", 38)
resC(4, "Warrior", { dps = true }, "WARRIOR", 45); resC(5, "Rogue", { dps = true }, "ROGUE", 38); resC(6, "Hunter", { dps = true }, "HUNTER", 45)
eq("Einladungen:", healerRun(), "Mage1,Warrior,Hunter")

print("== Abzug steigt mit jedem Träger: der dritte Stoffträger kommt hinter Leder wie du")
fresh()
resC(1, "Mage", { dps = true }, "MAGE", 38); resC(2, "Lock", { dps = true }, "WARLOCK", 38); resC(3, "Priest", { dps = true }, "PRIEST", 38)
resC(4, "Rogue", { dps = true }, "ROGUE", 38)
eq("Einladungen:", healerRun(), "Mage,Lock,Rogue")

print("== Nur Stoffträger da: trotzdem eingeladen")
fresh()
resC(1, "Mage", { dps = true }, "MAGE", 38); resC(2, "Lock", { dps = true }, "WARLOCK", 38); resC(3, "Priest", { dps = true }, "PRIEST", 38)
eq("Einladungen:", healerRun(), "Mage,Lock,Priest")
print("armor: alles ok")
