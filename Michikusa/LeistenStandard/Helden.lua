if not MichikusaKern.an("LeistenStandard") then return end -- Helden statt Greifen: links steht der eigene Charakter (Volk, Geschlecht, Klasse und Ruestung kommen automatisch vom Spiel),
-- rechts der eigene Begleiter oder das Flugtier des Volkes. Ohne Sockel, vom unteren Bildrand herauf wie die Greifen,
-- ab Werk in echten Farben.
-- /leisten helden = ein und aus, /leisten helden farbe | braun | rund = echte Farben, wie geschnitzt oder Portraet im runden Rahmen der Minikarte, /leisten helden still = ohne Bewegung, /leisten helden gross | klein = Figuren naeher oder weiter weg, tiergross | tierklein = nur das Tier rechts, hoechstens so gross wie sein Platz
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
-- Tier rechts nach Mass (Spieltest vom 31.12.2026: der Raptor war viel zu klein). Jedes Modell bringt seine eigene Kamera mit, darum passt kein fester
-- Abstand fuer alle Tiere. In einer Modellszene nennt das Spiel den Quader um das Modell. Daraus folgt der Abstand, bei dem es den Platz fuellt.
local RAND = 0.94   -- so viel vom Platz darf das Tier fuellen, der Rest ist Luft fuer Bewegungen
local FAMILIE = { Raptor = 0.85 }   -- nur fuer den alten Weg ohne Modellszene: Abstand gegenueber dem Mittel. Raptor nach Foto vom 31.12.2026
local function wert(v) return type(v) == "number" and not (issecretvalue and issecretvalue(v)) and v == v and v end
-- hx, hy, hz = halber Quader (vorn, seitlich, hoch), blick = Drehung, b und h = Platz, brenn = Brennweite in denselben Einheiten wie der Platz.
-- Liefert den Abstand der Kamera, wie weit das Tier nach oben (unten: minus) rueckt, damit die Fuesse unten stehen, den Abstand bis zur vordersten Kante und wie weit es zur Seite rueckt, damit es in der Mitte steht (schraeg gedreht wirkt die nahe Seite breiter).
function LeistenStandardTierPasst(hx, hy, hz, blick, b, h, brenn)
    local c, s = math.abs(math.cos(blick)), math.abs(math.sin(blick)); local vorn, seite = hx * c + hy * s, hx * s + hy * c
    local ecken = {}; for _, i in ipairs({ -1, 1 }) do for _, j in ipairs({ -1, 1 }) do ecken[#ecken + 1] = { i * hx * math.cos(blick) - j * hy * math.sin(blick), i * hx * math.sin(blick) + j * hy * math.cos(blick) } end end
    local function geht(d)
        if d <= vorn * 1.05 then return false end local nah = d - vorn; local hoch = hz - h / 2 * nah / brenn; local p, q = -seite, seite
        for _ = 1, 30 do local m, l, r = (p + q) / 2, 1e9, -1e9; for _, e in ipairs(ecken) do local x = (e[2] + m) / (d - e[1]); l, r = math.min(l, x), math.max(r, x) end if l + r > 0 then q = m else p = m end end local quer = (p + q) / 2
        for _, e in ipairs(ecken) do local t = d - e[1]; if brenn * math.abs(e[2] + quer) / t > b / 2 or brenn * (hz + hoch) / t > h / 2 or brenn * (hz - hoch) / t > h / 2 * 1.0001 then return false end end return true, hoch, quer
    end
    local u, o = 0, vorn + (seite + hz) * 2 * brenn / math.min(b, h) * 2 + 1; for _ = 1, 40 do local m = (u + o) / 2; if geht(m) then o = m else u = m end end
    local ok, hoch, quer = geht(o); if ok then return o, hoch, o - vorn, quer end
end
local function quader(a)   -- halbe Kanten des Modells, erst in der gezeigten Bewegung, sonst ueber alle
    for _, n in ipairs({ "GetActiveBoundingBox", "GetMaxBoundingBox" }) do
        local u, o = hol(a[n], a); if type(u) == "table" and type(o) == "table" then
            local r = {}; for i, x in ipairs({ "x", "y", "z" }) do local p, q = wert(u[x]), wert(o[x]); if p and q and q - p > 0.01 and q - p < 200 then r[i] = (q - p) / 2 end end
            if r[1] and r[2] and r[3] then return r[1], r[2], r[3] end end end
end
local function brennweite(z, b, h)   -- im Spiel gemessen: wo landen zwei Punkte auf dem Schirm? Sonst aus dem Blickwinkel, als Diagonale gerechnet, also eher zu klein als abgeschnitten
    local function punkt(x, y, hz) local ok, p, q = pcall(z.Project3DPointTo2D, z, x, y, hz); if ok then return wert(p), wert(q) end end
    if z.Project3DPointTo2D then
        pcall(z.SetCameraPosition, z, 10, 0, 0); local mx, my = punkt(0, 0, 0); local sx, sy = punkt(0, 1, 0); local ox, oy = punkt(0, 0, 1)
        if mx and my and sx and sy and ox and oy and mx > 0 and my > 0 then
            local u, v = 2 * mx / b, 2 * my / h; local f, g = math.abs(sx - mx) * 10 / u, math.abs(oy - my) * 10 / v
            if math.abs(u / v - 1) < 0.05 and f > 1 and math.abs(f / g - 1) < 0.05 then return f end end end
    local w = wert(hol(z.GetCameraFieldOfView, z)); return w and w > 0.05 and w < 3 and (b * b + h * h) ^ 0.5 / 2 / math.tan(w / 2) or nil
end
local function gross() return math.max(0.5, math.min(1, k().tierPlatz or 1)) end
local function passeEin(f)   -- true, wenn das Tier in der Szene sitzt
    local z, a = f.szene, f.tier; local b, h = wert(hol(z.GetWidth, z)), wert(hol(z.GetHeight, z)); if not (b and h and b > 10 and h > 10) then return false end
    local hx, hy, hz = quader(a); if not hx then return false end local brenn = brennweite(z, b, h); if not brenn then return false end
    local d, hoch, nah, quer = LeistenStandardTierPasst(hx, hy, hz, f.blick, b * RAND * gross(), h * RAND * gross(), brenn); if not d then return false end
    hoch = hoch - (h * (1 - gross()) * RAND / 2) * nah / brenn   -- kleiner gestellt: trotzdem unten stehen
    local ok = pcall(z.SetCameraNearClip, z, math.max(0.01, d / 200)) and pcall(z.SetCameraFarClip, z, d * 4 + 10) and pcall(z.SetCameraPosition, z, d, 0, 0) and pcall(a.SetPosition, a, 0, quer, hoch) and pcall(a.SetYaw, a, f.blick)
    if ok then f.passtZu = { b, h, gross() } end return ok
end
local function szene(f)   -- Szene anlegen; nil, wenn das Spiel keine hergibt
    if f.szene ~= nil then return f.szene or nil end f.szene = false
    local ok, z = pcall(CreateFrame, "ModelScene", nil, f); if not (ok and type(z) == "table" and z.CreateActor) then return end
    local gut, a = pcall(z.CreateActor, z); if not (gut and type(a) == "table") then gut, a = pcall(z.CreateActor, z, "LeistenStandardTier", "ModelSceneActorTemplate") end
    if not (gut and type(a) == "table" and a.GetMaxBoundingBox and a.SetUseCenterForOrigin) then z:Hide() return end
    f.szene, f.tier = z, a; z:SetFrameLevel(22); z:EnableMouse(false); pcall(a.SetUseCenterForOrigin, a, true, true, true); pcall(z.SetCameraOrientationByYawPitchRoll, z, math.pi, 0, 0)
    return z
end
local function szenenlicht(f)
    local z, braun = f.szene, k().heldenArt == "braun"; local a, d = braun and { 0.55, 0.33, 0.22 } or { 0.75, 0.75, 0.75 }, braun and { 0.95, 0.62, 0.42 } or { 0.95, 0.9, 0.8 }
    pcall(z.SetLightVisible, z, true); pcall(z.SetLightDirection, z, -1, 0.6, -1); pcall(z.SetLightAmbientColor, z, a[1], a[2], a[3]); pcall(z.SetLightDiffuseColor, z, d[1], d[2], d[3])
    pcall(z.SetDesaturation, z, braun and 1 or 0); pcall(z.SetPaused, z, k().heldenStill == true, false)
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
        if m.SetCamDistanceScale then pcall(m.SetCamDistanceScale, m, (f.weite or 1) / (k().heldenGross or 1) / (not f.links and math.min(k().tierGross or 1, 1) * gross() or 1)) end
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
    if not f.links and f.szene then local z = f.szene   -- genau der freie Platz, nichts ragt hinaus
        z:ClearAllPoints(); if rb then z:SetSize(rb, rh); z:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 0) else z:SetSize(b * 0.95, h * 1.3); z:SetPoint("BOTTOM", f, "BOTTOM", 0, 0) end
        local p = f.passtZu; if f.inSzene and p and not (math.abs(p[1] - (rb or b * 0.95)) < 1 and math.abs(p[2] - (rb and rh or h * 1.3)) < 1) then passeEin(f) end
    end
    if rb then   -- Rahmen = freier Platz; was darueber hinausragt, schneidet das Spiel ab
        f.modell:SetSize(rb, rh * 1.2); f.modell:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, -rh * 0.2)
    elseif f.ganz then f.modell:SetSize(b * 1.5, h * 1.35); f.modell:SetPoint("BOTTOM", f, "BOTTOM", 0, -h * 0.08)
    else f.modell:SetSize(b * 2, h * 2.9); f.modell:SetPoint("BOTTOM", f, "BOTTOM", 0, -h * 1.55) end
