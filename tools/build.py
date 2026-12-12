#!/usr/bin/env python3
# Leel Dungeon 만들기: 르엘 UI(통합판) 소스에서 던전 기능만 뽑아 단독판을 만들어요
#   python3 tools/build.py [../leelui]
#   * 통합판을 고친 뒤 다시 돌리면 단독판이 따라와요 (손으로 고친 파일은 tools/src/ 에)
#   * 빼는 것: 내 BiS 탭 · 주사위 기록 탭 · BiS ★ 표시 · 「BiS 많은 순」
import os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
SRC = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(OUT, '..', 'leelui'))
ADDON = 'LeelDungeon'


def rd(p):
    return open(os.path.join(SRC, p), encoding='utf-8').read()


def wr(p, s):
    with open(os.path.join(OUT, p), 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)


def sub(s, old, new, count=1, name=''):
    n = s.count(old)
    if n != count:
        raise SystemExit(f'[{name}] 찾는 글이 {count}번이 아니라 {n}번: {old[:80]!r}')
    return s.replace(old, new)


def between(s, start, end, name=''):
    a = s.find(start)
    if a < 0:
        raise SystemExit(f'[{name}] 시작을 못 찾음: {start[:60]!r}')
    b = s.find(end, a + len(start))
    if b < 0:
        raise SystemExit(f'[{name}] 끝을 못 찾음: {end[:60]!r}')
    return s[a:b]


def guard(s, name):
    # 파일 맨 위 `local ..., ns = ...` 바로 뒤에: 통합판이 던전 기능을 갖고 있으면 쉬기
    m = re.search(r'^local [^\n]*ns = \.\.\.\n', s, re.M)
    if not m:
        raise SystemExit(f'[{name}] ns 줄을 못 찾음')
    return s[:m.end()] + 'if ns.OFF then return end\n' + s[m.end():]


def common(s, name):
    s = s.replace('_G.LeelMapDungeonData', 'ns.LD()')
    s = s.replace('"Interface\\\\AddOns\\\\LeelUI\\\\media\\\\"', f'"Interface\\\\AddOns\\\\{ADDON}\\\\media\\\\"')
    s = re.sub(r'^-- LeelUI / ', f'-- {ADDON} / (르엘 UI에서 자동으로 옮김 · tools/build.py) ', s, count=1, flags=re.M)
    return guard(s, name)


files = {}

# ---------------------------------------------------------------- 공용 부품
loc = rd('Locale.lua')
loc = sub(loc, 'local v = ns.db and ns.db.lang', 'local v = (_G.LeelUI and _G.LeelUI.db and _G.LeelUI.db.lang) or (ns.db and ns.db.lang)', name='Locale')
loc = sub(loc, 'local KFONT = "Interface\\\\AddOns\\\\LeelUI\\\\media\\\\fonts\\\\NanumGothic.ttf"',
          f'local KFONT = "Interface\\\\AddOns\\\\{ADDON}\\\\media\\\\fonts\\\\NanumGothic.ttf"', name='Locale')
loc = sub(loc, 'return f and (f:find("LeelUI[\\\\/]media[\\\\/]fonts") ~= nil)',
          f'return f and (f:find("LeelUI[\\\\/]media[\\\\/]fonts") ~= nil or f:find("{ADDON}[\\\\/]media[\\\\/]fonts") ~= nil)', name='Locale')
loc = loc[:loc.index('-- /leel lang en')]          # /leel 명령 · 통합판 안내는 빼요 (/르엘던전 lang)
files['Locale.lua'] = common(loc, 'Locale')

wd = rd('Widgets.lua')
wd = wd[:wd.index('-- 마우스 툴팁 (C안)')]   # 툴팁 겉모양 바꾸기는 통합판 몫이라 빼요 (단독판은 툴팁을 건드리지 않아요)
files['Widgets.lua'] = common(wd, 'Widgets')

# 역할 짐작 (파티 찾기 · 선입 특성 표시): Gear.lua 에서 그 부분만
gear = rd('Gear.lua')
role = between(gear, 'local TREE_ROLE = {', '----------------------------------------------------------------------\n-- 무게', 'Gear')
files['GearRole.lua'] = guard('-- Leel Dungeon / GearRole.lua (르엘 UI Gear.lua 에서 역할 짐작만 옮김 · tools/build.py)\nlocal _, ns = ...\n'
                              'local function DB() ns.db.gear = ns.db.gear or {}; return ns.db.gear end\n' + role, 'GearRole')

