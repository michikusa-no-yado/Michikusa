if not MichikusaKern.an("LeistenStandard") then return end -- Helden statt Greifen: links steht der eigene Charakter (Volk, Geschlecht, Klasse und Ruestung kommen automatisch vom Spiel),
-- rechts der eigene Begleiter oder das Flugtier des Volkes. Ohne Sockel, vom unteren Bildrand herauf wie die Greifen,
-- ab Werk in echten Farben.
-- /leisten helden = ein und aus, /leisten helden farbe | braun | rund = echte Farben, wie geschnitzt oder Portraet im runden Rahmen der Minikarte, /leisten helden still = ohne Bewegung, /leisten helden gross | klein = Figuren naeher oder weiter weg, tiergross | tierklein = nur das Tier rechts
local TIER = {   -- Darstellungsnummern der Flugtiere aus dem Spiel
    Human = 1147, Dwarf = 1147, Gnome = 1147, NightElf = 479, Orc = 295, Troll = 295, Tauren = 295, Scourge = 1566,
}
local SEITE = { Alliance = 1147, Horde = 295 }
local links, rechts, zuletzt
local function hol(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function k() LeistenStandardKonto = LeistenStandardKonto or {}; return LeistenStandardKonto end
local function licht(m)   -- warmes Licht von oben; im Bronze-Look entfaerbt
    local bronze = k().heldenArt == "braun"
    if m.SetDesaturation then pcall(m.SetDesaturation, m, bronze and 1 or 0) end
    if m.SetLight and CreateColor and CreateVector3D then
        local a, d = bronze and { 0.55, 0.33, 0.22 } or { 0.75, 0.75, 0.75 }, bronze and { 0.95, 0.62, 0.42 } or { 0.95, 0.9, 0.8 }
        pcall(m.SetLight, m, true, { omnidirectional = false, point = CreateVector3D(-1, 0.6, -1), ambientIntensity = 0.9,
            ambientColor = CreateColor(a[1], a[2], a[3]), diffuseIntensity = 1, diffuseColor = CreateColor(d[1], d[2], d[3]) })
    end
end
local function baue(name, kappe, blick)
    local f = CreateFrame("Frame", name, UIParent)
    f.kappe, f.blick, f.links = kappe, blick, blick > 0
    f:SetFrameStrata("MEDIUM"); f:SetFrameLevel(20)
    f.modell = CreateFrame("PlayerModel", nil, f); f.modell:SetFrameLevel(22)
    -- runde Fassung: Portraet des Spiels im Rahmen der Minikarte
    f.bild = f:CreateTexture(nil, "ARTWORK"); f.rahmen = f:CreateTexture(nil, "OVERLAY")
    if f.rahmen.SetAtlas then pcall(f.rahmen.SetAtlas, f.rahmen, "ui-hud-minimap-frame") end
    f.modell:SetScript("OnModelLoaded", function(m)
        licht(m)
        if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end
        if m.SetCamDistanceScale then pcall(m.SetCamDistanceScale, m, (f.weite or 1) / (k().heldenGross or 1) / (not f.links and k().tierGross or 1)) end
        if m.SetRotation then pcall(m.SetRotation, m, f.blick) end
        if m.SetParticlesEnabled then pcall(m.SetParticlesEnabled, m, false) end
        if m.SetPaused then pcall(m.SetPaused, m, k().heldenStill == true) end
    end)
    return f
end
-- Freier Platz rechts unten: neben den Taschen und unter den rechten Leisten. Das Tier wird genau dort hineingesetzt, damit es nichts verdeckt.
local function kante(f, was)
    if not (type(f) == "table" and f[was] and hol(f.IsVisible, f)) then return end
    local v, s, u = hol(f[was], f), hol(f.GetEffectiveScale, f), hol(UIParent.GetEffectiveScale, UIParent)
    return v and s and u and v * s / u
end
local function ecke()
    local breit, l, o = hol(UIParent.GetWidth, UIParent), nil, nil
    if not breit then return end
    for _, n in ipairs({ "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot" }) do
        local r = kante(_G[n], "GetRight")
        if r and r > breit / 2 then l = math.max(l or 0, r) end
    end
    if not l or breit - l < 40 then return end
    l = l + 6
    for i = 25, 48 do   -- die beiden rechten Leisten
        local t = _G["BT4Button" .. i]
        local r, u = kante(t, "GetRight"), kante(t, "GetBottom")
        if r and u and r > l then o = math.min(o or u, u) end
    end
    return breit - l, math.max(60, math.min((o or 150) - 4, 170))
end
local function platz(f)   -- aussen buendig mit dem Greif; Beine liegen unter dem Bildrand, damit die Figur gross wirkt
    local b, h = hol(f.kappe.GetSize, f.kappe)
    if not b or b < 20 then return end
    local s = f.kappe:GetEffectiveScale() / UIParent:GetEffectiveScale()
    b, h = b * s, h * s
    local seite = f.links and "BOTTOMLEFT" or "BOTTOMRIGHT"
    f:ClearAllPoints(); f:SetPoint(seite, f.kappe, seite, 0, 0); f:SetSize(b * 0.95, h * 1.3)
    local d = h * 0.86   -- Verhaeltnis Rahmen zu Karte wie im Spiel: 215 x 226 zu 198
    f.rahmen:ClearAllPoints(); f.rahmen:SetSize(d * 215 / 198, d * 226 / 198); f.rahmen:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
    f.bild:ClearAllPoints(); f.bild:SetSize(d, d); f.bild:SetPoint("CENTER", f.rahmen, "CENTER", 0, 0)
    f.modell:ClearAllPoints()
    local rb, rh
    if f.ganz and not f.links then rb, rh = ecke() end
    if rb then   -- Rahmen = freier Platz; was darueber hinausragt, schneidet das Spiel ab
        f.modell:SetSize(rb, rh * 1.2); f.modell:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, -rh * 0.2)
    elseif f.ganz then f.modell:SetSize(b * 1.5, h * 1.35); f.modell:SetPoint("BOTTOM", f, "BOTTOM", 0, -h * 0.08)
    else f.modell:SetSize(b * 2, h * 2.9); f.modell:SetPoint("BOTTOM", f, "BOTTOM", 0, -h * 1.55) end
