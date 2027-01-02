-- Michikusa: das Gilden-Addon von Michikusa no Yado. GPL-3.0-or-later, siehe LICENSE.txt und AENDERUNGEN.txt.
-- Kern: entscheidet, welche Teile laufen, haelt die Teile getrennt und reicht gespeicherte Daten weiter.
local ADDON = ...
MichikusaKern = MichikusaKern or {}
local K = MichikusaKern
K.ladeStart = debugprofilestop and tonumber(debugprofilestop()) or nil
K.NAME, K.VERSION = "Michikusa", "1.9.4"
K.DISCORD = "https://discord.gg/HFdZaYVEfE"   -- die EINE Stelle fuer die Adresse, Gross- und Kleinschreibung zaehlt
K.NETZ = "https://github.com/michikusa-no-yado/Michikusa"   -- Quelltext und neue Fassungen, ebenfalls nur hier
K.BILDER = "Interface\\AddOns\\Michikusa\\Bilder\\"
K.OEFFENTLICH = true   -- nur paket.py stellt das im Paket fuer alle um: Standort in der Gilde erst nach Zustimmung, eigene Einstellungen gehen vor

-- Teile: frueher eigene Addons. Reihenfolge = Ladereihenfolge von frueher.
K.TEILE = {
    { name = "Berater", titel = "Berater", version = "0.27", sv = { "BeraterDB", "BeraterCharDB" } },
    { name = "LeistenStandard", titel = "Leisten", version = "2.5", sv = { "LeistenStandardKonto", "LeistenStandardDB" }, braucht = "Bartender4" },
    { name = "OneForAll", titel = "Handbuch", version = "6.22.0", sv = { "OneForAllDB", "ForeverCompanionDB", "ForeverLibraryTrackerDB", "OneForAllCharDB", "ForeverCompanionCharDB" } },
    { name = "QuestFenster", titel = "Quest-Fenster", version = "2.50", sv = { "QuestFensterDB", "QuestFensterWege", "QuestFensterCharDB" } },
}
local A = C_AddOns
local function frag(f, ...) if not f then return end local ok, a, b, c, d, e = pcall(f, ...); if ok then return a, b, c, d, e end end
local geladen = A and A.IsAddOnLoaded or IsAddOnLoaded
-- Laeuft das alte Addon noch einzeln? Dann ruht unser Teil, damit nichts doppelt erscheint.
local function altAn(name)
    if frag(geladen, name) then return true end
    local _, _, _, ladbar, grund = frag(A and A.GetAddOnInfo or GetAddOnInfo, name)
    return ladbar == true and grund ~= "DISABLED" and grund ~= "MISSING"
end
local teil = {}
for _, t in ipairs(K.TEILE) do
    teil[t.name] = t; t.ns = {}
    if altAn(t.name) then t.ruht = "alt"
    elseif t.braucht and not frag(geladen, t.braucht) then t.ruht = "fehlt" end
end
function K.an(name) local t = teil[name]; return t ~= nil and not t.ruht end
function K.teil(name) return teil[name] end
function K.modul(name) return ADDON, teil[name].ns end   -- ersetzt das "..." am Anfang der alten Dateien: jeder Teil behaelt seine eigene Tabelle
function K.version(name) return teil[name] and teil[name].version end
function K.geladen(name) if teil[name] then return true end return geladen(name) end   -- fuer Anzeigen, die nach "OneForAll" fragen

-- Gespeicherte Daten --------------------------------------------------------------------------------------------------
-- Die Namen sind dieselben wie frueher. Laeuft ein altes Addon einzeln, darf unsere Kopie seine Tabelle nicht verdraengen.
local vorher = {}
for _, t in ipairs(K.TEILE) do if t.ruht == "alt" then for _, v in ipairs(t.sv) do vorher[v] = { _G[v] } end end end
local function hinein(ziel, quelle)   -- Inhalt tauschen, die Tabelle selbst bleibt dieselbe
    for k in pairs(ziel) do ziel[k] = nil end
    for k, v in pairs(quelle) do ziel[k] = v end
