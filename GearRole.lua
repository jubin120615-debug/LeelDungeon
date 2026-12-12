-- Leel Dungeon / GearRole.lua (르엘 UI Gear.lua 에서 역할 짐작만 옮김 · tools/build.py)
local _, ns = ...
if ns.OFF then return end
local function DB() ns.db.gear = ns.db.gear or {}; return ns.db.gear end
local TREE_ROLE = {
    WARRIOR = { "melee", "melee", "tank" },
    PALADIN = { "healer", "tank", "melee" },
    HUNTER  = { "ranged", "ranged", "ranged" },
    ROGUE   = { "melee", "melee", "melee" },
    PRIEST  = { "healer", "healer", "caster" },
    SHAMAN  = { "caster", "melee", "healer" },
    MAGE    = { "caster", "caster", "caster" },
    WARLOCK = { "caster", "caster", "caster" },
    DRUID   = { "caster", "melee", "healer" },
}
local function ClassTag() local _, c = UnitClass("player"); return c end

-- 전문화 (새 게임 판): 역할(TANK · HEALER · DAMAGER) + 주 능력치(지능 = 주문)로
local function SpecRole(cls)
    local getSpec = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
    local getInfo = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) or GetSpecializationInfo
    if not (getSpec and getInfo) then return nil end
    local okS, spec = pcall(getSpec)
    if not okS or type(spec) ~= "number" or spec < 1 then return nil end
    local okI, _, name, _, _, role, primary = pcall(getInfo, spec)
    if not okI then return nil end
    if role == "TANK" then return "tank", name, spec end
    if role == "HEALER" then return "healer", name, spec end
    if role == "DAMAGER" then
        if cls == "HUNTER" then return "ranged", name, spec end
        if primary == 4 or primary == (LE_UNIT_STAT_INTELLECT or 4) then return "caster", name, spec end
        if primary == 1 or primary == 2 then return "melee", name, spec end
        -- 주 능력치를 안 알려 주면 직업으로
        local casters = { MAGE = true, WARLOCK = true, PRIEST = true }
        if casters[cls] then return "caster", name, spec end
        if cls == "DRUID" or cls == "SHAMAN" then
            -- 조화 · 정기는 1번 전문화
            return (spec == 1) and "caster" or "melee", name, spec
        end
        return "melee", name, spec
    end
    return nil
end
ns.GearSpecRole = SpecRole

