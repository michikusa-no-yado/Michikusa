-- Michikusa: Taschen. Das Spiel kann schon: alle Taschen in EINEM Fenster (Einstellung combinedBags), Suche und Sortieren per Knopf.
-- Wir bauen das nicht nach, sondern schalten es ein und legen unsere Leiste mit Kategorien dazu.
-- Die Plaetze bleiben die Knoepfe des Spiels: nichts wird angefasst, bewegt oder benutzt. Den Pfeil "besser fuer mich" malt der Berater dort ohnehin.
local K = MichikusaKern
local P, Q, Z = K.planer, K.quest, K.zusatz
local rein = P.rein
local T = {}
K.taschen = T
T.ART = { { "alle", "Alles" }, { "besser", "Besser" }, { "kleidung", "Ausrüstung" }, { "verbrauch", "Verbrauch" }, { "handwerk", "Handwerk" }, { "quest", "Quests" }, { "grau", "Plunder" } }
local function info(b, s)
    local i = K.sicher(C_Container.GetContainerItemInfo, b, s); if type(i) ~= "table" or not rein(i.itemID) then return end
    local q = K.sicher(C_Container.GetContainerItemQuestInfo, b, s)
    return { id = rein(i.itemID), n = tonumber(rein(i.stackCount)) or 1, guete = tonumber(rein(i.quality)) or 1, link = rein(i.hyperlink), quest = type(q) == "table" and (rein(q.isQuestItem) == true or rein(q.questID) ~= nil) or false }
end
function T.art(i)   -- genau eine Kategorie je Gegenstand; Questsachen und Startgegenstaende zuerst, damit sie nie als Plunder gelten
    local klasse = tonumber(rein(select(6, (C_Item.GetItemInfoInstant or GetItemInfoInstant)(i.id))))
    if i.quest or klasse == 12 or klasse == 13 or Q.nochGebraucht(i.id) then return "quest" end
    if i.guete == 0 then return "grau" end
    if klasse == 2 or klasse == 4 or klasse == 1 or klasse == 11 then return "kleidung" elseif klasse == 7 or klasse == 9 or klasse == 5 or klasse == 3 then return "handwerk" end
    return "verbrauch"
end
function T.besser(i) return K.besser(i.id) == true end
function T.passt(i, wahl) if wahl == "alle" then return true elseif wahl == "besser" then return T.besser(i) end return T.art(i) == wahl end
function T.zaehle()
    local r = { frei = 0, platz = 0, geld = 0 }; for _, a in ipairs(T.ART) do r[a[1]] = 0 end
    for b = 0, 4 do for s = 1, tonumber(rein(C_Container.GetContainerNumSlots(b))) or 0 do
        r.platz = r.platz + 1; local i = info(b, s)
        if not i then r.frei = r.frei + 1 else
            r.alle = r.alle + 1; local a = T.art(i); r[a] = r[a] + 1; if T.besser(i) then r.besser = r.besser + 1 end
            if a == "grau" then r.geld = r.geld + (tonumber(rein(select(11, (C_Item.GetItemInfo or GetItemInfo)(i.link or i.id)))) or 0) * i.n end
        end
    end end
    return r
end
local leiste, wahl, schleier = nil, "alle", {}
T.schleier = schleier
local function knoepfe() local r = {}; local f = ContainerFrameCombinedBags; if f and f:IsShown() and f.EnumerateValidItems then for _, k in f:EnumerateValidItems() do r[#r + 1] = k end end return r end
function T.male()
    if not leiste then return end
    local fenster = ContainerFrameCombinedBags; local da = Z.an("taschen") and fenster ~= nil and fenster:IsShown() == true; leiste:SetShown(da)
    for _, s in pairs(schleier) do s:Hide() end if not da then return end
    local z = T.zaehle(); if wahl ~= "alle" and z[wahl] == 0 then wahl = "alle" end
    for _, a in ipairs(T.ART) do local k = leiste.k[a[1]]; k:SetText(a[2] .. (a[1] ~= "alle" and z[a[1]] > 0 and " " .. z[a[1]] or "")); k:SetAlpha(a[1] == wahl and 1 or 0.65); k:SetEnabled(a[1] == "alle" or z[a[1]] > 0) end
    leiste.t:SetText(("%d von %d Plätzen frei"):format(z.frei, z.platz) .. (z.geld > 0 and "   Plunder: " .. C_CurrencyInfo.GetCoinTextureString(z.geld) or ""))
    if wahl == "alle" then return end
    for n, k in ipairs(knoepfe()) do
        local i = info(k:GetBagID(), k:GetID())
        if i and not T.passt(i, wahl) then
            local s = schleier[n]; if not s then s = CreateFrame("Frame", nil, leiste); s:EnableMouse(false); s.t = s:CreateTexture(nil, "OVERLAY"); s.t:SetAllPoints(); s.t:SetColorTexture(0, 0, 0, 0.74); schleier[n] = s end
            s:SetFrameStrata("HIGH"); s:ClearAllPoints(); s:SetAllPoints(k); s:Show()
        end
    end
end
local function baue()
    leiste = CreateFrame("Frame", "MichikusaTaschen", UIParent, "BackdropTemplate"); K.rand(leiste); leiste:SetSize(356, 104); leiste:SetFrameStrata("MEDIUM"); leiste:EnableMouse(true); leiste.k = {}
    if ContainerFrameCombinedBags then leiste:SetPoint("BOTTOMRIGHT", ContainerFrameCombinedBags, "TOPRIGHT", 0, 2) else leiste:SetPoint("CENTER") end
    for n, a in ipairs(T.ART) do
        local k = K.knopf(leiste, a[2], ({ 80, 110, 128, 90, 90, 68, 70 })[n], 20, function() T.wahl(a[1]) end)
        k:SetPoint("TOPLEFT", ({ 16, 98, 210, 16, 108, 200, 270 })[n], n <= 3 and -16 or -39); leiste.k[a[1]] = k
    end
    leiste.t = K.schrift(leiste, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); leiste.t:SetPoint("BOTTOMLEFT", 18, 18); leiste:Hide()
    if ContainerFrameCombinedBags then ContainerFrameCombinedBags:HookScript("OnShow", function() wahl = "alle"; C_Timer.After(0, function() K.sicher(T.male) end) end); ContainerFrameCombinedBags:HookScript("OnHide", function() K.sicher(T.male) end) end
end
function T.wahl(w) if w then wahl = w; T.male() end return wahl end
function T.anwenden()
    local d = Z.db()
    if Z.an("taschen") then
        if d.taschenVorher == nil then d.taschenVorher = GetCVar("combinedBags") or "0" end
        if GetCVar("combinedBags") ~= "1" and not InCombatLockdown() then SetCVar("combinedBags", "1") end
        if not leiste then baue() end
    elseif d.taschenVorher ~= nil and d.taschen ~= true and not InCombatLockdown() then SetCVar("combinedBags", d.taschenVorher); d.taschenVorher = nil end   -- wieder wie vorher
    T.male()
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "BAG_UPDATE_DELAYED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev) if ev == "PLAYER_LOGIN" then if Z.an("taschen") then T.anwenden() end elseif leiste and leiste:IsShown() then K.sicher(T.male) end end)
