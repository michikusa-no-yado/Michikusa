if not MichikusaKern.an("QuestFenster") then return end -- Gildenfenster des Spiels aufraeumen: Im Deutschen liegen "[Zum Bearbeiten anklicken]" und "[Klicken, um Filter einzurichten]" ueber den
-- Ueberschriften. Die Knoepfe bekommen kurze Worte aus dem Spiel selbst, und die Nachricht des Tages nutzt den leeren Platz darunter.
local function kurz(k, wort)
    if not k or not wort then return end
    local t = k:GetFontString()
    k:SetText("[" .. wort .. "]")
    if t then k:SetWidth((t:GetStringWidth() or 0) + 4) end
end
local function suche(f, text, tief)   -- Knopf mit genau diesem Text, auch in Unterfenstern
    for _, k in ipairs({ f:GetChildren() }) do
        if k.GetText and k.GetFontString and k:GetText() == text then return k end
        local x = tief < 3 and k.GetChildren and suche(k, text, tief + 1)
        if x then return x end
    end
end
local function ordne()
    local d = CommunitiesFrame and CommunitiesFrame.GuildDetailsFrame
    if not d then return end
    local i, n = d.Info, d.News
    if i then
        kurz(i.EditMOTDButton, EDIT); kurz(i.EditDetailsButton, EDIT)
        local h = i:GetHeight() or 0
        if i.MOTDScrollFrame and i.Bar1Left and not i.Bar1Left:IsShown() and h > 0 then i.MOTDScrollFrame:SetHeight(math.max(46, h - 128 - 22 - 12)) end   -- 128: ab hier die Gildeninformationen
    end
    local wort, k = type(FILTER) == "string" and FILTER or "Filter", n and n.SetFiltersButton
    if k then kurz(k, wort) end
    k = GUILD_SET_FILTERS_LINK and suche(d, GUILD_SET_FILTERS_LINK, 0)   -- heisst der Knopf in dieser Fassung anders: am Text erkennen
    if k then kurz(k, wort) end
end
local fertig
local function haenge()
    local d = CommunitiesFrame and CommunitiesFrame.GuildDetailsFrame
    if fertig or not d then return end
    fertig = true
    d:HookScript("OnShow", function() ordne(); C_Timer.After(0.3, ordne); C_Timer.After(1.5, ordne) end)   -- die Aufgabenliste darueber blendet das Spiel erst etwas spaeter aus
    ordne()
end
local e = CreateFrame("Frame")
e:RegisterEvent("ADDON_LOADED")
e:SetScript("OnEvent", function(_, _, name) if name == "Blizzard_Communities" then haenge() end end)
haenge()