end
local mitgabe = {}
-- Hat ein Charakter schon unseren Teil genommen und ein anderer laeuft noch mit dem alten Addon, gehoert der Kontostand uns: Er wird beiseitegelegt,
-- solange das alte laeuft, und kommt danach zurueck. Sonst schriebe das alte Addon seinen aelteren Stand darueber.
local function vomKonto(v) return not v:find("CharDB", 1, true) and v ~= "LeistenStandardDB" end
local uns = {}
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED"); f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, ev, name)
    if ev == "ADDON_LOADED" and name == ADDON then
        K.neuHier = type(MichikusaDB) ~= "table" or next(MichikusaDB) == nil   -- hatte noch nie Michikusa: dann darf der Start-Assistent fragen
        MichikusaDB = type(MichikusaDB) == "table" and MichikusaDB or {}
        MichikusaCharDB = type(MichikusaCharDB) == "table" and MichikusaCharDB or {}
        -- MinimapButtonButton sammelt jeden Knopf an der Minikarte ein, auch unseren Fuchs. Einmal bitten wir es, IHN stehen zu lassen; alle anderen Knoepfe bleiben, wo sie sind.
        local mbb = MinimapButtonButtonOptions; if not MichikusaDB.fuchsFrei and type(mbb) == "table" and type(mbb.blacklist) == "table" then mbb.blacklist["LibDBIcon10_OneForAll"] = true; mbb.blacklist["OneForAllMinimapButton"] = true; MichikusaDB.fuchsFrei = true end
        for _, t in ipairs(K.TEILE) do
            local eigen = MichikusaDB.eigen and MichikusaDB.eigen[t.name]
            if eigen and not t.ruht then
                local b = MichikusaDB.bewahrt and MichikusaDB.bewahrt[t.name]
                if b then for v, inhalt in pairs(b) do if type(_G[v]) == "table" and type(inhalt) == "table" then hinein(_G[v], inhalt) else _G[v] = inhalt end end MichikusaDB.bewahrt[t.name] = nil end
            elseif eigen and t.ruht == "alt" and not (MichikusaCharDB.uebergabe and MichikusaCharDB.uebergabe[t.name]) then
                uns[#uns + 1] = t.name; MichikusaDB.bewahrt = MichikusaDB.bewahrt or {}
                if not MichikusaDB.bewahrt[t.name] then local b = {}; for _, v in ipairs(t.sv) do if vomKonto(v) and _G[v] ~= vorher[v][1] then b[v] = _G[v] end end MichikusaDB.bewahrt[t.name] = b end
            end
            if t.ruht == "alt" then
                local mit = MichikusaCharDB.uebergabe and MichikusaCharDB.uebergabe[t.name]
                local schonDa = frag(geladen, t.name)
                for _, v in ipairs(t.sv) do
                    local unser, alt = _G[v], vorher[v][1]
                    if mit and type(unser) == "table" then
                        if schonDa and type(alt) == "table" then hinein(alt, unser); _G[v] = alt else mitgabe[t.name] = mitgabe[t.name] or {}; mitgabe[t.name][v] = unser end
                    elseif schonDa then _G[v] = alt end
                end
                if schonDa and mit then MichikusaCharDB.uebergabe[t.name] = nil end
            end
        end
    elseif ev == "ADDON_LOADED" and mitgabe[name] then   -- zurueck zum alten Addon: es bekommt den neuesten Stand
        for v, inhalt in pairs(mitgabe[name]) do if type(_G[v]) == "table" and _G[v] ~= inhalt then hinein(_G[v], inhalt) else _G[v] = inhalt end end
        mitgabe[name] = nil
        if MichikusaCharDB and MichikusaCharDB.uebergabe then MichikusaCharDB.uebergabe[name] = nil end
    elseif ev == "PLAYER_LOGIN" then
        C_Timer.After(6, function()
            local alt = {}
            for _, t in ipairs(K.TEILE) do if t.ruht == "alt" then alt[#alt + 1] = t.name end end
            if #uns > 0 then print("|cffd8b04aMichikusa:|r Auf einem anderen Charakter nimmst du schon unseren Teil (" .. table.concat(uns, ", ") .. "). Wechsle hier auch: /michi, Bereich Profile. Bis dahin gilt hier der alte Stand.") end
            if #alt > 0 then print("|cffd8b04aMichikusa:|r " .. table.concat(alt, ", ") .. (#alt == 1 and " läuft noch einzeln. Dieser Teil ruht hier, damit nichts doppelt erscheint." or " laufen noch einzeln. Diese Teile ruhen hier, damit nichts doppelt erscheint.")) end
        end)
    end
end)

-- Ein Klick wechselt zwischen altem Addon und unserem Teil (nur ausserhalb des Kampfes, laedt danach neu)
function K.wechsle(name, zumAlten)
    if InCombatLockdown() then print("|cffd8b04aMichikusa:|r Das geht nur außerhalb des Kampfes.") return false end
    local _, _, _, _, grund = frag(A and A.GetAddOnInfo, name)
    if zumAlten and grund == "MISSING" then print("|cffd8b04aMichikusa:|r " .. name .. " ist nicht mehr installiert.") return false end
    local ich = UnitGUID and UnitGUID("player") or nil
    if zumAlten then
        MichikusaCharDB.uebergabe = MichikusaCharDB.uebergabe or {}; MichikusaCharDB.uebergabe[name] = true
        if MichikusaDB.eigen then MichikusaDB.eigen[name] = nil end if MichikusaDB.bewahrt then MichikusaDB.bewahrt[name] = nil end
        frag(A.EnableAddOn, name, ich)
    else
        if not (MichikusaDB.eigen and MichikusaDB.eigen[name]) then MichikusaDB.eigen = MichikusaDB.eigen or {}; MichikusaDB.eigen[name] = true end
        frag(A.DisableAddOn, name, ich)
    end
    ReloadUI()
    return true
end
