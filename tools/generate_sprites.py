#!/usr/bin/env python3
"""
NOTE: rewrites Catalog.json (adds sprite fields). Review the diff before committing: later
hand edits to the catalog (night places, trick sounds, Rocket) must be kept.
Generate MapleStory-panda-style pixel-art icons for all 50 wearables,
201 foods, and 76 tricks, plus exact panda-fitted 28x32 wearable overlays
and visual verification contact sheets.

Zero external dependencies (pure Python + zlib/struct PNG encoder).
"""
import json
import math
import os
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG_PATH = ROOT / "BrushWatch" / "Data" / "Catalog.json"
ASSETS_SPRITES = ROOT / "BrushWatch" / "Assets.xcassets" / "Sprites"

# MapleStory Panda ink outline & core colors
INK = (0x24, 0x1C, 0x29, 0xFF)
WHITE = (0xFF, 0xFD, 0xF7, 0xFF)
CREAM = (0xEE, 0xE8, 0xDF, 0xFF)
SHADE = (0xD4, 0xCB, 0xD9, 0xFF)
FUR_DARK = (0x3C, 0x34, 0x47, 0xFF)
FUR_HI = (0x57, 0x4C, 0x66, 0xFF)
PUPIL = (0x0A, 0x07, 0x0F, 0xFF)
BLUSH = (0xFF, 0x9E, 0xB5, 0xFF)
TONGUE = (0xFF, 0x6E, 0x91, 0xFF)
NOSE = (0x2E, 0x22, 0x2E, 0xFF)
TRANSPARENT = (0, 0, 0, 0)

# Panda 22x27 reference grids (for contact sheet verification)
PANDA_HEAD = [
    "..KKKK..........KKKK..",
    ".KBBBBK........KBBBBK.",
    ".KBbBBKKKKKKKKKKBBbBK.",
    ".KBBBKWWWWWWWWWWKBBBK.",
    "..KKWWWWWWWWWWWWWWKK..",
    ".KWWWWWWWWWWWWWWWWWWK.",
    "KWWWBBBBWWWWWWBBBBWWWK",
    "KWWBBEEEBWWWWBEEEBBWWK",
    "KWWBBEZZBWWWWBZZEBBWWK",
    "KWWBBEZZBWWWWBZZEBBWWK",
    "KWPBBEZZBWWWWBZZEBBPWK",
    "KWPBBBBBWKKKKWBBBBBPWK",
    "KwPPWWWWWWNNWWWWWWPPwK",
    ".KwWWWWWWKppKWWWWWWwK.",
    "..KsWWWWWWWWWWWWWWsK..",
    "...KKssWWWWWWWWssKK...",
    ".....KKKKKKKKKKKK.....",
]
PANDA_BODY = [
    "...KKBBBBBBKK...",
    "..KBBbWWWWbBBK..",
    ".KBBBWWWWWWBBBK.",
    ".KKBWWWWWWWWBKK.",
    "..KBWWWWWWWWBK..",
    "..KWWWWWWWWWWK..",
    "..KWWWWWWWWWWK..",
    "...KBBBKKBBBK...",
    "...KBBK..KBBK...",
    "...KBBK..KBBK...",
    "...KKKK..KKKK...",
]
PANDA_ARM = ["KKKK", "KBBK", "KBBK", "KKKK"]
PANDA_PAL = {
    "K": INK, "B": FUR_DARK, "b": FUR_HI, "Z": PUPIL,
    "W": WHITE, "w": CREAM, "s": SHADE, "E": (255, 255, 255, 255),
    "P": BLUSH, "p": TONGUE, "N": NOSE,
}

# 8 new wearables added to reach exactly 50 wearables (14 hats, 12 shirts, 10 pants, 14 accessories)
NEW_WEARABLES = [
    {"id": "head_straw_hat", "name": "Straw Hat", "category": "headgear", "rarity": "rare", "glyph": "👒", "color": "#E8C166"},
    {"id": "head_chef_hat", "name": "Chef Hat", "category": "headgear", "rarity": "common", "glyph": "👨‍🍳", "color": "#FFFFFF"},
    {"id": "shirt_kung_fu_vest", "name": "Kung Fu Vest", "category": "shirt", "rarity": "epic", "glyph": "🥋", "color": "#D93829"},
    {"id": "shirt_astronaut_suit", "name": "Space Suit", "category": "shirt", "rarity": "legendary", "glyph": "🧑‍🚀", "color": "#E8EEF5"},
    {"id": "pants_kung_fu_shorts", "name": "Kung Fu Shorts", "category": "bottoms", "rarity": "rare", "glyph": "🩳", "color": "#C78C52"},
    {"id": "pants_pajama_pants", "name": "Pajama Pants", "category": "bottoms", "rarity": "common", "glyph": "👖", "color": "#7EB8F0"},
    {"id": "acc_angel_wings", "name": "Angel Wings", "category": "accessory", "rarity": "legendary", "glyph": "🪽", "color": "#FFFDF7"},
    {"id": "acc_super_cape", "name": "Super Cape", "category": "accessory", "rarity": "epic", "glyph": "🦸", "color": "#E03A3A"},
]

# Accessories rendered BEHIND the panda
BACK_ACCESSORIES = {"acc_backpack", "acc_angel_wings", "acc_super_cape"}


# ---- Color & PNG helpers ----

def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def shade_col(c, factor):
    r, g, b, a = c
    if factor > 1.0:
        return (min(255, int(r + (255 - r) * (factor - 1.0))),
                min(255, int(g + (255 - g) * (factor - 1.0))),
                min(255, int(b + (255 - b) * (factor - 1.0))), a)
    return (max(0, int(r * factor)), max(0, int(g * factor)), max(0, int(b * factor)), a)


def write_png(path, width, height, pixels):
    """Write RGBA pixel buffer (list of (r,g,b,a) of length width*height) as PNG."""
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        row_start = y * width
        for x in range(width):
            r, g, b, a = pixels[row_start + x]
            raw.extend((r, g, b, a))

    def chunk(tag, data):
        crc = zlib.crc32(tag + data) & 0xFFFFFFFF
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)


