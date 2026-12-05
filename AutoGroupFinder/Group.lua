local _, ns = ...
setfenv(1, ns.env) -- gemeinsamer, privater Namensraum aller Module (siehe Core.lua)

-- Gruppe und offene Plätze
-------------------------------------------------------------------------
-- Außerhalb von Dungeons: Größe und Rollen je Kategorie (Quests & Zones, Battlegrounds, Custom).
-- sizes = Auswahl oben im Fenster. Ohne eigene Wahl („Auto“) gilt die Größe der gewählten Aktivität,
-- ohne Angabe (Quests & Zones) 5 wie bei Dungeons; eine eigene Wahl wird je Kategorie gespeichert.
QUEST_CATEGORY = 116
GROUP_SETUP = {
  [116] = { any = true, sizes = { 2, 3, 4, 5 } },
  [118] = { any = true },
  [120] = { any = true, sizes = { 2, 3, 4, 5, 10, 20, 40 } },
}
function AutoSize()
  local _, _, maxPlayers = SearchActivities()
  return (maxPlayers and maxPlayers > 0) and maxPlayers or 5
end
-- → { size, auto (true = abgeleitet), any, sizes }
function GroupSetup(cat)
  local d = GROUP_SETUP[cat]
  if not d then return nil end
  local s = db.groupSetup[cat] or {}
  local any = s.any
  if any == nil then any = d.any end
  local size = s.size
  if size == 0 then size = nil end
  return { size = size or (d.sizes and AutoSize()), auto = size == nil and d.sizes ~= nil, any = any, sizes = d.sizes }
end
-- Gruppe außerhalb von Dungeons schon so groß wie eingestellt (oder größer)? Dann sucht nichts mehr;
-- gezeigt wird das an der Größe im Fenster, im Tooltip des Knopfs und im Chat beim Start. → have, size
function SizeFull(cat)
  local setup = GroupSetup(cat or CurrentCategory())
  if not setup or not setup.sizes or not IsInGroup() then return nil end
  local have = api.groupSize()
  if have >= setup.size then return have, setup.size end
end
function SetGroupSetup(cat, key, value)
  db.groupSetup[cat] = db.groupSetup[cat] or {}
  db.groupSetup[cat][key] = value
  Rebuild()
end

-- Tank und Heiler bei freier Größe: bis 5 je einer, darüber die Aufteilung der nächsten Größe anteilig
local function NeedFor(n)
  if n <= 5 then return { TANK = 1, HEALER = 1, DAMAGER = math.max(0, n - 2) } end
  local bucket = SizeBucket(n)
  local base, need = db.need[bucket] or DEFAULT_NEED[bucket], {}
  need.TANK = math.max(1, math.floor((base.TANK or 0) * n / bucket + 0.5))
  need.HEALER = math.max(1, math.floor((base.HEALER or 0) * n / bucket + 0.5))
  need.DAMAGER = math.max(0, n - need.TANK - need.HEALER)
  return need
end

-- size, need, cap; need.any = n heißt: n Spieler, Rolle egal
function Target()
  local cat, _, maxPlayers = SearchActivities()
  local setup = GroupSetup(cat)
  if setup then
    local n = setup.size or math.max(maxPlayers or 0, 5)
    return n, setup.any and { any = n } or NeedFor(n), n
  end
  local size = SizeBucket(maxPlayers)
  return size, db.need[size] or DEFAULT_NEED[size], math.max(maxPlayers or 0, 5)
end

function MemberKeys()
  local t = {}
  for _, m in ipairs(api.members()) do t[Key(m.name)] = m.unit end
  return t
end

