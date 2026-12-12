-- Leel Dungeon / Compat.lua
-- 르엘 UI(통합판)가 없어도 돌게: 통합판이 주던 공용 부품을 여기서 채워요
--   * 르엘 UI가 켜져 있고 그 안에 던전 기능이 아직 있으면 → 이 애드온은 쉬어요 (ns.OFF)
--   * 르엘 UI가 켜져 있지만 던전 기능이 빠졌으면 → 언어 · 글꼴을 르엘 UI 것으로 따라가요
--   * 르엘 UI가 없으면 → 혼자 돌아요

local ADDON, ns = ...
local G = _G.LeelUI          -- OptionalDeps: LeelUI 라서 먼저 불러져 있어요

-- 통합판 안에 던전 기능이 그대로 있으면 겹치지 않게 쉬어요
ns.OFF = (G and G.DungeonToggle) and true or false
ns.LeelUIOn = G ~= nil

ns.MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\media\\"
ns.WHITE = "Interface\\Buttons\\WHITE8X8"
ns.FONT = (G and G.FONT) or STANDARD_TEXT_FONT or "Fonts\\2002.TTF"
ns.NUM = ns.MEDIA .. "BarlowCondensed-ExtraBoldItalic.ttf"
ns.NUM_B = ns.NUM
if G and G.TrackText then ns.TrackText = function(...) return G.TrackText(...) end end

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cfff2b3c2[" .. (ns.L and ns.L("르엘 던전") or "르엘 던전") .. "]|r " .. tostring(msg))
end
ns.Print = Print

function ns.IsSecret(v)
    if issecretvalue then
        local ok, res = pcall(issecretvalue, v)
        return ok and res or false
    end
    return false
end
function ns.Try(fn, ...)
    local ok, res = pcall(fn, ...)
    if not ok then return false end
    local ok2, b = pcall(function() return res and true or false end)
    return ok2 and b or false
end

-- 던전 목록: 르엘 지도(LeelMap)가 있으면 그 자료 · 없으면 이 애드온에 든 목록 (DungeonList.lua)
function ns.LD() return _G.LeelMapDungeonData or ns.LDF end

-- 설정 저장 (LeelDungeonDB): 파일들이 불러질 때는 아직 없어서 ADDON_LOADED 에서 채워요
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    LeelDungeonDB = LeelDungeonDB or {}
    ns.db = LeelDungeonDB
    -- 언어: 르엘 UI가 있으면 그쪽 설정을 따라가요
    if G and G.db and G.db.lang then ns.db.lang = G.db.lang end
end)
