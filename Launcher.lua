-- Leel Dungeon / Launcher.lua
-- 들어가는 문: 미니맵 단추 (LeelLauncher-1.0 · 르엘 단독판끼리 단추 하나) · /르엘던전
--   르엘 UI(통합판)가 켜져 있으면 단추는 르엘 UI 쪽이 맡아요 (LeelLauncher 가 알아서 안 만들어요)

local ADDON, ns = ...
if ns.OFF then
    -- 르엘 UI 안에 르엘 던전이 있어서 쉬는 중: 명령만 남겨서 알려 줘요
    SLASH_LEELDUNGEON1 = "/르엘던전"
    SLASH_LEELDUNGEON2 = "/leeldungeon"
    SlashCmdList.LEELDUNGEON = function()
        DEFAULT_CHAT_FRAME:AddMessage("|cfff2b3c2[Leel Dungeon]|r " .. ((GetLocale and GetLocale() == "koKR") and "르엘 UI 안의 르엘 던전이 켜져 있어서 이 애드온은 쉬고 있어요. (르엘 UI를 끄면 혼자 돌아요)" or "Resting: LeelUI already has Leel Dungeon built in. (Turn off LeelUI to run it on its own)"))
        if _G.LeelUI and _G.LeelUI.DungeonToggle then _G.LeelUI.DungeonToggle() end
    end
    return
end
local L = function(s) return ns.L and ns.L(s) or s end
local MEDIA = ns.MEDIA

local function Open(tab)
    if ns.DungeonToggle then ns.DungeonToggle(tab) end
end
ns.LeelDungeonOpen = Open

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
    local db = ns.db; if not db then return end
    db.minimap = db.minimap or { hide = false, minimapPos = 200 }
    local LL = LibStub and LibStub("LeelLauncher-1.0", true)
    if not LL then return end
    LL:Register({
        id = "LeelDungeon", title = "Leel Dungeon",
        icon = MEDIA .. "icon", groupIcon = MEDIA .. "leel", circle = MEDIA .. "circle", pill = MEDIA .. "pill22",
        db = db.minimap,
        T = L,
        desc = function() return L("던전 · 파티 찾기 · 선입") end,
        wantButton = function() return db.button ~= false end,
        tipLeft = function() return L("열기") end,
        tipRight = function() return L("설정") end,
        onLeft = function() Open() end,
        onRight = function() Open("set") end,
    })
end)

SLASH_LEELDUNGEON1 = "/르엘던전"
SLASH_LEELDUNGEON2 = "/leeldungeon"
SlashCmdList.LEELDUNGEON = function(msg)
    msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    local lang = msg:match("^lang%s*(%a*)")
    if lang then
        if lang == "en" or lang == "english" then ns.db.lang = "en"
        elseif lang == "ko" or lang == "kr" or lang == "korean" then ns.db.lang = "ko"
        else ns.db.lang = "auto" end
        ns.Print("Language: " .. ns.db.lang .. " · /reload")
        return
    end
    if msg == "단추" or msg == "button" then
        ns.db.button = ns.db.button == false
        local LL = LibStub and LibStub("LeelLauncher-1.0", true)
        if LL then LL:Update() end
        ns.Print(ns.db.button == false and L("미니맵 단추를 숨겼어요") or L("미니맵 단추를 보여요"))
        return
    end
    if msg == "선입" or msg == "sunip" then return Open("sunip") end
    if msg == "설정" or msg == "set" then return Open("set") end
    Open()
end