-- Gibt die Belegung inklusive dir zurück und welche deiner Rollen du übernimmst:
-- die seltenste, die noch fehlt (Tank vor Heiler vor Schaden).
-- Eingeladene Rolle, bis das Add-on sie gesetzt hat; danach zählt die Rolle in der Gruppe,
-- damit ein Tausch per Rechtsklick aufs Porträt übernommen wird.
function MemberRole(k, unit)
  local asking = AskingRole and AskingRole(k)
  if asking then return asking end -- wird gerade gefragt: zählt in der vorausgewählten Rolle
  local actual = api.unitRole(unit)
  if roleQueue[k] == nil and (actual == "TANK" or actual == "HEALER" or actual == "DAMAGER") then return actual end
  return joined[k] or expired[k] or actual
end

-- skip: dieses Mitglied nicht mitzählen (Rollenwahl für jemanden, der gerade ohne uns dazukam)
function Filled(skip)
  local f = { TANK = 0, HEALER = 0, DAMAGER = 0 }
  for k, unit in pairs(MemberKeys()) do
    if k ~= skip then
      local r = MemberRole(k, unit)
      if r ~= "TANK" and r ~= "HEALER" then r = "DAMAGER" end -- ohne Rolle zählt als Schaden
      f[r] = f[r] + 1
    end
  end
  local _, need = Target()
  -- Selbst in Blizzards Gruppenanzeige gewechselt: das gilt, das Add-on setzt nicht dagegen
  local me = state.selfOverride
  if not me then
    for _, r in ipairs(ROLES) do
      if char.myRoles[r] and (need[r] or 0) - f[r] > 0 then me = r break end
    end
  end
  if not me then
    for _, r in ipairs(ROLES) do if char.myRoles[r] then me = r break end end
  end
  me = me or "DAMAGER"
  f[me] = f[me] + 1
  return f, me
end

-- rem = noch zu besetzen, open = davon noch ohne laufende Einladung
function Slots(skip)
  local _, need = Target()
  local f = Filled(skip)
  local rem, open = {}, {}
  if need.any then -- jede Rolle füllt denselben Rest
    local left = need.any - f.TANK - f.HEALER - f.DAMAGER
    rem.any = math.max(0, left)
    open.any = math.max(0, left - PendingCount())
    for _, r in ipairs(ROLES) do rem[r], open[r] = rem.any, open.any end
    return rem, open
  end
  for _, r in ipairs(ROLES) do
    rem[r] = math.max(0, (need[r] or 0) - f[r])
    open[r] = rem[r]
  end
  for _, p in pairs(pending) do if p.role then open[p.role] = math.max(0, open[p.role] - 1) end end
  return rem, open
end

function Composition()
  local _, need = Target()
  local f = Filled()
  local comp = {}
  for _, r in ipairs(ROLES) do
    local n = need.any and f[r] or need[r] or 0
    comp[r] = { math.min(f[r], n), n }
  end
  return comp
end

function AnyLeft(t)
  for _, r in ipairs(ROLES) do if t[r] > 0 then return true end end
  return false
end

function PendingCount()
  local n = 0
  for _ in pairs(pending) do n = n + 1 end
  return n
end

-- Eine Gruppe fasst 5; mehr erst nach dem Umwandeln in einen Schlachtzug.
function RoomLeft()
  local _, _, cap = Target()
  if not api.isRaid() then cap = math.min(cap, 5) end
  return cap - math.max(1, api.groupSize()) - PendingCount()
end

function NeedsRaid()
  local size = Target()
  return size > 5 and not api.isRaid() and api.groupSize() >= 5 and AnyLeft((Slots()))
end

function CanInvite() return api.canInvite() end

function RoleFor(c, open)
  for _, r in ipairs(ROLES) do
    if c.roles[r] and open[r] > 0 then return r end
  end
end

-- Seltene Rollen zuerst: reichlich vorhandene Rollen warten, bis die knappen beigetreten sind.
SCARCE_RATIO = 3  -- ab so vielen Kandidaten je offenem Platz gilt eine Rolle als reichlich vorhanden
SCARCE_WAIT = 180 -- so lange hält eine knappe Rolle ohne jeden Kandidaten die anderen höchstens auf

