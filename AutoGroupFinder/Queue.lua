local _, ns = ...
setfenv(1, ns.env) -- gemeinsamer, privater Namensraum aller Module (siehe Core.lua)

-- Warteschlange
-------------------------------------------------------------------------
function NeedText(rem)
  if rem.any then return T.ANY_PLAYERS:format(rem.any) end
  local parts = {}
  for _, r in ipairs(ROLES) do
    if rem[r] > 0 then parts[#parts + 1] = (rem[r] > 1 and rem[r] .. "× " or "") .. ROLE_NAME[r] end
  end
  return table.concat(parts, ", ")
end

-- resume: Fortsetzen nach Abgang oder Auflösung; since = ursprünglicher Start, damit die Wartezeit stimmt
function StartQueue(resume)
  if InCombatLockdown() then Print(T.CHAT_IN_COMBAT) return end
  local reason = BlockReason()
  if reason then Print(reason); OpenWindow() return end
  if not CanInvite() then Print(T.CHAT_LEADER_ONLY) return end
  local _, ids = SearchActivities()
  if #ids == 0 then Print(T.PICK_ACTIVITY) return end
  if (db.playstyle or 0) == 0 then Print(GROUP_FINDER_PLAYSTYLE_REQUIRED or T.PLAYSTYLE_REQUIRED) return end
  local rem = Slots()
  if not AnyLeft(rem) then
    local have, size = SizeFull()
    Print(have and T.CHAT_SIZE_FULL:format(have, size, T.GROUP_LABEL) or T.CHAT_NO_ROLE)
    if have then OpenWindow() end
    return
  end
  state.queued, state.queuedAt, state.lastSearchAt, state.searching = true, resume and resume.since or GetTime(), 0, nil
  state.resume, state.runDone, state.unlist, state.relist = nil, nil, nil, nil
  state.known = MemberKeys() -- wer jetzt schon da ist, wird nicht nach seiner Rolle gefragt
  wipe(state.lastSupply)
  state.offer = { n = 0, TANK = 0, HEALER = 0, DAMAGER = 0 }
  Estimate.OnStart()
  QueueLog(("start: %s, %d/%d%s"):format(NeedText(rem), api.groupSize(), select(3, Target()), resume and " (resume)" or ""))
  char.groupActivityID = ids[1]
  ListGroup()
  -- Kein Suchen im selben Klick: Blizzard erlaubt nur eine geschützte Aktion pro Klick, das Eintragen hat sie
  -- verbraucht (sonst ADDON_ACTION_BLOCKED). Die erste Suche läuft beim nächsten Klick oder Tastendruck.
  if resume then
    Print(T.CHAT_RESUMED:format(NeedText(rem)))
  else
    CloseWindow()
    Print(T.CHAT_STARTED:format(NeedText(rem)))
    Print(WorldClicks() and T.CHAT_NEXT_CLICK or T.CHAT_NEXT_KEY)
  end
  UpdateMinimap()
end

-- Eigener Eintrag (geschützt: braucht Klick oder Taste). Auch zum Wiedereintragen, wenn Blizzard ihn beendet hat.
function ListGroup()
  local _, ids = SearchActivities()
  if #ids == 0 then return end
  local okList, err = api.list({
    activityIDs = ids,
    generalPlaystyle = db.playstyle,
    voiceMode = db.voice,
    newPlayerFriendly = db.newPlayerFriendly and true or false,
  }, { tank = char.myRoles.TANK or false, healer = char.myRoles.HEALER or false, dps = char.myRoles.DAMAGER or false })
  if not okList then Print(T.CHAT_LIST_FAILED:format(tostring(err))) end
end

-- Start und Ende jeder Suche, übersteht /reload: /gf diag zeigt, wann und warum eine Suche aufgehört hat
-- (die Chatmeldungen des Add-ons speichert der Chatverlauf nicht)
function QueueLog(text)
  db.queueLog = db.queueLog or {}
  local log = db.queueLog
  if #log >= 30 then table.remove(log, 1) end
  log[#log + 1] = date("%d.%m. %H:%M:%S ") .. text
end

-- click: Aufruf aus Klick oder Taste. Austragen ist geschützt; sonst erledigt es der nächste Klick.
function StopQueue(msg, click)
  if state.queued then
    -- dazu das Angebot: Kandidaten je Rolle im Schnitt pro Suche (nur passende, ohne Gesperrte)
    local o, extra = state.offer, ""
    if o and o.n > 0 then
      extra = (" | offer/search T%.1f H%.1f D%.1f (%d)"):format(o.TANK / o.n, o.HEALER / o.n, o.DAMAGER / o.n, o.n)
    end
    QueueLog("stop: " .. tostring(msg or (click and "click" or "?")) .. extra)
  end
  state.queued, state.relist = false, nil
  if click then api.unlist() else state.unlist = true end
  if msg then Print(msg) end
  UpdateMinimap()
  if UpdateUI then UpdateUI() end
end

function FinishQueue()
  Estimate.RecordFill(GetTime() - state.queuedAt, state.lastJoinRole)
  char.lastFill = { s = GetTime() - state.queuedAt, t = time() }
  if state.historyEntry then state.historyEntry.wait = math.floor(char.lastFill.s) end
  db.page = 4 -- beim nächsten Öffnen die Gruppenübersicht
  state.completed, state.backfillNoted = true, false
  StopQueue(T.CHAT_COMPLETE)
  Stone.Set("found")
  Ding()
  if Notify then Notify(T.CHAT_COMPLETE) end
end

-- Voll, aber falsch besetzt (z. B. per /inv ein Schaden statt Tank): ehrlich melden, was fehlt.
-- Ohne „Komplett“-Klang und ohne Wartezeit-Statistik, denn diese Gruppe ist nicht wie gesucht zustande gekommen.
function FinishFull(rem)
  char.lastFill = { s = GetTime() - state.queuedAt, t = time() }
  if state.historyEntry then state.historyEntry.wait = math.floor(char.lastFill.s) end
  db.page = 4
  state.completed, state.backfillNoted = true, false
  local msg = T.CHAT_FULL_MISSING:format(NeedText(rem))
  StopQueue(msg)
  if Notify then Notify(msg) end
end

-- Gruppe steht (oder ist voll) und du führst: Taste, Minimap und Knopf starten den Bereitschaftscheck.
function GroupReady()
  if state.queued or not IsInGroup() or not UnitIsGroupLeader("player") then return false end
  local _, _, cap = Target()
  return not AnyLeft((Slots())) or api.groupSize() >= cap
end

function _G.AutoGroupFinder_Next()
  -- Ohne Weltklicks (Controller) erledigt die Taste zuerst Vorgemerktes, je Druck eine geschützte Aktion
  if not WorldClicks() and HardwareTick() then return end
  if GroupReady() then
    api.readyCheck()
  elseif state.queued then
    DoSearch(true)
  elseif state.resume then
    StartQueue(state.resume)
  else
    -- Starten nur über den Knopf im Fenster, wo Rollen, Dungeons und Spielstil zu sehen sind
    OpenWindow()
  end
end
function _G.AutoGroupFinder_Refresh() DoSearch(true) end

-------------------------------------------------------------------------
