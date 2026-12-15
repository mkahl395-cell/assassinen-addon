-- Assassinen Abklingzeiten – wichtige PvP-Fähigkeiten der Feinde als Symbole über ihrer Namensplakette.
-- Ohne Kampflog sehen wir nur, was das Spiel uns über Plaketten, Ziel und Fokus meldet:
-- gewirkte Zauber (UNIT_SPELLCAST_SUCCEEDED) und sichtbare Buffs (Eisblock, Entrinnen, Baumrinde …).
-- Die Zeiten sind die Grundwerte ohne Talente; gemerkt wird je Feind, auch wenn seine Plakette kurz weg ist.

local ADDON_NAME, ns = ...
local CD = {}
ns.Abklingen = CD

local MAX_ICONS = 5
local TICK = 0.2
local TRINKET_CD = 300

-- { Zauber-ID, Abklingzeit, Buff sichtbar?, Klasse }  – passende Ränge werden über den Namen erkannt
local LIST = {
    -- Schurke
    { 1856, 300, false, "ROGUE" },  -- Verschwinden
    { 2094, 300, false, "ROGUE" },  -- Blenden
    { 1766, 10, false, "ROGUE" },   -- Tritt
    { 1776, 10, false, "ROGUE" },   -- Solarplexus
    { 408, 20, false, "ROGUE" },    -- Nierenhieb
    { 5277, 300, true, "ROGUE" },   -- Entrinnen
    { 2983, 300, true, "ROGUE" },   -- Sprinten
    { 14177, 180, false, "ROGUE" }, -- Kaltblütigkeit
    { 13750, 300, true, "ROGUE" },  -- Adrenalinrausch
    { 13877, 120, true, "ROGUE" },  -- Klingenwirbel
    { 14185, 600, false, "ROGUE", reset = "class" }, -- Vorbereitung: alle anderen Schurken-Abklingzeiten fertig
    -- Magier
    { 1953, 15, false, "MAGE" },    -- Blinzeln
    { 2139, 30, false, "MAGE" },    -- Gegenzauber
    { 11958, 300, true, "MAGE" },   -- Eisblock
    { 122, 25, false, "MAGE" },     -- Frostnova
    { 11426, 30, true, "MAGE" },    -- Eisbarriere
    { 12043, 180, false, "MAGE" },  -- Geistesgegenwart
    { 12042, 180, true, "MAGE" },   -- Arkane Macht
    { 11129, 180, false, "MAGE" },  -- Verbrennung
    { 12051, 480, false, "MAGE" },  -- Hervorrufung
    { 12472, 600, false, "MAGE", reset = { 11958, 122, 11426 } }, -- Kälteeinbruch: Frost wieder bereit
    -- Priester
    { 8122, 30, false, "PRIEST" },  -- Psychischer Schrei
    { 15487, 45, false, "PRIEST" }, -- Stille
    { 10060, 180, true, "PRIEST" }, -- Seele der Macht
    { 6346, 30, false, "PRIEST" },  -- Furchtschutz
    { 14751, 180, false, "PRIEST" },-- Innerer Fokus
    { 19236, 600, false, "PRIEST" },-- Verzweifeltes Gebet
    -- Krieger
    { 20252, 30, false, "WARRIOR" },-- Abfangen
    { 100, 15, false, "WARRIOR" },  -- Sturmangriff
    { 6552, 10, false, "WARRIOR" }, -- Zuschlagen
    { 72, 12, false, "WARRIOR" },   -- Schildhieb
    { 676, 60, false, "WARRIOR" },  -- Entwaffnen
    { 5246, 180, false, "WARRIOR" },-- Drohruf
    { 12809, 45, false, "WARRIOR" },-- Erschütternder Schlag
    { 18499, 30, true, "WARRIOR" }, -- Berserkerwut
    { 12292, 180, true, "WARRIOR" },-- Todeswunsch
    { 1719, 1800, true, "WARRIOR" },-- Tollkühnheit
    { 20230, 1800, true, "WARRIOR" },-- Gegenschlag
    { 871, 1800, true, "WARRIOR" }, -- Schildwall
    -- Schamane
    { 8042, 6, false, "SHAMAN" },   -- Erdschock
    { 8177, 15, false, "SHAMAN" },  -- Totem der Erdung
    { 16188, 180, false, "SHAMAN" },-- Schnelligkeit der Natur
    { 16166, 180, false, "SHAMAN" },-- Elementarbeherrschung
    { 16190, 300, false, "SHAMAN" },-- Totem der Manaflut
    -- Hexenmeister
    { 6789, 120, false, "WARLOCK" },-- Todesmantel
    { 5484, 40, false, "WARLOCK" }, -- Schreckensgeheul
    { 17877, 15, false, "WARLOCK" },-- Schattenbrand
    { 18288, 180, false, "WARLOCK" },-- Fluch verstärken
    -- Jäger
    { 19503, 30, false, "HUNTER" }, -- Streuschuss
    { 1499, 15, false, "HUNTER" },  -- Eiskältefalle
    { 19263, 300, true, "HUNTER" }, -- Abschreckung
    { 19577, 60, false, "HUNTER" }, -- Einschüchterung
    { 5384, 30, false, "HUNTER" },  -- Totstellen
    { 19386, 120, false, "HUNTER" },-- Stich des Flügeldrachen
    { 19574, 120, true, "HUNTER" }, -- Zorn des Wildtiers
    { 3045, 300, true, "HUNTER" },  -- Schnellfeuer
    -- Druide
    { 5211, 60, false, "DRUID" },   -- Hieb
    { 22812, 60, true, "DRUID" },   -- Baumrinde
    { 17116, 180, false, "DRUID" }, -- Schnelligkeit der Natur
    { 29166, 360, false, "DRUID" }, -- Anregen
    { 16979, 15, false, "DRUID" },  -- Wilde Attacke
    { 1850, 300, true, "DRUID" },   -- Spurt
    { 22842, 180, true, "DRUID" },  -- Rasende Regeneration
    -- Paladin
    { 642, 300, true, "PALADIN" },  -- Gottesschild
    { 498, 300, true, "PALADIN" },  -- Göttlicher Schutz
    { 1022, 300, true, "PALADIN" }, -- Segen des Schutzes
    { 853, 60, false, "PALADIN" },  -- Hammer der Gerechtigkeit
    { 633, 3600, false, "PALADIN" },-- Handauflegung
    -- Völker
    { 7744, 120, false },           -- Wille der Verlassenen
    { 20549, 120, false },          -- Kriegsdonner
    { 20554, 180, true },           -- Berserker
    { 20572, 120, true },           -- Kochendes Blut
    { 20589, 105, false },          -- Entfesselungskünstler
    { 20594, 180, true },           -- Steingestalt
    { 20600, 180, false },          -- Wahrnehmung
}

