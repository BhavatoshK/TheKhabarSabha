#!/usr/bin/env python3
"""App icon + splash banata hai (agar assets/icon/ me pehle se nahi hain).
Apna design lagana ho to bas assets/icon/icon.png (1024x1024),
icon_foreground.png (1024x1024, transparent) aur splash.png daal dein."""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFont

NAVY = (11, 31, 75)
RED = (215, 38, 30)
SAFFRON = (255, 153, 51)
GREEN = (19, 136, 8)
WHITE = (255, 255, 255)

out = pathlib.Path(__file__).resolve().parent.parent / "assets" / "icon"
out.mkdir(parents=True, exist_ok=True)
if (out / "icon.png").exists() and (out / "splash_dark.png").exists():
    print("icons already present, skipping")
    sys.exit(0)

font_path = sys.argv[1] if len(sys.argv) > 1 else None


def font(size):
    return ImageFont.truetype(font_path, size)


def draw_mark(img, scale=1.0, cx=512, cy=512):
    d = ImageDraw.Draw(img)
    # "ख" bada akshar
    f = font(int(560 * scale))
    d.text((cx, cy - 40 * scale), "ख", font=f, fill=WHITE, anchor="mm")
    # tiranga patti
    w, h = int(420 * scale), int(26 * scale)
    y = int(cy + 230 * scale)
    x0 = cx - w // 2
    for i, c in enumerate((SAFFRON, WHITE, GREEN)):
        d.rectangle([x0 + i * w // 3, y, x0 + (i + 1) * w // 3, y + h], fill=c)
    # laal teer (arrow) – "बदलाव की दिशा"
    ax, ay = cx + int(210 * scale), cy - int(250 * scale)
    s = int(70 * scale)
    d.polygon([(ax, ay - s), (ax + s, ay + s // 3), (ax - s // 3, ay + s // 3)], fill=RED)


# full icon (legacy)
icon = Image.new("RGB", (1024, 1024), NAVY)
draw_mark(icon)
icon.save(out / "icon.png")

# adaptive foreground (safe zone ~66%)
fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
draw_mark(fg, scale=0.62)
fg.save(out / "icon_foreground.png")

# splash: wordmark (light + dark versions)
def splash(main, accent, mid, name):
    sp = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
    d = ImageDraw.Draw(sp)
    f1, f2 = font(70), font(190)
    d.text((576, 430), "THE", font=f1, fill=main, anchor="mm")
    tw = d.textlength("खबर", font=f2)
    tw2 = d.textlength("सभा", font=f2)
    x = 576 - (tw + tw2) / 2
    d.text((x, 600), "खबर", font=f2, fill=main, anchor="lm")
    d.text((x + tw, 600), "सभा", font=f2, fill=accent, anchor="lm")
    y = 740
    for i, c in enumerate((SAFFRON, mid, GREEN)):
        d.rectangle([376 + i * 133, y, 376 + (i + 1) * 133, y + 16], fill=c)
    sp.save(out / name)


splash(NAVY, RED, (230, 230, 230), "splash.png")
splash(WHITE, (255, 90, 78), WHITE, "splash_dark.png")
print("icons generated")
