# 갤러리 4장 (영어 먼저 · 한국어 아래) · 848x477
from playwright.sync_api import sync_playwright
from PIL import Image
S = [
 dict(pill="Leel Dungeon · 르엘 던전", h="One window for<br>your <em>dungeon run</em>", ko="던전 가기 전에 필요한 건 창 하나에",
      sub="Group posts · boss drops · loot calls on one screen.", subko="파티 글 · 우두머리별 드랍 · 선입을 한 화면에서.",
      li=[("Dungeon &amp; <b>raid list</b> for your level","레벨에 맞는 던전 · 레이드 목록"),("Live <b>group posts</b> · whisper in one click","지금 올라온 파티 글 · 바로 귓말"),("<b>Boss-by-boss drops</b> · waypoint to the entrance","우두머리별 드랍 템 · 입구 길잡이")],
      shot='<div class="shot" style="left:800px;top:90px;width:840px"><img src="win.png"></div>'),
 dict(pill="02 · Boss drops · 드랍 템", h="See what<br><em>every boss drops</em>", ko="어느 우두머리가 뭘 주는지 한눈에",
      sub="Pick a dungeon to see its drops, boss by boss.", subko="던전을 고르면 우두머리별로 나오는 템을 보여 줘요.",
      li=[("<b>Drop list</b> in boss order","우두머리 순서대로 드랍 목록"),("Call an item early with <b>[선입]</b>","템 옆 [선입]으로 미리 찜"),("New raids too: <b>Barrow Deeps, Hyjal Summit</b>","바로우 심층 · 하이잘 정상 같은 새 레이드도")],
      shot='<div class="shot" style="left:1060px;top:60px;width:470px"><img src="drops.png"></div>'),
 dict(pill="03 · Group finder · 파티 찾기", h="<em>LFG channel + Blizzard</em><br>group finder, one list", ko="채널 글 + 블리자드 파티 찾기를 한 화면에",
      sub="Channel posts and Blizzard listings, merged and sorted.", subko="채널 글과 블리자드 목록을 섞어서 한 줄로 보여 줘요.",
      li=[("<b>One list</b>, no switching between chat and the finder","두 곳을 따로 볼 필요 없이 한 목록"),("Each post tagged <b>channel or Blizzard</b> · newest first","글마다 채널 · 블리자드 표시 · 방금 올라온 순"),("<b>Apply · invite · whisper</b> · chat in the side panel","글 옆 신청 · 초대 · 귓말 · 오른쪽 칸에서 바로 대화")],
      shot='''<div class="mix" style="left:790px;top:58px"><span class="tag ch">💬 LFG channel <i>파티찾기 채널</i></span><b>+</b><span class="tag bz">🔎 Blizzard finder <i>블리자드 파티 찾기</i></span><b>=</b><span class="tag one">one list <i>한 목록</i></span></div>
  <div class="shot" style="left:770px;top:150px;width:860px"><img src="posts.png"><div class="ring" style="left:316px;top:6px;width:102px;height:30px"></div><div class="ring rc" style="left:40px;top:90px;width:72px;height:28px"></div><div class="ring rb" style="left:128px;top:144px;width:86px;height:28px"></div></div>'''),
 dict(pill="04 · Loot calls · 선입", h="Call your loot,<br><em>whisper once</em>", ko="선입 템 골라서 귓말 한 번에",
      sub="Your spec goes into a ready-made message.", subko="내 특성까지 넣은 문장을 미리 써 둬요.",
      li=[("<b>Call items</b> before you join","파티 들어가기 전 미리 선입"),("<b>Auto message</b>: “Lv60 Druid. Calling …”","「60레벨 드루이드 입니다. 선입 …」 자동 문장"),("Sent to the leader <b>by whisper</b>","파티장에게 귓말로 바로 전달")],
      shot='<div class="shot" style="left:990px;top:60px;width:470px"><img src="whisper.png"></div>'),
]
CSS = '''*{box-sizing:border-box;margin:0;padding:0}body{background:#000;font-family:"Noto Sans CJK KR",sans-serif}
.s{width:1696px;height:954px;position:relative;overflow:hidden;background:radial-gradient(ellipse at 70% 40%,#2b2220 0%,#161211 60%,#0f0c0b 100%);color:#f6ece8;margin-bottom:10px}
.pill{position:absolute;left:84px;top:110px;padding:6px 20px;border-radius:99px;background:#f2b3c2;color:#3a1c24;font-weight:700;font-size:22px}
h1{position:absolute;left:84px;top:166px;font-size:56px;line-height:1.18;font-weight:800;letter-spacing:-.5px;width:680px}
h1 em{font-style:normal;color:#f2b3c2}
.ko{position:absolute;left:84px;top:310px;font-size:26px;font-weight:700;color:#d9b5bd}
.sub{position:absolute;left:84px;top:366px;font-size:23px;color:#e2d4d0;width:680px}.sub span{display:block;font-size:19px;color:#a99894;margin-top:4px}
ul{position:absolute;left:84px;top:480px;list-style:none;width:680px}
li{font-size:23px;margin-bottom:16px;color:#efe3df;padding-left:34px;position:relative}
li:before{content:"";position:absolute;left:0;top:9px;width:16px;height:16px;border-radius:50%;background:#f2b3c2;box-shadow:0 0 0 4px rgba(242,179,194,.25)}
li b{color:#fff}li span{display:block;font-size:19px;color:#a99894;margin-top:3px}
.foot{position:absolute;left:84px;bottom:42px;display:flex;align-items:center;gap:12px;font-size:22px;color:#f2b3c2;font-weight:700}.foot img{width:38px;height:38px}
.pg{position:absolute;right:60px;bottom:40px;font-size:26px;color:#d99aaa;font-style:italic;font-weight:700}
.shot{position:absolute;border:3px solid #e6a9b8;border-radius:18px;overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.6)}.shot img{display:block;width:100%}
.mix{position:absolute;display:flex;align-items:center;gap:12px;font-size:22px;color:#f2b3c2;font-weight:800}
.tag{padding:8px 16px;border-radius:12px;font-weight:700;font-size:21px;white-space:nowrap}.tag i{font-style:normal;font-weight:500;font-size:16px;opacity:.8;margin-left:4px}
.ch{background:#3b2f22;color:#ffd36b;border:2px solid #a8894f}.bz{background:#1d2b44;color:#9cc4ff;border:2px solid #4f74a8}.one{background:#f2b3c2;color:#3a1c24}
.ring{position:absolute;border:3px solid #f2b3c2;border-radius:10px;box-shadow:0 0 14px rgba(242,179,194,.8)}
.rc{border-color:#ffd36b;box-shadow:0 0 14px rgba(255,211,107,.8)}.rb{border-color:#9cc4ff;box-shadow:0 0 14px rgba(156,196,255,.8)}'''
html = '<!DOCTYPE html><html><head><meta charset="utf-8"><style>' + CSS + '</style></head><body>'
for i, d in enumerate(S, 1):
    lis = ''.join(f'<li>{a}<span>{b}</span></li>' for a, b in d['li'])
    html += f'''<div class="s" id="s{i}"><div class="pill">{d["pill"]}</div><h1>{d["h"]}</h1><div class="ko">{d["ko"]}</div>
<div class="sub">{d["sub"]}<span>{d["subko"]}</span></div><ul>{lis}</ul>{d["shot"]}
<div class="foot"><img src="bunny.png">Leel Dungeon · 르엘 UI</div><div class="pg">{i} / 4</div></div>'''
html += '</body></html>'
open('slides.html', 'w', encoding='utf-8').write(html)
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={'width': 1696, 'height': 954})
    pg.goto('file:///home/claude/leeldungeon/tools/gallery/slides.html'); pg.wait_for_timeout(500)
    for i in range(1, 5): pg.locator(f'#s{i}').screenshot(path=f'/tmp/sl{i}.png')
    b.close()
ims = []
for i in range(1, 5):
    im = Image.open(f'/tmp/sl{i}.png').resize((848, 477), Image.LANCZOS); im.save(f'LeelDungeon_{i}.png'); ims.append(im)
    im.convert('RGB').save(f'/mnt/user-data/outputs/LeelDungeon_{i}.jpg', quality=90)
sh = Image.new('RGB', (848, 477 * 4)); [sh.paste(im, (0, 477 * k)) for k, im in enumerate(ims)]; sh.save('/tmp/all.png')
