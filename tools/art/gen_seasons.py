#!/usr/bin/env python3
"""Draws the seasonal theme art (winter, spring, summer, fall) into Textures/.

Each season gets, matching the Christmas set's sizes:
  <s>_wire.tga, <s>_a.tga, <s>_b.tga   256x64  garland tile for the title bar
                                              (wire + two sets that twinkle in turn)
  <s>_scene.tga                        2048x64 footer strip
  <s>_flyer.tga                        256x64  what flies across the footer now and then
  <s>1.tga, <s>2.tga, <s>3.tga         64x64   1st / 2nd / 3rd place icons
  <s>_icon.tga                         32x32   the theme button's icon

Run from the repo root:  python3 tools/art/gen_seasons.py
"""
import math
import random
from PIL import Image, ImageDraw, ImageFont

SS = 4  # draw at 4x, then scale down: smooth edges
OUT = "Textures/"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def s(self, v):
        return v * SS

    def pts(self, pts):
        return [(x * SS, y * SS) for x, y in pts]

    def ellipse(self, cx, cy, rx, ry, fill, outline=None, width=0):
        self.d.ellipse([(cx - rx) * SS, (cy - ry) * SS, (cx + rx) * SS, (cy + ry) * SS],
                       fill=fill, outline=outline, width=int(width * SS))

    def circle(self, cx, cy, r, fill, outline=None, width=0):
        self.ellipse(cx, cy, r, r, fill, outline, width)

    def poly(self, pts, fill, outline=None, width=0):
        self.d.polygon(self.pts(pts), fill=fill, outline=outline)
        if outline and width:
            self.d.line(self.pts(pts + [pts[0]]), fill=outline, width=int(width * SS), joint="curve")

    def line(self, pts, fill, width=1):
        self.d.line(self.pts(pts), fill=fill, width=max(1, int(width * SS)), joint="curve")

    def rect(self, x0, y0, x1, y1, fill, radius=0):
        if radius:
            self.d.rounded_rectangle([x0 * SS, y0 * SS, x1 * SS, y1 * SS], radius * SS, fill=fill)
        else:
            self.d.rectangle([x0 * SS, y0 * SS, x1 * SS, y1 * SS], fill=fill)

    def text(self, cx, cy, txt, size, fill, outline=(0, 0, 0, 255), ow=2):
        f = ImageFont.truetype(FONT, int(size * SS))
        self.d.text((cx * SS, cy * SS), txt, font=f, fill=fill, anchor="mm",
                    stroke_width=int(ow * SS), stroke_fill=outline)

    def save(self, name):
        write_tga(self.img.resize((self.w, self.h), Image.LANCZOS), OUT + name)


def write_tga(img, path):
    """Uncompressed 32-bit TGA, rows top to bottom, no footer: the same layout
    as the Christmas textures, which the game is known to read."""
    img = img.convert("RGBA")
    w, h = img.size
    header = bytes([0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, w & 255, w >> 8, h & 255, h >> 8, 32, 40])
    r, g, b, a = img.split()
    data = Image.merge("RGBA", (b, g, r, a)).tobytes()   # TGA stores blue, green, red, alpha
    with open(path, "wb") as f:
        f.write(header + data)


def star_points(cx, cy, r_out, r_in, n, rot=-math.pi / 2):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + i * math.pi / n
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


# ---------------------------------------------------------------- garland
# The tile repeats every 256 px with four hanging items, like the lights.
def wire_y(x):
    # droops between hooks at x = 0, 64, 128, ...; lowest at the middle of each span
    t = (x % 64) / 64.0
    return 14 + 12 * math.sin(math.pi * t)


def garland(season, wire_col, item):
    wire = Canvas(256, 64)
    pts = [(x, wire_y(x)) for x in range(0, 257, 2)]
    wire.line(pts, wire_col, 3)
    for i in range(4):
        x = 32 + i * 64
        wire.circle(x, wire_y(x) + 1, 2.2, wire_col)
    wire.save(f"{season}_wire.tga")
    for layer in ("a", "b"):
        c = Canvas(256, 64)
        for i in range(4):
            if (i % 2 == 0) == (layer == "a"):
                x = 32 + i * 64
                item(c, x, wire_y(x) + 2, i)
        c.save(f"{season}_{layer}.tga")