function Supply()
  local s = { TANK = 0, HEALER = 0, DAMAGER = 0 }
  for _, c in ipairs(candidates) do
    -- nur wer eingeladen werden darf (Spielweise und Stufe passen); fehlender Platz zählt nicht als Hindernis
    if c.hold ~= "level" and c.hold ~= "style" then
      for _, r in ipairs(ROLES) do if c.roles[r] then s[r] = s[r] + 1 end end
    end
  end
  return s
end

-- held = Rollen, die gerade nicht eingeladen werden; waiting = knappe Rollen, auf die sie warten
function HeldRoles()
  local held, waiting = {}, {}
  if not state.queued then return held, waiting end
  local rem, supply, now = Slots(), SupplyNow(), GetTime()
  if rem.any then return held, waiting end
  -- Streng (Option): ohne Tank in der Gruppe wartet jede andere Rolle, ohne Zeitlimit
  if db.tankFirst and rem.TANK > 0 and Filled().TANK == 0 then
    for _, r in ipairs(ROLES) do if r ~= "TANK" and rem[r] > 0 then held[r] = true end end
    return held, { "TANK" }
  end
  if not db.scarceFirst then return held, waiting end
  for _, r in ipairs(ROLES) do
    if rem[r] > 0 and supply[r] < SCARCE_RATIO * rem[r] then
      local last = math.max(state.lastSupply[r] or 0, state.queuedAt)
      if now - last < SCARCE_WAIT then waiting[#waiting + 1] = r end
    end
  end
  if #waiting > 0 then
    for _, r in ipairs(ROLES) do
      if rem[r] > 0 and supply[r] >= SCARCE_RATIO * rem[r] then held[r] = true end
    end
  end
  return held, waiting
end

-------------------------------------------------------------------------
-- Kandidaten aus den Suchergebnissen
-------------------------------------------------------------------------
ROLE_ORDER = { TANK = 1, HEALER = 2, DAMAGER = 3 }

-- Sprachfilter für die Suche (WowLocale-Struktur) oder nil für alle Sprachen
-- Bevorzugte Sprache: abwechselnd nur diese Spielsprache und alle suchen. Wer bei der gefilterten Suche
-- auftaucht, hat diese Spielsprache (state.langOf) und kommt innerhalb seiner Rolle zuerst dran.
-- Wer die Sprache spricht, aber einen anderen Client hat, ist nicht erkennbar und wird normal eingeladen.
function LanguageFilter()
  local pref = db.preferLang
  state.lastSearchLang = nil
  if not pref or pref == "none" then return nil end
  state.langToggle = not state.langToggle
  if not state.langToggle then return nil end
  state.lastSearchLang = pref
  local filter = {}
  for _, loc in ipairs(LANGUAGES) do filter[loc] = loc == pref end
  filter[pref] = true
  return filter
end

-- Angebot je Rolle; nach einer gefilterten Suche zählt das Angebot der letzten ungefilterten
function SupplyNow()
  return state.lastSearchLang and state.supplyAll or Supply()
end

function IsIgnoredName(name)
  if not (C_FriendList and C_FriendList.IsIgnored) then return false end
  local ok, ignored = pcall(C_FriendList.IsIgnored, name)
  return ok and ignored
end

function NewDemand() return { players = 0, groups = 0, TANK = 0, HEALER = 0, DAMAGER = 0 } end

-- Wer gerade wartet, täuscht: Beliebte Dungeons leeren sich schnell. Deshalb zählen wir,
-- wie viele verschiedene Spieler und Gruppen sich in den letzten 30 Minuten eingetragen haben.
POPULAR_WINDOW = 1800
function Popularity(activityID)
  local seenBy = db.popular[activityID]
  if not seenBy then return 0 end
  local n, cutoff = 0, time() - POPULAR_WINDOW
  for k, t in pairs(seenBy) do
    if t < cutoff then seenBy[k] = nil else n = n + 1 end
  end
  return n
end

-- Zonen der Dungeon-Eingänge (uiMapID) je Instanz (mapID der Aktivität); Namen kommen lokalisiert aus C_Map.
DUNGEON_ZONES = {
  [389] = { 1454 }, [36] = { 1436 }, [43] = { 1413 }, [33] = { 1421 }, [48] = { 1440 }, -- RFC, DM, WC, SFK, BFD
  [34] = { 1453 }, [90] = { 1426 }, [47] = { 1413 }, [189] = { 1420 }, [129] = { 1413 }, -- Verlies, Gnome, RFK, SM, RFD
  [70] = { 1418 }, [209] = { 1446 }, [349] = { 1443 }, [109] = { 1435 }, [429] = { 1444 }, -- Uld, ZF, Mara, ST, DM
  [230] = { 1428, 1427 }, [229] = { 1428, 1427 }, [329] = { 1423 }, [289] = { 1422 }, -- BRD, BRS, Strat, Scholo
  [409] = { 1428, 1427 }, [469] = { 1428, 1427 }, [249] = { 1445 }, [309] = { 1434 }, -- MC, BWL, Ony, ZG
  [509] = { 1451 }, [531] = { 1451 }, [533] = { 1423 }, -- AQ20, AQ40, Naxx
}
local nearCache = {}
-- Gebietsnamen je Nähe: 2 = Gebiet heißt wie der Dungeon (direkt am Eingang oder drin), 1 = Zone des Eingangs.
-- areaName ist das Gebiet wie auf der Minimap, vor Gnomeregan also „Gnomeregan“, in Kharanos „Kharanos“.
function NearNames(activityID)
  if nearCache[activityID] then return nearCache[activityID] end
  local names = {}
  local a = L.GetActivityInfoTable(activityID)
  if a and a.mapID then
    local inst = GetRealZoneText(a.mapID)
    for _, ui in ipairs(DUNGEON_ZONES[a.mapID] or {}) do
      local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(ui)
      if info and info.name then names[info.name] = 1 end
    end
    if inst and inst ~= "" then names[inst] = 2 end
  end
  nearCache[activityID] = names
  return names
end

-- Jede Minute: was älter ist als gebraucht, fliegt raus, damit lange Sitzungen nicht wachsen
function PruneState()
  local nowEpoch, now = time(), GetTime()
  for a, seenBy in pairs(db.popular) do
    for k, t in pairs(seenBy) do if t < nowEpoch - POPULAR_WINDOW then seenBy[k] = nil end end
    if next(seenBy) == nil then db.popular[a] = nil end
  end
  for k, l in pairs(state.listings) do if now - l.seenAt > 1800 then state.listings[k] = nil end end
  for k, t in pairs(seen) do if now - t > 7200 then seen[k] = nil; state.langOf[k] = nil end end
  for k, d in pairs(InviteInfo.byAddon) do if now - d.t > 600 then InviteInfo.byAddon[k] = nil end end
  for k, t in pairs(db.skipUntil) do if t <= nowEpoch then db.skipUntil[k] = nil end end
  for k, t in pairs(db.asked) do if t + ASK_COOLDOWN <= nowEpoch then db.asked[k] = nil end end
  Estimate.Prune()
end

-- Gruppen, denen genau deine seltene Rolle fehlt (nur Tank/Heiler, nur wenn du allein bist)
groupOffers = {}
-- Alle übrigen Gruppen-Einträge zu deiner Auswahl, wie Blizzard sie listet (eigener, einklappbarer Bereich)
groupListings = {}
ASK_COOLDOWN = 900 -- denselben Anführer frühestens nach 15 Minuten wieder anfragen

-- Gemischte Gruppe: weniger Streit um Beute. Abzug je Doppelung mit dir, den Mitgliedern und offenen
-- Einladungen: gleicher Rüstungstyp 1, gleiche Klasse zusätzlich 2 (insgesamt 3, da dieselbe Klasse auch
-- dieselbe Rüstung trägt). In der Sortierung (Rebuild) entscheidet das nach Freunden, „gerne wieder“,
-- Häufig-Verlasser, Sprache und Nähe, aber vor dem Alter des Eintrags; eingeladen wird der Reihe nach.
-- Wie in Classic: Jäger und Schamanen tragen erst ab Stufe 40 Schwere Rüstung (davor Leder),
-- Krieger und Paladine erst ab 40 Platte (davor Schwere Rüstung). Unbekannte Stufe zählt als ab 40.
ARMOR = { MAGE = "cloth", PRIEST = "cloth", WARLOCK = "cloth", ROGUE = "leather", DRUID = "leather",
  HUNTER = "mail", SHAMAN = "mail", WARRIOR = "plate", PALADIN = "plate" }
ARMOR_BELOW_40 = { HUNTER = "leather", SHAMAN = "leather", WARRIOR = "mail", PALADIN = "mail" }
function ArmorType(class, level)
  if not class then return nil end
  if level and level > 0 and level < 40 and ARMOR_BELOW_40[class] then return ARMOR_BELOW_40[class] end
  return ARMOR[class]
end
function GroupClasses()
  local classes, armor = {}, {}
  local function add(class, level)
    if not class or not Readable(class) then return end
    if not Readable(level) then level = nil end
    classes[class] = (classes[class] or 0) + 1
    local a = ArmorType(class, level)
    if a then armor[a] = (armor[a] or 0) + 1 end
  end
  add(select(2, UnitClass("player")), UnitLevel("player"))
  for _, unit in pairs(MemberKeys()) do add(select(2, UnitClass(unit)), UnitLevel(unit)) end
  for _, p in pairs(pending) do add(p.c and p.c.class, p.c and p.c.level) end
  return classes, armor
end
function Overlap(class, classes, armor, level)
  if not class then return 0 end
  return 2 * (classes[class] or 0) + (armor[ArmorType(class, level) or ""] or 0)
end

function Rebuild()
  wipe(candidates)
  wipe(groupOffers)
  wipe(groupListings)
  if not db then return end
  state.treeVersion = state.treeVersion + 1 -- Auswahl oder Daten können sich geändert haben
  local now = GetTime()
  local _, open = Slots()
  local wanted = {}
  for _, e in ipairs(ActivityTree().all) do
    if IsPicked(e) then wanted[e.id] = e end
  end
  local members = MemberKeys()
  local me = Key(MyName())
  local demand = wipe(state.demand)
  for _, id in ipairs(api.results()) do
    local info = api.info(id)
    -- geheime Werte (z. B. in Instanzen) dürfen wir nicht auswerten: Eintrag überspringen
    if not AllReadable(info, "isDelisted", "hasSelf", "numMembers", "leaderName", "activityIDs", "age",
        "generalPlaystyle", "numCharFriends", "numBNetFriends", "numGuildMates", "comment") then info = nil end
    if info and not info.isDelisted and not info.hasSelf then
      local solo = info.numMembers == 1
      local p = solo and api.leader(id)
      if p and not AllReadable(p, "lfgRoles", "level", "classFilename", "areaName") then p = nil end
      if p then
        state.areaTotal = (state.areaTotal or 0) + 1
        if p.areaName and p.areaName ~= "" then
          state.areaSeen = (state.areaSeen or 0) + 1
          db.areaSample = db.areaSample or {}
          if #db.areaSample < 40 and not tContains(db.areaSample, p.areaName) then tinsert(db.areaSample, p.areaName) end
        end
      end
      local r = p and p.lfgRoles
      -- Einträge merken, um spätere Einladungen dieser Anführer einordnen zu können
      if info.leaderName then
        local first = info.activityIDs and info.activityIDs[1]
        local a = first and L.GetActivityInfoTable(first)
        local counts = L.GetSearchResultMemberCounts and L.GetSearchResultMemberCounts(id)
        local max = (a and a.maxNumPlayers and a.maxNumPlayers > 0) and a.maxNumPlayers or 5
        -- Dungeons haben bei Blizzard eine feste Verteilung (1/1/3); daraus folgt, was fehlt
        local expected = a and (a.useDungeonRoleExpectations or max == 5) and DEFAULT_NEED[5]
        local comp, used = {}, 0
        for _, r in ipairs(ROLES) do
          local n = counts and counts[r] or 0
          local need = expected and math.max(n, expected[r]) or n
          comp[r] = { n, need }
          used = used + need
        end
        comp.EMPTY = math.max(0, max - used)
        state.listings[Key(info.leaderName)] = { activity = ActivityName(info, true), activityID = first,
          comp = comp, playstyle = info.generalPlaystyle, listing = true, seenAt = now,
          resultID = id, numMembers = info.numMembers, activityIDs = info.activityIDs }
        local lk = Key(info.leaderName)
        local role
        for _, r in ipairs({ "TANK", "HEALER" }) do
          if char.myRoles[r] and comp[r][1] < comp[r][2] then role = r break end
        end
        local match
        for _, a in ipairs(info.activityIDs or {}) do if wanted[a] then match = a break end end
        -- Jede Gruppe zur Auswahl erscheint (Grundsatz: mindestens wie Blizzard), außer bewusst Gesperrten.
        -- Fehlt ihr deine seltene Rolle und du bist allein: oben bei „brauchen dich“, sonst im Gruppen-Bereich.
        if match and not solo and lk ~= me and not db.blocked[lk]
            and (db.ratings[lk] or {}).v ~= -1 and not IsIgnoredName(info.leaderName) then
          if IsInGroup() then role = nil end
          local lp = api.leader(id)
          if lp and not AllReadable(lp, "areaName", "classFilename") then lp = nil end
          local area = lp and lp.areaName ~= "" and lp.areaName or nil
          local o = { id = id, name = info.leaderName, key = lk, role = role, comp = comp,
            activity = ActivityName(info), activityText = ActivityName(info, true), activityID = match,
            numMembers = info.numMembers, max = max, class = lp and lp.classFilename, area = area,
            friend = (info.numCharFriends or 0) + (info.numBNetFriends or 0) > 0,
            guild = (info.numGuildMates or 0) > 0, liked = (db.ratings[lk] or {}).v == 1,
            near = area and NearNames(match)[area], comment = info.comment,
            listedAt = info.age and (now - info.age) or now }
          if role then groupOffers[#groupOffers + 1] = o else groupListings[#groupListings + 1] = o end
        end
      end
      -- Nachfrage je Aktivität: Solo-Spieler nach Rolle, dazu suchende Gruppen
      local who = info.leaderName and Key(info.leaderName) or ("#" .. id)
      for _, a in ipairs(info.activityIDs or {}) do
        local d = demand[a] or NewDemand()
        demand[a] = d
        db.popular[a] = db.popular[a] or {}
        db.popular[a][who] = time()
        if solo then
          d.players = d.players + 1
          if r then
            if r.tank then d.TANK = d.TANK + 1 end
            if r.healer then d.HEALER = d.HEALER + 1 end
            if r.dps then d.DAMAGER = d.DAMAGER + 1 end
          end
        else
          d.groups = d.groups + 1
        end
      end
      -- Kandidaten nur aus Solo-Einträgen: wer mit anderen gelistet ist, steckt schon in einer Gruppe.
      -- Grundsatz: mindestens zeigen, was Blizzards Gruppensuche zeigt. Ausgeblendet werden nur bewusst Gesperrte
      -- (gesperrt, „nie wieder“, ignoriert, Abkühlzeit), Mitglieder und offene Einladungen. Rollenbedarf,
      -- Spielweise und Stufe entscheiden nur über Reihenfolge und automatische Einladungen (c.hold).
      local k = solo and info.leaderName and Key(info.leaderName)
      if k and r and not db.blocked[k] and (db.ratings[k] or {}).v ~= -1 and not IsIgnoredName(info.leaderName)
          and k ~= me and not members[k] and not pending[k] and (db.skipUntil[k] or 0) <= time() then
        local matches = {}
        for _, a in ipairs(info.activityIDs or {}) do
          if wanted[a] then matches[#matches + 1] = wanted[a] end
        end
        -- Zu niedrige Stufe für alle gewünschten Aktivitäten? Höhere Stufen sind willkommen.
        local levelOk = not db.levelCheck or not p.level or p.level == 0
        if not levelOk then
          for _, e in ipairs(matches) do
            if e.lo == 0 or p.level >= e.lo - db.levelTolerance then levelOk = true break end
          end
        end
        local styleOk = not db.samePlaystyle or db.playstyle == 0 or info.generalPlaystyle == db.playstyle
        if #matches > 0 then
          local c = {
            id = id, name = info.leaderName, key = k,
            roles = { TANK = r.tank, HEALER = r.healer, DAMAGER = r.dps },
            class = p.classFilename, level = p.level, activity = ActivityName(info),
            activityText = ActivityName(info, true), comment = info.comment,
            matchedActivity = matches[1] and matches[1].id,
            forIds = {}, forNames = nil,
            playstyle = info.generalPlaystyle,
            friend = (info.numCharFriends or 0) + (info.numBNetFriends or 0) > 0,
            guild = (info.numGuildMates or 0) > 0,
            area = p.areaName ~= "" and p.areaName or nil,
            leaver = Readable(p.isLeaver) and p.isLeaver == true or nil, -- Blizzards Markierung: verlässt oft früh
          }
          if state.lastSearchLang then state.langOf[k] = state.lastSearchLang end
          local names = {}
          for _, e in ipairs(matches) do c.forIds[#c.forIds + 1] = e.id names[#names + 1] = e.name end
          c.forNames = table.concat(names, ", ")
          c.liked = (db.ratings[k] or {}).v == 1
          c.lang = state.langOf[k]
          for _, e in ipairs(matches) do
            local n = c.area and NearNames(e.id)[c.area]
            if n and n > (c.near or 0) then c.near = n end
          end
          -- Rolle: eine offene, sonst die erste angegebene (dann nur zum Anzeigen und für Einladen von Hand)
          c.role = RoleFor(c, open)
          c.hold = not levelOk and "level" or not styleOk and "style" or nil
          if not c.role then
            c.hold = c.hold or "full"
            for _, x in ipairs(ROLES) do if c.roles[x] then c.role = x break end end
          end
          if c.role then
            if not seen[k] and not c.hold then seen[k] = now; Estimate.Arrived(c) end
            c.listedAt = info.age and (now - info.age) or seen[k] or now
            candidates[#candidates + 1] = c
          end
        end
      end
    end
  end
  -- Tanks, dann Heiler, dann Schaden; innerhalb einer Rolle standardmäßig die Neuesten zuerst.
  local classes, armor = GroupClasses()
  for _, c in ipairs(candidates) do c.overlap = db.mixClasses and Overlap(c.class, classes, armor, c.level) or 0 end
  table.sort(candidates, function(a, b)
    if a.role ~= b.role then return ROLE_ORDER[a.role] < ROLE_ORDER[b.role] end
    if (a.hold == nil) ~= (b.hold == nil) then return a.hold == nil end -- Einladbare zuerst
    if db.preferFriends then
      local af, bf = a.friend or a.guild, b.friend or b.guild
      if af ~= bf then return af end
    end
    if a.liked ~= b.liked then return a.liked end
    if (a.leaver or false) ~= (b.leaver or false) then return not a.leaver end
    local pref = db.preferLang ~= "none" and db.preferLang
    if pref and (a.lang == pref) ~= (b.lang == pref) then return a.lang == pref end
    if db.preferNear and (a.near or 0) ~= (b.near or 0) then return (a.near or 0) > (b.near or 0) end
    if a.overlap ~= b.overlap then return a.overlap < b.overlap end -- leichte Vorliebe für gemischte Gruppen
    if db.oldestFirst then return a.listedAt < b.listedAt end
    return a.listedAt > b.listedAt
  end)
  local function byOffer(a, b)
    local af, bf = a.friend or a.guild, b.friend or b.guild
    if af ~= bf then return af end
    if a.liked ~= b.liked then return a.liked end
    if (a.near or 0) ~= (b.near or 0) then return (a.near or 0) > (b.near or 0) end
    return a.listedAt > b.listedAt
  end
  table.sort(groupOffers, byOffer)
  table.sort(groupListings, byOffer)
  for r, n in pairs(Supply()) do if n > 0 then state.lastSupply[r] = GetTime() end end
  if not state.lastSearchLang then state.supplyAll = Supply() end
  if UpdateUI then UpdateUI() end
end

-- Mitglieder einer eingetragenen Gruppe, solange Blizzard den Eintrag noch kennt
-- Klassensymbol als Text, z. B. für die Mitglieder einer Gruppe in einer Zeile
function ClassIconText(class, size)
  local c = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
  if not c then return "" end
  size = size or 14
  return ("|TInterface\\WorldStateFrame\\Icons-Classes:%d:%d:0:0:256:256:%d:%d:%d:%d|t"):format(
    size, size, c[1] * 256, c[2] * 256, c[3] * 256, c[4] * 256)
end

function ListingMembers(l)
  if not (l and l.resultID and L.GetSearchResultPlayerInfo) then return nil end
  local list = {}
  for i = 1, l.numMembers or 0 do
    local ok, p = pcall(L.GetSearchResultPlayerInfo, l.resultID, i)
    if ok and AllReadable(p, "name", "classFilename", "level", "assignedRole") and p.name then
      local role = p.assignedRole
      if role ~= "TANK" and role ~= "HEALER" and role ~= "DAMAGER" then role = nil end
      list[#list + 1] = { name = p.name, class = p.classFilename, level = p.level, role = role,
        leaver = Readable(p.isLeaver) and p.isLeaver == true or nil }
    end
  end
  return #list > 0 and list or nil
end

-- Eigene Gruppe für die Einladungsnachricht: "Name~KLASSE~T/H/D~Stufe;..."
local ROLE_LETTER, LETTER_ROLE = { TANK = "T", HEALER = "H", DAMAGER = "D" }, { T = "TANK", H = "HEALER", D = "DAMAGER" }
function EncodeMembers()
  local _, me = Filled()
  local _, myClass = UnitClass("player")
  local list = { { name = MyName(), class = myClass, role = me, level = UnitLevel("player") } }
  for _, m in ipairs(History.Snapshot()) do list[#list + 1] = m end
  local out = {}
  for _, m in ipairs(list) do
    out[#out + 1] = ("%s~%s~%s~%d"):format((m.name or "?"):gsub("[~;\t]", ""), m.class or "", ROLE_LETTER[m.role] or "", m.level or 0)
  end
  return table.concat(out, ";")
end
function DecodeMembers(s)
  if not s or s == "" then return nil end
  local list = {}
  for name, class, r, level in s:gmatch("([^~;]+)~([^~;]*)~([^~;]*)~(%d+)") do
    list[#list + 1] = { name = name, class = class ~= "" and class or nil, role = LETTER_ROLE[r], level = tonumber(level) }
  end
  return #list > 0 and list or nil
end

function ToggleBlocked(name)
  local k = Key(name)
  db.blocked[k] = not db.blocked[k] or nil
  Print((db.blocked[k] and T.CHAT_BLOCKED or T.CHAT_UNBLOCKED):format(Short(name)))
  Rebuild()
end

-------------------------------------------------------------------------
