#!/usr/bin/env python3
"""Compose a macOS app icon from a transparent sticker PNG.

Usage:
  make_icon.py <source.png> <out-1024.png> [--plate]

Without --plate the sticker is used as-is on a transparent canvas (the image is
only scaled and centred). With --plate it is placed on the app's indigo
rounded-square plate with a soft glow.
"""
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 1024


def load_content(path):
    src = Image.open(path).convert("RGBA")
    bbox = src.getbbox()
    if bbox is None:
        raise SystemExit(f"image has no visible pixels: {path}")
    return src.crop(bbox)


def scaled_to_fit(art, max_w, max_h):
    scale = min(max_w / art.width, max_h / art.height)
    size = (max(1, int(art.width * scale)), max(1, int(art.height * scale)))
    return art.resize(size, Image.LANCZOS)


def compose_raw(art):
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    art = scaled_to_fit(art, int(S * 0.90), int(S * 0.90))
    ox = (S - art.width) // 2
    oy = (S - art.height) // 2
    canvas.alpha_composite(art, (ox, oy))
    return canvas


def compose_plate(art):
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=int(S * 0.225), fill=255)

    grad = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        grad.putpixel((0, y), (int(58 + 74 * t), int(78 + 78 * t), int(196 + 50 * t)))
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    canvas.paste(grad.resize((S, S)), (0, 0), mask)

    glow = Image.new("L", (S, S), 0)
    ImageDraw.Draw(glow).ellipse([S * 0.24, S * 0.34, S * 0.76, S * 0.86], fill=34)
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    white = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    white.putalpha(glow)
    canvas.alpha_composite(Image.composite(white, Image.new("RGBA", (S, S), (0, 0, 0, 0)), mask))

    art = scaled_to_fit(art, int(S * 0.72), int(S * 0.72))
    ox = (S - art.width) // 2
    oy = int(S * 0.55 - art.height / 2)
    canvas.alpha_composite(art, (ox, oy))
    return canvas


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    src, dst = sys.argv[1], sys.argv[2]
    plate = "--plate" in sys.argv[3:]
    art = load_content(src)
    icon = compose_plate(art) if plate else compose_raw(art)
    icon.save(dst)
    print(f"wrote {dst} ({icon.width}x{icon.height}, plate={plate})")


if __name__ == "__main__":
    main()