class Canvas:
    def __init__(self, w, h):
        self.w = w
        self.h = h
        self.px = [TRANSPARENT] * (w * h)

    def set(self, x, y, col):
        ix, iy = int(x), int(y)
        if 0 <= ix < self.w and 0 <= iy < self.h:
            self.px[iy * self.w + ix] = col

    def get(self, x, y):
        ix, iy = int(x), int(y)
        if 0 <= ix < self.w and 0 <= iy < self.h:
            return self.px[iy * self.w + ix]
        return TRANSPARENT

    def rect(self, x, y, w, h, col):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                self.set(xx, yy, col)

    def ellipse(self, cx, cy, rx, ry, col):
        if rx <= 0 or ry <= 0:
            return
        for y in range(int(math.floor(cy - ry)), int(math.ceil(cy + ry)) + 1):
            for x in range(int(math.floor(cx - rx)), int(math.ceil(cx + rx)) + 1):
                dx = (x - cx) / rx
                dy = (y - cy) / ry
                if dx * dx + dy * dy <= 1.0:
                    self.set(x, y, col)

    def line(self, x0, y0, x1, y1, col):
        dx = abs(x1 - x0)
        dy = abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx - dy
        x, y = int(x0), int(y0)
        while True:
            self.set(x, y, col)
            if x == int(x1) and y == int(y1):
                break
            e2 = 2 * err
            if e2 > -dy:
                err -= dy
                x += sx
            if e2 < dx:
                err += dx
                y += sy

    def grid(self, rows, pal, ox=0, oy=0):
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch in pal:
                    self.set(ox + x, oy + y, pal[ch])

    def outline(self, col=INK):
        pts = []
        for y in range(self.h):
            for x in range(self.w):
                if self.get(x, y)[3] != 0:
                    continue
                if any(self.get(x + dx, y + dy)[3] != 0 for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1))):
                    pts.append((x, y))
        for x, y in pts:
            self.set(x, y, col)

    def blit(self, other, ox=0, oy=0):
        for y in range(other.h):
            for x in range(other.w):
                c = other.get(x, y)
                if c[3] != 0:
                    self.set(ox + x, oy + y, c)

    def save(self, path):
        write_png(path, self.w, self.h, self.px)


