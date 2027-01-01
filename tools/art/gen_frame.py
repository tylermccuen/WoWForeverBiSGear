#!/usr/bin/env python3
"""Draws the stone and gold window art into Textures/.

  stone.tga       256x256  dark rock that tiles in both directions
  trim.tga        64x64    gold bracket for a window corner (top left; flip it for the others)
  ring.tga        128x128  gold ring round the spec portrait
  iconborder.tga  64x64    white border round an icon (tinted with the item's quality colour)
  tab.tga, tab_on.tga  64x32  a tab hanging under the window (first and last 12 px are its ends)
  arrow.tga       16x16    the small arrow on buttons that open a menu

Run from the repo root:  python3 tools/art/gen_frame.py
"""
import numpy as np
from PIL import Image, ImageDraw

OUT = "Textures/"
SS = 8


def save(img, name):
    """Uncompressed 32-bit TGA, rows top to bottom, no footer: the same layout
    as the seasonal textures, which the game is known to read."""
    r, g, b, a = img.convert("RGBA").split()
    w, h = img.size
    header = bytes([0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, w & 255, w >> 8, h & 255, h >> 8, 32, 40])
    with open(OUT + name + ".tga", "wb") as f:
        f.write(header + Image.merge("RGBA", (b, g, r, a)).tobytes())   # stored blue, green, red, alpha


def noise(rng, size, power, lo=1):
    """Smooth noise that repeats seamlessly (built from whole waves)."""
    f = np.fft.fftfreq(size) * size
    r = np.hypot(*np.meshgrid(f, f))
    amp = np.where(r >= lo, 1 / np.maximum(r, 1) ** power, 0)
    n = np.fft.ifft2(np.fft.fft2(rng.standard_normal((size, size))) * amp).real
    return (n - n.mean()) / n.std()


def stone():
    rng = np.random.default_rng(11)
    h = noise(rng, 256, 1.35, 3)
    light = (np.roll(h, 1, 0) - h) + (np.roll(h, 1, 1) - h)      # lit from the top left
    v = 33 + 5.5 * noise(rng, 256, 1.9, 2) + 4.5 * light / light.std() + 1.5 * rng.standard_normal((256, 256))
    rgb = np.stack([v * 1.06, v, v * 0.92, np.full_like(v, 255)], -1)
    save(Image.fromarray(np.clip(rgb, 0, 255).astype("uint8"), "RGBA"), "stone")


def gold(w, h):
    """Diagonal gold sheen."""
    x, y = np.meshgrid(np.linspace(0, 1, w), np.linspace(0, 1, h))
    t = np.clip((x + y) / 2, 0, 1)
    stops = [(0, (250, 226, 158)), (0.4, (196, 150, 66)), (1, (104, 72, 26))]
    ch = [np.interp(t, [s[0] for s in stops], [s[1][i] for s in stops]) for i in range(3)]
    return Image.fromarray(np.stack(ch + [np.full_like(t, 255)], -1).astype("uint8"), "RGBA")


def cut(mask_dark, mask_gold, w, h, fill):
    img = Image.new("RGBA", mask_dark.size, (18, 12, 4, 0))
    img.paste((18, 12, 4, 255), (0, 0), mask_dark)
    img.paste(fill, (0, 0), mask_gold)
    return img.resize((w, h), Image.LANCZOS)


def trim():
    n = 64 * SS

    def bracket(grow):
        m = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(m)
        s, g = SS, grow * SS
        pts = [(3, 3), (58, 3), (54, 11), (22, 11), (11, 22), (11, 54), (3, 58)]
        d.polygon([(x * s, y * s) for x, y in pts], fill=255)
        if g:
            d.line([(x * s, y * s) for x, y in pts + pts[:2]], fill=255, width=int(2 * g), joint="curve")
        return m
    img = cut(bracket(1.5), bracket(0), 64, 64, gold(n, n))
    save(img, "trim")


def ring():
    n = 128 * SS

    def band(a, b):
        m = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(m)
        c = n / 2
        d.ellipse([c - b * SS, c - b * SS, c + b * SS, c + b * SS], fill=255)
        d.ellipse([c - a * SS, c - a * SS, c + a * SS, c + a * SS], fill=0)
        return m
    save(cut(band(49, 63), band(51.5, 60.5), 128, 128, gold(n, n)), "ring")


def iconborder():
    n = 64 * SS
    img = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    d = ImageDraw.Draw(img)
    s = SS
    d.rounded_rectangle([0, 0, n - 1, n - 1], 7 * s, fill=(0, 0, 0, 255))
    d.rounded_rectangle([1.5 * s, 1.5 * s, n - 1.5 * s, n - 1.5 * s], 6 * s, fill=(255, 255, 255, 255))
    d.rounded_rectangle([5 * s, 5 * s, n - 5 * s, n - 5 * s], 3 * s, fill=(0, 0, 0, 0))
    save(img.resize((64, 64), Image.LANCZOS), "iconborder")


def tab(name, top, bottom, edge):
    w, h = 64 * SS, 32 * SS
    shape = Image.new("L", (w, h), 0)
    ImageDraw.Draw(shape).rounded_rectangle([0, -20 * SS, w - 1, h - 1], 7 * SS, fill=255)
    inner = Image.new("L", (w, h), 0)
    ImageDraw.Draw(inner).rounded_rectangle([1 * SS, -20 * SS, w - 1 - 1 * SS, h - 1 - 1 * SS], 6 * SS, fill=255)
    fill = Image.new("L", (w, h), 0)
    ImageDraw.Draw(fill).rounded_rectangle([2 * SS, -20 * SS, w - 1 - 2 * SS, h - 1 - 2 * SS], 5 * SS, fill=255)
    ramp = np.linspace(0, 1, h)[:, None, None]
    face = np.asarray(top) * (1 - ramp) + np.asarray(bottom) * ramp
    face = np.broadcast_to(face, (h, w, 3)).astype("uint8")
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    img.paste((0, 0, 0, 255), (0, 0), shape)
    img.paste(edge + (255,), (0, 0), inner)
    img.paste(Image.fromarray(face, "RGB").convert("RGBA"), (0, 0), fill)
    save(img.resize((64, 32), Image.LANCZOS), name)


def arrow():
    n = 16 * SS
    img = Image.new("RGBA", (n, n), (255, 209, 0, 0))
    ImageDraw.Draw(img).polygon([(2 * SS, 5 * SS), (14 * SS, 5 * SS), (8 * SS, 11.5 * SS)], fill=(255, 209, 0, 255))
    save(img.resize((16, 16), Image.LANCZOS), "arrow")


stone(); trim(); ring(); iconborder(); arrow()
tab("tab", (26, 22, 18), (54, 47, 39), (122, 108, 84))
tab("tab_on", (92, 80, 64), (58, 50, 40), (176, 146, 84))
