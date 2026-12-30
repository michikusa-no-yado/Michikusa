-- Michikusa: Auswertung nach dem Kampf. Das Spiel hat eine eigene Schadensanzeige (Blizzard_DamageMeter, Einstellung damageMeterEnabled) und zaehlt selbst mit.
-- Im Kampf sind die Zahlen fuer Addons GEHEIM. Darum: live zeigt das Fenster des Spiels, danach fasst unsere Tabelle alles zusammen.
-- Wir zaehlen nichts selbst und fassen das Fenster des Spiels nicht an (sonst duerfte es selbst nicht mehr rechnen).
local K = MichikusaKern
local P, Z = K.planer, K.zusatz
local rein = P.rein
local A = {}
K.kampf = A
A.SPALTEN = { { 0, "schaden" }, { 2, "heilung" }, { 5, "unter" }, { 9, "tode" } }   -- Nummern aus Enum.DamageMeterType
local function geheim(v) return issecretvalue ~= nil and issecretvalue(v) == true end
function A.kann() return C_DamageMeter ~= nil and C_DamageMeter.GetCombatSessionFromType ~= nil and rein((C_DamageMeter.IsDamageMeterAvailable())) ~= false end
function A.kaempfe()   -- Gesamt, letzter Kampf, davor
    local r = { { art = 0, name = "Alles zusammen" }, { art = 1, name = "Letzter Kampf" } }; local l = A.kann() and K.sicher(C_DamageMeter.GetAvailableCombatSessions) or {}
    for i = #l, 1, -1 do local s = l[i]; if #r < 12 and rein(s.sessionID) then local n = rein(s.name); r[#r + 1] = { id = s.sessionID, name = type(n) == "string" and n ~= "" and P.sauber(n, 28) or "Kampf " .. s.sessionID } end end return r
end
function A.lies(k)   -- Tabelle je Person oder nil und "geheim" oder "aus"
    if InCombatLockdown() then return nil, "geheim" end
    if not A.kann() then return nil, "aus" end
    local je, l, dauer = {}, {}, nil
    for _, sp in ipairs(A.SPALTEN) do
        local s; if k.id then s = K.sicher(C_DamageMeter.GetCombatSessionFromID, k.id, sp[1]) else s = K.sicher(C_DamageMeter.GetCombatSessionFromType, k.art, sp[1]) end
        if geheim(s) then return nil, "geheim" end
        if type(s) == "table" then
            dauer = dauer or tonumber(rein(s.durationSeconds))
            for _, q in ipairs(s.combatSources or {}) do
                if geheim(q.name) or geheim(q.totalAmount) then return nil, "geheim" end
                local n = rein(q.sourceGUID) or q.name; local x = je[n]
                if not x then x = { name = P.sauber(q.name, 40), klasse = q.classFilename, ich = q.isLocalPlayer == true, schaden = 0, heilung = 0, unter = 0, tode = 0, js = 0 }; je[n] = x; l[#l + 1] = x end
                if sp[2] == "tode" then x.tode = x.tode + 1 else x[sp[2]] = x[sp[2]] + (tonumber(q.totalAmount) or 0) end   -- jeder Tod ist dort ein eigener Eintrag
                if sp[2] == "schaden" then x.js = tonumber(rein(q.amountPerSecond)) or 0 end
            end
        end
    end
    table.sort(l, function(a, b) if a.schaden ~= b.schaden then return a.schaden > b.schaden end if a.heilung ~= b.heilung then return a.heilung > b.heilung end return a.name < b.name end)
    return l, nil, dauer
end
function A.zahl(n) local s = tostring(math.floor(n + 0.5)); while true do local t, k = s:gsub("^(%d+)(%d%d%d)", "%1.%2"); s = t; if k == 0 then return s end end end
local f, stelle = nil, 2
local function baue()
    f = CreateFrame("Frame", "MichikusaKampf", UIParent, "BackdropTemplate"); K.rand(f); f:SetSize(450, 276)
    local p = Z.db().kampfPlatz; if p then f:SetPoint(p[1], UIParent, p[1], p[2], p[3]) else f:SetPoint("BOTTOMRIGHT", -330, 260) end
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing(); local a, _, _, x, y = f:GetPoint(1); Z.db().kampfPlatz = { a, x, y } end)
    f.x = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.x:SetSize(26, 26); f.x:SetPoint("TOPRIGHT", -5, -5); f.x:SetScript("OnClick", function() f:Hide() end)
    f.l = K.knopf(f, "<", 24, 20, function() stelle = stelle - 1; A.male() end); f.l:SetPoint("TOPLEFT", 16, -14); f.r = K.knopf(f, ">", 24, 20, function() stelle = stelle + 1; A.male() end); f.r:SetPoint("TOPLEFT", 252, -14)
    f.n = K.schrift(f, "GameFontNormal", K.GOLD); f.n:SetPoint("TOPLEFT", 44, -18); f.n:SetWidth(204); f.n:SetJustifyH("CENTER"); f.n:SetWordWrap(false)
    f.zeit = K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }); f.zeit:SetPoint("TOPLEFT", 288, -20); f.z = {}
    for i, n in ipairs({ "Schaden (je Sek.)", "Heilung", "Unterbrochen", "Tode" }) do local t = K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }); t:SetPoint("TOPRIGHT", ({ -214, -142, -60, -20 })[i], -44); t:SetText(n); t:SetJustifyH("RIGHT") end
    for n = 1, 9 do
        local z = CreateFrame("Frame", nil, f); z:SetSize(418, 21); z:SetPoint("TOPLEFT", 16, -60 - (n - 1) * 22); z.b = z:CreateTexture(nil, "BACKGROUND"); z.b:SetTexture("Interface\\TargetingFrame\\UI-StatusBar"); z.b:SetPoint("TOPLEFT"); z.b:SetHeight(20); z.t = {}
        for i = 0, 4 do local t = K.schrift(z, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); if i == 0 then t:SetPoint("LEFT", 6, 0); t:SetWidth(120); t:SetWordWrap(false) else t:SetPoint("RIGHT", ({ -198, -126, -44, -4 })[i], 0); t:SetJustifyH("RIGHT") end z.t[i] = t end f.z[n] = z
    end
    f.h = K.schrift(f, "GameFontHighlight", { 0.66, 0.62, 0.55 }); f.h:SetPoint("TOP", 0, -72); f.h:SetWidth(340); f.h:SetJustifyH("CENTER"); f.h:SetWordWrap(true); f:Hide()