def snowflake(c, cx, cy, r, col, w=2.2):
    for k in range(6):
        a = k * math.pi / 3
        x1, y1 = cx + r * math.cos(a), cy + r * math.sin(a)
        c.line([(cx, cy), (x1, y1)], col, w)
        for f in (0.55,):
            bx, by = cx + r * f * math.cos(a), cy + r * f * math.sin(a)
            for s in (-1, 1):
                b = a + s * math.pi / 4
                c.line([(bx, by), (bx + r * 0.35 * math.cos(b), by + r * 0.35 * math.sin(b))], col, w * 0.8)
    c.circle(cx, cy, w * 0.9, col)


def flower(c, cx, cy, r, petal, centre, n=5):
    for k in range(n):
        a = k * 2 * math.pi / n - math.pi / 2
        c.ellipse(cx + r * 0.62 * math.cos(a), cy + r * 0.62 * math.sin(a), r * 0.48, r * 0.48, petal)
    c.circle(cx, cy, r * 0.36, centre)


def maple_leaf(c, cx, cy, r, col, vein=None):
    pts = []
    # a simple 5-lobed leaf
    lobes = [(-90, 1.0), (-35, 0.85), (20, 0.7), (160, 0.7), (215, 0.85)]
    seq = []
    for ang, rr in [(-90, 1.0), (-62, 0.45), (-35, 0.9), (-5, 0.5), (25, 0.75), (60, 0.35), (90, 0.25),
                    (120, 0.35), (155, 0.75), (185, 0.5), (215, 0.9), (242, 0.45)]:
        a = math.radians(ang)
        seq.append((cx + r * rr * math.cos(a), cy + r * rr * math.sin(a)))
    c.poly(seq, col)
    c.line([(cx, cy + r * 0.25), (cx, cy + r * 0.85)], (110, 60, 20, 255), 1.6)
    if vein:
        c.line([(cx, cy + r * 0.2), (cx, cy - r * 0.7)], vein, 1.0)


# ---------------------------------------------------------------- footer
def ground(c, y, col, col2=None, bump=2.5, seed=1):
    rnd = random.Random(seed)
    pts = [(0, 64)]
    x = 0
    while x <= c.w:
        pts.append((x, y + bump * math.sin(x / 37.0 + seed) + bump * 0.6 * math.sin(x / 11.0)))
        x += 4
    pts.append((c.w, 64))
    c.poly(pts, col)
    if col2:
        c.poly([(px, py + 3) if 0 < px < c.w else (px, py) for px, py in pts], col2)


def pine(c, x, base, h, green, snow=None):
    c.rect(x - 1.4, base - h * 0.18, x + 1.4, base, (90, 60, 35, 255))
    for k in range(3):
        top = base - h + k * h * 0.26
        bw = h * (0.22 + k * 0.12)
        bot = top + h * 0.42
        c.poly([(x, top), (x - bw, bot), (x + bw, bot)], green)
        if snow:
            c.poly([(x, top), (x - bw * 0.45, top + h * 0.2), (x + bw * 0.45, top + h * 0.2)], snow)


def round_tree(c, x, base, h, trunk, leaf_cols, rnd):
    c.rect(x - 1.8, base - h * 0.45, x + 1.8, base, trunk)
    cy = base - h * 0.62
    for _ in range(9):
        c.circle(x + rnd.uniform(-h * 0.25, h * 0.25), cy + rnd.uniform(-h * 0.22, h * 0.18),
                 h * rnd.uniform(0.16, 0.24), rnd.choice(leaf_cols))


