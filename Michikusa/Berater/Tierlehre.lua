if not MichikusaKern.an("Berater") then return end -- Jaeger: was ein Wildtier dem eigenen Tier beibringen kann (Daten in Lehren.lua), und eine Erinnerung ans Knurren im Dungeon.
-- Zeigt nur an. Umschalten, zaehmen und lehren macht immer der Spieler selbst.
local _, B = MichikusaKern.modul("Berater")
local hol = B.hol
local jeTier, gelernt, wann   -- Tier -> Liste der Zauber; bekannte Zauber, kurz gemerkt
local function zerlege()
    jeTier = {}
    for _, z in ipairs(B.LEHREN or {}) do
        local sp, rang, arten, tiere = z:match("^(%d+)|(%d+)|([%d,]*)|([%d,]+)$")
        local e = { zauber = tonumber(sp), rang = tonumber(rang), arten = arten ~= "" and "," .. arten .. "," or nil }
        for n in (tiere or ""):gmatch("%d+") do n = tonumber(n); jeTier[n] = jeTier[n] or {}; table.insert(jeTier[n], e) end
    end
end
-- Sagt das Spiel bei fast allen Zaubern Ja, kennt die Abfrage sie nicht: dann lieber keine Aussage.
local function bekannt()
    if gelernt and GetTime and wann and GetTime() - wann < 5 then return gelernt end
    local r, ja, alle = {}, 0, 0
    for _, z in ipairs(B.LEHREN or {}) do
        local sp = tonumber(z:match("^%d+"))
        alle = alle + 1
        if hol(IsPlayerSpell, sp) == true then r[sp] = true; ja = ja + 1 end
    end
    if alle == 0 or type(IsPlayerSpell) ~= "function" or ja > alle * 0.9 then r = nil end
    gelernt, wann = r or false, GetTime and GetTime() or 0
    return gelernt
end
-- Was lehrt dieses Tier? { name, rang, neu = noch nicht gelernt (nil = unbekannt), kann = passt zum Tier dabei (nil = keins dabei) }
function B.lehrt(npc)
    if B.klasse() ~= "HUNTER" then return {} end
    if not jeTier then zerlege() end
    local r, da = {}, bekannt()
    local name, id = hol(UnitCreatureFamily, "pet")
    local art = B.tierart(name, id)
    for _, e in ipairs(jeTier[npc or 0] or {}) do
        local n = B.text(hol(C_Spell and C_Spell.GetSpellName or GetSpellInfo, e.zauber))
        if n then
            local x = { name = n, rang = e.rang, zauber = e.zauber }
            if da then x.neu = not da[e.zauber] end
            if not e.arten then x.kann = true elseif art then x.kann = e.arten:find("," .. art .. ",", 1, true) ~= nil end
            r[#r + 1] = x
        end
    end
    return r
end
function B.lehrtNeues(npc) for _, x in ipairs(B.lehrt(npc)) do if x.neu and x.kann then return x end end end

-- Knurren --------------------------------------------------------------------------------------------------------------
-- Im Dungeon mit anderen zieht ein knurrendes Tier dem Tank die Gegner weg. Einmal erinnern, danach einmal ans Wiedereinschalten.
local KNURREN = 2649
local function knurrt()   -- true, false oder nil (kein Tier, kein Knurren in der Leiste, geheim)
    if not hol(UnitExists, "pet") then return end
    local name = B.text(hol(C_Spell and C_Spell.GetSpellName or GetSpellInfo, KNURREN))
    if not name then return end
    for i = 1, NUM_PET_ACTION_SLOTS or 10 do
        local n, _, _, _, _, von = hol(GetPetActionInfo, i)
        if n == name then return von and true or false end
    end
end
local drin, erinnert = false, false
function B.knurrenSchau()
    if B.klasse() ~= "HUNTER" or B.db().aus or B.db().ohneKnurren then return end
    if OneForAllDB and OneForAllDB.qol and OneForAllDB.qol.growlWarn == true then return end   -- OneForAll sagt es schon
    local k = knurrt()
    if k == nil or B.imKampf() then return end
    local satz
    if drin then
        if k and not erinnert and hol(IsInGroup) and B.zweck() ~= "tank" then erinnert = true; satz = "Dein Tier knurrt noch. Schalte Knurren im Dungeon aus, sonst nimmt es dem Tank die Gegner weg." end
    elseif erinnert and not hol(UnitIsDeadOrGhost, "player") then
        erinnert = false
        if not k then satz = "Knurren ist noch aus. Schalte es wieder an, wenn du allein weiterspielst." end
    end
    if not satz then return end
    print("|cffffd100Berater:|r " .. satz)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then hol(UIErrorsFrame.AddMessage, UIErrorsFrame, satz, 1, 0.82, 0) end
end
local e, wartet = CreateFrame("Frame", "BeraterKnurren"), false
for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "UNIT_PET", "PET_BAR_UPDATE", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev)
    if B.klasse() ~= "HUNTER" then return end
    if ev == "PLAYER_ENTERING_WORLD" then
        local da, art = hol(IsInInstance)
        drin = da and (art == "party" or art == "raid") or false
    end
    if wartet or not (drin or erinnert) then return end
    wartet = true
    C_Timer.After(4, function() wartet = false; B.knurrenSchau() end)   -- Tier und Leiste kommen einen Moment spaeter
end)
