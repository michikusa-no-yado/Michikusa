if not MichikusaKern.an("QuestFenster") then return end -- Gegner schnell markieren. Maus auf den Gegner, Alt + mittlere Maustaste: erst Totenkopf, beim naechsten Kreuz, dann Stern und so weiter.
-- Strg + mittlere Maustaste nimmt das Zeichen weg. Dazu eine kleine Leiste ueber dem Zielfenster, sobald man in einer Gruppe einen Gegner anvisiert.
-- Das Setzen ist vom Spiel geschuetzt, darum laeuft alles ueber sichere Knoepfe, die auch im Kampf gehen.
local FOLGE = { 8, 7, 1, 4, 6, 3, 5, 2 }   -- Totenkopf, Kreuz, Stern, Dreieck, Quadrat, Diamant, Mond, Kreis
local NAMEN = { "Stern", "Kreis", "Diamant", "Dreieck", "Mond", "Quadrat", "Kreuz", "Totenkopf" }
local WEN = "[@mouseover,harm,nodead][harm,nodead]"
local TASTE, WEG = "ALT-BUTTON3", "CTRL-BUTTON3"
local setzer, loescher, leiste
local function sag(t) print("|cffffd100Markieren:|r " .. t) end
local function an() return not (QuestFensterDB and QuestFensterDB.markieren == false) end
local function knopf(name, eltern)
    local b = CreateFrame("Button", name, eltern, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyDown"); b:SetAttribute("useOnKeyDown", true); b:SetAttribute("type", "macro")
    return b
end
local function baue()
    local h = CreateFrame("Frame", "QuestFensterMarkierHalter", UIParent, "SecureHandlerBaseTemplate")
    setzer = knopf("QuestFensterMarkieren", UIParent)
    setzer:SetAttribute("folge", table.concat(FOLGE, " ")); setzer:SetAttribute("nr", 0); setzer:SetAttribute("wen", WEN)
    -- laeuft im geschuetzten Bereich, darum auch im Kampf: naechstes Zeichen, aber nur, wenn wirklich ein Gegner da ist
    SecureHandlerWrapScript(setzer, "OnClick", h, [[
        if SecureCmdOptionParse(self:GetAttribute("wen") .. " ja; nein") ~= "ja" then self:SetAttribute("macrotext", "") return end
        local nr = self:GetAttribute("nr") % 8 + 1
        self:SetAttribute("nr", nr)
        self:SetAttribute("macrotext", "/tm " .. self:GetAttribute("wen") .. " !" .. select(nr, strsplit(" ", self:GetAttribute("folge"))))
    ]])
    loescher = knopf("QuestFensterMarkeWeg", UIParent); loescher:SetAttribute("macrotext", "/tm " .. WEN .. " 0")
    leiste = CreateFrame("Frame", "QuestFensterMarkierLeiste", UIParent, "SecureHandlerStateTemplate,BackdropTemplate")
    leiste:SetSize(9 * 22 + 8, 28); leiste:SetPoint("BOTTOM", TargetFrame or UIParent, "TOP", 0, 2); leiste:SetFrameStrata("MEDIUM")
    leiste:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    leiste:SetBackdropColor(0.05, 0.045, 0.055, 0.85); leiste:SetBackdropBorderColor(0.55, 0.45, 0.3, 1)
    for i = 1, 9 do
        local z = FOLGE[i] or 0
        local b = knopf("QuestFensterMarke" .. i, leiste); b:SetSize(20, 20); b:SetPoint("LEFT", 5 + (i - 1) * 22, 0)
        b:SetAttribute("macrotext", "/tm " .. (z > 0 and "!" or "") .. z)
        b.bild = b:CreateTexture(nil, "ARTWORK"); b.bild:SetAllPoints()
        b.bild:SetTexture(z > 0 and "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. z or "Interface\\Buttons\\UI-GroupLoot-Pass-Up")
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        b:SetScript("OnEnter", function() GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(z > 0 and NAMEN[z] or "Zeichen wegnehmen", 1, 0.82, 0); GameTooltip:AddLine("Schneller: Maus auf den Gegner, Alt + mittlere Maustaste", 1, 1, 1); GameTooltip:Show() end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
end
local function stelle()   -- nur ausserhalb des Kampfes erlaubt
    if InCombatLockdown() then return end
    if not an() then
        if setzer then ClearOverrideBindings(setzer); UnregisterStateDriver(leiste, "visibility"); leiste:Hide() end
        return
    end
    if not setzer then baue() end
    ClearOverrideBindings(setzer)
    for t, k in pairs({ [TASTE] = "QuestFensterMarkieren", [WEG] = "QuestFensterMarkeWeg" }) do   -- eigene Belegung des Spielers geht vor
        if (GetBindingAction(t) or "") == "" then SetOverrideBindingClick(setzer, false, t, k) end
    end
    RegisterStateDriver(leiste, "visibility", "[group,harm,nodead] show; hide")
end
-- nicht auf UPDATE_BINDINGS hoeren: das eigene Setzen der Tasten loest es aus, das liefe im Kreis
local e = CreateFrame("Frame")
for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED" }) do e:RegisterEvent(n) end
e:SetScript("OnEvent", function(_, was)
    if was == "PLAYER_REGEN_ENABLED" and setzer and not InCombatLockdown() then setzer:SetAttribute("nr", 0) end   -- nach dem Kampf wieder mit dem Totenkopf anfangen
    if was ~= "PLAYER_REGEN_ENABLED" or not setzer then stelle() end
end)
SLASH_QFMARKIEREN1, SLASH_QFMARKIEREN2 = "/markieren", "/marker"
SlashCmdList.QFMARKIEREN = function(m)
    if InCombatLockdown() then sag("Das geht erst nach dem Kampf.") return end
    if (m or ""):lower():match("^%s*neu") then if setzer then setzer:SetAttribute("nr", 0) end sag("Es geht wieder mit dem Totenkopf los.") return end
    QuestFensterDB = QuestFensterDB or {}
    if an() then QuestFensterDB.markieren = false else QuestFensterDB.markieren = nil end
    stelle(); sag(an() and "An. Maus auf den Gegner, dann Alt + mittlere Maustaste. Strg + mittlere Maustaste nimmt das Zeichen weg." or "Aus.")
end
