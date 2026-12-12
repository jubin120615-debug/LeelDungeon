"""르엘 단독판 아이콘 만들기
통합판 토끼(icon.tga)를 그대로 쓰고 오른쪽 아래에 배지만 얹어요.

  python tools/make_icon.py <통합판 icon.tga> <배지 이름> <내보낼 tga>
  배지 이름: star (Leel Spot) · 나중에 crown · people 등을 GLYPHS에 더하면 돼요

규칙: 배지 가운데 (49.5, 49.5) · 반지름 13.4 (64px 기준) · 진한 테두리 #34161e + 흰 원 · 그림은 진한 색 한 가지
"""
import math
import sys

from PIL import Image, ImageDraw

S = 8  # 8배로 그린 뒤 줄여서 가장자리를 부드럽게
INK = (52, 22, 30, 255)
CX = CY = 49.5


def p(x, y):
    return (x * S, y * S)


def star(d):
    # 네 갈래 반짝이: 가운데로 오목하게 휜 별
    # 아스트로이드(x = R cos³t, y = R sin³t): 가운데로 오목하게 휜 네 갈래 별
    R, n = 7.6, 96
    pts = []
    for i in range(n):
        t = i / n * 2 * math.pi
        c, s = math.cos(t), math.sin(t)
        pts.append(p(CX + R * c * abs(c) ** 1.6, CY + R * s * abs(s) ** 1.6))
    d.polygon(pts, fill=INK)


def gate(d):
    # 던전 문: 위가 둥근 아치 문 + 창살 (Leel Dungeon)
    l, r, top, bot = CX - 6.4, CX + 6.4, CY - 7.2, CY + 7.0
    w = r - l
    d.rectangle([p(l, top + w / 2), p(r, bot)], fill=INK)
    d.ellipse([p(l, top), p(r, top + w)], fill=INK)
    # 창살 (흰 틈)
    gap = (250, 242, 244, 255)
    for x in (CX - 3.1, CX, CX + 3.1):
        d.rectangle([p(x - 0.55, top + 3.0), p(x + 0.55, bot - 1.4)], fill=gap)
    d.rectangle([p(l + 1.4, CY + 0.6), p(r - 1.4, CY + 1.7)], fill=gap)


GLYPHS = {"star": star, "gate": gate}


def badge(size=64):
    img = Image.new("RGBA", (size * S, size * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    r1, r2 = 13.4, 11.7
    d.ellipse([p(CX - r1, CY - r1), p(CX + r1, CY + r1)], fill=INK)
    # 흰 원: 오른쪽 아래가 밝고 왼쪽 위가 살짝 어두운 결
    for i in range(40, 0, -1):
        k = i / 40
        r = r2 * k
        ox, oy = (1 - k) * 2.0, (1 - k) * 2.0
        c = (int(217 + (253 - 217) * (1 - k)), int(201 + (246 - 201) * (1 - k)), int(205 + (248 - 205) * (1 - k)), 255)
        d.ellipse([p(CX + ox - r, CY + oy - r), p(CX + ox + r, CY + oy + r)], fill=c)
    return img, d


def main(src, name, out):
    base = Image.open(src).convert("RGBA").resize((64, 64), Image.LANCZOS)
    img, d = badge()
    GLYPHS[name](d)
    img = img.resize((64, 64), Image.LANCZOS)
    base.alpha_composite(img)
    base.save(out)
    print("저장:", out)


if __name__ == "__main__":
    main(*sys.argv[1:4])