def scene_winter():
    c = Canvas(2048, 64)
    rnd = random.Random(7)
    for _ in range(140):  # falling snow in the sky
        c.circle(rnd.uniform(0, 2048), rnd.uniform(2, 44), rnd.uniform(0.5, 1.1), (235, 242, 255, 200))
    for x in range(30, 2048, 58):
        if rnd.random() < 0.8:
            h = rnd.uniform(26, 46)
            pine(c, x + rnd.uniform(-12, 12), 50, h, (34, 92, 62, 255), (240, 246, 255, 255))
    ground(c, 46, (236, 242, 252, 255), (210, 222, 240, 255), seed=3)
    # a snowman, a little left of centre, and one on the right
    for sx in (930, 1560):
        c.circle(sx, 44, 8.5, (250, 252, 255, 255)); c.circle(sx, 31, 6.4, (250, 252, 255, 255))
        c.circle(sx, 21, 4.8, (250, 252, 255, 255))
        c.rect(sx - 4, 12, sx + 4, 16.5, (30, 30, 36, 255)); c.rect(sx - 6, 16, sx + 6, 17.6, (30, 30, 36, 255))
        c.poly([(sx, 21), (sx + 7, 22.4), (sx, 23)], (245, 140, 40, 255))
        c.circle(sx - 1.8, 19.6, 0.8, (30, 30, 36, 255)); c.circle(sx + 1.8, 19.6, 0.8, (30, 30, 36, 255))
        c.rect(sx - 5.6, 25.4, sx + 5.6, 27.6, (200, 40, 40, 255)); c.rect(sx + 2, 25.4, sx + 4.4, 33, (200, 40, 40, 255))
        c.line([(sx - 6, 31), (sx - 15, 24)], (110, 75, 40, 255), 1.6); c.line([(sx + 6, 31), (sx + 15, 24)], (110, 75, 40, 255), 1.6)
    # a fox curled near the snowman
    fx = 1180
    c.ellipse(fx, 44, 10, 5, (225, 120, 50, 255)); c.circle(fx + 10, 40.5, 4, (225, 120, 50, 255))
    c.poly([(fx + 8.5, 38), (fx + 10, 33.5), (fx + 11.6, 37.8)], (225, 120, 50, 255))
    c.poly([(fx + 11.8, 38), (fx + 13.8, 34), (fx + 14.2, 39)], (225, 120, 50, 255))
    c.circle(fx + 13.6, 41.6, 1.3, (250, 250, 250, 255)); c.circle(fx + 11.2, 39.6, 0.7, (30, 30, 30, 255))
    c.ellipse(fx - 11, 45.5, 7, 3.4, (225, 120, 50, 255)); c.circle(fx - 17, 45.5, 2.6, (250, 250, 250, 255))
    c.save("winter_scene.tga")


def scene_spring():
    c = Canvas(2048, 64)
    rnd = random.Random(11)
    for x in range(40, 2048, 90):
        if rnd.random() < 0.75:
            round_tree(c, x + rnd.uniform(-20, 20), 50, rnd.uniform(32, 48), (110, 80, 55, 255),
                       [(250, 190, 215, 255), (255, 214, 232, 255), (240, 160, 195, 255), (255, 240, 246, 255)], rnd)
    ground(c, 46, (110, 180, 90, 255), (90, 160, 75, 255), seed=5)
    for _ in range(320):  # flowers in the grass
        x, y = rnd.uniform(0, 2048), rnd.uniform(48, 62)
        col = rnd.choice([(255, 230, 90, 255), (255, 255, 255, 255), (250, 150, 190, 255), (180, 150, 240, 255)])
        c.circle(x, y, rnd.uniform(0.8, 1.5), col)
    for tx in (520, 1290, 1720):  # tulips
        for k in range(3):
            x = tx + k * 8
            c.line([(x, 56), (x, 42)], (60, 130, 60, 255), 1.5)
            col = [(235, 70, 90, 255), (250, 200, 60, 255), (240, 120, 200, 255)][k]
            c.poly([(x - 3.2, 41), (x - 3.2, 36.5), (x - 1.4, 38.6), (x, 35.8), (x + 1.4, 38.6), (x + 3.2, 36.5), (x + 3.2, 41), (x, 43.5)], col)
    bx = 1010  # a bunny
    c.ellipse(bx, 44, 9, 6, (245, 245, 245, 255)); c.circle(bx + 8, 39, 4.6, (245, 245, 245, 255))
    c.ellipse(bx + 6.5, 30.8, 1.6, 5.2, (245, 245, 245, 255)); c.ellipse(bx + 9.8, 31.4, 1.6, 5, (245, 245, 245, 255))
    c.ellipse(bx + 6.5, 31.2, 0.7, 3.6, (245, 190, 200, 255)); c.ellipse(bx + 9.8, 31.8, 0.7, 3.4, (245, 190, 200, 255))
    c.circle(bx - 9, 43, 2.6, (255, 255, 255, 255)); c.circle(bx + 9.6, 38.4, 0.9, (40, 40, 40, 255))
    c.save("spring_scene.tga")