# 던전 드랍 · 던전 그림 · 입구: BiS.lua 에서 그 부분만
bis = rd('BiS.lua')
parts = [
    between(bis, 'local dropIdx\n', 'local TYPE_INV =', 'BiS drop'),
    between(bis, 'ns._bn = { asked = {} }', '-- 검색: 템 이름', 'BiS boss'),
    between(bis, 'local LS = "Interface\\\\Glues', 'ns.BiSArtTest = function()', 'BiS art'),
    between(bis, '-- 던전 입구 (세계 지도 번호', '-- 파티 찾기가 불러요: 내 BiS 목표 템', 'BiS ent'),
    between(bis, '-- 선입 보드가 불러요: 던전 그림', 'local function DungeonList()', 'BiS fn'),
]
drops = ('-- Leel Dungeon / Drops.lua (르엘 UI BiS.lua 에서 던전 드랍 · 그림 · 입구만 옮김 · tools/build.py)\n'
         'local _, ns = ...\n'
         'local L = function(s) return ns.L and ns.L(s) or s end\n'
         'local B = ns.BiSData\n'
         'local function It(id) return B and B.items[id] end\n'
         'local function DB() ns.db.bis = ns.db.bis or {}; return ns.db.bis end\n'
         + '\n'.join(parts))
files['Drops.lua'] = common(drops, 'Drops')

# 드랍 자료: BiSData 에서 던전 드랍이 있는 템만 (능력치 글은 비워요)
bd = rd('BiSData.lua')
items = []
for m in re.finditer(r'^\[(\d+)\]=\{(.*)\},$', bd, re.M):
    v = m.group(2)
    srcs = re.findall(r'\{"d",\d+,-?\d+,"[a-z_]+",\d+,\d\}', v)
    if not srcs:
        continue
    f = re.match(r'((?:[^,]*,){8})"[^"]*",(.*?),(\{\{.*\}\}|\{\}),(\d+)$', v)
    head = f.group(1) + '"",' + f.group(2)
    items.append(f'[{m.group(1)}]={{{head},{{{",".join(srcs)}}},{f.group(4)}}},')
hdr = bd[:bd.index('local _, ns')].replace('-- LeelUI / BiSData.lua', '-- Leel Dungeon / DropData.lua (르엘 UI BiSData.lua 에서 던전 드랍 템만 · tools/build.py)')
files['DropData.lua'] = guard(hdr + 'local _, ns = ...\nlocal B = { items = {\n' + '\n'.join(items) + '\n} }\nns.BiSData = B\n', 'DropData')

# 던전 목록: 르엘 지도가 없을 때 쓰는 작은 목록 (던전 · 우두머리 이름)
dd = rd('LeelMap/DungeonData.lua')
dl = between(dd, 'D.dungeons = {', '\n}\n', 'DL') + '\n}\n'
routes = []
rsec = dd[dd.index('D.routes = {'):dd.index('D.rooms = {')]
for key, body in re.findall(r'(?s)  \["(\w+)"\] = \{\n(.*?)\n  \},', rsec):
    st = body.split('\n')[2]
    stops = re.findall(r'\{("\w+"),\d+,[\d.]+,[\d.]+,("(?:[^"\\]|\\.)*"),("(?:[^"\\]|\\.)*")', st)
    routes.append(f'  ["{key}"] = {{ stops = {{' + ','.join(f'{{{k},0,0,0,{ko},{en}}}' for k, ko, en in stops) + '} },')
lic = dd[:dd.index('local D = {}')]
files['DungeonList.lua'] = guard(lic.replace('-- LeelMap', '-- Leel Dungeon / DungeonList.lua (르엘 지도 DungeonData.lua 에서 목록 · 우두머리 이름만 · 르엘 지도가 없을 때만 써요)', 1)
                                 + 'local _, ns = ...\nlocal D = {}\n' + dl + 'D.routes = {\n' + '\n'.join(routes) + '\n}\nns.LDF = D\n', 'DungeonList')

# ---------------------------------------------------------------- 기능 파일
sunip = common(rd('Sunip.lua'), 'Sunip')
files['Sunip.lua'] = sunip

lfg = common(rd('LFGBoard.lua'), 'LFGBoard')
# 기능별 설정은 르엘 허브에 있어서: 허브가 없으면 톱니 단추를 숨겨요
lfg = sub(lfg, 'gear:SetScript("OnClick", function() if ns.ToggleHub then ns:ToggleHub("LeelUI_LFGBoard") end end)',
          'gear:SetScript("OnClick", function() if ns.ToggleHub then ns:ToggleHub("LeelUI_LFGBoard") end end)\n    if not ns.ToggleHub then gear:Hide() end', name='LFG')
files['LFGBoard.lua'] = lfg