def write_imageset(name, canvas):
    folder = ASSETS_SPRITES / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    canvas.save(folder / f"{name}.png")
    contents = {
        "images": [{"filename": f"{name}.png", "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


# =============================================================================
# 1. ALL 50 WEARABLES — FITTED 28x32 OVERLAYS + MATCHING 16x16 DRAWER ICONS
# Panda (22x27) sits inside 28x32 at (PAD_X=3, PAD_Y=5) when bob=0:
#   Ears:       x=4..8 and 19..23, y=6..9
#   Crown/Head: x=9..18, y=7..9   (top of skull y=8)
#   Eyes:       x=6..11 and 16..21, y=12..16
#   Neck:       x=8..19, y=20..22
#   Torso:      x=8..19, y=21..25 (arms x=5..8 and 19..22, y=21..25)
#   Bottoms:    x=8..19, y=26..28 (legs x=9..12 and 15..18, y=28..30)
#   Right paw:  x=19..22, y=21..25
# =============================================================================

def draw_worn_wearable(item):
    iid = item["id"]
    cat = item["category"]
    base = hex_rgba(item.get("color", "#D84040"))
    hi = shade_col(base, 1.32)
    dk = shade_col(base, 0.68)
    gold = hex_rgba("#F5C644")
    gold_dk = hex_rgba("#BD861C")
    red = hex_rgba("#E03A3A")
    red_dk = hex_rgba("#9E1E24")

    c = Canvas(28, 32)

    # ---- HEADGEAR (14) — fitted snugly to skull y=7..10, ears x=4..8 & 19..23 ----
    if cat == "headgear":
        if iid == "head_baseball_cap":
            c.ellipse(13.5, 7.5, 5.8, 3.0, base)
            c.rect(8, 7, 11, 2, base)
            c.rect(9, 5, 5, 1, hi)
            c.rect(8, 8, 14, 2, dk)  # forward brim sticking right
            c.rect(13, 4, 2, 1, gold)  # top button
        elif iid == "head_top_hat":
            c.rect(9, 1, 10, 7, base)
            c.rect(10, 2, 2, 5, hi)
            c.rect(9, 6, 10, 2, red)  # red ribbon band
            c.rect(6, 7, 16, 2, dk)   # wide brim
        elif iid == "head_crown":
            c.rect(9, 6, 10, 3, gold)
            c.rect(9, 3, 2, 3, gold)
            c.rect(13, 2, 2, 4, gold)
            c.rect(17, 3, 2, 3, gold)
            c.rect(10, 7, 8, 1, gold_dk)
            c.set(10, 6, red)
            c.set(14, 6, hex_rgba("#38B6FF"))
            c.set(17, 6, red)
            c.set(13, 3, WHITE)
        elif iid == "head_party_hat":
            for row in range(6):
                w = 2 + row * 2
                c.rect(14 - w // 2, 2 + row, w, 1, base if row % 2 == 0 else hi)
            c.rect(9, 7, 10, 2, gold)  # trim
            c.ellipse(13.5, 1.5, 1.2, 1.2, gold)  # pompom
        elif iid == "head_graduation_cap":
            c.rect(9, 6, 10, 3, base)
            c.rect(6, 4, 16, 2, dk)
            c.rect(8, 3, 12, 2, hi)
            c.rect(20, 5, 1, 5, gold)  # tassel
            c.rect(19, 9, 2, 2, gold)
        elif iid == "head_helmet":
            c.ellipse(13.5, 7.2, 6.4, 3.6, base)
            c.rect(8, 7, 12, 2, dk)
            c.rect(10, 5, 6, 1, hi)
            c.rect(13, 5, 2, 3, WHITE)  # emblem cross
            c.rect(12, 6, 4, 1, WHITE)
        elif iid == "head_cowboy_hat":
            c.rect(9, 3, 10, 5, base)
            c.rect(10, 4, 3, 2, hi)
            c.rect(9, 6, 10, 1, dk)  # hatband
            c.rect(5, 7, 18, 2, base)
            c.set(5, 6, hi)
            c.set(22, 6, hi)
            c.rect(13, 6, 2, 1, gold)
        elif iid == "head_wizard_hat":
            c.rect(6, 7, 16, 2, dk)
            for row in range(6):
                w = max(2, 10 - row * 2)
                c.rect(14 - w // 2 + (row // 3), 2 + (5 - row), w, 1, base)
            c.rect(10, 6, 8, 1, gold)
            c.set(13, 4, gold)  # star
            c.set(15, 2, hi)
        elif iid == "head_ninja_headband":
            c.rect(6, 8, 16, 2, base)  # wraps cleanly across forehead above eyes!
            c.rect(11, 8, 6, 2, hex_rgba("#C8D4E0"))  # metal plate
            c.rect(12, 8, 4, 1, WHITE)
            c.rect(22, 9, 3, 2, dk)  # fluttering tie tail
            c.rect(24, 10, 2, 2, base)
        elif iid == "head_flower_crown":
            c.rect(7, 7, 14, 2, hex_rgba("#4CA84E"))  # leafy vine
            for fx, col in [(8, base), (11, gold), (14, hex_rgba("#FF6E91")), (17, hex_rgba("#8AE6FF")), (19, base)]:
                c.rect(fx, 6, 2, 2, col)
                c.set(fx, 7, WHITE)
        elif iid == "head_beanie":
            c.ellipse(13.5, 6.8, 5.8, 3.2, base)
            c.rect(8, 7, 12, 2, dk)  # ribbed cuff
            for rx in range(9, 19, 2):
                c.set(rx, 7, hi)
            c.ellipse(13.5, 3.0, 1.5, 1.3, hi)  # pompom
        elif iid == "head_viking_helmet":
            c.ellipse(13.5, 7.2, 5.8, 3.2, base)
            c.rect(8, 7, 12, 2, dk)
            c.rect(13, 4, 2, 4, hi)
            # Curved white Viking horns outside ears!
            c.rect(6, 5, 2, 3, WHITE)
            c.rect(5, 3, 2, 3, CREAM)
            c.rect(20, 5, 2, 3, WHITE)
            c.rect(21, 3, 2, 3, CREAM)
        elif iid == "head_straw_hat":
            # Iconic Kung Fu Panda conical straw hat!
            c.rect(4, 7, 20, 2, dk)
            c.rect(5, 6, 18, 2, base)
            c.rect(7, 5, 14, 1, hi)
            c.rect(9, 4, 10, 1, base)
            c.rect(11, 3, 6, 1, hi)
            c.rect(13, 2, 2, 1, base)
            c.rect(8, 7, 12, 1, red)  # red ribbon band
        elif iid == "head_chef_hat":
            c.rect(9, 6, 10, 3, CREAM)
            c.ellipse(10.5, 4.0, 2.5, 2.2, WHITE)
            c.ellipse(13.5, 3.2, 2.8, 2.5, WHITE)
            c.ellipse(16.5, 4.0, 2.5, 2.2, WHITE)
            c.rect(9, 7, 10, 1, SHADE)

    # ---- SHIRTS (12) — fitted cleanly to torso x=8..19, y=21..25 ----
    elif cat == "shirt":
        # Base tunic silhouette hugging panda's belly
        c.rect(8, 21, 12, 5, base)
        c.rect(7, 22, 14, 3, base)
        c.rect(8, 25, 12, 1, dk)  # bottom hem shadow

        if iid == "shirt_plain_tee":
            c.rect(9, 21, 10, 4, WHITE)
            c.rect(9, 24, 10, 1, CREAM)
            c.rect(12, 21, 4, 1, SHADE)  # collar
        elif iid == "shirt_red_tee":
            c.rect(9, 22, 10, 2, hi)
            c.rect(12, 21, 4, 1, dk)
        elif iid == "shirt_striped_shirt":
            for sy in (21, 23, 25):
                c.rect(8, sy, 12, 1, WHITE)
        elif iid == "shirt_hoodie":
            c.rect(10, 24, 8, 2, dk)  # kangaroo pocket
            c.rect(12, 21, 1, 3, WHITE)  # drawstrings
            c.rect(15, 21, 1, 3, WHITE)
            c.rect(9, 21, 10, 1, hi)
        elif iid == "shirt_lab_coat":
            c.rect(8, 21, 12, 6, WHITE)  # longer coat!
            c.rect(13, 21, 2, 6, hex_rgba("#8AC8E8"))  # inner blue shirt
            c.rect(9, 24, 3, 2, SHADE)  # pocket
            c.set(10, 24, red)  # pocket pen
        elif iid == "shirt_kimono":
            c.rect(8, 21, 12, 5, base)
            c.line(10, 21, 15, 24, WHITE)  # wrapped kimono lapel
            c.line(17, 21, 13, 24, hi)
            c.rect(8, 24, 12, 2, gold)  # obi sash
            c.rect(13, 24, 2, 2, red)
        elif iid == "shirt_superhero_suit":
            c.rect(8, 21, 12, 5, base)
            c.rect(12, 22, 4, 2, gold)  # chest emblem
            c.rect(13, 22, 2, 1, red)
            c.rect(8, 25, 12, 1, gold)  # utility belt
        elif iid == "shirt_tuxedo":
            c.rect(8, 21, 12, 5, base)
            c.rect(12, 21, 4, 4, WHITE)  # white dress shirt V
            c.rect(13, 21, 2, 1, red)    # tiny bow tie
            c.set(13, 23, gold)          # button
            c.set(14, 24, gold)
        elif iid == "shirt_hawaiian_shirt":
            c.rect(8, 21, 12, 5, base)
            for fx, fy, fc in [(9, 22, WHITE), (16, 22, hex_rgba("#FFE052")), (12, 24, hex_rgba("#FF6E91")), (17, 24, hex_rgba("#5CD64B"))]:
                c.rect(fx, fy, 2, 1, fc)
        elif iid == "shirt_sports_jersey":
            c.rect(8, 21, 12, 5, base)
            c.rect(8, 21, 12, 1, WHITE)  # shoulder stripe
            c.rect(13, 22, 2, 3, WHITE)  # number "1"
        elif iid == "shirt_kung_fu_vest":
            c.rect(8, 21, 12, 5, base)
            c.rect(11, 21, 6, 4, WHITE)  # open V chest
            c.rect(10, 21, 1, 4, gold)   # gold trim
            c.rect(17, 21, 1, 4, gold)
            c.rect(8, 24, 12, 2, gold)   # gold waist sash
            c.rect(13, 24, 2, 2, red_dk)
        elif iid == "shirt_astronaut_suit":
            c.rect(8, 21, 12, 5, base)
            c.rect(8, 21, 12, 1, hex_rgba("#3888E8"))  # blue collar
            c.rect(11, 22, 6, 2, hex_rgba("#7A8FA6"))  # chest control box
            c.set(12, 22, red)
            c.set(15, 22, hex_rgba("#5CD64B"))
            c.rect(8, 25, 12, 1, hex_rgba("#D84040"))  # red belt

    # ---- BOTTOMS (10) — fitted cleanly to hips/legs x=8..19, y=26..29 ----
    elif cat == "bottoms":
        if iid == "pants_jeans":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 2, base)
            c.rect(15, 28, 4, 2, base)
            c.rect(8, 26, 12, 1, dk)
            c.set(10, 27, gold)  # pocket rivets
            c.set(17, 27, gold)
        elif iid == "pants_shorts":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 1, dk)
            c.rect(15, 28, 4, 1, dk)
            c.rect(8, 26, 12, 1, hi)
        elif iid == "pants_track_pants":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 2, base)
            c.rect(15, 28, 4, 2, base)
            c.rect(9, 26, 1, 4, WHITE)   # side sport stripes!
            c.rect(18, 26, 1, 4, WHITE)
        elif iid == "pants_kilt":
            c.rect(8, 26, 12, 3, base)
            for kx in range(9, 19, 3):
                c.rect(kx, 26, 1, 3, red)
            c.rect(8, 27, 12, 1, gold)  # tartan plaid!
        elif iid == "pants_swim_trunks":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 1, base)
            c.rect(15, 28, 4, 1, base)
            c.rect(8, 26, 12, 1, WHITE)  # drawstring waist
            c.rect(10, 27, 2, 1, gold)
            c.rect(16, 27, 2, 1, gold)
        elif iid == "pants_cargo_pants":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 2, base)
            c.rect(15, 28, 4, 2, base)
            c.rect(8, 27, 2, 2, dk)   # cargo side pockets
            c.rect(18, 27, 2, 2, dk)
        elif iid == "pants_tutu":
            c.rect(7, 26, 14, 2, base)
            c.rect(6, 27, 16, 2, hi)  # frilly skirt flare!
            for tx in range(7, 21, 2):
                c.set(tx, 28, base)
        elif iid == "pants_golden_pants":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 2, base)
            c.rect(15, 28, 4, 2, base)
            c.rect(9, 26, 3, 1, WHITE)  # gold gleam!
            c.rect(15, 27, 2, 1, hi)
        elif iid == "pants_kung_fu_shorts":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 1, dk)
            c.rect(15, 28, 4, 1, dk)
            c.rect(8, 25, 12, 1, red)   # red kung fu waist sash!
            c.rect(13, 25, 2, 2, gold)
            c.rect(10, 27, 3, 1, hi)    # stitched patch
        elif iid == "pants_pajama_pants":
            c.rect(8, 26, 12, 2, base)
            c.rect(9, 28, 4, 2, base)
            c.rect(15, 28, 4, 2, base)
            c.set(10, 27, gold)  # tiny stars
            c.set(14, 26, WHITE)
            c.set(17, 28, gold)

    # ---- ACCESSORIES (14) — anatomically fitted per item type! ----
    elif cat == "accessory":
        if iid == "acc_sunglasses":
            # Sits right over Panda's eyes (y=12..15, left x=6..11, right x=16..21)!
            c.rect(6, 13, 6, 3, base)
            c.rect(16, 13, 6, 3, base)
            c.rect(12, 13, 4, 1, base)  # bridge
            c.rect(7, 13, 2, 1, hex_rgba("#7EC8FF"))  # cool lens reflection
            c.rect(17, 13, 2, 1, hex_rgba("#7EC8FF"))
        elif iid == "acc_scarf":
            # Wraps warmly around Panda's neck (y=20..22) with hanging end!
            c.rect(8, 20, 12, 2, base)
            c.rect(9, 20, 10, 1, hi)
            c.rect(16, 22, 3, 4, base)
            c.rect(16, 23, 3, 1, gold)  # stripe
            c.rect(16, 25, 3, 1, dk)
        elif iid == "acc_bow_tie":
            # Centered right at Panda's neck (x=11..16, y=20..22)!
            c.rect(11, 20, 2, 3, base)
            c.rect(15, 20, 2, 3, base)
            c.rect(13, 21, 2, 1, hi)
        elif iid == "acc_medal":
            # Gold medal hanging on red ribbon around neck onto chest!
            c.line(11, 20, 13, 23, red)
            c.line(16, 20, 14, 23, red)
            c.ellipse(13.5, 24.0, 1.8, 1.8, gold)
            c.set(13, 23, WHITE)
        elif iid == "acc_backpack":
            # Rendered BEHIND panda peeking cleanly on both sides!
            c.rect(4, 19, 20, 7, base)
            c.rect(5, 18, 18, 2, hi)
            c.rect(5, 23, 18, 2, dk)
        elif iid == "acc_angel_wings":
            # Rendered BEHIND panda — feathered white wings spreading left & right!
            for side in (-1, 1):
                cx = 13.5
                for step in range(5):
                    wx = int(cx + side * (7 + step))
                    wy = 16 + step
                    c.rect(wx, wy, 2, 6 - step // 2, WHITE if step % 2 == 0 else CREAM)
                    c.set(wx, wy, hex_rgba("#D6EEFF"))
        elif iid == "acc_super_cape":
            # Rendered BEHIND panda — flowing crimson superhero cape!
            c.rect(6, 20, 16, 3, base)
            c.rect(5, 23, 18, 4, base)
            c.rect(4, 27, 20, 3, dk)
            c.rect(6, 20, 16, 1, gold)
        elif iid == "acc_katana":
            # Held cleanly in right paw (x=21..26, angling upward!)
            c.line(21, 23, 26, 12, hex_rgba("#DCE6F0"))
            c.line(22, 23, 26, 14, WHITE)
            c.rect(20, 22, 3, 1, gold)  # tsuba guard
            c.rect(20, 23, 2, 3, hex_rgba("#2B2336"))  # hilt
        elif iid == "acc_magic_wand":
            c.line(21, 24, 25, 15, base)
            c.rect(24, 13, 3, 3, gold)  # glowing star tip!
            c.set(25, 14, WHITE)
        elif iid == "acc_lightsaber_toy":
            c.rect(21, 22, 2, 4, hex_rgba("#8A96A8"))  # metallic hilt
            c.rect(21, 10, 2, 12, base)  # glowing cyan blade!
            c.rect(21, 11, 1, 10, WHITE)
        elif iid == "acc_guitar":
            # Acoustic guitar slung diagonally across front/side!
            c.ellipse(21, 24, 3.0, 3.2, base)
            c.ellipse(21, 24, 1.2, 1.2, dk)
            c.line(21, 21, 25, 14, hi)
            c.rect(24, 13, 2, 2, dk)
        elif iid == "acc_shield":
            # Knight shield held on right side!
            c.rect(19, 20, 6, 5, base)
            c.rect(20, 25, 4, 2, dk)
            c.rect(21, 21, 2, 4, gold)  # emblem stripe
            c.rect(20, 22, 4, 1, gold)
        elif iid == "acc_balloon":
            # Floating red balloon held on string from right paw!
            c.line(21, 22, 24, 13, CREAM)
            c.ellipse(24, 9, 3.0, 3.6, base)
            c.set(23, 7, WHITE)
        elif iid == "acc_skateboard":
            # Cute mini skateboard tucked under feet!
            c.rect(6, 29, 16, 2, base)
            c.rect(7, 29, 14, 1, hi)
            c.rect(8, 31, 2, 1, gold)
            c.rect(18, 31, 2, 1, gold)

    c.outline(INK)
    return c


def crop_to_icon_16(worn_canvas):
    """Center the non-transparent bounding box of a wearable into a crisp 16x16 drawer icon."""
    xs = [x for y in range(worn_canvas.h) for x in range(worn_canvas.w) if worn_canvas.get(x, y)[3] != 0]
    ys = [y for y in range(worn_canvas.h) for x in range(worn_canvas.w) if worn_canvas.get(x, y)[3] != 0]
    if not xs:
        return Canvas(16, 16)
    x0, x1 = min(xs), max(xs)
    y0, y1 = min(ys), max(ys)
    bw, bh = x1 - x0 + 1, y1 - y0 + 1
    out = Canvas(16, 16)
    if bw <= 16 and bh <= 16:
        ox = (16 - bw) // 2
        oy = (16 - bh) // 2
        for y in range(bh):
            for x in range(bw):
                out.set(ox + x, oy + y, worn_canvas.get(x0 + x, y0 + y))
    else:
        # Nearest-neighbor crisp fit into 14x14 centered in 16x16
        scale = min(14.0 / bw, 14.0 / bh)
        nw = max(1, int(round(bw * scale)))
        nh = max(1, int(round(bh * scale)))
        ox = (16 - nw) // 2
        oy = (16 - nh) // 2
        for y in range(nh):
            for x in range(nw):
                sx = x0 + min(bw - 1, int(x / scale))
                sy = y0 + min(bh - 1, int(y / scale))
                out.set(ox + x, oy + y, worn_canvas.get(sx, sy))
    return out


# =============================================================================
# 2. ALL 201 FOODS — CRISP 16x16 MAPLESTORY-STYLE PIXEL ICONS
# =============================================================================

FOOD_SHAPES = {
    # Exact recognizable pixel silhouettes by keyword/family
    "round_fruit": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 8.5, 4.6, 4.4, col),
        c.ellipse(6.5, 7.2, 2.0, 1.8, hi),
        c.rect(7, 3, 1, 2, hex_rgba("#7A4A24")),
        c.rect(8, 3, 3, 2, acc),
    ),
    "citrus": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 8.2, 4.8, 4.6, col),
        c.ellipse(6.5, 7.0, 2.2, 1.8, hi),
        c.set(8, 3, hex_rgba("#4CA84E")),
        c.set(9, 3, hex_rgba("#6CD45E")),
        c.set(10, 9, dk), c.set(6, 10, dk),
    ),
    "berry": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 8.5, 4.0, 4.4, col),
        c.rect(5, 4, 6, 2, hex_rgba("#4CA84E")),
        c.set(6, 7, hi), c.set(9, 8, hi), c.set(7, 10, hi),
    ),
    "long_fruit": lambda c, col, hi, dk, acc: (
        c.line(4, 11, 11, 4, col),
        c.line(5, 11, 11, 5, col),
        c.line(5, 10, 10, 5, hi),
        c.rect(11, 3, 2, 2, acc),
    ),
    "slice": lambda c, col, hi, dk, acc: (
        [c.rect(8 - i, 3 + i, i * 2 + 1, 1, col) for i in range(1, 6)],
        c.rect(3, 9, 11, 2, acc),
        c.rect(3, 11, 11, 1, dk),
        c.set(7, 6, hi), c.set(9, 7, hi),
    ),
    "leafy": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 7.5, 4.5, 4.0, col),
        c.ellipse(6.0, 6.5, 2.5, 2.2, hi),
        c.ellipse(9.5, 8.0, 2.4, 2.2, dk),
        c.rect(7, 11, 2, 2, CREAM),
    ),
    "bowl": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 6.5, 4.6, 2.4, col),
        c.rect(3, 7, 10, 4, acc),
        c.rect(4, 11, 8, 2, shade_col(acc, 0.72)),
        c.rect(5, 6, 4, 1, hi),
        c.set(6, 4, WHITE), c.set(9, 3, WHITE),  # steam!
    ),
    "burger": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 5.5, 4.8, 2.4, col),
        c.rect(3, 7, 10, 1, hex_rgba("#5CD64B")),  # lettuce
        c.rect(3, 8, 10, 2, dk),                   # patty
        c.rect(3, 10, 10, 2, col),                 # bottom bun
        c.set(6, 4, WHITE), c.set(9, 4, WHITE),
    ),
    "cake": lambda c, col, hi, dk, acc: (
        c.rect(3, 6, 10, 6, col),
        c.rect(3, 6, 10, 2, WHITE),  # frosting
        c.rect(3, 9, 10, 1, acc),    # filling stripe
        c.rect(7, 3, 2, 3, hex_rgba("#FF6E91")),  # candle/cherry
        c.set(7, 2, hex_rgba("#FFD84D")),
    ),
    "drink": lambda c, col, hi, dk, acc: (
        c.rect(5, 5, 6, 8, col),
        c.rect(6, 6, 2, 6, hi),
        c.rect(4, 4, 8, 2, WHITE),
        c.line(8, 2, 9, 5, acc),  # straw!
    ),
    "sushi": lambda c, col, hi, dk, acc: (
        c.rect(3, 6, 10, 6, WHITE),
        c.rect(3, 5, 10, 3, col),
        c.rect(6, 5, 4, 7, FUR_DARK),  # nori band
        c.rect(4, 6, 2, 1, hi),
    ),
    "dumpling": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 9.0, 5.0, 3.2, col),
        c.ellipse(7.5, 7.5, 3.6, 2.0, hi),
        c.set(6, 6, dk), c.set(8, 6, dk), c.set(10, 6, dk),  # pleats!
    ),
    "candy": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 7.5, 3.6, 3.6, col),
        c.ellipse(6.5, 6.5, 1.5, 1.5, hi),
        c.rect(2, 6, 2, 3, acc),
        c.rect(12, 6, 2, 3, acc),
    ),
    "bar": lambda c, col, hi, dk, acc: (
        c.rect(4, 3, 8, 10, col),
        c.rect(4, 8, 8, 5, acc),  # wrapper
        c.rect(5, 4, 2, 3, hi),
        c.rect(8, 4, 3, 1, dk),
    ),
    "bread": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 8.0, 5.2, 3.5, col),
        c.rect(4, 8, 8, 3, dk),
        c.rect(5, 6, 5, 1, hi),
        c.set(6, 7, acc), c.set(9, 7, acc),
    ),
    "skewer": lambda c, col, hi, dk, acc: (
        c.line(3, 12, 12, 3, hex_rgba("#D8B07A")),
        c.ellipse(6, 9, 2.0, 2.0, col),
        c.ellipse(8.5, 6.5, 2.0, 2.0, acc),
        c.ellipse(10.5, 4.5, 1.8, 1.8, hi),
    ),
    "meat": lambda c, col, hi, dk, acc: (
        c.ellipse(6.8, 7.5, 4.2, 3.4, col),
        c.ellipse(6.0, 6.8, 1.8, 1.4, hi),
        c.rect(10, 9, 3, 2, WHITE),  # bone!
        c.set(12, 8, WHITE), c.set(12, 11, WHITE),
    ),
    "donut": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 8.0, 4.8, 4.6, col),
        c.ellipse(7.5, 7.5, 4.4, 3.8, acc),  # icing
        c.ellipse(7.5, 8.0, 1.6, 1.5, TRANSPARENT),  # hole!
        c.set(6, 6, WHITE), c.set(9, 6, hex_rgba("#FFD84D")), c.set(10, 9, hex_rgba("#6EF2D6")),
    ),
    "icecream": lambda c, col, hi, dk, acc: (
        c.ellipse(7.5, 5.5, 3.6, 3.2, col),
        c.ellipse(6.5, 4.5, 1.5, 1.3, hi),
        c.rect(5, 8, 6, 2, acc),
        c.rect(6, 10, 4, 2, acc),
        c.rect(7, 12, 2, 2, shade_col(acc, 0.8)),
    ),
    "star": lambda c, col, hi, dk, acc: (
        c.rect(7, 3, 2, 10, col),
        c.rect(3, 7, 10, 2, col),
        c.rect(5, 5, 6, 6, col),
        c.rect(6, 6, 3, 3, hi),
        c.set(6, 6, WHITE),
    ),
}


