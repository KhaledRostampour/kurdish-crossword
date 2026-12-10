"""Peyvistan app icon: a Kurdish word wheel spelling پەیڤ with the name پەیڤستان. Writes all platform sizes
and the in-app mark (assets/images/ui/logo_mark.png, no background or name)."""
import json, math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
S = 1024


def lin(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


FONT = ROOT / "assets/fonts/Vazirmatn-Variable.ttf"


def vfont(size, weight=900):
    f = ImageFont.truetype(str(FONT), size)
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def wheel_mark(s=S, wordmark=True, bg=True):
    """Word-wheel mark: the letters of پەیڤ around a cream wheel, joined by a gold swipe path
    (the way the game is played), with the name پەیڤستان on a ribbon underneath."""
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    k = s / S
    cx, cy = s / 2, s * (0.405 if wordmark else 0.5)
    if bg:
        px = img.load()
        inner, outer = (31, 122, 112), (12, 38, 58)
        for y in range(s):
            for x in range(s):
                d = math.hypot(x - cx, y - cy) / (s * 0.78)
                px[x, y] = lin(inner, outer, min(1, d) ** 1.2) + (255,)
        rays = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        rd = ImageDraw.Draw(rays)
        for i in range(21):
            a = -math.pi / 2 + i * 2 * math.pi / 21
            w = 0.06
            rd.polygon([(cx + math.cos(a - w) * 330 * k, cy + math.sin(a - w) * 330 * k), (cx + math.cos(a) * 720 * k, cy + math.sin(a) * 720 * k),
                        (cx + math.cos(a + w) * 330 * k, cy + math.sin(a + w) * 330 * k)], fill=(255, 205, 90, 46))
        img = Image.alpha_composite(img, rays.filter(ImageFilter.GaussianBlur(6 * k)))
    R = (300 if wordmark else 340) * k
    # wheel shadow, gold rim, cream face
    sh = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([cx - R, cy - R + 26 * k, cx + R, cy + R + 26 * k], fill=(0, 0, 0, 120))
    img = Image.alpha_composite(img, sh.filter(ImageFilter.GaussianBlur(26 * k)))
    d = ImageDraw.Draw(img)
    d.ellipse([cx - R - 14 * k, cy - R - 14 * k, cx + R + 14 * k, cy + R + 14 * k], fill=(240, 176, 58, 255))
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(255, 248, 232, 255))
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([cx - R * 0.8, cy - R * 0.85, cx + R * 0.5, cy - R * 0.1], fill=(255, 255, 255, 120))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(40 * k)))
    d = ImageDraw.Draw(img)
    # پ ە ی ڤ, read right to left: start upper right, swing down and round to upper left
    letters = ["پ", "ە", "ی", "ڤ"]
    angles = [-40, 40, 140, 220]
    r = R * 0.62
    pts = [(cx + math.cos(math.radians(a)) * r, cy + math.sin(math.radians(a)) * r) for a in angles]
    path = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    pd = ImageDraw.Draw(path)
    pd.line(pts, fill=(226, 120, 34, 255), width=int(54 * k), joint="curve")
    for x, y in pts:
        pd.ellipse([x - 27 * k, y - 27 * k, x + 27 * k, y + 27 * k], fill=(226, 120, 34, 255))
    img = Image.alpha_composite(img, path)
    d = ImageDraw.Draw(img)
    font = vfont(int(R * 0.43))
    for (x, y), ch in zip(pts, letters):
        d.ellipse([x - R * 0.28, y - R * 0.28, x + R * 0.28, y + R * 0.28], fill=(232, 128, 38, 255))
        d.ellipse([x - R * 0.255, y - R * 0.255, x + R * 0.255, y + R * 0.255], fill=(246, 160, 52, 255))
        d.text((x, y + 4 * k), ch, font=font, fill=(255, 255, 255, 255), anchor="mm")
    # small sun in the hub
    hub = R * 0.19
    for i in range(21):
        a = -math.pi / 2 + i * 2 * math.pi / 21
        w = 0.11
        d.polygon([(cx + math.cos(a - w) * hub, cy + math.sin(a - w) * hub), (cx + math.cos(a) * hub * 1.55, cy + math.sin(a) * hub * 1.55),
                   (cx + math.cos(a + w) * hub, cy + math.sin(a + w) * hub)], fill=(240, 176, 58, 255))
    d.ellipse([cx - hub, cy - hub, cx + hub, cy + hub], fill=(240, 176, 58, 255))
    if wordmark:
        wf = vfont(int(128 * k))
        word = "پەیڤستان"
        bx, by = cx, s * 0.835
        box = d.textbbox((bx, by), word, font=wf, anchor="mm", direction="rtl", language="ckb")
        pad_x, pad_y = 40 * k, 12 * k
        rb = [box[0] - pad_x, box[1] - pad_y, box[2] + pad_x, box[3] + pad_y]
        sh = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ImageDraw.Draw(sh).rounded_rectangle([rb[0], rb[1] + 16 * k, rb[2], rb[3] + 16 * k], 60 * k, fill=(0, 0, 0, 130))
        img = Image.alpha_composite(img, sh.filter(ImageFilter.GaussianBlur(16 * k)))
        d = ImageDraw.Draw(img)
        d.rounded_rectangle(rb, 60 * k, fill=(196, 58, 50, 255))
        d.rounded_rectangle([rb[0] + 8 * k, rb[1] + 8 * k, rb[2] - 8 * k, rb[3] - 8 * k], 52 * k, outline=(255, 214, 120, 255), width=int(5 * k))
        d.text((bx, by + 4 * k), word, font=wf, fill=(255, 250, 238, 255), anchor="mm", direction="rtl", language="ckb")
    return img


def make(full_bleed=True):
    return wheel_mark()


def main():
    icon = make()
    out = ROOT / "assets/icon"
    out.mkdir(parents=True, exist_ok=True)
    icon.save(out / "icon.png")
    wheel_mark(512, wordmark=False, bg=False).save(ROOT / "assets/images/ui/logo_mark.png", optimize=True)
    rgb = icon.convert("RGB")
    # Android
    for name, sz in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        p = ROOT / f"android/app/src/main/res/mipmap-{name}/ic_launcher.png"
        if p.parent.exists():
            rgb.resize((sz, sz), Image.LANCZOS).save(p)
    # iOS
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    if ios.exists():
        meta = json.loads((ios / "Contents.json").read_text())
        for im in meta["images"]:
            fn = im.get("filename")
            if not fn:
                continue
            base = float(im["size"].split("x")[0]) * int(im["scale"][0])
            rgb.resize((int(base), int(base)), Image.LANCZOS).save(ios / fn)
    # Web
    web = ROOT / "web"
    if web.exists():
        rgb.resize((32, 32), Image.LANCZOS).save(web / "favicon.png")
        for n, sz in [("Icon-192.png", 192), ("Icon-512.png", 512), ("Icon-maskable-192.png", 192), ("Icon-maskable-512.png", 512)]:
            rgb.resize((sz, sz), Image.LANCZOS).save(web / "icons" / n)
    print("icon written")


if __name__ == "__main__":
    main()