-- 와우 포에버: 옛날식 특성 나무 3개가 새 게임 판 특성(C_Traits) 한 판에 나란히 들어 있어요
--   칸의 가로 자리(posX)로 왼쪽 · 가운데 · 오른쪽 나무를 나눠서 찍은 점수를 세요
--   (빈 가로 틈이 가장 큰 두 곳에서 자름 · 왼쪽부터 = 옛날 특성 창 탭 순서)
local function TraitTreePoints()
    local CT, TR = C_ClassTalents, C_Traits
    if not (CT and TR and CT.GetActiveConfigID and TR.GetConfigInfo and TR.GetTreeNodes and TR.GetNodeInfo) then return end
    local okC, cfg = pcall(CT.GetActiveConfigID)
    if not okC or not cfg then return end
    local okI, ci = pcall(TR.GetConfigInfo, cfg)
    local tree = okI and ci and ci.treeIDs and ci.treeIDs[1]
    if not tree then return end
    local okN, nodes = pcall(TR.GetTreeNodes, tree)
    if not okN or type(nodes) ~= "table" then return end
    local list, xs, seen = {}, {}, {}
    for _, nid in ipairs(nodes) do
        local ok, n = pcall(TR.GetNodeInfo, cfg, nid)
        if ok and n and n.posX and (n.isVisible ~= false) then
            local r = n.activeRank or n.currentRank or 0
            list[#list + 1] = { x = n.posX, r = r }
            if not seen[n.posX] then seen[n.posX] = true; xs[#xs + 1] = n.posX end
        end
    end
    if #xs < 3 then return end
    table.sort(xs)
    local gaps = {}
    for i = 2, #xs do gaps[#gaps + 1] = { g = xs[i] - xs[i - 1], at = (xs[i] + xs[i - 1]) / 2 } end
    table.sort(gaps, function(a, b) return a.g > b.g end)
    local c1, c2
    local g3 = gaps[3] and gaps[3].g or 0
    if gaps[2] and gaps[2].g > g3 * 1.3 then
        c1, c2 = gaps[1].at, gaps[2].at
        if c1 > c2 then c1, c2 = c2, c1 end
    else
        -- 틈이 뚜렷하지 않으면 전체 폭을 셋으로
        local lo, hi = xs[1], xs[#xs]
        c1, c2 = lo + (hi - lo) / 3, lo + (hi - lo) * 2 / 3
    end
    local pts = { 0, 0, 0 }
    for _, n in ipairs(list) do
        local t = (n.x < c1) and 1 or ((n.x < c2) and 2 or 3)
        pts[t] = pts[t] + n.r
    end
    return pts
end
ns.GearTraitPoints = TraitTreePoints

-- 자동 역할: 내가 실제로 찍은 특성이 먼저예요
--   (와우 포에버는 특성 나무를 쓰는데, 전문화 정보는 찍은 특성과 상관없이 같은 값을 줄 때가 있어서
--    전문화만 믿으면 캐릭마다 똑같은 역할이 나와요)
--   전문화 번호가 가장 많이 찍은 나무와 같을 때만 전문화의 자세한 역할(곰 탱커 등)을 써요
local function GuessRole()
    local cls = ClassTag()
    local sr, _, sspec = SpecRole(cls)
    -- 전문화가 하나뿐이면(와우 포에버: 이름 = 직업 이름) 특성과 상관없는 값이라 안 믿어요
    local okNS, nspec = pcall(GetNumSpecializations or function() return 2 end)
    if okNS and type(nspec) == "number" and nspec <= 1 then sr = nil end
    local map = TREE_ROLE[cls] or { "melee", "melee", "melee" }
    local best, bp = 1, -1
    if GetNumTalentTabs then
        for i = 1, (GetNumTalentTabs() or 0) do
            local pts = 0
            -- 1) 특성 하나하나의 찍은 점수를 더해요 (어느 판이든 GetTalentInfo 의 5번째 = 현재 점수)
            if GetNumTalents and GetTalentInfo then
                for j = 1, (GetNumTalents(i) or 0) do
                    local okT, _, _, _, _, rank = pcall(GetTalentInfo, i, j)
                    if okT and type(rank) == "number" then pts = pts + rank end
                end
            end
            -- 2) 안 되면 계열 정보에서: 클래식 = (이름, 아이콘, 점수) · 새 판 = (번호, 이름, 설명, 아이콘, 점수)
            if pts == 0 and GetTalentTabInfo then
                local r = { pcall(GetTalentTabInfo, i) }
                if r[1] then
                    if type(r[2]) == "string" and type(r[4]) == "number" then pts = r[4]
                    elseif type(r[3]) == "string" and type(r[6]) == "number" then pts = r[6] end
                end
            end
            if pts > bp then best, bp = i, pts end
        end
    end
    -- 옛날 특성 함수가 없거나 비었으면 새 판 특성(C_Traits)에서
    if bp <= 0 then
        local tp = TraitTreePoints()
        if tp then for i = 1, 3 do if tp[i] > bp then best, bp = i, tp[i] end end end
    end
    if bp > 0 then
        if sr and sspec == best then return sr end
        return map[best] or "melee"
    end
    if sr then return sr end
    if bp <= 0 then
        -- 특성이 없으면 직업 기본
        local def = { WARRIOR = "melee", PALADIN = "melee", HUNTER = "ranged", ROGUE = "melee", PRIEST = "healer",
                      SHAMAN = "melee", MAGE = "caster", WARLOCK = "caster", DRUID = "melee" }
        return def[cls] or "melee"
    end
    return map[best] or "melee"
end

-- 특성 짐작은 5초에 한 번만 (BiS 창이 점수를 수천 번 셀 때마다 특성을 다 훑지 않게)
local guessT, guessV = -100, nil
function ns.GearRoleForget() guessV = nil end
local function Role()
    if DB().role then return DB().role end
    local now = GetTime and GetTime() or 0
    if not guessV or now - guessT > 5 then guessV, guessT = GuessRole(), now end
    return guessV
end
ns.GearRole = Role

