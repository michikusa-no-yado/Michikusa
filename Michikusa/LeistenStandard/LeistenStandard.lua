if not MichikusaKern.an("LeistenStandard") then return end -- 1) Setzt je Charakter genau einmal das gemeinsame Bartender4-Profil "Default".
-- 2) Belegt je Charakter genau einmal alle Felder ohne Taste mit freien Tasten.
--    Vorhandene Belegungen bleiben, nur "Leistenseite 1-6" (Umschalt+1 bis 6) wird ersetzt.
-- /leisten neu = erneut belegen, /leisten zurueck = eigene Belegung wieder entfernen
-- AUTOMATIK = false (oeffentliche Fassung): alles erst nach "/leisten an", damit niemandem ungefragt etwas umgestellt wird.
local AUTOMATIK = false
function LeistenStandardAktiv()
    local k = LeistenStandardKonto or {}
    if k.aus then return false end
    return AUTOMATIK or k.an == true
end
local f = CreateFrame("Frame")
local PLAN = {   -- Bartender-Leiste, Blizzard-Name, Tasten
    { bar = 6, name = "MULTIACTIONBAR1BUTTON", vor = "SHIFT-" },   -- ueber der Hauptleiste links
    { bar = 5, name = "MULTIACTIONBAR2BUTTON", vor = "ALT-" },     -- ueber der Hauptleiste rechts
    { bar = 3, name = "MULTIACTIONBAR3BUTTON", tasten = { "NUMPAD1", "NUMPAD2", "NUMPAD3", "NUMPAD4", "NUMPAD5", "NUMPAD6",
        "NUMPAD7", "NUMPAD8", "NUMPAD9", "NUMPAD0", "NUMPADDECIMAL", "NUMPADPLUS" } },   -- rechts, innere Leiste
    { bar = 4, name = "MULTIACTIONBAR4BUTTON", tasten = { "ALT-Q", "ALT-E", "ALT-R", "ALT-F", "ALT-T", "ALT-G",
        "ALT-C", "ALT-V", "ALT-X", "ALT-Y", "ALT-B", "ALT-H" } },   -- rechts, aeussere Leiste
}
local function frei(taste)
    local a = GetBindingAction(taste)
    return not a or a == "" or a:match("^ACTIONPAGE%d$") ~= nil
end
local function hatTaste(p, k)
    return GetBindingKey(p.name .. k) or GetBindingKey(("CLICK BT4Button%d:Keybind"):format((p.bar - 1) * 12 + k))
end
-- Begleiter: Strg+1 bis 0. Auf dem Mac zusaetzlich mit Cmd, weil manche Tastaturen dort Strg und Cmd vertauschen.
local ERSATZ = { "ALT-N", "ALT-M", "ALT-K", "ALT-L", "ALT-U", "ALT-I", "ALT-O", "ALT-P" }   -- wenn die Wunschtaste vergeben ist
local function begleiter(alt)
    local n, fehlt = 0, 0
    for k = 1, 10 do
        local name = "BONUSACTIONBUTTON" .. k
        if not (GetBindingKey(name) or GetBindingKey(("CLICK BT4PetButton%d:LeftButton"):format(k))) then
            local ziffer = k % 10
            for _, t in ipairs(IsMacClient and IsMacClient() and { "CTRL-" .. ziffer, "META-" .. ziffer } or { "CTRL-" .. ziffer }) do
                local vorher = GetBindingAction(t) or ""
                if vorher == "" and SetBinding(t, name) then alt[t] = alt[t] or vorher; n = n + 1 end
            end
            if not GetBindingKey(name) then fehlt = fehlt + 1 end
        end
    end
    return n, fehlt
end
local function belegen()
    local alt, n, ohne = LeistenStandardDB.alt or {}, 0, 0
    for _, p in ipairs(PLAN) do
        for k = 1, 12 do
            if not hatTaste(p, k) then
                local t = p.tasten and p.tasten[k]
                if p.vor then
                    local h = GetBindingKey("ACTIONBUTTON" .. k)
                    if h and not h:find("%-.") then t = p.vor .. h end   -- nur einfache Taste, keine Kombination
                end
                if not (t and frei(t)) then
                    t = nil
                    for _, e in ipairs(ERSATZ) do if frei(e) then t = e break end end
                end
                if t then
                    local vorher = GetBindingAction(t) or ""
                    if SetBinding(t, p.name .. k) then alt[t] = alt[t] or vorher; n = n + 1 else ohne = ohne + 1 end
                else ohne = ohne + 1 end
            end
        end
    end
    local bn, bf = begleiter(alt)
    n, ohne = n + bn, ohne + bf
    LeistenStandardDB.alt = alt
    if n > 0 then SaveBindings(GetCurrentBindingSet()) end
    print(("|cffffd100Leisten:|r %d Felder haben jetzt eine Taste%s."):format(n, ohne > 0 and (", " .. ohne .. " blieben ohne, weil die Taste schon vergeben ist") or ""))