local S
local byId, byName              -- Zauber-ID / lokalisierter Name -> Eintrag
local used = {}                 -- Feind -> { [Grund-ID] = { start, dur, icon } }
local shown = {}                -- nameplateN -> Feind
local holders = {}              -- nameplateN -> unsere Symbolleiste (schwebt frei über der Plakette)
-- Zähler für /assa cds pruefen: was liefert das Spiel wirklich?
local diag = { casts = 0, enemyCasts = 0, secretIds = 0, hits = 0, auraScans = 0, auraHits = 0, added = 0, unknown = {}, err = nil }

local function Safe(v) return ns.Safe(v) end
local function Print(msg) ns.Print(msg) end

local function Try(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then diag.err = tostring(err) end
    return ok
end

local function SpellName(id)
    if type(id) ~= "number" then return end
    if C_Spell and C_Spell.GetSpellName then return Safe(C_Spell.GetSpellName(id)) end
    if GetSpellInfo then return Safe((GetSpellInfo(id))) end
end

local function SpellIcon(id)
    if type(id) ~= "number" then return end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, id)
        if ok and Safe(t) then return Safe(t) end
    end
    if GetSpellTexture then
        local ok, t = pcall(GetSpellTexture, id)
        if ok and Safe(t) then return Safe(t) end
    end
    if GetSpellInfo then
        local ok, _, _, t = pcall(GetSpellInfo, id)
        if ok and Safe(t) then return Safe(t) end
    end
end

local function Build()
    byId, byName = {}, {}
    local named = 0
    for _, e in ipairs(LIST) do
        e.id, e.cd, e.aura, e.class = e[1], e[2], e[3], e[4]
        byId[e.id] = e
        local ok, n = pcall(SpellName, e.id)
        if ok and type(n) == "string" and n ~= "" then byName[n] = e named = named + 1 end
    end
    if named == 0 then byName = nil end -- Zaubernamen noch nicht da: später nochmal
end