def classify_food(fid):
    n = fid.replace("food_", "")
    # Explicit color + shape mapping so every single food is distinct & appetizing!
    rules = [
        (["golden_apple"], "round_fruit", "#F5C644", "#5CD64B"),
        (["green_apple"], "round_fruit", "#6CE048", "#3CA828"),
        (["apple", "pomegranate", "tomato", "beetroot"], "round_fruit", "#E84135", "#4CA84E"),
        (["pear", "fig"], "round_fruit", "#B8D848", "#4CA84E"),
        (["orange", "persimmon", "grapefruit", "apricot", "pumpkin"], "citrus", "#FF9233", "#4CA84E"),
        (["lemon", "passion_fruit"], "citrus", "#FFE047", "#4CA84E"),
        (["lime", "kiwi", "olive", "avocado"], "citrus", "#6AD448", "#3B7A28"),
        (["banana", "corn", "sweet_corn"], "long_fruit", "#FFE052", "#68B844"),
        (["carrot", "radish"], "long_fruit", "#FF7F2A", "#4CA84E"),
        (["chili_pepper", "dragon_pepper"], "long_fruit", "#E82C2C", "#4CA84E"),
        (["cucumber", "zucchini", "asparagus", "celery", "leek", "pea_pod", "edamame"], "long_fruit", "#52BD48", "#8CE86E"),
        (["eggplant"], "long_fruit", "#7A3EC8", "#4CA84E"),
        (["strawberry", "raspberry", "cherries", "cranberries", "lychee"], "berry", "#F0385A", "#4CA84E"),
        (["blueberries", "blackberry", "grapes", "raisins", "crystal_berry"], "berry", "#5B6BF0", "#9AD8FF"),
        (["peach", "plum", "mango", "papaya"], "round_fruit", "#FF9E6E", "#FF6E91"),
        (["watermelon", "dragon_fruit", "melon"], "slice", "#FF4C68", "#4CA84E"),
        (["pineapple"], "berry", "#F5C644", "#4CA84E"),
        (["coconut"], "round_fruit", "#8C5A34", "#FFFDF7"),
        (["lettuce", "broccoli", "spinach", "cabbage", "kale", "bok_choy", "artichoke", "salad"], "leafy", "#52C448", "#8CE86E"),
        (["cauliflower", "garlic", "onion", "turnip"], "leafy", "#F5EFE0", "#C8B8A8"),
        (["mushroom"], "round_fruit", "#E84135", "#FFFDF7"),
        (["potato", "peanuts", "beans", "chestnut", "ginger_root", "date", "yam", "sweet_potato"], "bread", "#C78C52", "#8C5A34"),
        (["bell_pepper"], "round_fruit", "#48C448", "#FFE052"),
        (["pizza", "pie", "apple_pie", "meat_pie", "cheesecake", "shortcake", "tiramisu", "cheese", "moon_cheese", "quesadilla", "nachos"], "slice", "#F5C644", "#E85A38"),
        (["burger", "sandwich", "grilled_cheese", "taco"], "burger", "#E09A48", "#E84135"),
        (["bread", "croissant", "baguette", "flatbread", "pretzel", "bagel", "waffle", "toast", "french_toast", "cloud_bread", "churro", "cinnamon_roll", "crackers", "rice_cracker", "fortune_cookie"], "bread", "#E0A458", "#B5722A"),
        (["pancakes", "pancake_stack"], "cake", "#E8A84C", "#A85A1E"),
        (["donut", "macaron"], "donut", "#E0A458", "#FF85B3"),
        (["birthday_cake", "rainbow_cake", "cupcake", "muffin", "custard", "pudding", "jelly"], "cake", "#FF9EB5", "#FFE052"),
        (["chocolate_bar", "brownie", "granola_bar"], "bar", "#6E3B24", "#D93829"),
        (["candy", "gummy_bears", "marshmallow", "toffee", "caramel", "lollipop", "cotton_candy"], "candy", "#FF70A6", "#6EF2D6"),
        (["soft_serve", "shaved_ice", "ice_cream"], "icecream", "#FF9EC4", "#E0A458"),
        (["milk", "yogurt", "tea", "juice_box", "bubble_tea", "coconut_water", "smoothie", "honey_pot", "canned_soup"], "drink", "#8AD8FF", "#FF85B3"),
        (["sushi", "onigiri", "rice_ball", "seaweed_snack", "bento", "royal_feast"], "sushi", "#FF6B4A", "#241C29"),
        (["dumpling", "dumplings", "gyoza", "bao_bun", "pierogi", "empanada", "ninja_dumpling", "tamale", "burrito", "spring_roll"], "dumpling", "#FFF5DC", "#D4B890"),
        (["ramen", "udon", "pho", "pad_thai", "spaghetti", "lasagna", "curry_rice", "rice_bowl", "fried_rice", "risotto", "hot_pot", "paella", "fondue", "cereal", "oatmeal", "quinoa_bowl", "noodle_box", "thunder_noodles", "mac_and_cheese", "popcorn"], "bowl", "#FFD452", "#E04838"),
        (["oden", "dango", "mochi", "kebab", "corn_dog", "hot_dog", "fried_shrimp", "tempura", "fish_sticks", "cheese_stick", "fries"], "skewer", "#FF8FB3", "#7AE868"),
        (["meatball", "drumstick", "steak", "bacon", "chicken_nuggets", "falafel"], "meat", "#C85A34", "#FFFDF7"),
        (["egg", "omelette", "butter", "fish_cake", "mooncake", "tofu", "cookie", "pretzel_bites"], "round_fruit", "#FFE066", "#FFFFFF"),
        (["starfruit", "star_candy"], "star", "#FFD84D", "#FFFDF7"),
    ]
    for keys, shape, col, acc in rules:
        if any(k == n for k in keys):
            return shape, col, acc
    for keys, shape, col, acc in rules:
        if any(k in n for k in keys):
            return shape, col, acc
    return "round_fruit", "#FF9E6E", "#4CA84E"


