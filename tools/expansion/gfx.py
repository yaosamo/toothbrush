"""Shared pixel-art canvas and PNG/imageset helpers for BrushWatch expansion."""
import json
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
CATALOG_PATH = ROOT / "BrushWatch" / "Data" / "Catalog.json"
ASSETS_DIR = ROOT / "BrushWatch" / "Assets.xcassets"
ASSETS_SPRITES = ASSETS_DIR / "Sprites"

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


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def shade(c, factor):
    r, g, b, a = c
    if factor > 1.0:
        f = factor - 1.0
        return (
            min(255, int(r + (255 - r) * f)),
            min(255, int(g + (255 - g) * f)),
            min(255, int(b + (255 - b) * f)),
            a,
        )
    return (max(0, int(r * factor)), max(0, int(g * factor)), max(0, int(b * factor)), a)


def blend(bg, fg):
    fa = fg[3] / 255.0
    if fa >= 1.0:
        return fg
    if fa <= 0.0:
        return bg
    inv = 1.0 - fa
    return (
        int(fg[0] * fa + bg[0] * inv),
        int(fg[1] * fa + bg[1] * inv),
        int(fg[2] * fa + bg[2] * inv),
        min(255, int(fg[3] + bg[3] * inv)),
    )


def write_png(path, width, height, pixels):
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
            if col[3] == 255 or col[3] == 0:
                self.px[iy * self.w + ix] = col
            else:
                self.px[iy * self.w + ix] = blend(self.px[iy * self.w + ix], col)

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
        x0, y0, x1, y1 = int(x0), int(y0), int(x1), int(y1)
        dx = abs(x1 - x0)
        dy = abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx - dy
        x, y = x0, y0
        while True:
            self.set(x, y, col)
            if x == x1 and y == y1:
                break
            e2 = 2 * err
            if e2 > -dy:
                err -= dy
                x += sx
            if e2 < dx:
                err += dx
                y += sy

    def poly(self, pts, col):
        if not pts:
            return
        min_y = max(0, int(min(p[1] for p in pts)))
        max_y = min(self.h - 1, int(max(p[1] for p in pts)))
        n = len(pts)
        for y in range(min_y, max_y + 1):
            xs = []
            for i in range(n):
                x1, y1 = pts[i]
                x2, y2 = pts[(i + 1) % n]
                if (y1 <= y < y2) or (y2 <= y < y1):
                    xs.append(x1 + (y - y1) * (x2 - x1) / (y2 - y1))
            xs.sort()
            for i in range(0, len(xs) - 1, 2):
                for x in range(int(math.ceil(xs[i])), int(math.floor(xs[i + 1])) + 1):
                    self.set(x, y, col)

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


def crop_to_icon_16(worn):
    """Crop a 28x32 worn sprite's non-transparent bounds and center-fit into a crisp 16x16 icon."""
    xs, ys = [], []
    for y in range(worn.h):
        for x in range(worn.w):
            if worn.get(x, y)[3] != 0:
                xs.append(x)
                ys.append(y)
    if not xs:
        return Canvas(16, 16)
    x0, x1 = min(xs), max(xs)
    y0, y1 = min(ys), max(ys)
    bw, bh = x1 - x0 + 1, y1 - y0 + 1
    icon = Canvas(16, 16)
    if bw <= 16 and bh <= 16:
        ox = (16 - bw) // 2
        oy = (16 - bh) // 2
        for y in range(bh):
            for x in range(bw):
                c = worn.get(x0 + x, y0 + y)
                if c[3] != 0:
                    icon.set(ox + x, oy + y, c)
    else:
        scale = max(bw / 15.0, bh / 15.0)
        nw = max(1, int(round(bw / scale)))
        nh = max(1, int(round(bh / scale)))
        ox = (16 - nw) // 2
        oy = (16 - nh) // 2
        for y in range(nh):
            for x in range(nw):
                sx = min(x1, x0 + int(x * scale))
                sy = min(y1, y0 + int(y * scale))
                c = worn.get(sx, sy)
                if c[3] != 0:
                    icon.set(ox + x, oy + y, c)
    return icon


def write_sprite_imageset(name, canvas):
    folder = ASSETS_SPRITES / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    canvas.save(folder / f"{name}.png")
    contents = {
        "images": [{"filename": f"{name}.png", "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def write_bg_imageset(name, canvas):
    folder = ASSETS_DIR / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    canvas.save(folder / f"{name}.png")
    contents = {
        "images": [{"idiom": "universal", "filename": f"{name}.png", "scale": "1x"}],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def render_panda_base():
    tile = Canvas(28, 32)
    tile.grid(PANDA_BODY, PANDA_PAL, 3 + 3, 5 + 16)
    tile.grid(PANDA_ARM, PANDA_PAL, 3 + 2, 5 + 17)
    tile.grid(PANDA_ARM, PANDA_PAL, 3 + 16, 5 + 17)
    tile.grid(PANDA_HEAD, PANDA_PAL, 3 + 0, 5 + 1)
    return tile