end
local function zurueck()
    for t, a in pairs(LeistenStandardDB.alt or {}) do SetBinding(t, a ~= "" and a or nil) end
    LeistenStandardDB.alt = nil
    SaveBindings(GetCurrentBindingSet())
    print("|cffffd100Leisten:|r Die automatische Tastenbelegung ist entfernt.")
end
-- 3) Passt die zwei senkrechten Leisten rechts einmal je Konto in die Luecke zwischen Minikarte und Greif ein.
local function bartender()
    local lib = LibStub and LibStub("AceAddon-3.0", true)
    return lib and lib:GetAddon("Bartender4", true)
end
local function greifOben()   -- Oberkante des Greifs rechts unten, in UIParent-Einheiten
    local g = _G.BlizzardArtRightCap
    local t = g and g:IsShown() and g:GetTop() and g:GetTop() * g:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return math.max(60, math.min(t or 80, 100))
end
local function einpassen()
    local bt = bartender()
    local mod = bt and bt:GetModule("ActionBars", true)
    local innen, aussen = mod and mod.actionbars and mod.actionbars[3], mod and mod.actionbars and mod.actionbars[4]
    if not (innen and aussen and Minimap and Minimap:GetBottom()) then return false end
    local oben = Minimap:GetBottom() * Minimap:GetEffectiveScale() / UIParent:GetEffectiveScale() - 26   -- Platz fuer die Koordinaten
    local unten = greifOben() + 4
    local b, h = aussen:GetSize()
    if not h or h < 100 or oben - unten < 150 then return false end
    local s = math.max(0.5, math.min(1, (oben - unten) / h))
    local rechts = UIParent:GetWidth() - 2
    for i, bar in ipairs({ aussen, innen }) do
        bar:SetConfigScale(s)
        bar:ClearSetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (rechts - i * b * s + (i - 1) * 4 * s) / s, oben / s)
        bar:SavePosition()
    end
    return true, s
end
-- 4) Tastenbeschriftung auch auf Begleiter- und Haltungsleiste zeigen (Bartender4 blendet sie ab Werk aus)
local function beschriften()
    local bt = bartender()
    for _, name in ipairs({ "PetBar", "StanceBar" }) do
        local mod = bt and bt:GetModule(name, true)
        if mod and mod.db and mod.db.profile.hidehotkey ~= false then
            mod.db.profile.hidehotkey = false
            if mod.bar and mod.bar.ForAll then pcall(mod.bar.ForAll, mod.bar, "Update") end
        end
    end
end
local function abraeumen()   -- Tasten und Bartender4-Profil dieses Charakters zuruecksetzen
    if LeistenStandardDB.alt then zurueck() end
    local bt = bartender()
    if LeistenStandardDB.profil and bt and bt.db and bt.db.SetProfile then pcall(bt.db.SetProfile, bt.db, LeistenStandardDB.profil) end
    LeistenStandardDB.profil, LeistenStandardDB.done, LeistenStandardDB.tasten = nil, nil, nil
end
local function setzen()
    LeistenStandardDB = LeistenStandardDB or {}
    LeistenStandardKonto = LeistenStandardKonto or {}
    if InCombatLockdown() then return end
    if not LeistenStandardAktiv() then
        if LeistenStandardDB.done or LeistenStandardDB.alt then abraeumen() end   -- auf einem anderen Charakter abgeschaltet
        if not LeistenStandardKonto.gruss then
            LeistenStandardKonto.gruss = true
            print("|cffffd100Leisten:|r Mit /leisten an einschalten: gleiches Bartender4-Profil und Tasten für alle deine Charaktere, neue Zauberränge automatisch, Erfahrung unten. Bis dahin bleibt alles, wie es ist.")
        end
        f:UnregisterAllEvents()
        return
    end
    if not LeistenStandardDB.done then
        local lib = LibStub and LibStub("AceAddon-3.0", true)
        local bt = lib and lib:GetAddon("Bartender4", true)
        if not (bt and bt.db and bt.db.SetProfile) then return end
        local vorher = bt.db:GetCurrentProfile()
        if vorher ~= "Default" then LeistenStandardDB.profil = vorher; bt.db:SetProfile("Default") end
        LeistenStandardDB.done = true
    end
    if (LeistenStandardDB.tasten or 0) < 2 then
        if not GetBindingKey("ACTIONBUTTON1") then return end   -- Belegung noch nicht geladen
        LeistenStandardDB.tasten = 2
        belegen()
    end
    beschriften()
    LeistenStandardKonto = LeistenStandardKonto or {}
    if not LeistenStandardKonto.rechts and einpassen() then LeistenStandardKonto.rechts = 1 end
    f:UnregisterAllEvents()