def draw_food_icon(item):
    shape, col_hex, acc_hex = classify_food(item["id"])
    # Subtle deterministic hue variation per food id so similar foods still look distinct!
    col = hex_rgba(col_hex)
    acc = hex_rgba(acc_hex)
    if "rainbow" in item["id"]:
        acc = hex_rgba("#6EF2D6")
    elif "thunder" in item["id"]:
        acc = hex_rgba("#FFE052")
    elif "ninja" in item["id"]:
        acc = hex_rgba("#3C3447")
    elif "cloud" in item["id"]:
        col = hex_rgba("#EBF6FF")
    hi = shade_col(col, 1.38)
    dk = shade_col(col, 0.70)
    c = Canvas(16, 16)
    FOOD_SHAPES[shape](c, col, hi, dk, acc)
    c.outline(INK)
    return c


# =============================================================================
# 3. ALL 76 TRICKS — CRISP 16x16 MAPLESTORY ACTION ICONS
# =============================================================================

def draw_trick_icon(item):
    aid = item["id"].replace("act_", "")
    motion = item.get("motion", "jump")
    c = Canvas(16, 16)

    # Color theme by trick vibe
    if any(k in aid for k in ("fart", "barf", "burp", "sneeze", "drool", "nose", "raspberry", "hiccup")):
        bg = hex_rgba("#8AE868") if "rainbow" not in aid else hex_rgba("#FF85B3")
        fg = hex_rgba("#D8FFB8")
    elif any(k in aid for k in ("kung_fu", "karate", "crane", "tiger", "dragon", "drunken", "flying", "nunchuck", "ninja", "meditate", "shaolin", "iron_fist", "fire", "lightning", "thunder")):
        bg = hex_rgba("#FF6B3D")
        fg = hex_rgba("#FFD84D")
    elif any(k in aid for k in ("disco", "robot", "floss", "breakdance", "ballet", "conga", "chicken", "worm", "hula", "tap", "moonwalk", "sing", "air_guitar")):
        bg = hex_rgba("#A86BFF")
        fg = hex_rgba("#7EE8FF")
    elif any(k in aid for k in ("float", "levitate", "teleport", "supernova", "black_hole", "clone")):
        bg = hex_rgba("#4A90F0")
        fg = hex_rgba("#FFE066")
    else:
        bg = hex_rgba("#FFAA3B")
        fg = hex_rgba("#FFF5B8")

    hi = shade_col(bg, 1.3)
    dk = shade_col(bg, 0.7)

    # Distinct MapleStory-style mini action emblems!
    if "fart" in aid or "zoomies" in aid or "vanish" in aid:
        # Comic puff cloud!
        c.ellipse(6.5, 8.5, 3.6, 3.2, bg)
        c.ellipse(10.0, 7.5, 2.8, 2.5, hi)
        c.ellipse(9.0, 10.0, 2.4, 2.0, bg)
        c.line(2, 7, 4, 7, fg)
        c.line(2, 10, 4, 10, fg)
    elif "kick" in aid or "punch" in aid or "fist" in aid or "chop" in aid or "claw" in aid or "supernova" in aid:
        # Starburst comic POW impact!
        c.ellipse(7.5, 7.5, 4.0, 4.0, bg)
        for dx, dy in [(-5, 0), (5, 0), (0, -5), (0, 5), (-4, -4), (4, -4), (-4, 4), (4, 4)]:
            c.line(7.5, 7.5, 7.5 + dx, 7.5 + dy, fg)
        c.ellipse(7.5, 7.5, 2.2, 2.2, WHITE)
    elif "fire" in aid or "dragon" in aid:
        # Pixel flame!
        c.ellipse(7.5, 9.5, 4.0, 3.5, hex_rgba("#FF522B"))
        c.ellipse(7.5, 7.0, 2.8, 3.2, hex_rgba("#FF9E2B"))
        c.ellipse(7.5, 10.0, 2.0, 2.2, hex_rgba("#FFF075"))
        c.rect(7, 3, 2, 2, hex_rgba("#FF522B"))
    elif "lightning" in aid or "thunder" in aid or "nunchuck" in aid:
        # Electric lightning bolt!
        c.line(9, 2, 5, 8, fg)
        c.line(10, 2, 6, 8, fg)
        c.rect(5, 7, 6, 2, fg)
        c.line(10, 8, 6, 13, fg)
        c.line(9, 8, 5, 13, WHITE)
    elif "sing" in aid or "shake" in aid or "conga" in aid or "disco" in aid or "guitar" in aid:
        # Musical note!
        c.rect(9, 3, 2, 8, bg)
        c.rect(9, 3, 4, 2, hi)
        c.ellipse(7.5, 11.0, 2.4, 2.0, bg)
        c.set(7, 10, WHITE)
    elif "kiss" in aid or "hula" in aid or "ballet" in aid:
        # Cute pixel heart!
        c.ellipse(5.5, 6.5, 2.4, 2.4, hex_rgba("#FF5C8D"))
        c.ellipse(9.5, 6.5, 2.4, 2.4, hex_rgba("#FF5C8D"))
        for r in range(5):
            c.rect(4 + r, 8 + r, 8 - r * 2, 1, hex_rgba("#FF5C8D"))
        c.set(5, 5, WHITE)
    elif "snore" in aid or "yawn" in aid or "faint" in aid or "play_dead" in aid:
        # Sleepy Zzz!
        c.rect(4, 4, 5, 1, bg); c.line(8, 5, 4, 8, bg); c.rect(4, 8, 5, 1, bg)
        c.rect(8, 9, 4, 1, hi); c.line(11, 10, 8, 12, hi); c.rect(8, 12, 4, 1, hi)
    elif motion in ("jump", "flip", "bounce", "grow"):
        # Upward spring arrow + sparkle!
        c.rect(6, 6, 4, 7, bg)
        for r in range(4):
            c.rect(7 - r, 2 + r, 2 + r * 2, 1, hi)
        c.set(3, 4, fg); c.set(12, 4, fg)
    elif motion in ("spin", "wiggle", "dash"):
        # Swirl / speed spiral!
        c.ellipse(7.5, 7.5, 4.8, 4.8, bg)
        c.ellipse(7.5, 7.5, 2.8, 2.8, TRANSPARENT)
        c.rect(7, 3, 4, 2, hi)
        c.ellipse(7.5, 7.5, 1.5, 1.5, fg)
    elif motion in ("float", "shrink"):
        # Glowing magic sparkle!
        c.rect(7, 2, 2, 12, fg)
        c.rect(2, 7, 12, 2, fg)
        c.rect(5, 5, 6, 6, bg)
        c.rect(6, 6, 4, 4, WHITE)
    else:
        # Cute mini panda paw emblem!
        c.ellipse(7.5, 9.5, 3.6, 2.8, bg)
        c.ellipse(4.5, 5.5, 1.4, 1.4, hi)
        c.ellipse(7.5, 4.5, 1.4, 1.4, hi)
        c.ellipse(10.5, 5.5, 1.4, 1.4, hi)
        c.ellipse(7.5, 9.5, 1.8, 1.3, fg)

    c.outline(INK)
    return c