dg = common(rd('Dungeon.lua'), 'Dungeon')
N = 'Dungeon'
dg = sub(dg, '    { id = "bis", label = "내 BiS" },\n    { id = "log", label = "주사위 기록" },\n', '', name=N)
dg = sub(dg, 'if ns.dungeonLeftAt and time() - ns.dungeonLeftAt < 600 then return "log" end', '', name=N)
dg = sub(dg, '{ { "lv", "레벨" }, { "party", "파티" }, { "bis", "BiS" }, { "name", "이름" } }', '{ { "lv", "레벨" }, { "party", "파티" }, { "name", "이름" } }', name=N)
dg = sub(dg, 'bb.s:SetText(L("★ = 내 BiS"))', 'bb.s:SetText("")', name=N)
# 설정 탭: 통합판 전용 줄 (기능을 한 창에 모으기 · 르엘 허브 단추) 은 빼고, 안내 글을 단독판에 맞게
dg = sub(dg, '''    local c1 = Check(f, "던전 기능을 이 창 하나로 모으기", "끄면 파티 찾기 · 선입 · BiS가 예전처럼 따로 열려요 (/reload 뒤에)",
        function() return DB().hub ~= false end, function(v) DB().hub = v and true or false end)
    c1:SetPoint("TOPLEFT", 18, -42); c1:SetPoint("RIGHT", f, "RIGHT", -18, 0)''',
         '''    local c1 = Check(f, "미니맵 단추 보이기", "르엘 UI가 켜져 있으면 르엘 UI 단추가 대신해요",
        function() return ns.db.button ~= false end, function(v) ns.db.button = v and true or false; local LL = LibStub and LibStub("LeelLauncher-1.0", true); if LL then LL:Update() end end)
    c1:SetPoint("TOPLEFT", 18, -42); c1:SetPoint("RIGHT", f, "RIGHT", -18, 0)''', name=N)
dg = sub(dg, '"파티 찾기 · 선입 · 내 BiS 창의 분홍을 와우 금색으로 (끄면 르엘 분홍 · /reload 뒤에)"', '"파티 찾기 · 선입 창의 분홍을 와우 금색으로 (끄면 르엘 분홍 · /reload 뒤에)"', name=N)
dg = sub(dg, '''    local hd2 = Font(f, 13.5, GOLD); hd2:SetPoint("TOPLEFT", c3, "BOTTOMLEFT", 0, -18); hd2:SetText(L("기능별 설정 (르엘 허브)"))''',
         '''    local hd2 = Font(f, 13.5, GOLD); hd2:SetPoint("TOPLEFT", c3, "BOTTOMLEFT", 0, -18); hd2:SetText(L("기능별 설정 (르엘 허브)"))
    if not ns.ToggleHub then hd2:SetText(""); hd2:SetHeight(1) end''', name=N)
dg = sub(dg, '''        b:SetScript("OnClick", function() if ns.ToggleHub then ns:ToggleHub(e[2]) end end)''',
         '''        b:SetScript("OnClick", function() if ns.ToggleHub then ns:ToggleHub(e[2]) end end)
        if not ns.ToggleHub then b:Hide() end''', name=N)
dg = sub(dg, 'tip:SetText(L("미니맵 르엘 BiS 단추 · /파찾 · /선입 · /르엘bis · 캐릭터 창 BiS 단추가 모두 이 창을 열어요"))',
         'tip:SetText(L("미니맵 르엘 던전 단추 · /르엘던전 · /파찾 · /선입 이 모두 이 창을 열어요"))', name=N)
# 내 BiS · 주사위 기록으로 가는 길은 빼요
dg = sub(dg, '''ns.BiSToggle = function(...)
    if HubOn() then return Toggle("bis") end
    if oBiS then return oBiS(...) end
end''', '', name=N)
dg = sub(dg, '''-- 주사위 기록장도 이 창의 탭으로
ns.RollLog = function(show)
    if HubOn() and show ~= false then
        if show == nil and S and S:IsShown() and cur == "log" then S:Hide() return end
        return Open("log")
    end
    if oRollLog then return oRollLog(show) end
end''', '', name=N)
files['Dungeon.lua'] = dg

# ---------------------------------------------------------------- 손으로 만든 파일
for f in ('Compat.lua', 'Launcher.lua'):
    files[f] = open(os.path.join(HERE, 'src', f), encoding='utf-8').read()