def scene_summer():
    c = Canvas(2048, 64)
    rnd = random.Random(13)
    c.circle(1500, 14, 7, (255, 214, 80, 255))  # the sun
    for k in range(12):
        a = k * math.pi / 6
        c.line([(1500 + 9 * math.cos(a), 14 + 9 * math.sin(a)), (1500 + 12 * math.cos(a), 14 + 12 * math.sin(a))], (255, 214, 80, 255), 1.2)
    c.rect(0, 32, 2048, 48, (60, 140, 200, 255))  # the sea
    for _ in range(90):
        x, y = rnd.uniform(0, 2048), rnd.uniform(34, 46)
        c.line([(x, y), (x + 3, y - 0.8), (x + 6, y)], (220, 240, 255, 230), 0.8)
    ground(c, 46, (238, 212, 150, 255), (222, 192, 128, 255), bump=1.2, seed=2)
    for px in (260, 760, 1180, 1880):  # palms
        base = 54
        trunk = [(px + 6 * math.sin(t / 10.0), base - t) for t in range(0, 44, 2)]
        c.line(trunk, (140, 100, 60, 255), 3.4)
        tx, ty = trunk[-1]
        for ang in (-160, -120, -60, -20, 200):
            a = math.radians(ang)
            pts = [(tx, ty)]
            for k in range(1, 8):
                pts.append((tx + k * 3.2 * math.cos(a), ty + k * 3.2 * math.sin(a) + k * k * 0.22))
            c.line(pts, (60, 150, 70, 255), 3.0)
        c.circle(tx, ty + 2, 2.2, (110, 75, 40, 255)); c.circle(tx + 3, ty + 2.6, 2.0, (110, 75, 40, 255))
    sx = 960  # sandcastle
    c.rect(sx - 12, 40, sx + 12, 56, (214, 180, 112, 255))
    for k in (-12, -3, 6):
        c.rect(sx + k, 35, sx + k + 6, 40, (214, 180, 112, 255))
    c.rect(sx - 2.5, 48, sx + 2.5, 56, (170, 136, 80, 255))
    c.line([(sx + 2, 35), (sx + 2, 26)], (90, 70, 50, 255), 1.0); c.poly([(sx + 2, 26), (sx + 9, 28), (sx + 2, 30)], (230, 60, 60, 255))
    ux = 1360  # beach umbrella
    c.line([(ux, 56), (ux, 28)], (120, 120, 120, 255), 1.4)
    for k in range(6):
        a0, a1 = math.pi + k * math.pi / 6, math.pi + (k + 1) * math.pi / 6
        col = (235, 70, 70, 255) if k % 2 == 0 else (250, 250, 250, 255)
        c.poly([(ux, 27), (ux + 16 * math.cos(a0), 32 + 7 * math.sin(a0)), (ux + 16 * math.cos(a1), 32 + 7 * math.sin(a1))], col)
    cx = 600  # crab
    c.ellipse(cx, 52, 6.4, 4, (225, 80, 60, 255))
    c.circle(cx - 2, 47.6, 1.1, (30, 30, 30, 255)); c.circle(cx + 2, 47.6, 1.1, (30, 30, 30, 255))
    for s in (-1, 1):
        c.line([(cx + s * 4.5, 50.5), (cx + s * 9.5, 46)], (225, 80, 60, 255), 1.5); c.circle(cx + s * 10.5, 45, 2.3, (225, 80, 60, 255))
        c.line([(cx + s * 4, 54.5), (cx + s * 8, 57.5)], (225, 80, 60, 255), 1.2)
    c.save("summer_scene.tga")