# =============================================================================
# 4. VISUAL VERIFICATION CONTACT SHEETS
# =============================================================================

def render_panda_with_wearable(worn, is_back):
    """Compose the 22x27 Panda + 28x32 fitted wearable onto a 28x32 check tile."""
    tile = Canvas(28, 32)
    # Soft studio background
    tile.rect(0, 0, 28, 32, (242, 238, 228, 255))
    tile.rect(0, 30, 28, 2, (218, 210, 196, 255))

    if is_back:
        tile.blit(worn, 0, 0)

    # Panda sits at (PAD_X=3, PAD_Y=5), top = 1 -> y = 6
    tile.grid(PANDA_BODY, PANDA_PAL, 3 + 3, 5 + 16)
    tile.grid(PANDA_ARM, PANDA_PAL, 3 + 2, 5 + 17)
    tile.grid(PANDA_ARM, PANDA_PAL, 3 + 16, 5 + 17)
    tile.grid(PANDA_HEAD, PANDA_PAL, 3 + 0, 5 + 1)

    if not is_back:
        tile.blit(worn, 0, 0)
    return tile


def make_contact_sheet(tiles, cols, scale=4):
    rows = math.ceil(len(tiles) / cols)
    tw, th = tiles[0].w, tiles[0].h
    pad = 2
    cw = cols * (tw + pad) + pad
    ch = rows * (th + pad) + pad
    sheet = Canvas(cw, ch)
    sheet.rect(0, 0, cw, ch, (36, 28, 41, 255))
    for i, t in enumerate(tiles):
        r, col = divmod(i, cols)
        sheet.blit(t, pad + col * (tw + pad), pad + r * (th + pad))
    # Nearest-neighbor upscale for easy visual inspection
    up = Canvas(cw * scale, ch * scale)
    for y in range(ch):
        for x in range(cw):
            c = sheet.get(x, y)
            for dy in range(scale):
                for dx in range(scale):
                    up.set(x * scale + dx, y * scale + dy, c)
    return up


