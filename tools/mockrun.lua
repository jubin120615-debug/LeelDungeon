-- 가짜 와우 환경에서 toc 순서대로 불러 보고 ADDON_LOADED · PLAYER_LOGIN · 창 열기까지 돌려 봐요 (오류만 잡는 시험)
--   lua5.1 tools/mockrun.lua [LeelUI 켜짐 흉내: 1]
local withLeel = arg[1] == "1"
local frames, handlers = {}, {}
local magic
local mt = {}
mt.__index = function(t, k)
    if k == "GetStringWidth" or k == "GetWidth" or k == "GetHeight" or k == "GetTop" or k == "GetLeft" or k == "GetBottom" or k == "GetRight" or k == "GetFrameLevel" or k == "GetNumPoints" or k == "GetEffectiveScale" or k == "GetScale" or k == "GetAlpha" or k == "GetValue" or k == "GetVerticalScroll" or k == "GetLineHeight" or k == "GetNumLines" or k == "GetStringHeight" then
        return function() return 10 end
    end
    if k == "GetText" then return function() return "" end end
    if k == "IsShown" or k == "IsVisible" or k == "IsMouseOver" or k == "GetChecked" or k == "IsForbidden" or k == "HasFocus" or k == "IsDragging" then return function() return false end end
    if k == "GetFont" then return function() return "Fonts\\2002.TTF", 12, "" end end
    if k == "GetTexture" then return function() return 1 end end
    if k == "GetPoint" then return function() return "CENTER", nil, "CENTER", 0, 0 end end
    if k == "SetScript" then return function(self, ev, fn) rawset(self, "__s_" .. ev, fn) end end
    if k == "GetScript" then return function(self, ev) return rawget(self, "__s_" .. ev) end end
    if k == "HookScript" then return function(self, ev, fn) rawset(self, "__s_" .. ev, fn) end end
    if k == "RegisterEvent" then return function(self, ev) handlers[ev] = handlers[ev] or {}; table.insert(handlers[ev], self) end end
    if k == "GetParent" then return function() return magic() end end
    if k == "CreateAnimationGroup" or k == "CreateAnimation" or k == "CreateTexture" or k == "CreateFontString" or k == "CreateMaskTexture" or k == "CreateLine" then
        return function() return magic() end
    end
    return function() return nil end
end
mt.__call = function() return magic() end
function magic() return setmetatable({}, mt) end

local G = {}
setmetatable(_G, { __index = function(t, k)
    if k == "arg" or k == "LeelUI" or k:match("^LeelMap") or k == "LibStub" or k:match("^LeelUI_") or k:match("^LeelDungeon") or k == "issecretvalue" or k:match("^SLASH_") then return nil end
    local v = magic()
    rawset(t, k, v)
    return v
end })
CreateFrame = function(_, name) local f = magic(); if name then _G[name] = f end; frames[#frames + 1] = f; return f end
UIParent = magic(); WorldFrame = magic(); DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("CHAT", m) end }
Enum = {}
STANDARD_TEXT_FONT = "Fonts\\2002.TTF"
GetLocale = function() return "koKR" end
UnitName = function() return "슈엘" end
UnitClass = function() return "사냥꾼", "HUNTER", 3 end
UnitLevel = function() return 60 end
UnitFactionGroup = function() return "Horde" end
GetRealmName = function() return "서버" end
GetTime = function() return 1000 end
time = os.time; date = os.date
issecretvalue = function() return false end
InCombatLockdown = function() return false end
IsInInstance = function() return false, "none" end
IsInGroup = function() return false end
IsInRaid = function() return false end
GetNumGroupMembers = function() return 0 end
GetChannelList = function() return end
GetChannelName = function() return 0 end
UISpecialFrames = {}
tinsert = table.insert; tremove = table.remove; wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
strsplit = function(d, s) local o = {} for p in (s .. d):gmatch("(.-)" .. d:gsub("%p", "%%%0")) do o[#o + 1] = p end return unpack(o) end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
format = string.format; strlower = string.lower; strupper = string.upper; strsub = string.sub; strfind = string.find; gsub = string.gsub; strlen = string.len
floor = math.floor; ceil = math.ceil; abs = math.abs; max = math.max; min = math.min
hooksecurefunc = function() end
SlashCmdList = {}
C_Timer = { After = function() end, NewTicker = function() return magic() end, NewTimer = function() return magic() end }
C_AddOns = { IsAddOnLoaded = function(n) return withLeel and n == "LeelUI" end, LoadAddOn = function() end }
C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function() end }
LibStub = nil
bit = { band = function(a, b) return 0 end, lshift = function(a, b) return a * 2 ^ b end }
if withLeel then rawset(_G, "LeelUI", { FONT = "x", db = { lang = "ko" }, DungeonToggle = function() end }) end
issecretvalue = function() return false end

-- 르엘 UI 저장 자료 흉내 (자료 옮기기 시험)
LeelUIDB = { roll = { on = true }, black = { ["홍길동"] = { note = "먹튀", at = 1, met = 2 } }, rollLog = { { t = 1 } }, gear = {}, dungeon = { pick = "home" }, sunip = {}, lfgb = {}, bis = {} }

local ns = {}
local function load(file)
    local f, err = loadfile(file)
    if not f then print("LOADFAIL", file, err) return end
    local ok, e = pcall(f, "LeelDungeon", ns)
    if not ok then print("ERROR", file, e) end
end
for line in io.lines("LeelDungeon.toc") do
    line = line:gsub("\r", "")
    if line:match("%.lua$") then load((line:gsub("\\", "/"))) end
end
print("OFF", ns.OFF)
local function fire(ev, ...)
    for _, f in ipairs(handlers[ev] or {}) do
        local fn = rawget(f, "__s_OnEvent")
        if fn then local ok, e = pcall(fn, f, ev, ...); if not ok then print("EVENT ERROR", ev, e) end end
    end
end
fire("ADDON_LOADED", "LeelDungeon")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
if not ns.OFF then
    print("db", ns.db ~= nil, "Dungeons", #(ns.LD().dungeons), "drop keys", (function() local n = 0 for _ in pairs(ns.BiSSunipDungeons()) do n = n + 1 end return n end)())
    for _, tab in ipairs({ "home", "sunip", "set" }) do
        local ok, e = pcall(ns.DungeonOpen, tab)
        print("open", tab, ok, ok and "" or e)
    end
    local b = ns.BiSSunipBosses("deadmines"); print("deadmines bosses", #b, b[1] and b[1].name)
    print("slash", SlashCmdList.LEELDUNGEON ~= nil, SlashCmdList.LEELSUNIP ~= nil, SlashCmdList.LEELLFGB ~= nil)
end