end
local function setzeModelle()
    links.weite, links.ganz, rechts.ganz = 1, false, true
    pcall(links.modell.ClearModel, links.modell); pcall(links.modell.SetUnit, links.modell, "player")
    pcall(rechts.modell.ClearModel, rechts.modell)
    if hol(UnitExists, "pet") then   -- Abstand im Spiel gemessen: 1.95 fuellte nur 43 % der Ecke, 1.15 ragte ueber die Tasche
        rechts.weite = 1.38; rechts.art = "pet"; pcall(rechts.modell.SetUnit, rechts.modell, "pet")
    else
        local _, volk = hol(UnitRace, "player")
        local seite = SEITE[hol(UnitFactionGroup, "player") or ""]
        rechts.weite = 1.6; rechts.art = "tier"; rechts.nummer = TIER[volk or ""] or seite or 1147
        pcall(rechts.modell.SetDisplayInfo, rechts.modell, rechts.nummer)
        C_Timer.After(4, function()   -- Tier nicht da: lieber der eigene Charakter als eine leere Stelle
            if rechts.art == "tier" and rechts.modell.GetModelFileID and not hol(rechts.modell.GetModelFileID, rechts.modell) then
                rechts.weite = 1; rechts.ganz = false; rechts.art = "selbst"; platz(rechts); pcall(rechts.modell.SetUnit, rechts.modell, "player")
            end
        end)
    end
end
local function runde()   -- blendet zwischen Figur und rundem Rahmen um; liefert true, wenn rund
    local rund = k().heldenArt == "rund"
    for _, f in ipairs({ links, rechts }) do f.modell:SetShown(not rund); f.bild:SetShown(rund); f.rahmen:SetShown(rund) end
    if not rund then return false end
    pcall(SetPortraitTexture, links.bild, "player")
    if hol(UnitExists, "pet") then rechts.gesicht = "pet"; pcall(SetPortraitTexture, rechts.bild, "pet")
    else
        local _, volk = hol(UnitRace, "player")
        rechts.gesicht = TIER[volk or ""] or SEITE[hol(UnitFactionGroup, "player") or ""] or 1147
        if not (SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, rechts.bild, rechts.gesicht)) then
            rechts.gesicht = "player"; pcall(SetPortraitTexture, rechts.bild, "player")
        end
    end
    return true
end
local function an() return LeistenStandardAktiv() and not k().heldenAus end
local function zeichne(neu)
    local l, r = _G.BlizzardArtLeftCap, _G.BlizzardArtRightCap
    if not (l and r) then return end
    if not an() then
        if links then links:Hide(); rechts:Hide() end
        l:SetAlpha(1); r:SetAlpha(1)
        return
    end
    if not links then
        links = baue("LeistenStandardHeldLinks", l, 0.45)
        rechts = baue("LeistenStandardHeldRechts", r, -0.35)
        neu = true
    end
    local sichtbar = l:IsVisible() and r:IsVisible()
    links:SetShown(sichtbar); rechts:SetShown(sichtbar)
    l:SetAlpha(0); r:SetAlpha(0)
    if not sichtbar then return end
    if neu or not zuletzt then zuletzt = true; if not runde() then setzeModelle() end end
    platz(links); platz(rechts)
end
local e, wartet = CreateFrame("Frame"), false
for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "UNIT_MODEL_CHANGED", "UNIT_PET", "PLAYER_EQUIPMENT_CHANGED", "UNIT_PORTRAIT_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, wer)
    if (ev == "UNIT_MODEL_CHANGED" or ev == "UNIT_PET" or ev == "UNIT_PORTRAIT_UPDATE") and wer ~= "player" and wer ~= "pet" then return end
    if not e.takt then e.takt = C_Timer.NewTicker(3, function() zeichne(false) end) end   -- folgt Bartender, falls es umbaut
    if wartet then return end
    wartet = true
    C_Timer.After(ev == "PLAYER_ENTERING_WORLD" and 5 or 0.7, function() wartet = false; zeichne(true) end)
end)
function LeistenStandardHelden(was)
    if was == "braun" or was == "farbe" or was == "rund" then k().heldenArt = was ~= "farbe" and was or nil; k().heldenAus = nil
    elseif was == "gross" or was == "klein" then
        k().heldenGross = math.max(0.6, math.min(2, (k().heldenGross or 1) * (was == "gross" and 1.1 or 1 / 1.1))); k().heldenAus = nil
    elseif was == "tiergross" or was == "tierklein" then
        k().tierGross = math.max(0.5, math.min(2, (k().tierGross or 1) * (was == "tiergross" and 1.15 or 1 / 1.15))); k().heldenAus = nil
    elseif was == "still" then k().heldenStill = not k().heldenStill or nil; k().heldenAus = nil
    else k().heldenAus = not k().heldenAus or nil end
    zeichne(true)
end