-- Welcher Eintrag passt zu diesem Zauber? Unbekannte Ränge über den Namen, PvP-Schmuck über "Immun…"
local function Lookup(id, name)
    if not byId or not byName then Build() end
    if type(id) == "number" and byId[id] then return byId[id] end
    if type(name) ~= "string" or name == "" then return end
    if byName and byName[name] then return byName[name] end
    if name:find("^Immun") then return { id = "trinket", cd = TRINKET_CD } end
end

local function KeyFor(unit)
    if Safe(UnitIsPlayer(unit)) then
        local name, realm = UnitName(unit)
        name, realm = Safe(name), Safe(realm)
        if not name or name == "" or name == UNKNOWNOBJECT then return end
        return name .. "-" .. (realm or "")
    end
    return Safe(UnitGUID and UnitGUID(unit))
end

local function IsEnemyPlayer(unit)
    if not Safe(UnitExists(unit)) or not Safe(UnitIsPlayer(unit)) or Safe(UnitIsUnit(unit, "player")) then return false end
    return (Safe(UnitIsEnemy("player", unit)) or Safe(UnitCanAttack("player", unit))) and true or false
end

---------------------------------------------------------------------------
-- Anzeige: eigene Leiste auf UIParent, oben an die Plakette geheftet.
-- Die Lage der Plakette darf ein Addon nicht abfragen ("Can't measure restricted regions"),
-- anheften geht aber – dann führt das Spiel die Leiste selbst mit der Plakette mit.
---------------------------------------------------------------------------

local function PlateFor(unit)
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return end
    local ok, p = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok and type(p) == "table" then return p end
end

local function Holder(unit)
    local h = holders[unit]
    if h then return h end
    h = CreateFrame("Frame", nil, UIParent)
    h:SetSize(1, 1)
    if h.SetFrameStrata then h:SetFrameStrata("LOW") end
    if h.EnableMouse then h:EnableMouse(false) end
    h.icons = {}
    h:Hide()
    holders[unit] = h
    return h
end
CD.HolderFor = function(unit) return holders[unit] end

local function Place(unit, h)
    local plate = PlateFor(unit)
    if not plate then h.plate = nil h:Hide() return false end
    if h.plate == plate then return true end
    h:ClearAllPoints()
    local ok, err = pcall(h.SetPoint, h, "BOTTOM", plate, "TOP", 0, 2)
    if not ok then
        diag.err = tostring(err)
        h.plate = nil
        h:Hide()
        return false
    end
    h.plate = plate
    return true
end

local function Icon(h, i)
    local b = h.icons[i]
    if b then return b end
    b = CreateFrame("Frame", nil, h)
    b.border = b:CreateTexture(nil, "BACKGROUND")
    b.border:SetAllPoints()
    b.border:SetColorTexture(0, 0, 0, .9)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", 1, -1)
    b.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    b.tex:SetTexCoord(.08, .92, .08, .92)
    local ok, cd = pcall(CreateFrame, "Cooldown", nil, b, "CooldownFrameTemplate")
    if ok and cd then
        b.cd = cd
        cd:SetAllPoints(b.tex)
        if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
        if cd.SetDrawEdge then cd:SetDrawEdge(false) end
    end
    local top = CreateFrame("Frame", nil, b)
    top:SetAllPoints()
    if top.SetFrameLevel and b.GetFrameLevel then top:SetFrameLevel((b:GetFrameLevel() or 1) + 3) end
    b.text = top:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    b.text:SetPoint("CENTER", 0, 0)
    h.icons[i] = b
    return b
end

local function Remaining(r, now) return r.start + r.dur - now end

local function TimeText(s)
    if s >= 60 then return math.ceil(s / 60) .. "m" end
    return tostring(math.ceil(s))
end