end
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function() C_Timer.After(4, setzen) end)
-- 5) Neuer Rang gelernt: alten Rang auf den Leisten ersetzen. Ersetzt wird nur, was vorher der hoechste Rang war;
-- wer absichtlich einen niedrigeren Rang liegen hat (Heiler), behaelt ihn. /leisten raenge stellt alles um.
local HEILER = { PRIEST = true, DRUID = true, PALADIN = true, SHAMAN = true }
local function sicher(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function rangVon(id, unter)
    local t = unter and unter ~= "" and unter or sicher(C_Spell and C_Spell.GetSpellSubtext or GetSpellSubtext, id)
    return t and tonumber(tostring(t):match("(%d+)"))
end
local function nameVon(id)
    local n = C_Spell and sicher(C_Spell.GetSpellName, id)
    return n or (GetSpellInfo and (sicher(GetSpellInfo, id)))
end
local function hoechste()
    local m, bank = {}, (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
    if not (C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines) then return m end
    for z = 1, (sicher(C_SpellBook.GetNumSpellBookSkillLines) or 0) do
        local li = sicher(C_SpellBook.GetSpellBookSkillLineInfo, z)
        for i = (li and li.itemIndexOffset or 0) + 1, (li and li.itemIndexOffset or 0) + (li and li.numSpellBookItems or 0) do
            local e = sicher(C_SpellBook.GetSpellBookItemInfo, i, bank)
            local id = e and (e.spellID or e.actionID)
            if id and e.name and not e.isPassive and (not C_SpellBook.IsSpellKnown or sicher(C_SpellBook.IsSpellKnown, id)) then
                local rang = rangVon(id, e.subName)
                if rang and (not m[e.name] or rang > m[e.name].rang) then m[e.name] = { id = id, rang = rang } end
            end
        end
    end
    return m
end
local function raenge(alle)
    if InCombatLockdown() or sicher(GetCursorInfo) then return false end   -- nicht stoeren, spaeter nochmal
    if not (alle or LeistenStandardAktiv()) then return true end
    LeistenStandardDB = LeistenStandardDB or {}
    local merk, best, gemeldet = LeistenStandardDB.raenge, hoechste(), {}
    if not next(best) then return false end
    if not merk and AUTOMATIK then alle = alle or not HEILER[select(2, UnitClass("player")) or ""] end
    for platz = 1, 180 do
        local art, id = sicher(GetActionInfo, platz)
        local name = art == "spell" and id and nameVon(id)
        local b, rang = name and best[name], name and rangVon(id)
        if b and rang and b.rang > rang and (alle or (merk and merk[name] == id)) then
            pcall(C_Spell and C_Spell.PickupSpell or PickupSpell, b.id)
            if sicher(GetCursorInfo) == "spell" then
                pcall(PlaceAction, platz)
                if not gemeldet[name] then
                    gemeldet[name] = true
                    print(("|cffffd100Leisten:|r %s liegt jetzt in Rang %d auf der Leiste."):format(name, b.rang))
                end
            end
            ClearCursor()
        end
    end
    merk = {}
    for name, b in pairs(best) do merk[name] = b.id end
    LeistenStandardDB.raenge = merk
    return true
end
local rf, wartet, offen = CreateFrame("Frame"), false, false
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "LEARNED_SPELL_IN_SKILL_LINE", "LEARNED_SPELL_IN_TAB", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED" }) do
    pcall(rf.RegisterEvent, rf, e)
end
rf:SetScript("OnEvent", function(_, ev)
    if ev ~= "PLAYER_REGEN_ENABLED" then offen = true end
    if not offen or wartet then return end
    wartet = true
    C_Timer.After(ev == "PLAYER_ENTERING_WORLD" and 6 or 2, function()
        wartet = false
        if raenge(false) then offen = false end
    end)
end)
-- 6) Leisten frei bearbeiten (Wunsch vom 28.12.2026): ausserhalb des Kampfes laesst sich alles einfach mit der linken Maustaste nehmen, auf eine andere
-- Taste ziehen oder neben die Leiste werfen (weg). Im Kampf ist gesperrt, damit nichts aus Versehen verrutscht. Bartender4 sperrt ab Werk immer.
local function schloss(zu)
    local bt = LeistenStandardAktiv() and bartender()
    if not (bt and bt.db and bt.db.profile and bt.Bar and bt.Bar.ForAll) then return end
    if LeistenStandardKonto and LeistenStandardKonto.schloss then zu = true end
    bt.db.profile.buttonlock = zu
    pcall(bt.Bar.ForAll, bt.Bar, "ForAll", "SetAttribute", "buttonlock", zu)
end
local sf = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do sf:RegisterEvent(e) end
sf:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_REGEN_DISABLED" then schloss(true)   -- dieses Ereignis kommt, kurz bevor das Spiel Aenderungen verbietet
    else C_Timer.After(ev == "PLAYER_ENTERING_WORLD" and 5 or 0.5, function() if not InCombatLockdown() then schloss(false) end end) end
end)
SLASH_LEISTENSTANDARD1 = "/leisten"
SlashCmdList.LEISTENSTANDARD = function(b)
    if InCombatLockdown() then print("Leisten: geht nur ausserhalb des Kampfes.") return end
    LeistenStandardDB = LeistenStandardDB or {}
    b = (b or ""):lower()
    if b == "neu" then belegen() elseif b:match("^zur") then zurueck()
    elseif b == "an" then
        LeistenStandardKonto = LeistenStandardKonto or {}
        LeistenStandardKonto.an, LeistenStandardKonto.aus = true, nil
        setzen(); raenge(false)
        print("|cffffd100Leisten:|r eingeschaltet, für alle deine Charaktere. Ausschalten: /leisten aus")
    elseif b == "aus" then
        LeistenStandardKonto = LeistenStandardKonto or {}
        LeistenStandardKonto.an, LeistenStandardKonto.aus = nil, true
        abraeumen(); LeistenStandardDB.raenge = nil
        if LeistenStandardXPAus then LeistenStandardXPAus() end
        print("|cffffd100Leisten:|r ausgeschaltet. Tasten und Bartender4-Profil sind zurückgestellt, deine anderen Charaktere folgen beim nächsten Einloggen.")
    elseif b == "raenge" or b == "ränge" then raenge(true)
    elseif b:match("^entf") then LeistenStandardEntfernung(true)
    elseif b == "schloss" then
        LeistenStandardKonto = LeistenStandardKonto or {}
        LeistenStandardKonto.schloss = not LeistenStandardKonto.schloss or nil
        schloss(false)
        print(LeistenStandardKonto.schloss and "|cffffd100Leisten:|r abgeschlossen. Verschieben geht nur noch mit gedrückter Umschalttaste." or "|cffffd100Leisten:|r offen. Außerhalb des Kampfes kannst du alles einfach mit der Maus nehmen, verschieben oder neben die Leiste werfen.")
    elseif b:match("^helden") then LeistenStandardHelden(b:match("^helden%s+(%a+)"))
    elseif b == "figur" then LeistenStandardFigurUmschalten()
    elseif b == "figur neu" then LeistenStandardFigurUmschalten(true)
    elseif b == "xp" then LeistenStandardXPUmschalten()
    elseif b == "rechts" then print(einpassen() and "|cffffd100Leisten:|r rechte Leisten neu eingepasst." or "|cffffd100Leisten:|r Einpassen ging nicht.")
    else print("|cffffd100Leisten:|r /leisten an und /leisten aus, /leisten neu belegt freie Felder, /leisten zurueck entfernt die Belegung, /leisten rechts passt die rechten Leisten neu ein, /leisten raenge setzt überall den höchsten Rang, /leisten xp schaltet den Erfahrungsbalken um, /leisten figur blendet die Rüstungsfigur ein und aus, /leisten figur neu setzt sie an ihren Platz zurück, /leisten helden schaltet die Figuren unten um (auch: helden farbe, braun, rund, still, gross, klein).") end
end