def scene_fall():
    c = Canvas(2048, 64)
    rnd = random.Random(17)
    leaf_cols = [(230, 120, 40, 255), (210, 70, 40, 255), (240, 180, 60, 255), (190, 95, 45, 255)]
    for x in range(36, 2048, 70):
        if rnd.random() < 0.8:
            round_tree(c, x + rnd.uniform(-15, 15), 50, rnd.uniform(32, 50), (95, 65, 40, 255), leaf_cols, rnd)
    ground(c, 46, (150, 105, 55, 255), (130, 90, 45, 255), seed=9)
    for _ in range(280):  # leaves on the ground
        c.circle(rnd.uniform(0, 2048), rnd.uniform(47, 62), rnd.uniform(0.8, 1.6), rnd.choice(leaf_cols))
    for _ in range(40):  # leaves falling
        x, y = rnd.uniform(0, 2048), rnd.uniform(6, 40)
        c.ellipse(x, y, 1.6, 0.9, rnd.choice(leaf_cols))
    for px in (480, 505, 1100, 1630, 1652):  # pumpkins
        r = rnd.uniform(6, 8)
        c.ellipse(px, 55 - r * 0.6, r * 1.25, r, (235, 125, 30, 255))
        c.ellipse(px, 55 - r * 0.6, r * 0.45, r, (215, 105, 20, 255))
        c.rect(px - 0.8, 55 - r * 1.75, px + 0.8, 55 - r * 1.35, (90, 110, 40, 255))
    for hx in (800, 1360):  # hay bales
        c.rect(hx - 13, 40, hx + 13, 56, (220, 185, 95, 255), radius=3)
        for k in range(-9, 12, 5):
            c.line([(hx + k, 41), (hx + k - 1.5, 55)], (190, 150, 70, 255), 0.9)
    c.save("fall_scene.tga")


# ---------------------------------------------------------------- flyers
def flyer_winter():  # a snowy owl
    c = Canvas(256, 64)
    x, y = 128, 32
    c.ellipse(x, y, 16, 10, (245, 246, 250, 255))
    c.poly([(x - 8, y - 2), (x - 46, y - 18), (x - 40, y - 4), (x - 30, y + 2)], (240, 242, 248, 255))
    c.poly([(x + 8, y - 2), (x + 46, y - 18), (x + 40, y - 4), (x + 30, y + 2)], (240, 242, 248, 255))
    for k in range(5):
        c.circle(x - 34 + k * 5, y - 9 + k * 1.6, 1.0, (140, 140, 150, 255))
        c.circle(x + 14 + k * 5, y - 2 - k * 1.6, 1.0, (140, 140, 150, 255))
    c.circle(x - 14, y - 4, 7, (245, 246, 250, 255))
    c.circle(x - 16.5, y - 5.5, 1.6, (250, 200, 40, 255)); c.circle(x - 11.5, y - 5.5, 1.6, (250, 200, 40, 255))
    c.poly([(x - 14, y - 3.5), (x - 15.2, y - 1), (x - 12.8, y - 1)], (60, 60, 60, 255))
    c.save("winter_flyer.tga")


def butterfly(c, x, y, s, col, col2):
    c.ellipse(x - s * 0.55, y - s * 0.35, s * 0.6, s * 0.5, col); c.ellipse(x + s * 0.55, y - s * 0.35, s * 0.6, s * 0.5, col)
    c.ellipse(x - s * 0.45, y + s * 0.35, s * 0.42, s * 0.36, col2); c.ellipse(x + s * 0.45, y + s * 0.35, s * 0.42, s * 0.36, col2)
    c.ellipse(x, y, s * 0.12, s * 0.55, (50, 40, 40, 255))
    c.line([(x, y - s * 0.5), (x - s * 0.3, y - s * 0.95)], (50, 40, 40, 255), 1.0)
    c.line([(x, y - s * 0.5), (x + s * 0.3, y - s * 0.95)], (50, 40, 40, 255), 1.0)


def flyer_spring():
    c = Canvas(256, 64)
    butterfly(c, 80, 34, 22, (250, 170, 60, 255), (240, 120, 50, 255))
    butterfly(c, 170, 24, 16, (140, 170, 250, 255), (110, 130, 235, 255))
    c.save("spring_flyer.tga")


def gull(c, x, y, s):
    c.line([(x - s, y - s * 0.3), (x - s * 0.45, y - s * 0.55), (x, y)], (250, 250, 250, 255), s * 0.2)
    c.line([(x, y), (x + s * 0.45, y - s * 0.55), (x + s, y - s * 0.3)], (250, 250, 250, 255), s * 0.2)
    c.line([(x - s, y - s * 0.3), (x - s * 1.15, y - s * 0.2)], (60, 60, 70, 255), s * 0.18)
    c.line([(x + s, y - s * 0.3), (x + s * 1.15, y - s * 0.2)], (60, 60, 70, 255), s * 0.18)


