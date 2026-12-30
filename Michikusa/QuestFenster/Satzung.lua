if not MichikusaKern.an("QuestFenster") then return end -- Fuer Gildengruender: /satzung fluestert dem angeklickten Spieler die Bitte um eine Unterschrift. /satzung knopf legt dafuer einen Knopf in die Leiste.
-- Gesendet wird nur auf Tastendruck oder Klick, immer nur an das eigene Ziel und an jeden hoechstens einmal je 5 Minuten.
local TEXT = "Hey! Wir gründen gerade eine neue Gilde und brauchen dafür noch Unterschriften. Könntest du mir kurz die Gildensatzung unterschreiben? Vielen Dank schon mal im Voraus!"
local ENGLISCH = "Hey! We are founding a new guild and still need a few signatures. Could you please sign our guild charter real quick? Thank you so much in advance!"
local KNOEPFE = { { "Satzung", "INV_Scroll_03", "/satzung", "deutsch" }, { "Charter", "INV_Scroll_06", "/satzung en", "englisch" } }
local gefragt = {}
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function sag(t) print("|cffffd100Gildensatzung:|r " .. t) end
local function text(en) local d = QuestFensterDB or {}; if en then return d.satzungEn or ENGLISCH end return d.satzung or TEXT end
local function voll(u)   -- wie das Spiel selbst beim Fluestern: Vor- und Nachname
    local n = NameUtil and ruf(NameUtil.GetUnmodifiedUnitFullName, u)
    if type(n) == "string" and n ~= "" then return n end
    local a, b = ruf(UnitFullName or UnitName, u)
    return a and (b and b ~= "" and a .. "-" .. b or a)
end
local function frage(en)
    if not ruf(UnitExists, "target") or not ruf(UnitIsPlayer, "target") then sag("Klick zuerst einen Spieler an.") return end
    if ruf(UnitIsUnit, "target", "player") then sag("Das bist du selbst.") return end
    if ruf(UnitFactionGroup, "target") ~= ruf(UnitFactionGroup, "player") then sag("Der Spieler gehört zur anderen Seite.") return end
    local name, gilde = voll("target"), ruf(GetGuildInfo, "target")
    if not name then sag("Das Spiel verrät den Namen gerade nicht.") return end
    if gilde then sag(name .. " ist schon in einer Gilde: " .. gilde .. ".") return end
    local merk = name .. (en and "/en" or "")   -- wer kein Deutsch versteht, darf gleich danach auf Englisch gefragt werden
    if gefragt[merk] and GetTime() - gefragt[merk] < 300 then sag(name .. " hast du gerade erst gefragt.") return end
    if C_ChatInfo and ruf(C_ChatInfo.InChatMessagingLockdown) then sag("Hier lässt das Spiel gerade keine Nachricht zu. Versuch es gleich noch einmal.") return end
    local senden = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if pcall(senden, text(en), "WHISPER", nil, name) then gefragt[merk] = GetTime() else sag("Die Nachricht ging nicht raus.") end
end
local function einKnopf(k)
    local titel, bild, befehl, sprache = k[1], k[2], k[3], k[4]
    local nr = ruf(GetMacroIndexByName, titel)
    if not nr or nr == 0 then nr = ruf(CreateMacro, titel, bild, befehl) end
    if not nr or nr == 0 then sag("Das Makro ließ sich nicht anlegen. Vielleicht sind alle Plätze belegt.") return end
    local function taste(p)
        local t = ruf(GetBindingKey, "MULTIACTIONBAR1BUTTON" .. p)
        return t and (t:gsub("SHIFT%-", "Umschalt+"):gsub("ALT%-", "Alt+"):gsub("CTRL%-", "Strg+")) or "Platz " .. p
    end
    for p = 1, 12 do   -- schon auf der Leiste ueber der Hauptleiste?
        local art, id = ruf(GetActionInfo, 60 + p)
        if art == "macro" and (id == nr or ruf(GetActionText, 60 + p) == titel) then sag("Knopf " .. sprache .. ": " .. taste(p)) return end
    end
    for p = 1, 12 do
        if not HasAction(60 + p) then
            ClearCursor(); pcall(PickupMacro, nr); pcall(PlaceAction, 60 + p); ClearCursor()
            if HasAction(60 + p) then sag("Neuer Knopf " .. sprache .. ": " .. taste(p)) return end
        end
    end
    sag("In der Leiste ist kein Platz frei. Das Makro heißt " .. titel .. ", du findest es mit /makro.")
end
local function knopf()
    if InCombatLockdown() then sag("Die Knöpfe lege ich erst nach dem Kampf an.") return end
    for _, k in ipairs(KNOEPFE) do einKnopf(k) end
end
local function weg(leise)   -- beide Knoepfe aus den Leisten nehmen und ihre Makros loeschen, nur die von hier (Name UND Befehl)
    if InCombatLockdown() then if not leise then sag("Das geht erst nach dem Kampf.") end return end
    local n = 0
    for _, k in ipairs(KNOEPFE) do
        local nr = ruf(GetMacroIndexByName, k[1])
        local inhalt = nr and nr > 0 and ruf(GetMacroBody, nr)
        if type(inhalt) == "string" and inhalt:match("^%s*(.-)%s*$") == k[3] then
            for p = 1, 180 do
                local art, id = ruf(GetActionInfo, p)
                if art == "macro" and (id == nr or ruf(GetActionText, p) == k[1]) then ClearCursor(); pcall(PickupAction, p); ClearCursor() end
            end
            if pcall(DeleteMacro, nr) then n = n + 1 end
        end
    end
    if n > 0 then sag("Die Knöpfe zum Gründen sind weg. Mit /satzung knopf kommen sie wieder.") elseif not leise then sag("Es sind keine Knöpfe da.") end
    return true
end
-- Wer in einer Gilde ist, braucht sie nicht mehr: einmal je Charakter von selbst aufraeumen
local e = CreateFrame("Frame")
e:RegisterEvent("PLAYER_ENTERING_WORLD"); e:RegisterEvent("PLAYER_REGEN_ENABLED")
e:SetScript("OnEvent", function()
    C_Timer.After(8, function()
        QuestFensterCharDB = QuestFensterCharDB or {}
        if not QuestFensterCharDB.satzungWeg and ruf(IsInGuild) and weg(true) then QuestFensterCharDB.satzungWeg = true end
    end)
end)
SLASH_QFSATZUNG1 = "/satzung"
SlashCmdList.QFSATZUNG = function(m)
    m = (m or ""):match("^%s*(.-)%s*$")
    local was, rest = m:match("^(%S+)%s*(.*)$")
    was = was and was:lower()   -- "Knopf" und "Text" gross geschrieben gelten auch
    if not was then frage()
    elseif was == "en" and rest == "" then frage(true)
    elseif was == "en" then QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.satzungEn = rest:sub(1, 250); sag("Neuer englischer Text: " .. QuestFensterDB.satzungEn)
    elseif was == "weg" then weg()
    elseif was:find("knopf", 1, true) or was:find("taste", 1, true) then knopf()
    elseif was == "text" and rest ~= "" then QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.satzung = rest:sub(1, 250); sag("Neuer Text: " .. QuestFensterDB.satzung)
    elseif was == "text" then QuestFensterDB.satzung = nil; sag("Wieder der alte Text: " .. TEXT)
    else sag("/satzung fragt dein Ziel auf Deutsch, /satzung en auf Englisch, /satzung knopf legt beide Knöpfe an, /satzung weg nimmt sie wieder heraus, /satzung text … ändert den Text.") end
end