end
local function zeigeTier(f, laden)   -- in die Szene laden, messen, erst dann zeigen. Geht das nicht, bleibt die Figur auf dem alten Weg
    f.gang = (f.gang or 0) + 1; f.inSzene = false; local gang, z = f.gang, szene(f); f.modell:SetAlpha(1); if not z then return end
    pcall(f.tier.ClearModel, f.tier); if not hol(laden, f.tier) then z:Hide() return end
    f.modell:SetAlpha(0); z:SetAlpha(0); z:Show(); szenenlicht(f); platz(f); local n = 0
    local function schau()
        if gang ~= f.gang then return end n = n + 1
        if k().heldenArt ~= "rund" and hol(f.tier.IsLoaded, f.tier) ~= false and passeEin(f) then f.inSzene = true; z:SetAlpha(1); C_Timer.After(1, function() if gang == f.gang and f.inSzene then passeEin(f) end end) return end
        if n < 13 then C_Timer.After(0.25, schau) else z:Hide(); f.modell:SetAlpha(1) end
    end
    schau()
end
local function setzeModelle()
    links.weite, links.ganz, rechts.ganz = 1, false, true
    pcall(links.modell.ClearModel, links.modell); pcall(links.modell.SetUnit, links.modell, "player")
    pcall(rechts.modell.ClearModel, rechts.modell)
    if hol(UnitExists, "pet") then   -- Abstand im Spiel gemessen: 1.95 fuellte nur 43 % der Ecke, 1.15 ragte ueber die Tasche
        rechts.weite = 1.38 * (FAMILIE[hol(UnitCreatureFamily, "pet") or ""] or 1); rechts.art = "pet"; pcall(rechts.modell.SetUnit, rechts.modell, "pet")
        zeigeTier(rechts, function(a) return a:SetModelByUnit("pet") end)
    else
        local _, volk = hol(UnitRace, "player")
        local seite = SEITE[hol(UnitFactionGroup, "player") or ""]
        rechts.weite = 1.6; rechts.art = "tier"; rechts.nummer = TIER[volk or ""] or seite or 1147
        pcall(rechts.modell.SetDisplayInfo, rechts.modell, rechts.nummer)
        zeigeTier(rechts, function(a) return a:SetModelByCreatureDisplayID(rechts.nummer) end)
        C_Timer.After(4, function()   -- Tier nicht da: lieber der eigene Charakter als eine leere Stelle
            if rechts.art == "tier" and not rechts.inSzene and rechts.modell.GetModelFileID and not hol(rechts.modell.GetModelFileID, rechts.modell) then
                rechts.weite = 1; rechts.ganz = false; rechts.art = "selbst"; platz(rechts); pcall(rechts.modell.SetUnit, rechts.modell, "player")
            end
        end)
    end
end
local function runde()   -- blendet zwischen Figur und rundem Rahmen um; liefert true, wenn rund
    local rund = k().heldenArt == "rund"
    for _, f in ipairs({ links, rechts }) do f.modell:SetShown(not rund); f.bild:SetShown(rund); f.rahmen:SetShown(rund) end
    if not rund then return false end
    rechts.gang = (rechts.gang or 0) + 1; rechts.inSzene = false; if rechts.szene then rechts.szene:Hide() end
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
        k().tierPlatz = math.max(0.5, math.min(1, gross() + (was == "tiergross" and 0.05 or -0.05))); k().heldenAus = nil
    elseif was == "still" then k().heldenStill = not k().heldenStill or nil; k().heldenAus = nil
    else k().heldenAus = not k().heldenAus or nil end
    zeichne(true)
end
function LeistenStandardTierGroesse(v)   -- 50 bis 100: wie viel vom Platz das Tier fuellt
    if v == nil then return math.floor(gross() * 100 + 0.5) end k().tierPlatz = v < 100 and math.max(50, v) / 100 or nil; if rechts then if rechts.inSzene then passeEin(rechts) else zeichne(true) end end
end