def flyer_summer():
    c = Canvas(256, 64)
    gull(c, 70, 36, 18); gull(c, 130, 24, 14); gull(c, 185, 40, 16)
    c.save("summer_flyer.tga")


def goose(c, x, y, s):
    col = (165, 150, 135, 255)
    c.ellipse(x, y, s * 0.55, s * 0.18, col)
    c.line([(x - s * 0.5, y), (x - s * 0.95, y - s * 0.15)], col, s * 0.12)
    c.circle(x - s * 0.98, y - s * 0.16, s * 0.1, (30, 30, 30, 255))
    c.poly([(x - s * 0.1, y), (x + s * 0.1, y - s * 0.85), (x + s * 0.3, y)], col)
    c.poly([(x - s * 0.05, y), (x + s * 0.25, y + s * 0.55), (x + s * 0.35, y)], (135, 120, 105, 255))
    c.circle(x - s * 0.9, y - s * 0.1, s * 0.07, (245, 245, 245, 255))


def flyer_fall():
    c = Canvas(256, 64)
    for k, (dx, dy) in enumerate([(0, 0), (26, -9), (26, 9), (52, -18), (52, 18)]):
        goose(c, 90 + dx, 32 + dy, 16)
    c.save("fall_flyer.tga")


# ---------------------------------------------------------------- places
def place_icons(season, draws):
    for n, fn in enumerate(draws, start=1):
        c = Canvas(64, 64)
        fn(c)
        c.text(32, 38, str(n), 18, (255, 255, 255, 255), (40, 30, 30, 255), 2.4)
        c.save(f"{season}{n}.tga")


def icon(season, fn):
    c = Canvas(32, 32)
    fn(c)
    c.save(f"{season}_icon.tga")


def winter_set():
    def flake(c):
        snowflake(c, 32, 30, 24, (150, 210, 255, 255), 5.5)
        snowflake(c, 32, 30, 24, (235, 248, 255, 255), 3.2)
    def mitten(c):
        c.ellipse(30, 30, 15, 19, (210, 50, 50, 255))
        c.ellipse(46, 28, 6, 9, (210, 50, 50, 255))
        c.rect(15, 46, 45, 56, (245, 245, 245, 255), radius=3)
        for k in range(18, 44, 6):
            c.circle(k, 22, 1.5, (250, 230, 230, 255))
    def cocoa(c):
        c.rect(14, 22, 46, 54, (150, 85, 50, 255), radius=5)
        c.ellipse(30, 22, 16, 5, (110, 60, 35, 255))
        c.ellipse(30, 21, 13, 3.5, (250, 250, 250, 255))
        c.ellipse(50, 37, 7, 9, (0, 0, 0, 0), (150, 85, 50, 255), 3.5)
        for k in (22, 30, 38):
            c.line([(k, 15), (k + 2, 10), (k, 5)], (230, 230, 230, 200), 1.6)
    place_icons("winter", [flake, mitten, cocoa])
    icon("winter", lambda c: (snowflake(c, 16, 16, 13, (150, 210, 255, 255), 3.2), snowflake(c, 16, 16, 13, (240, 250, 255, 255), 1.8)))
    garland("winter", (190, 205, 225, 255),
            lambda c, x, y, i: (snowflake(c, x, y + 15, 13, (150, 205, 255, 255), 3.8), snowflake(c, x, y + 15, 13, (245, 250, 255, 255), 2.2)))
    scene_winter(); flyer_winter()


def spring_set():
    def tulip(c):
        c.line([(32, 60), (32, 30)], (60, 140, 60, 255), 4)
        c.ellipse(24, 46, 7, 3, (80, 160, 70, 255))
        c.poly([(18, 30), (18, 12), (25, 20), (32, 8), (39, 20), (46, 12), (46, 30), (32, 40)], (235, 80, 120, 255))
    def daisy(c):
        flower(c, 32, 30, 26, (255, 255, 255, 255), (250, 200, 50, 255), n=10)
    def bfly(c):
        butterfly(c, 32, 30, 28, (120, 160, 250, 255), (90, 120, 230, 255))
    place_icons("spring", [tulip, daisy, bfly])
    icon("spring", lambda c: flower(c, 16, 16, 14, (250, 170, 205, 255), (255, 220, 80, 255)))
    garland("spring", (90, 150, 80, 255),
            lambda c, x, y, i: flower(c, x, y + 13, 12, [(250, 170, 205, 255), (255, 255, 255, 255)][i % 2] if i < 2 else [(255, 230, 120, 255), (200, 170, 250, 255)][i % 2], (255, 210, 70, 255)))
    scene_spring(); flyer_spring()


