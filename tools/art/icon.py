"""Peyvistan app icon: Kurdish sun over a letter tile. Writes all platform sizes."""
import json, math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
S = 1024


def lin(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


def make(full_bleed=True):
    img = Image.new("RGBA", (S, S))
    px = img.load()
    top, bot = (23, 140, 90), (8, 66, 52)
    for y in range(S):
        for x in range(S):
            d = math.hypot(x - S / 2, y - S * 0.42) / (S * 0.75)
            px[x, y] = lin(top, bot, min(1, d)) + (255,)
    d = ImageDraw.Draw(img)
    cx, cy = S / 2, S * 0.44
    # 21-ray sun
    for i in range(21):
        a = -math.pi / 2 + i * 2 * math.pi / 21
        w = 0.075
        p = [(cx + math.cos(a - w) * 250, cy + math.sin(a - w) * 250),
             (cx + math.cos(a) * 430, cy + math.sin(a) * 430),
             (cx + math.cos(a + w) * 250, cy + math.sin(a + w) * 250)]
        d.polygon(p, fill=(245, 184, 61, 255))
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([cx - 300, cy - 300, cx + 300, cy + 300], fill=(255, 220, 120, 150))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(60)))
    d = ImageDraw.Draw(img)
    d.ellipse([cx - 270, cy - 270, cx + 270, cy + 270], fill=(245, 184, 61, 255))
    # tile with shadow
    sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([262, 312, 762, 812], 90, fill=(0, 0, 0, 120))
    img = Image.alpha_composite(img, sh.filter(ImageFilter.GaussianBlur(24)))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([262, 282, 762, 782], 90, fill=(217, 137, 26, 255))
    d.rounded_rectangle([262, 262, 762, 752], 90, fill=(255, 252, 245, 255))
    font = ImageFont.truetype(str(ROOT / "assets/fonts/Vazirmatn-Variable.ttf"), 430)
    try:
        font.set_variation_by_axes([900])
    except Exception:
        pass
    d.text((S / 2, 490), "پ", font=font, fill=(90, 58, 27, 255), anchor="mm")
    # kilim band at bottom
    for i in range(0, S, 64):
        d.polygon([(i, S), (i + 32, S - 56), (i + 64, S)], fill=(224, 72, 62, 255))
        d.polygon([(i + 16, S), (i + 32, S - 26), (i + 48, S)], fill=(255, 246, 227, 255))
    return img


def main():
    icon = make()
    out = ROOT / "assets/icon"
    out.mkdir(parents=True, exist_ok=True)
    icon.save(out / "icon.png")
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