-- Aktive Abklingzeiten eines Feindes, die kürzeste zuerst
local function Active(key, now)
    local list = {}
    for id, r in pairs(used[key] or {}) do
        if Remaining(r, now) > 0 then list[#list + 1] = r else used[key][id] = nil end
    end
    table.sort(list, function(a, b) return Remaining(a, now) < Remaining(b, now) end)
    return list
end

local function Render(unit)
    local key = shown[unit]
    local now = GetTime()
    local list = (S.cds ~= false and key) and Active(key, now) or {}
    local h = holders[unit]
    if #list == 0 then
        if h then h:Hide() end
        return
    end
    h = Holder(unit)
    if not Place(unit, h) then return end
    local size = S.cdSize or 24
    local n = math.min(#list, MAX_ICONS)
    h:SetSize(n * (size + 2), size)
    for i = 1, MAX_ICONS do
        local r = list[i]
        if r then
            local b = Icon(h, i)
            b:SetSize(size, size)
            b:ClearAllPoints()
            b:SetPoint("LEFT", h, "LEFT", (i - 1) * (size + 2), 0)
            b.tex:SetTexture(r.icon or 134400)
            if b.cd and b.cdStart ~= r.start then
                b.cdStart = r.start
                b.cd:SetCooldown(r.start, r.dur)
            end
            local rem = Remaining(r, now)
            b.text:SetText(TimeText(rem))
            if rem <= 5 then b.text:SetTextColor(1, .25, .25) else b.text:SetTextColor(1, 1, 1) end
            b:Show()
        elseif h.icons[i] then
            h.icons[i]:Hide()
        end
    end
    h:Show()
end
CD.Render = Render

local function RenderKey(key)
    for unit, k in pairs(shown) do
        if k == key then Try(Render, unit) end
    end
end

---------------------------------------------------------------------------
-- Erkennen
---------------------------------------------------------------------------

local function Start(key, e, start, spellId)
    local list = used[key]
    if not list then list = {} used[key] = list end
    local r = list[e.id]
    if r and math.abs(r.start - start) < 1.5 then return false end -- derselbe Zauber über Plakette, Ziel und Fokus
    if e.reset == "class" then
        for id in pairs(list) do
            if byId[id] and byId[id].class == e.class and id ~= e.id then list[id] = nil end
        end
    elseif type(e.reset) == "table" then
        for _, id in ipairs(e.reset) do list[id] = nil end
    end
    list[e.id] = { start = start, dur = e.cd, icon = SpellIcon(spellId) or SpellIcon(e.id) }
    return true
end

function CD.OnCast(unit, spellID)
    if not S or S.cds == false or type(unit) ~= "string" then return end
    diag.casts = diag.casts + 1
    if not IsEnemyPlayer(unit) then return end
    diag.enemyCasts = diag.enemyCasts + 1
    local id = Safe(spellID)
    if spellID ~= nil and id == nil then diag.secretIds = diag.secretIds + 1 end
    local name = SpellName(id)
    local e = Lookup(id, name)
    if not e then
        if name then
            table.insert(diag.unknown, 1, name)
            while #diag.unknown > 3 do table.remove(diag.unknown) end
        end
        return
    end
    diag.hits = diag.hits + 1
    local key = KeyFor(unit)
    if key and Start(key, e, GetTime(), id) then RenderKey(key) end
end

-- Sichtbarer Buff einer Abklingzeit: Beginn aus der Restdauer, falls wir das Wirken verpasst haben
function CD.OnAura(unit)
    if not S or S.cds == false or not IsEnemyPlayer(unit) then return end
    local key = KeyFor(unit)
    if not key then return end
    diag.auraScans = diag.auraScans + 1
    local now, changed = GetTime(), false
    for i = 1, 40 do
        local name, id, expires, duration
        if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
            local a = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
            if type(a) ~= "table" then break end
            name, id, expires, duration = Safe(a.name), Safe(a.spellId), Safe(a.expirationTime), Safe(a.duration)
        elseif UnitBuff then
            local n, _, _, _, d, x, _, _, _, sid = UnitBuff(unit, i)
            name, id, expires, duration = Safe(n), Safe(sid), Safe(x), Safe(d)
            if not name then break end
        else
            break
        end
        local e = Lookup(id, name)
        if e and e.aura then
            local r = used[key] and used[key][e.id]
            if not r or Remaining(r, now) <= 0 then
                local start = now
                if type(expires) == "number" and type(duration) == "number" and duration > 0 and expires > now then
                    start = expires - duration
                end
                if Start(key, e, start, id) then changed = true diag.auraHits = diag.auraHits + 1 end
            end
        end
    end
    if changed then RenderKey(key) end
end

function CD.PlateAdded(unit)
    diag.added = diag.added + 1
    shown[unit] = KeyFor(unit)
    Try(CD.OnAura, unit)
    Try(Render, unit)
end

function CD.PlateRemoved(unit)
    shown[unit] = nil
    if holders[unit] then holders[unit].plate = nil holders[unit]:Hide() end
end

function CD.Get(key) return used[key] end

-- Plakettenrahmen werden vom Spiel wiederverwendet: Leisten bei Bedarf neu anheften
local function Follow()
    for unit, h in pairs(holders) do
        if h:IsShown() then Place(unit, h) end
    end
end
CD.Follow = Follow

---------------------------------------------------------------------------
-- Befehle
---------------------------------------------------------------------------

local function Check()
    local plates, enemies, found = 0, 0, 0
    for i = 1, 40 do
        local u = "nameplate" .. i
        if Safe(UnitExists(u)) then
            plates = plates + 1
            if IsEnemyPlayer(u) then enemies = enemies + 1 end
            if PlateFor(u) then found = found + 1 end
        end
    end
    local records = 0
    for _, l in pairs(used) do for _ in pairs(l) do records = records + 1 end end
    Print(string.format("Abklingzeiten: %s, Größe %d", S.cds ~= false and "an" or "aus", S.cdSize or 24))
    local pinned = 0
    for _, h in pairs(holders) do if h.plate and h:IsShown() then pinned = pinned + 1 end end
    Print(string.format("Plaketten jetzt: %d (davon feindliche Spieler: %d, Rahmen gefunden: %d) · Leisten angeheftet: %d", plates, enemies, found, pinned))
    Print(string.format("Zauber seit dem Einloggen: %d gemeldet, %d von Feinden, %d mit verborgener Nummer, %d erkannt",
        diag.casts, diag.enemyCasts, diag.secretIds, diag.hits))
    Print(string.format("Buffs geprüft: %d, erkannt: %d · Plaketten erschienen: %d · gespeicherte Abklingzeiten: %d",
        diag.auraScans, diag.auraHits, diag.added, records))
    if #diag.unknown > 0 then Print("Zuletzt gesehen (nicht in der Liste): " .. table.concat(diag.unknown, ", ")) end
    if diag.err then Print("|cffff4040Letzter Fehler:|r " .. diag.err) end
end

function CD.Slash(cmd, raw, arg)
    if cmd ~= "cds" and cmd ~= "abklingzeiten" then return false end
    local n = tonumber(arg)
    if n then
        S.cdSize = math.max(14, math.min(48, math.floor(n)))
        Print(string.format("Abklingzeit-Symbole: %d Pixel groß.", S.cdSize))
    elseif arg == "pruefen" or arg == "prüfen" then
        Check()
    elseif arg == "test" then
        local key = KeyFor("target")
        if not key then Print("Nimm zuerst jemanden mit Namensplakette ins Ziel (ein NPC reicht).") return true end
        local now = GetTime()
        used[key] = {
            [1856] = { start = now - 60, dur = 300, icon = SpellIcon(1856) },
            [2094] = { start = now - 280, dur = 300, icon = SpellIcon(2094) },
            [1766] = { start = now - 3, dur = 10, icon = SpellIcon(1766) },
        }
        local found = false
        for i = 1, 40 do
            local u = "nameplate" .. i
            if Safe(UnitExists(u)) and Safe(UnitIsUnit(u, "target")) then shown[u] = key found = true end
        end
        RenderKey(key)
        if found then
            Print("Test: drei Abklingzeiten über der Plakette deines Ziels (Verschwinden, Blenden, Tritt).")
        else
            Print("Test gespeichert, aber dein Ziel hat gerade keine Namensplakette – mit V einschalten.")
        end
    else
        Print("Abklingzeiten über den Feind-Plaketten: " .. ns.OnOff(ns.Toggle("cds", arg))
            .. "  (/assa cds <Größe> | test | pruefen)")
        for u in pairs(shown) do Try(Render, u) end
    end
    return true
end

function CD.Init()
    S = ns.settings
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "UNIT_AURA", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", function(_, event, unit, _, spellID)
        if type(unit) ~= "string" then return end
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            if unit:find("^nameplate") or unit == "target" or unit == "focus" then Try(CD.OnCast, unit, spellID) end
        elseif event == "UNIT_AURA" then
            if unit:find("^nameplate") then Try(CD.OnAura, unit) end
        elseif event == "NAME_PLATE_UNIT_ADDED" then
            CD.PlateAdded(unit)
        elseif event == "NAME_PLATE_UNIT_REMOVED" then
            Try(CD.PlateRemoved, unit)
        end
    end)
    C_Timer.NewTicker(TICK, function()
        Try(Follow)
        for u in pairs(shown) do Try(Render, u) end
    end)
end