end
function A.male()
    if not f or not f:IsShown() then return end
    local k = A.kaempfe(); stelle = (stelle - 1) % #k + 1; local w = k[stelle]; local l, warum, dauer = A.lies(w)
    f.n:SetText(w.name); f.zeit:SetText(dauer and dauer > 0 and ("%d:%02d"):format(math.floor(dauer / 60), math.floor(dauer % 60)) or ""); l = l or {}
    f.h:SetText(warum == "geheim" and "Im Kampf hält das Spiel die Zahlen geheim. Gleich danach stehen sie hier." or warum == "aus" and "Die Schadensanzeige des Spiels ist nicht verfügbar." or #l == 0 and "Noch kein Kampf gezählt." or "")
    f:SetHeight(#l == 0 and 130 or 78 + math.min(#f.z, #l) * 22)
    local max = 1; for _, x in ipairs(l) do max = math.max(max, x.schaden) end
    for n, z in ipairs(f.z) do
        local x = l[n]; z:SetShown(x ~= nil)
        if x then
            local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[x.klasse]; z.b:SetVertexColor(c and c.r or 0.5, c and c.g or 0.5, c and c.b or 0.5, x.ich and 0.7 or 0.4); z.b:SetWidth(math.max(1, 418 * x.schaden / max)); z.t[0]:SetText(x.name)
            z.t[1]:SetText(A.zahl(x.schaden) .. (x.js > 0 and " (" .. A.zahl(x.js) .. ")" or "")); z.t[2]:SetText(x.heilung > 0 and A.zahl(x.heilung) or ""); z.t[3]:SetText(x.unter > 0 and A.zahl(x.unter) or ""); z.t[4]:SetText(x.tode > 0 and x.tode or "")
        end
    end
end
function A.zeige() if not Z.an("kampf") then return false end if not f then baue() end f:Show(); A.male(); return true end
function A.anwenden()
    local d = Z.db()
    if Z.an("kampf") then   -- ohne die Zaehlung des Spiels gibt es keine Zahlen
        if d.kampfVorher == nil then d.kampfVorher = GetCVar("damageMeterEnabled") or "0" end if GetCVar("damageMeterEnabled") ~= "1" and not InCombatLockdown() then SetCVar("damageMeterEnabled", "1") end
    else
        if d.kampfVorher ~= nil and d.kampf ~= true and not InCombatLockdown() then SetCVar("damageMeterEnabled", d.kampfVorher); d.kampfVorher = nil end if f then f:Hide() end
    end
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "DAMAGE_METER_RESET" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev)
    if not Z.an("kampf") then return end
    if ev == "PLAYER_LOGIN" then A.anwenden() elseif ev == "PLAYER_REGEN_ENABLED" then C_Timer.After(1.5, function() K.sicher(A.male) end) else K.sicher(A.male) end
end)
