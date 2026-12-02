#!/usr/bin/env python3
"""Procedural painter for Peyvistan phase backgrounds and postcards.

Every image is original: layered atmospheric landscapes + hand-built
silhouettes (citadels, terraces, waterfalls, dancers, fires...).

  python3 tools/art/paint.py            # all phases + splash
  python3 tools/art/paint.py 01 07      # only phases whose id contains these
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "images" / "phases"
W, H = 1080, 1920
SS = 1  # supersampling handled by blur


# ----------------------------------------------------------------- helpers
def hexrgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float32)


def mix(a, b, t):
    return a * (1 - t) + b * t


def vgrad(stops, h=H, w=W):
    """Vertical gradient from list of (pos, rgb)."""
    ys = np.linspace(0, 1, h)
    img = np.zeros((h, w, 3), np.float32)
    for i in range(len(stops) - 1):
        p0, c0 = stops[i]
        p1, c1 = stops[i + 1]
        m = (ys >= p0) & (ys <= p1)
        t = ((ys[m] - p0) / max(1e-6, p1 - p0))[:, None]
        img[m] = (c0[None, :] * (1 - t) + c1[None, :] * t)[:, None, :]
    return img


def ridge(rng, n=W, base=0.6, amp=0.15, rough=0.55, octaves=8, peaks=None):
    """1D fractal ridge line in [0..1] (fraction of height)."""
    pts = np.zeros(n)
    freq = 1.5
    a = 1.0
    for _ in range(octaves):
        phase = rng.random() * 100
        xs = np.linspace(0, freq, n) + phase
        # smooth value noise
        k = np.floor(xs).astype(int)
        f = xs - k
        vals = {}
        def v(i):
            if i not in vals:
                vals[i] = rng.random() * 2 - 1
            return vals[i]
        lo = np.array([v(i) for i in k])
        hi = np.array([v(i + 1) for i in k])
        s = f * f * (3 - 2 * f)
        pts += (lo * (1 - s) + hi * s) * a
        freq *= 2.1
        a *= rough
    pts = pts / np.abs(pts).max()
    y = base - pts * amp
    if peaks:
        xs = np.linspace(0, 1, n)
        for cx, height, width in peaks:
            y -= height * np.exp(-((xs - cx) / width) ** 2)
    return y


def fill_below(img, line, color, alpha=1.0, soft=2.0, shade=None):
    """Fill region below a ridge line with color (optionally vertical shading)."""
    h, w, _ = img.shape
    ys = np.arange(h)[:, None] / h
    mask = (ys >= line[None, :]).astype(np.float32)
    if soft:
        m = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(soft))
        mask = np.asarray(m).astype(np.float32) / 255
    col = np.broadcast_to(color, img.shape).copy()
    if shade is not None:
        depth = np.clip((ys - line[None, :]) / 0.35, 0, 1)[..., None]
        col = mix(col, shade, depth)
    a = (mask * alpha)[..., None]
    img[:] = mix(img, col, a)


def glow(img, cx, cy, r, color, strength=1.0):
    h, w, _ = img.shape
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / r
    a = np.clip(np.exp(-d * d * 2.2) * strength, 0, 1)[..., None]
    img[:] = img + (color - img) * a * 0.9 + color * a * 0.15


def disc(img, cx, cy, r, color):
    h, w, _ = img.shape
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    a = np.clip(r + 1.5 - d, 0, 1)[..., None]
    img[:] = mix(img, color, a)


def stars(img, rng, n=400, top=0.55):
    h, w, _ = img.shape
    for _ in range(n):
        x, y = rng.randrange(w), int(rng.random() ** 1.6 * h * top)
        b = rng.random() ** 3
        r = 1 if b < 0.85 else 2
        img[max(0, y - r + 1):y + r, max(0, x - r + 1):x + r] = mix(img[max(0, y - r + 1):y + r, max(0, x - r + 1):x + r], np.array([255, 250, 235], np.float32), 0.4 + 0.6 * b)


def clouds(img, rng, y0, y1, color, alpha=0.35, n=7):
    h, w, _ = img.shape
    layer = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(layer)
    for _ in range(n):
        cx = rng.randrange(-100, w + 100)
        cy = int(rng.uniform(y0, y1) * h)
        cw = rng.randrange(260, 620)
        for k in range(9):
            ex = cx + rng.randrange(-cw // 2, cw // 2)
            ey = cy + rng.randrange(-30, 25)
            rx = rng.randrange(60, 170)
            d.ellipse([ex - rx, ey - rx * 0.45, ex + rx, ey + rx * 0.45], fill=255)
    layer = layer.filter(ImageFilter.GaussianBlur(28))
    a = (np.asarray(layer).astype(np.float32) / 255 * alpha)[..., None]
    img[:] = mix(img, color, a)


def poly_layer(img, polys, color, blur=1.2, alpha=1.0):
    """Draw polygons/ellipses as a mask and composite color."""
    h, w, _ = img.shape
    layer = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(layer)
    for kind, data in polys:
        if kind == "poly":
            d.polygon(data, fill=255)
        elif kind == "rect":
            d.rectangle(data, fill=255)
        elif kind == "ellipse":
            d.ellipse(data, fill=255)
        elif kind == "line":
            pts, width = data
            d.line(pts, fill=255, width=width, joint="curve")
    if blur:
        layer = layer.filter(ImageFilter.GaussianBlur(blur))
    a = (np.asarray(layer).astype(np.float32) / 255 * alpha)[..., None]
    img[:] = mix(img, color, a)


def water(img, y, top_color, bottom_color, rng, reflect=True):
    h, w, _ = img.shape
    yi = int(y * h)
    if reflect:
        src = img[max(0, 2 * yi - h):yi][::-1].copy()
        if src.shape[0] < h - yi:
            pad = np.repeat(src[-1:], h - yi - src.shape[0], axis=0)
            src = np.concatenate([src, pad])
        refl = src[: h - yi]
    else:
        refl = np.zeros((h - yi, w, 3), np.float32) + top_color
    grad = vgrad([(0, top_color), (1, bottom_color)], h=h - yi, w=w)
    out = mix(refl, grad, 0.55)
    # ripples
    for _ in range(int((h - yi) / 5)):
        ry = rng.randrange(0, h - yi)
        rx = rng.randrange(0, w)
        ln = rng.randrange(20, 160)
        out[ry:ry + 2, rx:rx + ln] = mix(out[ry:ry + 2, rx:rx + ln], np.array([255, 255, 255], np.float32), 0.10 + 0.15 * (1 - ry / (h - yi)))
    img[yi:] = out


def grain(img, rng, amt=5):
    n = np.random.default_rng(rng.randrange(1 << 30)).normal(0, amt, img.shape[:2])[..., None]
    img += n


def vignette(img, strength=0.35):
    h, w, _ = img.shape
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)
    img *= (1 - strength * np.clip(d - 0.55, 0, 1) ** 1.5)[..., None]


# ----------------------------------------------------------------- silhouettes
def houses(rng, x0, x1, ybase, size, rows=1, slope=0.0, spread=1.0, flat=True):
    """Stacked flat-roof houses (Kurdish mountain villages)."""
    polys = []
    windows = []
    for r in range(rows):
        x = x0
        while x < x1:
            hw = size * rng.uniform(0.8, 1.6)
            hh = size * rng.uniform(0.6, 1.1)
            yb = ybase - r * size * 0.85 * spread + (x - x0) * slope
            polys.append(("rect", [x, yb - hh, x + hw, yb]))
            if rng.random() < 0.5:
                wx = x + hw * rng.uniform(0.2, 0.6)
                wy = yb - hh * rng.uniform(0.4, 0.7)
                windows.append(("rect", [wx, wy, wx + size * 0.14, wy + size * 0.2]))
            x += hw + size * rng.uniform(0.0, 0.25)
    return polys, windows


def tower(x, ybase, w, h, crenel=True):
    out = [("rect", [x, ybase - h, x + w, ybase])]
    if crenel:
        cw = w / 5
        for i in range(0, 5, 2):
            out.append(("rect", [x + i * cw, ybase - h - cw * 0.9, x + (i + 1) * cw, ybase - h]))
    return out


def minaret(x, ybase, w, h):
    return [
        ("rect", [x, ybase - h, x + w, ybase]),
        ("rect", [x - w * 0.3, ybase - h * 0.78, x + w * 1.3, ybase - h * 0.74]),
        ("poly", [(x - w * 0.05, ybase - h), (x + w * 0.5, ybase - h - w * 1.6), (x + w * 1.05, ybase - h)]),
    ]


def dome(x, ybase, r):
    return [("ellipse", [x - r, ybase - r, x + r, ybase + r]), ("rect", [x - r, ybase, x + r, ybase + r * 0.6])]


def tree_round(x, ybase, r):
    return [("ellipse", [x - r, ybase - 2.1 * r, x + r, ybase - 0.2 * r]), ("rect", [x - r * 0.12, ybase - r * 0.5, x + r * 0.12, ybase])]


def poplar(x, ybase, h):
    w = h * 0.16
    return [("ellipse", [x - w, ybase - h, x + w, ybase - h * 0.05]), ("rect", [x - w * 0.12, ybase - h * 0.2, x + w * 0.12, ybase])]


def person(x, ybase, h, arms=None, dress=True):
    head = h * 0.13
    body_top = ybase - h + head * 2
    out = [("ellipse", [x - head, ybase - h, x + head, ybase - h + head * 2])]
    if dress:
        out.append(("poly", [(x - h * 0.08, body_top), (x + h * 0.08, body_top), (x + h * 0.2, ybase - h * 0.3), (x - h * 0.2, ybase - h * 0.3)]))
    else:
        out.append(("rect", [x - h * 0.09, body_top, x + h * 0.09, ybase - h * 0.45]))
    out.append(("line", ([(x - h * 0.06, ybase - h * 0.35), (x - h * 0.1, ybase)], int(h * 0.07))))
    out.append(("line", ([(x + h * 0.06, ybase - h * 0.35), (x + h * 0.1, ybase)], int(h * 0.07))))
    if arms:
        for ax, ay in arms:
            out.append(("line", ([(x, body_top + h * 0.05), (ax, ay)], int(h * 0.06))))
    return out


def fire(img, x, ybase, h, rng):
    polys_o, polys_i = [], []
    for k in range(6):
        dx = rng.uniform(-0.3, 0.3) * h * 0.5
        hh = h * rng.uniform(0.6, 1.0)
        polys_o.append(("poly", [(x - h * 0.22 + dx, ybase), (x + dx * 0.5, ybase - hh), (x + h * 0.22 + dx, ybase)]))
        polys_i.append(("poly", [(x - h * 0.1 + dx, ybase), (x + dx * 0.4, ybase - hh * 0.6), (x + h * 0.1 + dx, ybase)]))
    glow(img, x, ybase - h * 0.4, h * 2.2, np.array([255, 150, 50], np.float32), 0.55)
    poly_layer(img, polys_o, np.array([255, 110, 30], np.float32), blur=3)
    poly_layer(img, polys_i, np.array([255, 220, 120], np.float32), blur=2)


# ----------------------------------------------------------------- palettes
TIMES = {
    "golden": [(0, "#2b3a67"), (0.35, "#e7a65b"), (0.55, "#f6d08a"), (1, "#f3c98b")],
    "dawn": [(0, "#33406e"), (0.3, "#b77ba0"), (0.5, "#f2b28c"), (1, "#f7d9b0")],
    "day": [(0, "#2f78c4"), (0.4, "#7fb8e6"), (0.6, "#cfe6f3"), (1, "#e9f2ea")],
    "dusk": [(0, "#141a3a"), (0.3, "#4b2f6b"), (0.5, "#c0546a"), (0.62, "#f19a5a"), (1, "#f0b070")],
    "night": [(0, "#060a1c"), (0.4, "#15214a"), (0.62, "#2c3d73"), (1, "#36477a")],
    "misty": [(0, "#5d7c8c"), (0.45, "#a7c0c4"), (0.6, "#dfe6dc"), (1, "#e8ecdf")],
}


def sky(time):
    return vgrad([(p, hexrgb(c)) for p, c in TIMES[time]])


def atmos(base, skycol, depth):
    return mix(hexrgb(base), skycol, depth)


# ----------------------------------------------------------------- scenes
def scene(pid: str, accent: str, seed: int):
    rng = random.Random(seed)
    nrng = np.random.default_rng(seed)
    acc = hexrgb(accent)
    key = pid.split("_", 2)[2]

    def base(time, sun=None, moon=None, star=False, cloud=True):
        img = sky(time)
        if star:
            stars(img, rng)
        if sun:
            sx, sy, sr, sc = sun
            glow(img, sx * W, sy * H, sr * 6, hexrgb(sc), 0.8)
            disc(img, sx * W, sy * H, sr, hexrgb("#fff3d0"))
        if moon:
            mx, my, mr = moon
            glow(img, mx * W, my * H, mr * 5, hexrgb("#9fb3e8"), 0.5)
            disc(img, mx * W, my * H, mr, hexrgb("#f4efd8"))
            disc(img, mx * W + mr * 0.45, my * H - mr * 0.2, mr * 0.9, img[int(my * H), int(min(W - 1, mx * W + mr * 2.2))])
        if cloud:
            clouds(img, rng, 0.12, 0.45, hexrgb("#fff2e0") if time != "night" else hexrgb("#4a5a8a"), 0.35)
        return img

    def mountains(img, layers, top=0.42, spread=0.08, amp=0.09, far="#6d7fa6", near="#24323f", peaks=None, snow=False):
        skyc = img[int(H * 0.55), W // 2].copy()
        for i in range(layers):
            t = i / max(1, layers - 1)
            line = ridge(rng, base=top + spread * i, amp=amp * (1 - 0.3 * t), peaks=peaks if i == 0 else None)
            col = mix(atmos(far, skyc, 0.35 * (1 - t)), hexrgb(near), t)
            fill_below(img, line, col, shade=col * 0.75)
            if snow and i == 0:
                sl = line + 0.012
                fill_below(img, line, hexrgb("#f4f6fb"), alpha=0.9)
                fill_below(img, sl + 0.02 + ridge(rng, base=0, amp=0.01), col, shade=col * 0.8)
        return img

    # default composition values
    img = None
    if key == "erbil_citadel":
        img = base("golden", sun=(0.72, 0.36, 46, "#ffd27a"))
        mountains(img, 2, top=0.5, spread=0.03, amp=0.03, far="#c08a5a", near="#a0683c")
        # citadel mound
        mound = 0.62 - 0.12 * np.exp(-((np.linspace(0, 1, W) - 0.5) / 0.32) ** 6)
        fill_below(img, mound, hexrgb("#b9773f"), shade=hexrgb("#7a4a26"))
        hp, win = houses(rng, 80, 1000, 0.5 * H + 4, 54, rows=1)
        walls = [("rect", [70, 0.47 * H, 1010, 0.505 * H])]
        for x in range(90, 1000, 120):
            walls += tower(x, 0.505 * H, 46, 0.075 * H, crenel=False)
        walls += [("rect", [470, 0.40 * H, 610, 0.505 * H]), ("poly", [(470, 0.40 * H), (540, 0.37 * H), (610, 0.40 * H)])]
        poly_layer(img, walls, hexrgb("#c98f55"))
        poly_layer(img, [("rect", [515, 0.45 * H, 565, 0.505 * H])], hexrgb("#5a3519"))
        poly_layer(img, hp, hexrgb("#d9a066"), alpha=0.6)
        city, cw = houses(rng, -20, 1100, 0.76 * H, 70, rows=3, spread=0.9)
        poly_layer(img, city, hexrgb("#6b3f22"))
        poly_layer(img, cw, hexrgb("#ffcc70"), blur=0)
    elif key == "amed_fortress":
        img = base("dusk", sun=(0.3, 0.52, 40, "#ffb36b"))
        mountains(img, 2, top=0.52, spread=0.03, amp=0.03, far="#7a5a7a", near="#4a3a4a")
        # basalt wall
        w = [("rect", [-10, 0.5 * H, 1090, 0.64 * H])]
        for x in range(-20, 1100, 170):
            w += tower(x, 0.64 * H, 90, 0.2 * H, crenel=True)
        poly_layer(img, w, hexrgb("#262224"))
        poly_layer(img, [("ellipse", [x + 30, 0.52 * H, x + 60, 0.56 * H]) for x in range(-20, 1100, 170)], hexrgb("#ffb36b"), alpha=0.7)
        # Hevsel gardens + Tigris
        water(img, 0.78, hexrgb("#e07a5a"), hexrgb("#2a2440"), rng)
        g = []
        for x in range(-40, 1120, 46):
            g += tree_round(x + rng.randrange(-10, 10), 0.78 * H + rng.randrange(-6, 6), rng.randrange(26, 40))
        poly_layer(img, g, hexrgb("#1d3a2a"))
    elif key == "hawraman":
        img = base("misty", cloud=True)
        mountains(img, 4, top=0.30, spread=0.07, amp=0.1, far="#8fa7a4", near="#3f5f4f")
        for r in range(9):
            y = 0.5 + r * 0.045
            hp, win = houses(rng, 120 + r * 40 - 60 * (r % 2), 980 - r * 30, y * H, 46 + r * 3, rows=1)
            poly_layer(img, hp, mix(hexrgb("#b69a7a"), hexrgb("#6b5040"), r / 9))
            poly_layer(img, win, hexrgb("#3b2a20"), blur=0)
        clouds(img, rng, 0.35, 0.55, hexrgb("#ffffff"), 0.4, n=5)
    elif key == "amedi":
        img = base("day", sun=(0.2, 0.2, 40, "#fff2c0"))
        mountains(img, 3, top=0.36, spread=0.08, amp=0.08, far="#8aa6c2", near="#486c4a")
        plateau = 0.52 - 0.06 * np.exp(-((np.linspace(0, 1, W) - 0.5) / 0.28) ** 8)
        fill_below(img, plateau, hexrgb("#a58a62"), shade=hexrgb("#5e4a33"))
        hp, win = houses(rng, 260, 820, 0.465 * H, 40, rows=2)
        poly_layer(img, hp, hexrgb("#efe3cc"))
        poly_layer(img, win, hexrgb("#6b4a2a"), blur=0)
        poly_layer(img, minaret(600, 0.44 * H, 26, 0.13 * H), hexrgb("#e6d3b0"))
        mountains(img, 1, top=0.82, spread=0, amp=0.04, far="#2f5a36", near="#2f5a36")
    elif key == "mardin":
        img = base("golden", sun=(0.8, 0.3, 44, "#ffdc8a"))
        mountains(img, 2, top=0.46, spread=0.04, amp=0.05, far="#c29468", near="#a17048")
        for r in range(8):
            hp, win = houses(rng, 40 + r * 20, 1040 - r * 20, (0.5 + r * 0.055) * H, 64, rows=1)
            poly_layer(img, hp, mix(hexrgb("#e8c48e"), hexrgb("#b5875a"), r / 8))
            poly_layer(img, win, hexrgb("#6a3f1e"), blur=0)
        poly_layer(img, minaret(300, 0.53 * H, 30, 0.16 * H) + dome(520, 0.53 * H, 70), hexrgb("#e9cf9c"))
        water(img, 0.93, hexrgb("#d7a26a"), hexrgb("#9c6a3a"), rng, reflect=False)
    elif key == "qamishlo":
        img = base("golden", sun=(0.5, 0.48, 50, "#ffd27a"))
        mountains(img, 1, top=0.58, spread=0, amp=0.01, far="#c79b62", near="#c79b62")
        # wheat fields bands
        for i, c in enumerate(["#d9a84e", "#e7bd62", "#caa04a", "#b98d3c"]):
            fill_below(img, ridge(rng, base=0.62 + i * 0.08, amp=0.01), hexrgb(c), shade=hexrgb(c) * 0.85)
        g = []
        for x in range(30, 1080, 140):
            g += poplar(x, 0.6 * H + rng.randrange(-4, 4), rng.randrange(120, 190))
        poly_layer(img, g, hexrgb("#4a4a2a"))
        hp, win = houses(rng, 300, 800, 0.6 * H, 40, rows=1)
        poly_layer(img, hp, hexrgb("#8a6a4a"))
    elif key == "zagros":
        img = base("dawn", sun=(0.62, 0.3, 36, "#ffe2b0"))
        mountains(img, 5, top=0.25, spread=0.08, amp=0.14, far="#9b8fb8", near="#2c3e3a",
                  peaks=[(0.35, 0.08, 0.08), (0.7, 0.06, 0.1)], snow=True)
        clouds(img, rng, 0.45, 0.6, hexrgb("#ffffff"), 0.35, n=4)
    elif key == "lake_van":
        img = base("day", sun=(0.78, 0.18, 38, "#fff5d0"))
        mountains(img, 2, top=0.4, spread=0.04, amp=0.06, far="#8fb0cf", near="#6b8aa8", peaks=[(0.2, 0.08, 0.06)], snow=True)
        water(img, 0.5, hexrgb("#4aa3d9"), hexrgb("#0f4f86"), rng)
        isl = 0.5 - 0.05 * np.exp(-((np.linspace(0, 1, W) - 0.55) / 0.12) ** 4)
        fill_below(img, isl, hexrgb("#7a6a5a"), shade=hexrgb("#4a3a2a"))
        fill_below(img, np.full(W, 0.505), mix(img[int(0.52 * H), W // 2], hexrgb("#0f4f86"), 0.3))
        church = [("rect", [560, 0.40 * H, 660, 0.455 * H]), ("rect", [592, 0.375 * H, 628, 0.40 * H]),
                  ("poly", [(586, 0.375 * H), (610, 0.345 * H), (634, 0.375 * H)])]
        poly_layer(img, church, hexrgb("#c79a6e"))
    elif key == "ararat":
        img = base("dawn", sun=(0.18, 0.34, 34, "#ffe0b8"))
        xs = np.linspace(0, 1, W)
        big = 0.62 - 0.36 * np.exp(-((xs - 0.58) / 0.2) ** 2) - 0.2 * np.exp(-((xs - 0.25) / 0.1) ** 2)
        big = big - 0.01 * ridge(rng, base=0, amp=1)
        fill_below(img, big, hexrgb("#8a7fa8"), shade=hexrgb("#4a4466"))
        fill_below(img, big, hexrgb("#f6f2f4"), alpha=0.95)
        cut = big + 0.10 + 0.03 * ridge(rng, base=0, amp=1, rough=0.7)
        fill_below(img, cut, hexrgb("#7d6f93"), shade=hexrgb("#3d3550"))
        mountains(img, 2, top=0.66, spread=0.08, amp=0.02, far="#7a6a6a", near="#3b3030")
    elif key == "zarivar":
        img = base("misty")
        mountains(img, 3, top=0.36, spread=0.06, amp=0.08, far="#8aa7a0", near="#2f5a4a")
        water(img, 0.55, hexrgb("#8fb7b0"), hexrgb("#2e5a55"), rng)
        reeds = []
        for x in range(0, 1080, 9):
            hgt = rng.randrange(120, 300)
            reeds.append(("line", ([(x, H), (x + rng.randrange(-30, 30), H - hgt)], 4)))
        poly_layer(img, reeds, hexrgb("#29402f"), blur=0.8)
    elif key == "gali_ali_beg":
        img = base("day", cloud=False)
        xs = np.linspace(0, 1, W)
        cliffL = 0.15 + 0.5 * (xs > 0.62) + 0.0 * xs
        poly_layer(img, [("poly", [(0, 0.12 * H), (380, 0.2 * H), (420, H), (0, H)]), ("poly", [(1080, 0.1 * H), (700, 0.22 * H), (660, H), (1080, H)])], hexrgb("#4f6a4a"))
        poly_layer(img, [("poly", [(380, 0.2 * H), (700, 0.22 * H), (720, 0.3 * H), (360, 0.3 * H)])], hexrgb("#6a8a5a"))
        # waterfall streams
        fall = []
        for k in range(26):
            x = rng.randrange(400, 690)
            fall.append(("line", ([(x, 0.27 * H), (x + rng.randrange(-6, 6), 0.72 * H)], rng.randrange(6, 16))))
        poly_layer(img, fall, hexrgb("#f4fbff"), blur=2, alpha=0.9)
        clouds(img, rng, 0.66, 0.76, hexrgb("#ffffff"), 0.75, n=5)
        water(img, 0.74, hexrgb("#7fc6d8"), hexrgb("#2a6a7a"), rng, reflect=False)
        g = []
        for x in list(range(0, 360, 60)) + list(range(730, 1080, 60)):
            g += tree_round(x, 0.74 * H, rng.randrange(40, 70))
        poly_layer(img, g, hexrgb("#24402a"))
    elif key == "afrin":
        img = base("golden", sun=(0.25, 0.32, 42, "#ffe6a0"))
        mountains(img, 3, top=0.42, spread=0.06, amp=0.05, far="#a7a37a", near="#6b7a4a")
        for r in range(6):
            y = 0.62 + r * 0.065
            g = []
            for x in range(-60 + (r % 2) * 70, 1140, 140):
                g += tree_round(x, y * H, 34 + r * 7)
            poly_layer(img, g, mix(hexrgb("#7d8f5a"), hexrgb("#3a4a2a"), r / 6))
    elif key == "sulaymaniyah":
        img = base("dusk", sun=(0.5, 0.5, 30, "#ffb07a"))
        mountains(img, 2, top=0.36, spread=0.05, amp=0.06, far="#6a5a8a", near="#3a3456", peaks=[(0.5, 0.06, 0.18)])
        city, cw = houses(rng, -20, 1100, 0.72 * H, 66, rows=5, spread=0.75)
        poly_layer(img, city, hexrgb("#221c30"))
        poly_layer(img, cw, hexrgb("#ffd27a"), blur=0)
    elif key == "hasankeyf":
        img = base("golden", sun=(0.7, 0.3, 40, "#ffd890"))
        poly_layer(img, [("poly", [(0, 0.3 * H), (300, 0.34 * H), (360, 0.55 * H), (0, 0.6 * H)])], hexrgb("#b07a4a"))
        poly_layer(img, [("poly", [(1080, 0.32 * H), (820, 0.38 * H), (760, 0.58 * H), (1080, 0.6 * H)])], hexrgb("#9a6a3e"))
        water(img, 0.58, hexrgb("#c99a62"), hexrgb("#3a5a5a"), rng)
        pillars = [("rect", [x, 0.47 * H, x + 50, 0.6 * H]) for x in (330, 520, 710)]
        poly_layer(img, pillars, hexrgb("#7a5232"))
        poly_layer(img, minaret(190, 0.34 * H, 34, 0.16 * H), hexrgb("#d9aa6e"))
    elif key == "sanandaj":
        img = base("day", sun=(0.8, 0.2, 36, "#fff4cc"))
        mountains(img, 3, top=0.34, spread=0.07, amp=0.08, far="#9ab0c8", near="#5a6a4a", peaks=[(0.3, 0.05, 0.12)])
        city, cw = houses(rng, -20, 1100, 0.74 * H, 58, rows=4, spread=0.8)
        poly_layer(img, city, hexrgb("#c6a682"))
        poly_layer(img, cw, hexrgb("#5a3a20"), blur=0)
        poly_layer(img, dome(540, 0.56 * H, 60) + minaret(640, 0.6 * H, 24, 0.12 * H), hexrgb("#3a8aa8"))
    elif key == "mahabad":
        img = base("dawn", sun=(0.4, 0.36, 36, "#ffe4c0"))
        mountains(img, 3, top=0.4, spread=0.06, amp=0.06, far="#a08aa8", near="#4a5a3a")
        water(img, 0.62, hexrgb("#c9a8b0"), hexrgb("#3a4a5a"), rng)
        city, cw = houses(rng, 60, 1020, 0.62 * H, 46, rows=2, spread=0.8)
        poly_layer(img, city, hexrgb("#6a5a4a"))
    elif key == "akre":
        img = base("night", moon=(0.75, 0.16, 38), star=True, cloud=False)
        mountains(img, 2, top=0.34, spread=0.1, amp=0.1, far="#3a4a6a", near="#1c2236")
        for r in range(9):
            hp, win = houses(rng, 100 + r * 30, 980 - r * 30, (0.48 + r * 0.05) * H, 50, rows=1)
            poly_layer(img, hp, mix(hexrgb("#4a4a6a"), hexrgb("#2a2a3a"), r / 9))
            poly_layer(img, win, hexrgb("#ffcf70"), blur=0)
        for (x, y) in [(220, 0.42), (520, 0.38), (840, 0.44), (400, 0.6), (700, 0.66)]:
            fire(img, x, y * H, 70, rng)
    elif key == "nemrut":
        img = base("dawn", sun=(0.5, 0.42, 48, "#ffd9a0"))
        xs = np.linspace(0, 1, W)
        summit = 0.6 - 0.16 * np.exp(-((xs - 0.5) / 0.22) ** 2)
        fill_below(img, summit, hexrgb("#a48060"), shade=hexrgb("#5a4030"))
        heads = []
        for i, x in enumerate([180, 360, 720, 900]):
            y = 0.72 * H + (i % 2) * 30
            heads += [("ellipse", [x - 70, y - 170, x + 70, y]), ("poly", [(x - 60, y - 150), (x, y - 270), (x + 60, y - 150)])]
        poly_layer(img, heads, hexrgb("#4a3424"))
        mountains(img, 1, top=0.86, spread=0, amp=0.02, far="#3a2a1a", near="#3a2a1a")
    elif key in ("ehmede_xani", "melaye_ciziri", "nali", "cegerxwin", "sherko_bekas", "mesture_erdelan"):
        look = {
            "ehmede_xani": ("night", "#2c3a66", "#141a30"),
            "melaye_ciziri": ("night", "#2c3a66", "#141a30"),
            "nali": ("dusk", "#7a4a7a", "#2a1a30"),
            "cegerxwin": ("dawn", "#9a7a8a", "#4a3a2a"),
            "sherko_bekas": ("golden", "#a08060", "#3a2a1a"),
            "mesture_erdelan": ("misty", "#7a9aa0", "#2a3a3a"),
        }[key]
        tm, far_c, near_c = look
        if tm == "night":
            img = base("night", moon=(0.25 + 0.5 * rng.random(), 0.14, 34), star=True, cloud=False)
        else:
            img = base(tm, sun=(0.3 + 0.4 * rng.random(), 0.3, 40, "#ffe2b0"))
        mountains(img, 2, top=0.5, spread=0.07, amp=0.06, far=far_c, near=near_c)
        if key == "nali":
            hs, hw = houses(rng, 80, 1000, 0.62 * H, 46, rows=2)
            poly_layer(img, hs, hexrgb("#3a2438"))
            poly_layer(img, hw, hexrgb("#ffc870"), blur=0.5)
        if key == "cegerxwin":
            fill_below(img, np.full(W, 0.66), hexrgb("#d9a85a"), shade=hexrgb("#8a6a30"))
            stalks = [("line", ([(x, 0.66 * H), (x + rng.uniform(-8, 8), 0.66 * H - rng.uniform(30, 70))], 3)) for x in range(0, 1080, 14)]
            poly_layer(img, stalks, hexrgb("#b88a3a"), blur=0.5)
        if key == "sherko_bekas":
            birds = []
            for _ in range(9):
                bx, by, bs = rng.uniform(150, 950), rng.uniform(0.2, 0.42) * H, rng.uniform(14, 28)
                birds.append(("line", ([(bx - bs, by), (bx - bs * 0.4, by - bs * 0.45), (bx, by), (bx + bs * 0.4, by - bs * 0.45), (bx + bs, by)], 4)))
            poly_layer(img, birds, hexrgb("#3a2a1a"), blur=0.5)
            poly_layer(img, [("poly", [(380, 0.6 * H), (540, 0.5 * H), (700, 0.6 * H)])] + tree_round(540, 0.6 * H, 60), hexrgb("#3a2a1a"))
        if key == "mesture_erdelan":
            pal = [("rect", [380, 0.5 * H, 700, 0.58 * H])] + tower(380, 0.58 * H, 60, 0.13 * H) + tower(640, 0.58 * H, 60, 0.13 * H)
            poly_layer(img, pal, hexrgb("#2a3a3a"))
        if key == "ehmede_xani":
            pal = [("rect", [360, 0.44 * H, 760, 0.52 * H])] + dome(560, 0.44 * H, 70) + minaret(720, 0.52 * H, 30, 0.2 * H)
            poly_layer(img, pal, hexrgb("#0f1428"))
        if key == "melaye_ciziri":
            water(img, 0.62, hexrgb("#2c3d73"), hexrgb("#0a1020"), rng)
            br = [("rect", [0, 0.585 * H, 1080, 0.6 * H])] + [("rect", [x, 0.6 * H, x + 40, 0.66 * H]) for x in range(80, 1080, 220)]
            poly_layer(img, br, hexrgb("#0f1428"))
        # open book + candle in foreground
        book = [("poly", [(240, 0.83 * H), (540, 0.8 * H), (540, 0.9 * H), (240, 0.93 * H)]),
                ("poly", [(840, 0.83 * H), (540, 0.8 * H), (540, 0.9 * H), (840, 0.93 * H)])]
        poly_layer(img, [("rect", [0, 0.9 * H, 1080, H])], hexrgb("#24160e"))
        poly_layer(img, book, hexrgb("#f3e6c4"))
        lines = [("line", ([(280, 0.84 * H + k * 18), (510, 0.815 * H + k * 18)], 3)) for k in range(5)]
        lines += [("line", ([(570, 0.815 * H + k * 18), (800, 0.84 * H + k * 18)], 3)) for k in range(5)]
        poly_layer(img, lines, hexrgb("#8a6a4a"), blur=0)
        poly_layer(img, [("rect", [890, 0.78 * H, 930, 0.9 * H])], hexrgb("#efe2c0"))
        fire(img, 910, 0.78 * H, 40, rng)
    elif key == "mem_u_zin":
        img = base("night", moon=(0.7, 0.14, 40), star=True, cloud=False)
        disc(img, 0.3 * W, 0.2 * H, 6, hexrgb("#fff4d0"))
        disc(img, 0.36 * W, 0.18 * H, 6, hexrgb("#fff4d0"))
        glow(img, 0.33 * W, 0.19 * H, 60, hexrgb("#ffe0a0"), 0.6)
        mountains(img, 2, top=0.5, spread=0.06, amp=0.04, far="#2c3a66", near="#141a30")
        castle = [("rect", [200, 0.44 * H, 880, 0.56 * H])]
        for x in range(200, 880, 130):
            castle += tower(x, 0.56 * H, 70, 0.16 * H)
        poly_layer(img, castle, hexrgb("#10162a"))
        water(img, 0.6, hexrgb("#2c3d73"), hexrgb("#070b18"), rng)
    elif key == "sharafnama":
        img = vgrad([(0, hexrgb("#2a1a10")), (0.6, hexrgb("#5a3a22")), (1, hexrgb("#2a1a10"))])
        glow(img, 0.5 * W, 0.42 * H, 420, hexrgb("#ffb860"), 0.7)
        page = [("poly", [(180, 0.3 * H), (540, 0.26 * H), (540, 0.66 * H), (180, 0.7 * H)]),
                ("poly", [(900, 0.3 * H), (540, 0.26 * H), (540, 0.66 * H), (900, 0.7 * H)])]
        poly_layer(img, page, hexrgb("#f1dfb4"))
        border = [("line", ([(210, 0.31 * H), (510, 0.28 * H), (510, 0.64 * H), (210, 0.67 * H), (210, 0.31 * H)], 6)),
                  ("line", ([(870, 0.31 * H), (570, 0.28 * H), (570, 0.64 * H), (870, 0.67 * H), (870, 0.31 * H)], 6))]
        poly_layer(img, border, hexrgb("#a0522d"), blur=0)
        lines = [("line", ([(240, 0.33 * H + k * 26), (490, 0.305 * H + k * 26)], 4)) for k in range(12)]
        lines += [("line", ([(590, 0.305 * H + k * 26), (840, 0.33 * H + k * 26)], 4)) for k in range(12)]
        poly_layer(img, lines, hexrgb("#3a2a1a"), blur=0, alpha=0.75)
        poly_layer(img, [("line", ([(760, 0.78 * H), (980, 0.5 * H)], 10))], hexrgb("#e8d8b0"))
        poly_layer(img, [("rect", [0, 0.8 * H, 1080, H])], hexrgb("#1c120a"))
    elif key == "newroz":
        img = base("night", star=True, cloud=False)
        glow(img, 0.5 * W, 0.6 * H, 700, hexrgb("#ff7a3a"), 0.5)
        mountains(img, 3, top=0.42, spread=0.08, amp=0.1, far="#4a2a4a", near="#1a1018")
        for (x, y, s) in [(160, 0.42, 50), (420, 0.38, 60), (700, 0.44, 50), (920, 0.4, 44), (300, 0.56, 70), (820, 0.6, 80)]:
            fire(img, x, y * H, s, rng)
        fire(img, 540, 0.8 * H, 220, rng)
        ppl = []
        for i, x in enumerate(range(90, 1080, 110)):
            if 420 < x < 660:
                continue
            ppl += person(x, 0.93 * H, 210, arms=[(x - 55, 0.83 * H), (x + 55, 0.83 * H)], dress=i % 2 == 0)
        poly_layer(img, ppl, hexrgb("#0b0608"))
    elif key == "dengbej":
        img = vgrad([(0, hexrgb("#0e0a14")), (0.5, hexrgb("#2a1a20")), (1, hexrgb("#120a0a"))])
        stars(img, rng, n=200, top=0.4)
        fire(img, 540, 0.82 * H, 160, rng)
        ppl = person(300, 0.9 * H, 330, arms=[(250, 0.66 * H)], dress=False) + person(800, 0.9 * H, 300, dress=True)
        poly_layer(img, ppl, hexrgb("#050304"))
        poly_layer(img, [("rect", [0, 0.9 * H, 1080, H])], hexrgb("#0a0606"))
    elif key == "tenbur_daf":
        img = vgrad([(0, hexrgb("#3a1a2a")), (0.5, hexrgb("#9a4a2a")), (1, hexrgb("#2a1010"))])
        glow(img, 0.5 * W, 0.45 * H, 500, hexrgb("#ffb060"), 0.6)
        # daf (frame drum)
        poly_layer(img, [("ellipse", [180, 0.34 * H, 620, 0.34 * H + 440])], hexrgb("#e8c99a"))
        poly_layer(img, [("ellipse", [215, 0.34 * H + 35, 585, 0.34 * H + 405])], hexrgb("#f6e2bc"))
        rings = [("ellipse", [200 + k * 30, 0.34 * H + 20 + k * 30, 600 - k * 30, 0.34 * H + 420 - k * 30]) for k in (0,)]
        # tenbur (long neck lute)
        lute = [("ellipse", [600, 0.6 * H, 860, 0.6 * H + 300]), ("poly", [(700, 0.62 * H), (920, 0.16 * H), (950, 0.17 * H), (760, 0.63 * H)])]
        poly_layer(img, lute, hexrgb("#6a3a1a"))
        poly_layer(img, [("line", ([(735, 0.65 * H), (935, 0.17 * H)], 2))], hexrgb("#f0e0c0"), blur=0)
        poly_layer(img, [("rect", [0, 0.86 * H, 1080, H])], hexrgb("#2a1010"))
    elif key == "govend_attire":
        img = base("golden", sun=(0.5, 0.44, 54, "#ffe0a0"))
        mountains(img, 3, top=0.42, spread=0.07, amp=0.06, far="#c08a6a", near="#5a7a3a")
        fill_below(img, np.full(W, 0.78), hexrgb("#6a9a3a"), shade=hexrgb("#3a5a20"))
        cols = ["#d23b3b", "#2f8f5f", "#e0a030", "#7a3fb0", "#2f6fd0", "#e05a8a"]
        xs = list(range(80, 1080, 115))
        for i, x in enumerate(xs):
            body = person(x, 0.9 * H, 280, arms=[(x - 58, 0.8 * H), (x + 58, 0.8 * H)], dress=True)
            poly_layer(img, body, hexrgb(cols[i % len(cols)]))
        poly_layer(img, [("line", ([(xs[0] - 58, 0.8 * H), (xs[-1] + 58, 0.8 * H)], 12))], hexrgb("#3a2a1a"), blur=1)
    else:
        img = base("golden")
        mountains(img, 4)

    # unify with accent color, grain, vignette
    img = mix(img, img * (acc / 255 * 0.6 + 0.6), 0.12)
    grain(img, rng, 4)
    vignette(img, 0.4)
    return np.clip(img, 0, 255).astype(np.uint8)


def splash(seed=3):
    rng = random.Random(seed)
    img = sky("dawn")
    glow(img, 0.5 * W, 0.5 * H, 60 * 6, hexrgb("#ffd49a"), 0.9)
    disc(img, 0.5 * W, 0.5 * H, 60, hexrgb("#fff3d0"))
    skyc = img[int(H * 0.55), W // 2].copy()
    for i, (far, top, amp) in enumerate([("#a08ab8", 0.46, 0.12), ("#7a6a98", 0.54, 0.1), ("#4a4a6a", 0.62, 0.08), ("#2a3040", 0.72, 0.06), ("#161c26", 0.82, 0.04)]):
        line = ridge(rng, base=top, amp=amp)
        col = mix(hexrgb(far), skyc, 0.2 * (1 - i / 4))
        fill_below(img, line, col, shade=col * 0.8)
        if i == 1:
            clouds(img, rng, 0.5, 0.6, hexrgb("#ffe8d0"), 0.35, n=4)
    grain(img, rng, 4)
    vignette(img, 0.45)
    return np.clip(img, 0, 255).astype(np.uint8)


def main():
    import json
    master = json.loads((ROOT / "tools" / "crossword_generator" / "phases_master.json").read_text(encoding="utf-8"))
    only = sys.argv[1:]
    (OUT / "thumbs").mkdir(parents=True, exist_ok=True)
    (ROOT / "assets" / "images" / "ui").mkdir(parents=True, exist_ok=True)
    if not only or "splash" in only:
        Image.fromarray(splash()).save(ROOT / "assets/images/ui/splash.jpg", quality=84, optimize=True, progressive=True)
        print("splash")
    for i, p in enumerate(master):
        if only and not any(o in p["id"] for o in only):
            continue
        arr = scene(p["id"], p["accentColorHex"], seed=100 + i)
        im = Image.fromarray(arr)
        im.save(OUT / f"{p['id']}.jpg", quality=82, optimize=True, progressive=True)
        th = im.resize((360, 640), Image.LANCZOS).crop((0, 40, 360, 598))
        th.save(OUT / "thumbs" / f"{p['id']}.jpg", quality=80, optimize=True)
        print(p["id"])


if __name__ == "__main__":
    main()