def summer_set():
    def sun(c):
        for k in range(12):
            a = k * math.pi / 6
            c.poly([(32 + 18 * math.cos(a - 0.18), 30 + 18 * math.sin(a - 0.18)), (32 + 29 * math.cos(a), 30 + 29 * math.sin(a)),
                    (32 + 18 * math.cos(a + 0.18), 30 + 18 * math.sin(a + 0.18))], (255, 180, 40, 255))
        c.circle(32, 30, 19, (255, 214, 70, 255))
    def icecream(c):
        c.poly([(18, 30), (46, 30), (32, 62)], (215, 165, 95, 255))
        for k in range(22, 46, 6):
            c.line([(k, 30), (k + 8, 46)], (185, 130, 70, 255), 1.4)
        c.circle(25, 24, 10, (250, 170, 200, 255)); c.circle(39, 24, 10, (250, 240, 200, 255)); c.circle(32, 14, 9, (140, 90, 60, 255))
    def shell(c):
        c.poly([(32, 58), (8, 26), (14, 14), (32, 8), (50, 14), (56, 26)], (250, 195, 165, 255))
        for k in range(-3, 4):
            c.line([(32, 56), (32 + k * 7, 12 + abs(k) * 2)], (220, 150, 120, 255), 1.6)
        c.rect(24, 54, 40, 60, (240, 175, 145, 255), radius=2)
    place_icons("summer", [sun, icecream, shell])
    icon("summer", lambda c: (c.circle(16, 16, 9, (255, 214, 70, 255)),
                              [c.line([(16 + 11 * math.cos(k * math.pi / 4), 16 + 11 * math.sin(k * math.pi / 4)),
                                       (16 + 15 * math.cos(k * math.pi / 4), 16 + 15 * math.sin(k * math.pi / 4))], (255, 190, 50, 255), 2) for k in range(8)]))
    cols = [(230, 70, 70, 255), (250, 200, 60, 255), (70, 150, 230, 255), (90, 190, 110, 255)]
    garland("summer", (230, 225, 210, 255),
            lambda c, x, y, i: c.poly([(x - 9, y - 1), (x + 9, y - 1), (x, y + 20)], cols[i]))
    scene_summer(); flyer_summer()


def fall_set():
    def leaf(c):
        maple_leaf(c, 32, 30, 28, (225, 85, 35, 255), (255, 170, 90, 255))
    def pumpkin(c):
        c.ellipse(32, 36, 26, 21, (235, 125, 30, 255))
        c.ellipse(32, 36, 10, 21, (215, 100, 20, 255))
        c.ellipse(20, 36, 7, 19, (225, 112, 25, 255)); c.ellipse(44, 36, 7, 19, (225, 112, 25, 255))
        c.rect(29, 8, 35, 18, (90, 110, 40, 255), radius=2)
    def acorn(c):
        c.ellipse(32, 38, 16, 20, (190, 130, 70, 255))
        c.ellipse(32, 20, 20, 10, (120, 80, 45, 255))
        for k in range(16, 50, 5):
            c.line([(k, 16), (k, 26)], (95, 60, 30, 255), 1.2)
        c.rect(30.5, 6, 33.5, 13, (95, 60, 30, 255))
    place_icons("fall", [leaf, pumpkin, acorn])
    icon("fall", lambda c: maple_leaf(c, 16, 15, 14, (230, 100, 35, 255)))
    lcols = [(230, 110, 40, 255), (210, 60, 40, 255), (240, 180, 60, 255), (200, 90, 40, 255)]
    garland("fall", (110, 80, 50, 255), lambda c, x, y, i: maple_leaf(c, x, y + 13, 12, lcols[i]))
    scene_fall(); flyer_fall()


if __name__ == "__main__":
    winter_set(); spring_set(); summer_set(); fall_set()
    print("seasonal art written to", OUT)