# ---------------------------------------------------------------- 영어 번역: 이 애드온 글에 쓰인 것만
alltxt = '\n'.join(files.values())
HAN = re.compile(r'[가-힣]{2,}')
E, P, F = [], [], []
STR = r'"((?:[^"\\]|\\.)*)"'
for fn in sorted(os.listdir(SRC)):
    if not (fn.startswith('Locale_en') and fn.endswith('.lua')):
        continue
    for line in open(os.path.join(SRC, fn), encoding='utf-8'):
        for k, v in re.findall(r'\bE\[' + STR + r'\]\s*=\s*' + STR, line):
            if f'"{k}"' in alltxt or (len(k) > 3 and k in alltxt):
                E.append(f'E["{k}"] = "{v}"')
        for k, v in re.findall(r'\bF\[' + STR + r'\]\s*=\s*' + STR, line):
            if k in alltxt:
                F.append(f'F["{k}"] = "{v}"')
        m = re.match(r'\s*P\[#P \+ 1\] = \{ ' + STR + r', ' + STR + r' \}', line)
        if m:
            runs = HAN.findall(m.group(1))
            if runs and all(r in alltxt for r in runs):
                P.append(line.strip())
en = ('-- Leel Dungeon / Locale_en.lua (르엘 UI 영어 번역에서 이 애드온 글만 · tools/build.py)\nlocal _, ns = ...\n'
      'local E, P, F = ns.EN, ns.EN_PAT, ns.EN_FRAG\n'
      + '\n'.join(dict.fromkeys(E)) + '\n' + '\n'.join(dict.fromkeys(F)) + '\n' + '\n'.join(dict.fromkeys(P)) + '\n'
      + 'E["르엘 던전"] = "Leel Dungeon"; E["던전 · 파티 찾기 · 선입"] = "Dungeons · Group finder · Loot calls"\n'
      + 'E["열기"] = "Open"; E["설정"] = "Settings"; E["미니맵 단추 보이기"] = "Show minimap button"\n'
      + 'E["르엘 UI가 켜져 있으면 르엘 UI 단추가 대신해요"] = "When LeelUI is on, its button is used instead"\n'
      + 'E["미니맵 단추를 숨겼어요"] = "Minimap button hidden"; E["미니맵 단추를 보여요"] = "Minimap button shown"\n'
      + 'E["미니맵 르엘 던전 단추 · /르엘던전 · /파찾 · /선입 이 모두 이 창을 열어요"] = "The Leel Dungeon minimap button, /leeldungeon, /lfgb and /sunip all open this window"\n')
files['Locale_en.lua'] = guard(en, 'Locale_en')

# ---------------------------------------------------------------- 쓰기
for name, s in files.items():
    wr(name, s)

# 그림: 이 애드온 파일에 쓰인 것만 media 로
media_out = os.path.join(OUT, 'media')
os.makedirs(os.path.join(media_out, 'fonts'), exist_ok=True)
used = set(re.findall(r'MEDIA\s*\.\.\s*"([A-Za-z0-9_]+)"', alltxt)) | set(re.findall(r'M2\s*\.\.\s*"([A-Za-z0-9_]+)"', alltxt))
used.discard('lsa_')
used |= {f[:-4] for f in os.listdir(os.path.join(SRC, 'media')) if f.startswith('lsa_')}   # 던전 줄 그림
used |= {'circle', 'bunny'}
srcmedia = os.path.join(HERE, 'src', 'media')   # 단독판만 쓰는 그림 (아이콘 · 단추)
for f in os.listdir(srcmedia):
    shutil.copy(os.path.join(srcmedia, f), os.path.join(media_out, f))
    used.discard(f[:-4])
missing = []
for n in sorted(used):
    p = os.path.join(SRC, 'media', n + '.tga')
    if os.path.exists(p):
        shutil.copy(p, os.path.join(media_out, n + '.tga'))
    else:
        missing.append(n)
for f in ('BarlowCondensed-ExtraBoldItalic.ttf', 'OFL-BarlowCondensed.txt'):
    shutil.copy(os.path.join(SRC, 'media', f), os.path.join(media_out, f))
for f in ('NanumGothic.ttf', 'OFL-fonts.txt'):
    shutil.copy(os.path.join(SRC, 'media', 'fonts', f), os.path.join(media_out, 'fonts', f))
shutil.copy(os.path.join(SRC, 'LICENSE-WoWSims.txt'), os.path.join(OUT, 'LICENSE-WoWSims.txt'))
shutil.copy(os.path.join(SRC, 'LeelMap', 'LICENSE-ForeverDungeonRoutes.txt'), os.path.join(OUT, 'LICENSE-ForeverDungeonRoutes.txt'))
print('파일', len(files), '· 템', len(items), '· 번역', len(E), len(F), len(P), '· 그림', len(used) - len(missing), '· 없는 그림', missing)
