-- Leel Dungeon / Drops.lua (르엘 UI BiS.lua 에서 던전 드랍 · 그림 · 입구만 옮김 · tools/build.py)
local _, ns = ...
if ns.OFF then return end
local L = function(s) return ns.L and ns.L(s) or s end
local B = ns.BiSData
local function It(id) return B and B.items[id] end
local function DB() ns.db.bis = ns.db.bis or {}; return ns.db.bis end
local dropIdx
local function DropIndex()
    if dropIdx then return dropIdx end
    dropIdx = {}
    for id, t in pairs(B.items) do
        for _, s in ipairs(t[13]) do
            if s[1] == "d" and s[4] ~= "" then
                local l = dropIdx[s[4]] or {}
                dropIdx[s[4]] = l
                l[#l + 1] = { id = id, stop = s[5] or 0 }
            end
        end
    end
    return dropIdx
end

ns._bn = { asked = {} }   -- 파일 지역 변수가 200개를 넘지 않게 ns 안에
ns._bn.npc = {
    ["Sneed's Shredder"] = { 642 }, ["Deviate Faerie Dragon"] = { 5912 }, ["Deathsworn Captain"] = { 3872 },
    ["Bruegal Ironknuckle"] = { 1720 }, ["Razorfen Spearhide"] = { 4438 }, ["Earthcaller Halmgar"] = { 4842 },
    ["Blind Hunter"] = { 4425 }, ["Dark Iron Ambassador"] = { 6228 }, ["Ironspine"] = { 6489 },
    ["Azshir the Sleepless"] = { 6490 }, ["Fallen Champion"] = { 6488 }, ["Scarlet Commander Mograine"] = { 3976 },
    ["Zerillis"] = { 10082 }, ["Sergeant Bly"] = { 7604 }, ["Dustwraith"] = { 10081 }, ["Sandarr Dunereaver"] = { 10080 },
    ["Meshlok the Harvester"] = { 12237 }, ["Warder Stilgiss & Verek"] = { 9041, 9042 }, ["Panzor the Invincible"] = { 8923 },
    ["Old Ironbark"] = { 11491 }, ["Spirestone Butcher"] = { 9219 }, ["Spirestone Battle Lord, Spirestone Lord Magus"] = { 9218, 9217 },
    ["Bijou"] = { 10257 }, ["Crystal Fang"] = { 10376 }, ["Bannok Grimaxe"] = { 9596 }, ["Ghok Bashguud"] = { 9718 },
    ["Solakar Flamewreath"] = { 10264 }, ["Goraluk Anvilcrack"] = { 10899 }, ["Jed Runewatcher"] = { 10509 },
}
function ns.NpcName(id)
    if not id then return nil end
    ns.db.npcName = ns.db.npcName or {}
    local loc = (GetLocale and GetLocale()) or "?"
    local ck = loc .. ":" .. id
    if ns.db.npcName[ck] then return ns.db.npcName[ck] end
    local link = "unit:Creature-0-0-0-0-" .. id .. "-0000000000"
    local name
    if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
        local l1 = ok and type(data) == "table" and data.lines and data.lines[1]
        name = l1 and l1.leftText
    else
        if not ns._bn.tip then ns._bn.tip = CreateFrame("GameTooltip", "LeelUI_NpcScan", UIParent, "GameTooltipTemplate") end
        ns._bn.tip:SetOwner(WorldFrame, "ANCHOR_NONE"); ns._bn.tip:ClearLines()
        pcall(ns._bn.tip.SetHyperlink, ns._bn.tip, link)
        local fs = _G["LeelUI_NpcScanTextLeft1"]
        name = fs and fs:GetText()
        ns._bn.tip:Hide()
    end
    if type(name) == "string" and not (issecretvalue and issecretvalue(name)) and name ~= "" and name ~= RETRIEVING_DATA then
        ns.db.npcName[ck] = name
        return name
    end
    -- 처음엔 서버에 물어보는 중이라 비어 있어요 · 잠깐 뒤 다시
    if not ns._bn.asked[id] then ns._bn.asked[id] = true; C_Timer.After(2, function() ns._bn.asked[id] = nil end) end
    return nil
end
function ns._bn.hangul(t) return type(t) == "string" and t:find("[\234-\237][\128-\191][\128-\191]") ~= nil end
local function BossName(key, stop)
    local LD = ns.LD()
    local route = LD and LD.routes and LD.routes[key]
    local st = route and route.stops[stop]
    if not st then return nil end
    local n = 0
    for i = 1, stop do local s2 = route.stops[i]; if s2 and s2[1] == "boss" then n = n + 1 end end
    local nm = (ns.EnOn and ns.EnOn()) and st[6] or st[5]
    if not (ns.EnOn and ns.EnOn()) and not ns._bn.hangul(nm) then
        local ids = ns._bn.npc[st[6] or ""]
        if ids then
            local parts = {}
            for _, id in ipairs(ids) do local x = ns.NpcName(id); if x then parts[#parts + 1] = x end end
            if #parts == #ids then nm = table.concat(parts, " · ") end
        end
    end
    return (st[1] == "boss" and (n .. " · ") or "") .. (nm or "")
end

local LS = "Interface\\Glues\\LoadingScreens\\"
local ART = {
    ragefire = { "LoadScreenRagefireChasm", "LoadScreenRagefire" },
    deadmines = { "LoadScreenDeadmines", "LoadScreenDeadMines" },
    wailingcaverns = { "LoadScreenWailingCaverns" },
    shadowfang = { "LoadScreenShadowfangKeep", "LoadScreenShadowFang", "LoadScreenShadowfang" },
    blackfathom = { "LoadScreenBlackfathomDeeps", "LoadScreenBlackFathomDeeps", "LoadScreenBlackfathom" },
    stockade = { "LoadScreenStormwindStockade", "LoadScreenStockades", "LoadScreenStockade", "LoadScreenStormwindJail" },
    razorfenkraul = { "LoadScreenRazorfenKraul" },
    gnomeregan = { "LoadScreenGnomeregan" },
    sm_graveyard = { "LoadScreenScarletMonastery", "LoadScreenMonastery", "LoadScreenScarletMonastary", "LoadScreenScarlet", "LoadScreenScarletMonestary", "LoadScreenScarletMonasteryGraveyard" },
    sm_library = { "LoadScreenScarletMonastery", "LoadScreenMonastery", "LoadScreenScarletMonastary", "LoadScreenScarlet", "LoadScreenScarletMonestary", "LoadScreenScarletMonasteryLibrary" },
    sm_armory = { "LoadScreenScarletMonastery", "LoadScreenMonastery", "LoadScreenScarletMonastary", "LoadScreenScarlet", "LoadScreenScarletMonestary", "LoadScreenScarletMonasteryArmory" },
    sm_cathedral = { "LoadScreenScarletMonastery", "LoadScreenMonastery", "LoadScreenScarletMonastary", "LoadScreenScarlet", "LoadScreenScarletMonestary", "LoadScreenScarletMonasteryCathedral" },
    razorfendowns = { "LoadScreenRazorfenDowns" },
    uldaman = { "LoadScreenUldaman" },
    zulfarrak = { "LoadScreenZulFarrak", "LoadScreenZulfarrak" },
    maraudon = { "LoadScreenMaraudon" },
    sunkentemple = { "LoadScreenSunkenTemple", "LoadScreenTempleOfAtalHakkar" },
    blackrockdepths = { "LoadScreenBlackrockDepths", "LoadScreenBlackRockDepths" },
    diremaul_east = { "LoadScreenDireMaul", "LoadScreenDiremaul" },
    diremaul_west = { "LoadScreenDireMaul", "LoadScreenDiremaul" },
    diremaul_north = { "LoadScreenDireMaul", "LoadScreenDiremaul" },
    lowerblackrock = { "LoadScreenBlackrockSpire", "LoadScreenBlackRockSpire", "LoadScreenLowerBlackrockSpire" },
    upperblackrock = { "LoadScreenBlackrockSpire", "LoadScreenBlackRockSpire", "LoadScreenUpperBlackrockSpire" },
    scholomance = { "LoadScreenScholomance" },
    stratholme = { "LoadScreenStratholme", "LoadScreenStrathome", "LoadScreenStratholmeOld", "LoadScreenStrat", "LoadScreenStratholmeDungeon", "LoadScreenCullingOfStratholme" },
    stratholme_ud = { "LoadScreenStratholme", "LoadScreenStrathome", "LoadScreenStratholmeOld", "LoadScreenStrat", "LoadScreenStratholmeDungeon", "LoadScreenCullingOfStratholme" },
    moltencore = { "LoadScreenMoltenCore" },
    onyxia = { "LoadScreenOnyxiasLair", "LoadScreenOnyxia", "LoadScreenOnyxiaLair", "LoadScreenOnyxiaslair", "LoadScreenOnyxiasLairRaid" },
    blackwinglair = { "LoadScreenBlackwingLair", "LoadScreenBlackWingLair" },
    zulgurub = { "LoadScreenZulGurub", "LoadScreenZulgurub" },
    ruinsofahnqiraj = { "LoadScreenAhnQirajRuins", "LoadScreenAQRuins", "LoadScreenRuinsofAhnQiraj", "LoadScreenRuinsOfAhnQiraj", "LoadScreenAQ20", "LoadScreenAhnQiraj20", "LoadScreenAhnQiraj", "LoadScreenAQ" },
    templeofahnqiraj = { "LoadScreenAhnQirajTemple", "LoadScreenAQTemple", "LoadScreenTempleofAhnQiraj", "LoadScreenTempleOfAhnQiraj", "LoadScreenAQ40", "LoadScreenAhnQiraj40", "LoadScreenAhnQiraj", "LoadScreenAQ" },
    naxxramas = { "LoadScreenNaxxramas" },
}
-- 게임 안에 로딩 그림이 없는 곳: 위키 그림을 줄 크기로 잘라 넣었어요 (media/lsa_*.tga · 512x128)
local OWN_ART = { onyxia = 1, ruinsofahnqiraj = 1, templeofahnqiraj = 1, hallofthanes = 1, ruinsoflordaeron = 1,
    excavationsite = 1, dalaran = 1, blackmawhold = 1, alcazprison = 1,
    drownedcity = 1, kroldok = 1, shapersterrace = 1 }   -- 포에버 새 던전 3곳: WoW Forever 위키 로딩 그림
local artCache, artProbe = {}, nil
-- 이 경로의 그림이 게임에 있나: 붙여 보고 파일 번호가 잡히면 있어요
local function HasTex(path)
    if not artProbe then artProbe = UIParent:CreateTexture(nil, "BACKGROUND"); artProbe:Hide() end
    artProbe:SetTexture(nil)
    local ok, r = pcall(artProbe.SetTexture, artProbe, path)
    if not ok or r == false then return false end
    local t = artProbe:GetTexture()
    return type(t) == "number" and t > 0
end
local function DungeonArt(key)
    if artCache[key] ~= nil then return artCache[key] or nil end
    local found = false
    local db = DB()
    -- 시험 명령으로 직접 고른 그림이 있으면 그것
    local pick = db.art and db.art[key]
    if pick then found = pick
    elseif OWN_ART[key] then found = ns.MEDIA .. "lsa_" .. key
    else
        for _, n in ipairs(ART[key] or {}) do
            for _, suf in ipairs({ "Wide", "_Wide", "" }) do   -- 넓은 그림이 있으면 그걸 먼저
                if HasTex(LS .. n .. suf) then found = LS .. n .. suf break end
            end
            if found then break end
        end
    end
    artCache[key] = found
    return found or nil
end

-- 던전 입구 (세계 지도 번호 · x · y %): 클래식 던전은 알려진 입구 자리 · 포에버 새 던전은 던전 지도의 위 지도로
ns.BIS_ENTRANCE = {
    ragefire = { 1454, 52.0, 49.5 }, deadmines = { 1436, 42.6, 71.6 }, wailingcaverns = { 1413, 46.0, 36.6 },
    shadowfang = { 1421, 44.8, 67.8 }, blackfathom = { 1440, 14.2, 13.9 }, stockade = { 1453 },
    razorfenkraul = { 1413, 42.3, 89.9 }, gnomeregan = { 1426, 24.3, 39.8 },
    sm_graveyard = { 1420, 84.0, 30.6 }, sm_library = { 1420, 84.0, 30.6 }, sm_armory = { 1420, 84.0, 30.6 }, sm_cathedral = { 1420, 84.0, 30.6 },
    razorfendowns = { 1413, 50.8, 92.9 }, uldaman = { 1418, 44.6, 12.1 }, zulfarrak = { 1446, 38.7, 20.0 },
    maraudon = { 1443, 29.1, 62.5 }, sunkentemple = { 1435, 70.0, 54.8 },
    blackrockdepths = { 1428, 29.4, 38.3 }, lowerblackrock = { 1428, 29.4, 38.3 }, upperblackrock = { 1428, 29.4, 38.3 },
    moltencore = { 1428, 29.4, 38.3 }, blackwinglair = { 1428, 29.4, 38.3 },
    diremaul_east = { 1444, 59.2, 45.1 }, diremaul_west = { 1444, 59.2, 45.1 }, diremaul_north = { 1444, 59.2, 45.1 },
    scholomance = { 1422, 69.7, 73.2 }, stratholme = { 1423, 27.2, 11.6 }, stratholme_ud = { 1423, 43.6, 19.4 },
    onyxia = { 1445, 52.6, 77.0 }, zulgurub = { 1434, 53.9, 17.6 },
    ruinsofahnqiraj = { 1451, 28.6, 92.4 }, templeofahnqiraj = { 1451, 28.6, 92.4 }, naxxramas = { 1423, 39.9, 25.8 },
}

-- 선입 보드가 불러요: 던전 그림 (경로 · 우리 그림인지 · 가로:세로)
function ns.BiSDungeonArt(key)
    B = B or ns.BiSData
    local art = key and DungeonArt(key)
    if not art then return nil end
    local own = OWN_ART[key] or (DB().art and DB().art[key])
    local aspect = own and 4 or (art:find("Wide", 1, true) and 16 / 9 or 4 / 3)
    return art, own and true or false, aspect
end
-- 선입 보드가 불러요: 드랍이 있는 던전 목록 · 던전 하나의 우두머리별 템
function ns.BiSSunipDungeons()
    B = B or ns.BiSData
    if not B then return {} end
    local LD = ns.LD()
    local out = {}
    for key in pairs(DropIndex()) do
        local info
        if LD then for _, d in ipairs(LD.dungeons) do if d.key == key then info = d break end end end
        out[#out + 1] = { key = key, name = info and ((ns.EnOn and ns.EnOn()) and info.en or info.ko) or key,
            lo = info and info.lv and info.lv[1] or 0, hi = info and info.lv and info.lv[2] or 60 }
    end
    table.sort(out, function(a, b)
        if a.lo ~= b.lo then return a.lo < b.lo end
        if a.hi ~= b.hi then return a.hi < b.hi end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end
function ns.BiSSunipBosses(key)
    B = B or ns.BiSData
    local list = B and key and DropIndex()[key]
    if not list then return {} end
    local by, seen = {}, {}
    for _, e in ipairs(list) do
        local st = e.stop or 0
        if not seen[e.id .. ":" .. st] then
            seen[e.id .. ":" .. st] = true
            by[st] = by[st] or {}
            table.insert(by[st], e.id)
        end
    end
    local out = {}
    for st, ids in pairs(by) do
        table.sort(ids, function(a, b)
            local ta, tb = It(a), It(b)
            local qa, qb = ta and ta[8] or 1, tb and tb[8] or 1
            if qa ~= qb then return qa > qb end
            return a < b
        end)
        local nm = st > 0 and BossName(key, st) or nil
        local num = nm and tonumber(nm:match("^(%d+) · "))
        nm = nm and nm:gsub("^%d+ · ", "")
        out[#out + 1] = { st = st, num = num, name = (nm and nm ~= "") and nm or L("그 밖 (잡몹 · 상자)"), items = ids }
    end
    table.sort(out, function(a, b)
        if (a.st == 0) ~= (b.st == 0) then return b.st == 0 end
        return a.st < b.st
    end)
    return out
end
function ns.BiSEntrance(key)
    local e = ns.BIS_ENTRANCE[key]
    if e then return e[1], e[2], e[3] end
    -- 새 던전: 던전 지도(층)의 위 지도 = 입구가 있는 지역 (자리는 몰라요)
    local LD = ns.LD()
    for _, d in ipairs(LD and LD.dungeons or {}) do
        if d.key == key and d.floors and d.floors[1] then
            local m = d.floors[1]
            for _ = 1, 4 do
                local info = C_Map.GetMapInfo(m)
                if not info or not info.parentMapID or info.parentMapID == 0 then return nil end
                m = info.parentMapID
                local pi = C_Map.GetMapInfo(m)
                if pi and pi.mapType == (Enum.UIMapType and Enum.UIMapType.Zone or 3) then return m end
            end
        end
    end
end
function ns.BiSShowEntrance(key)
    local m, x, y = ns.BiSEntrance(key)
    if not m then return end
    if InCombatLockdown and InCombatLockdown() then ns.Print(L("전투가 끝나고 열어 주세요.")) return end
    if x and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(m) then
        pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(m, x / 100, y / 100))
        pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
    if not WorldMapFrame:IsShown() then pcall(ToggleWorldMap) end
    pcall(WorldMapFrame.SetMapID, WorldMapFrame, m)
    local info = C_Map.GetMapInfo(m)
    local nm
    for _, d in ipairs(ns.LD() and ns.LD().dungeons or {}) do if d.key == key then nm = (ns.EnOn and ns.EnOn()) and d.en or d.ko end end
    if x then ns.Print((L("%s 입구에 길잡이를 꽂았어요 · %s %.0f, %.0f")):format(nm or key, info and info.name or "", x, y))
    else ns.Print((L("%s 는 %s 에 있어요 (입구 자리는 지도에서 확인해 주세요)")):format(nm or key, info and info.name or "")) end
end