def main():
    data = json.loads(CATALOG_PATH.read_text())
    items = data["items"]
    existing_ids = {x["id"] for x in items}

    # Add the 8 new wearables idempotently to reach exactly 50 wearables
    for nw in NEW_WEARABLES:
        if nw["id"] not in existing_ids:
            items.append(dict(nw))
            existing_ids.add(nw["id"])

    # Ensure Assets.xcassets/Sprites folder exists with Contents.json
    ASSETS_SPRITES.mkdir(parents=True, exist_ok=True)
    (ASSETS_SPRITES / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n")

    # Icons drawn by hand afterwards; never overwritten here.
    HAND_DRAWN_ICONS = {"item_acc_sunglasses", "item_act_rocket", "item_act_palm_strike", "item_act_high_kick", "item_act_flying_kick", "item_act_laser", "item_act_piano", "item_act_art", "item_act_detector", "item_act_dance"}

    wearable_cats = {"headgear", "shirt", "bottoms", "accessory"}
    wearable_tiles = []
    food_tiles = []
    trick_tiles = []

    counts = {"wearable": 0, "food": 0, "action": 0}
    for item in items:
        cat = item["category"]
        iid = item["id"]
        sprite_name = f"item_{iid}"

        if cat in wearable_cats:
            worn = draw_worn_wearable(item)
            icon = crop_to_icon_16(worn)
            write_imageset(f"worn_{iid}", worn)
            if sprite_name not in HAND_DRAWN_ICONS:
                write_imageset(sprite_name, icon)
            item["sprite"] = sprite_name
            wearable_tiles.append(render_panda_with_wearable(worn, iid in BACK_ACCESSORIES))
            counts["wearable"] += 1
        elif cat == "food":
            icon = draw_food_icon(item)
            write_imageset(sprite_name, icon)
            item["sprite"] = sprite_name
            food_tiles.append(icon)
            counts["food"] += 1
        elif cat == "action":
            icon = draw_trick_icon(item)
            if sprite_name not in HAND_DRAWN_ICONS:
                write_imageset(sprite_name, icon)
            item["sprite"] = sprite_name
            trick_tiles.append(icon)
            counts["action"] += 1

    # Save updated Catalog.json
    CATALOG_PATH.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")

    # Save visual verification contact sheets in tools/
    make_contact_sheet(wearable_tiles, cols=10, scale=4).save(ROOT / "tools" / "wearable_fit_sheet.png")
    make_contact_sheet(food_tiles[:60], cols=12, scale=4).save(ROOT / "tools" / "foods_sample_sheet.png")
    make_contact_sheet(trick_tiles, cols=12, scale=4).save(ROOT / "tools" / "tricks_sheet.png")

    print(f"Generated {counts['wearable']} wearables (icons + fitted worn overlays), {counts['food']} foods, {counts['action']} tricks!")


if __name__ == "__main__":
    main()
