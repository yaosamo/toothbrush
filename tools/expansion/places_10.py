"""10 brand-new 192x340 pixel-art places (horizon/floor at y=180 = 53% height)."""
import math
import random
from .gfx import Canvas, hex_rgba, shade, WHITE

PLACES_10 = [
    {"id": "loc_moon", "name": "Moon Surface", "category": "location", "rarity": "epic", "glyph": "🌕", "color": "#8D99AE", "sprite": "bg_moon"},
    {"id": "loc_volcano", "name": "Volcano Lair", "category": "location", "rarity": "epic", "glyph": "🌋", "color": "#D94E28", "sprite": "bg_volcano"},
    {"id": "loc_underwater", "name": "Coral Reef", "category": "location", "rarity": "rare", "glyph": "🐠", "color": "#1CA3B8", "sprite": "bg_underwater"},
    {"id": "loc_candy", "name": "Candy Land", "category": "location", "rarity": "rare", "glyph": "🍭", "color": "#FF9BC0", "sprite": "bg_candy"},
    {"id": "loc_pirate_ship", "name": "Pirate Deck", "category": "location", "rarity": "rare", "glyph": "🏴‍☠️", "color": "#8C5830", "sprite": "bg_pirate_ship"},
    {"id": "loc_arcade", "name": "Retro Arcade", "category": "location", "rarity": "epic", "glyph": "🕹️", "color": "#4E2A84", "sprite": "bg_arcade"},
    {"id": "loc_winter", "name": "Winter Cabin", "category": "location", "rarity": "rare", "glyph": "❄️", "color": "#7AC5E8", "sprite": "bg_winter"},
    {"id": "loc_cloud_castle", "name": "Cloud Castle", "category": "location", "rarity": "legendary", "glyph": "🏰", "color": "#A3D5FF", "sprite": "bg_cloud_castle"},
    {"id": "loc_jungle_ruins", "name": "Jungle Ruins", "category": "location", "rarity": "epic", "glyph": "🗿", "color": "#3C7A47", "sprite": "bg_jungle_ruins"},
    {"id": "loc_space_station", "name": "Space Station", "category": "location", "rarity": "legendary", "glyph": "🚀", "color": "#2C3E50", "sprite": "bg_space_station"},
]

W, H, FLOOR = 192, 340, 180


def vgrad(c, y0, y1, top_col, bot_col, bands=12):
    span = max(1, y1 - y0)
    for y in range(y0, y1):
        t = int(((y - y0) / span) * bands) / max(1, bands - 1)
        col = (
            int(top_col[0] + (bot_col[0] - top_col[0]) * t),
            int(top_col[1] + (bot_col[1] - top_col[1]) * t),
            int(top_col[2] + (bot_col[2] - top_col[2]) * t),
            255,
        )
        c.rect(0, y, W, 1, col)


def draw_place_10(item):
    iid = item["id"]
    rng = random.Random(iid)
    c = Canvas(W, H)

    if iid == "loc_moon":
        # Deep starry space + glowing Earth + lunar hills + cratered regolith floor + flag!
        vgrad(c, 0, FLOOR, hex_rgba("#090C1C"), hex_rgba("#1A2242"), bands=10)
        for _ in range(75):
            sx, sy = rng.randint(0, W - 1), rng.randint(4, FLOOR - 18)
            c.set(sx, sy, WHITE if rng.random() > 0.35 else hex_rgba("#90E0EF"))
        # Glowing blue Earth in upper right
        c.ellipse(144, 66, 22, 22, hex_rgba("#2196F3"))
        c.ellipse(138, 60, 9, 6, hex_rgba("#52C44B"))
        c.ellipse(152, 72, 8, 5, hex_rgba("#52C44B"))
        c.ellipse(144, 54, 12, 3, (255, 255, 255, 160))
        # Distant lunar ridge
        c.poly([(0, FLOOR), (0, 152), (42, 138), (96, 156), (148, 134), (192, 150), (192, FLOOR)], hex_rgba("#6C758A"))
        # Lunar floor
        vgrad(c, FLOOR, H, hex_rgba("#B0B8C9"), hex_rgba("#8D96AA"), bands=8)
        for cx, cy, rx, ry in [(34, 198, 18, 6), (150, 210, 22, 7), (92, 245, 26, 8), (44, 290, 16, 5), (144, 302, 20, 6)]:
            c.ellipse(cx, cy, rx, ry, hex_rgba("#767E91"))
            c.ellipse(cx, cy + 1, rx - 3, ry - 2, hex_rgba("#9AA3B5"))
        # Cute panda flag planted on left!
        c.rect(32, 134, 2, 48, WHITE)
        c.rect(34, 134, 22, 14, hex_rgba("#FF6B6B"))
        c.ellipse(45, 141, 4, 4, WHITE)
        c.set(43, 140, hex_rgba("#241C29")); c.set(47, 140, hex_rgba("#241C29"))

    elif iid == "loc_volcano":
        # Fiery magma sky + smoking peaks + glowing lava river + obsidian stone floor
        vgrad(c, 0, FLOOR, hex_rgba("#2B0F1A"), hex_rgba("#B83214"), bands=12)
        # Smoke clouds
        for cx, cy, rx in [(44, 58, 28), (82, 46, 34), (138, 64, 26)]:
            c.ellipse(cx, cy, rx, 14, hex_rgba("#4A2C30"))
        # Volcano peaks
        c.poly([(0, FLOOR), (46, 88), (74, 88), (126, FLOOR)], hex_rgba("#3D2428"))
        c.poly([(100, FLOOR), (144, 100), (168, 100), (192, 150), (192, FLOOR)], hex_rgba("#2E1A1E"))
        # Lava glow spilling down volcano
        c.poly([(52, 88), (68, 88), (78, FLOOR), (44, FLOOR)], hex_rgba("#FF5A1F"))
        c.poly([(56, 88), (64, 88), (68, FLOOR), (52, FLOOR)], hex_rgba("#FFD447"))
        # Obsidian basalt floor + glowing magma cracks
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#2E232B"))
        c.rect(0, FLOOR, W, 6, hex_rgba("#FF6B24"))
        c.rect(0, FLOOR + 2, W, 2, hex_rgba("#FFD447"))
        for y in range(FLOOR + 24, H, 28):
            c.line(0, y, W, y, hex_rgba("#1E161C"))
            for x in range(16 + (y % 24), W, 38):
                c.line(x, y, x, min(H - 1, y + 28), hex_rgba("#1E161C"))
        # Glowing lava pools on sides
        c.ellipse(26, 214, 18, 6, hex_rgba("#FF5A1F")); c.ellipse(26, 214, 10, 3, hex_rgba("#FFD447"))
        c.ellipse(166, 224, 20, 7, hex_rgba("#FF5A1F")); c.ellipse(166, 224, 12, 3, hex_rgba("#FFD447"))

    elif iid == "loc_underwater":
        # Turquoise ocean + sunbeams + coral & swaying kelp + bubbles + sandy seabed
        vgrad(c, 0, FLOOR, hex_rgba("#0D698B"), hex_rgba("#24B8C4"), bands=12)
        # Sunbeams angling from surface
        for sx in (24, 78, 134):
            c.poly([(sx, 0), (sx + 20, 0), (sx + 48, FLOOR), (sx + 16, FLOOR)], (160, 250, 255, 36))
        # Swaying green kelp
        for kx in (16, 30, 162, 178):
            for ky in range(84, FLOOR, 4):
                off = int(math.sin(ky * 0.12) * 3)
                c.rect(kx + off, ky, 5, 4, hex_rgba("#2A9D5C"))
        # Colorful coral formations
        c.ellipse(46, 174, 14, 14, hex_rgba("#FF6B8B"))
        c.ellipse(148, 174, 16, 12, hex_rgba("#FF9F43"))
        c.ellipse(128, 178, 10, 9, hex_rgba("#A66CFF"))
        # Tiny fish silhouettes
        for fx, fy, col in [(52, 84, "#FFD447"), (120, 62, "#FF6B6B"), (144, 108, "#FFE066")]:
            c.ellipse(fx, fy, 6, 3, hex_rgba(col))
            c.poly([(fx - 6, fy), (fx - 10, fy - 3), (fx - 10, fy + 3)], hex_rgba(col))
        # Bubbles
        for _ in range(24):
            bx, by = rng.randint(8, W - 8), rng.randint(12, FLOOR - 10)
            c.ellipse(bx, by, 2, 2, (210, 250, 255, 160))
        # Sandy ocean floor with seashells
        vgrad(c, FLOOR, H, hex_rgba("#F2D28B"), hex_rgba("#D9B266"), bands=8)
        for sx, sy in [(30, 206), (156, 200), (62, 256), (132, 282)]:
            c.ellipse(sx, sy, 5, 3, hex_rgba("#FF8BB5"))

    elif iid == "loc_candy":
        # Cotton-candy pink/cyan sky + frosting hills + giant lollipops + wafer floor!
        vgrad(c, 0, FLOOR, hex_rgba("#FFB5DA"), hex_rgba("#FFF0F7"), bands=10)
        # Fluffy cotton candy clouds
        for cx, cy in [(38, 52), (134, 44), (92, 82)]:
            c.ellipse(cx, cy, 24, 11, WHITE)
            c.ellipse(cx - 14, cy + 3, 14, 8, hex_rgba("#FFE0EE"))
            c.ellipse(cx + 14, cy + 3, 14, 8, hex_rgba("#FFE0EE"))
        # Pastel frosted hills
        c.ellipse(44, FLOOR + 8, 66, 46, hex_rgba("#9BF6FF"))
        c.ellipse(148, FLOOR + 8, 70, 52, hex_rgba("#FFC6FF"))
        # Giant swirl lollipops
        for lx, ly, col in [(28, 122, "#FF4D8D"), (164, 116, "#4CC9F0"), (56, 138, "#FFD447")]:
            c.rect(lx - 1, ly, 3, FLOOR - ly, WHITE)
            c.ellipse(lx, ly, 13, 13, hex_rgba(col))
            c.ellipse(lx, ly, 8, 8, WHITE)
            c.ellipse(lx, ly, 4, 4, hex_rgba(col))
        # Wafer-cookie checkered floor!
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#F5D098"))
        for y in range(FLOOR, H, 16):
            c.rect(0, y, W, 2, hex_rgba("#D9A462"))
        for x in range(0, W, 16):
            c.rect(x, FLOOR, 2, H - FLOOR, hex_rgba("#D9A462"))
        # Gumdrops along the floor edge
        for gx, col in [(18, "#FF4D8D"), (44, "#52E07A"), (148, "#FFD447"), (174, "#A66CFF")]:
            c.ellipse(gx, FLOOR + 6, 7, 5, hex_rgba(col))

    elif iid == "loc_pirate_ship":
        # Ocean horizon + wooden mast + billowy cream sails + Jolly Roger + planked deck!
        vgrad(c, 0, 124, hex_rgba("#4EA8DE"), hex_rgba("#BDE0FE"), bands=8)
        vgrad(c, 124, FLOOR, hex_rgba("#1A659E"), hex_rgba("#004E89"), bands=6)
        # Wooden mast & billowy sail behind center
        c.rect(92, 16, 8, FLOOR - 16, hex_rgba("#6E3D22"))
        c.rect(24, 48, 144, 78, hex_rgba("#FFF5E1"))
        c.rect(24, 48, 144, 5, hex_rgba("#7A4924"))
        c.rect(24, 124, 144, 5, hex_rgba("#7A4924"))
        # Jolly Roger flag at top
        c.rect(98, 18, 30, 18, hex_rgba("#241C29"))
        c.ellipse(113, 26, 4, 4, WHITE)
        # Wooden deck railing at y=160..180
        c.rect(0, 158, W, 6, hex_rgba("#8C5228"))
        for rx in range(10, W, 22):
            c.rect(rx, 164, 6, 16, hex_rgba("#6E3D22"))
        # Wooden ship deck planks
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#A86B3B"))
        for y in range(FLOOR, H, 14):
            c.rect(0, y, W, 2, hex_rgba("#7A4924"))
        # Gold treasure barrel on right
        c.rect(152, 166, 22, 22, hex_rgba("#7A4924"))
        c.rect(152, 172, 22, 2, hex_rgba("#576574"))
        c.rect(152, 182, 22, 2, hex_rgba("#576574"))

    elif iid == "loc_arcade":
        # 80s neon synthwave arcade room: glowing cabinets, neon tubes, patterned carpet!
        vgrad(c, 0, FLOOR, hex_rgba("#160A2E"), hex_rgba("#2D1458"), bands=10)
        # Neon wall stripe
        c.rect(0, 44, W, 4, hex_rgba("#FF2E93"))
        c.rect(0, 52, W, 2, hex_rgba("#00F5D4"))
        # Arcade cabinets lining the back wall
        for ax, col in [(10, "#FF2E93"), (56, "#00F5D4"), (108, "#FFD447"), (152, "#9B5DE5")]:
            c.rect(ax, 84, 34, 96, hex_rgba("#241C3A"))
            c.rect(ax + 3, 87, 28, 12, hex_rgba(col))  # marquee
            c.rect(ax + 5, 104, 24, 24, hex_rgba("#0B0818"))  # CRT screen
            c.rect(ax + 8, 108, 18, 16, hex_rgba(col))
            c.rect(ax + 3, 134, 28, 8, hex_rgba("#3D2E5E"))  # joystick panel
            c.set(ax + 9, 136, hex_rgba("#FF2E93")); c.set(ax + 22, 137, hex_rgba("#FFD447"))
        # Retro neon-speckled arcade carpet!
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#1D1138"))
        for y in range(FLOOR + 8, H, 20):
            for x in range(8 + (y % 16), W, 24):
                c.rect(x, y, 4, 2, hex_rgba("#FF2E93"))
                c.rect(x + 8, y + 6, 3, 3, hex_rgba("#00F5D4"))
                c.set(x + 14, y + 2, hex_rgba("#FFD447"))

    elif iid == "loc_winter":
        # Aurora borealis night sky + snowy pine mountains + cozy snowfield!
        vgrad(c, 0, FLOOR, hex_rgba("#0B1D3A"), hex_rgba("#234E70"), bands=10)
        # Glowing green/cyan aurora ribbons
        for x in range(0, W, 2):
            ay = int(42 + math.sin(x * 0.05) * 14)
            c.rect(x, ay, 2, 18, (80, 255, 180, 90))
            c.rect(x, ay + 10, 2, 12, (120, 200, 255, 70))
        # Snow-capped mountains
        c.poly([(0, FLOOR), (48, 96), (96, FLOOR)], hex_rgba("#5C7A99"))
        c.poly([(36, 120), (48, 96), (60, 120)], WHITE)
        c.poly([(84, FLOOR), (144, 88), (192, 160), (192, FLOOR)], hex_rgba("#4A6785"))
        c.poly([(130, 114), (144, 88), (158, 114)], WHITE)
        # Snowy pine trees
        for tx in (18, 42, 154, 176):
            c.poly([(tx, 128), (tx - 14, 174), (tx + 14, 174)], hex_rgba("#1F5A42"))
            c.poly([(tx, 128), (tx - 8, 150), (tx + 8, 150)], WHITE)
        # Falling snowflakes
        for _ in range(45):
            c.set(rng.randint(0, W - 1), rng.randint(4, FLOOR + 20), WHITE)
        # Crisp snowy ground + cozy wooden plank rug in center
        vgrad(c, FLOOR, H, hex_rgba("#EEF7FF"), hex_rgba("#C8E2F5"), bands=8)
        c.rect(52, FLOOR + 12, 88, 18, hex_rgba("#A86B3B"))
        c.rect(56, FLOOR + 15, 80, 12, hex_rgba("#C98A52"))

    elif iid == "loc_cloud_castle":
        # Golden-hour pastel sky + rainbow arc + floating castle towers + fluffy cloud floor!
        vgrad(c, 0, FLOOR, hex_rgba("#64B5F6"), hex_rgba("#FFE5EC"), bands=12)
        # Rainbow arc in sky
        rcols = ["#FF595E", "#FF924C", "#FFCA3A", "#8AC926", "#1982C4", "#6A4C93"]
        for i, col in enumerate(rcols):
            rad = 78 - i * 4
            for deg in range(180, 361, 2):
                rx = int(96 + rad * math.cos(math.radians(deg)))
                ry = int(172 + rad * math.sin(math.radians(deg)))
                c.rect(rx, ry, 3, 3, hex_rgba(col))
        # Pastel fairy-tale castle towers
        for tx, th in [(26, 76), (144, 84), (82, 60)]:
            c.rect(tx, FLOOR - th, 24, th, WHITE)
            c.rect(tx + 2, FLOOR - th, 20, th, hex_rgba("#F3E8FF"))
            c.poly([(tx - 4, FLOOR - th), (tx + 12, FLOOR - th - 26), (tx + 28, FLOOR - th)], hex_rgba("#FF85D5"))
            c.rect(tx + 9, FLOOR - th + 14, 6, 10, hex_rgba("#64B5F6"))
        # Fluffy white cloud floor!
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#EBF5FF"))
        for cx in range(12, W + 12, 28):
            c.ellipse(cx, FLOOR + 2, 22, 14, WHITE)
        for cy in range(FLOOR + 34, H, 36):
            for cx in range(16, W + 12, 42):
                c.ellipse(cx, cy, 24, 10, WHITE)

    elif iid == "loc_jungle_ruins":
        # Lush emerald jungle + mossy ancient stone temple + waterfall + hanging vines!
        vgrad(c, 0, FLOOR, hex_rgba("#1B4332"), hex_rgba("#40916C"), bands=10)
        # Ancient stepped stone pyramid in background
        c.rect(42, 128, 108, 52, hex_rgba("#6C757D"))
        c.rect(58, 100, 76, 28, hex_rgba("#7D858C"))
        c.rect(74, 76, 44, 24, hex_rgba("#8D959C"))
        c.rect(86, 142, 20, 38, hex_rgba("#2B303A"))  # dark doorway
        # Shimmering waterfall on right
        c.rect(158, 64, 22, FLOOR - 64, hex_rgba("#48CAE4"))
        c.rect(164, 64, 8, FLOOR - 64, hex_rgba("#CAF0F8"))
        # Hanging jungle vines
        for vx, vl in [(16, 110), (34, 84), (138, 92), (180, 100)]:
            c.rect(vx, 0, 3, vl, hex_rgba("#52B788"))
            for vy in range(14, vl, 16):
                c.rect(vx - 3, vy, 9, 4, hex_rgba("#74C69D"))
        # Mossy carved temple flagstone floor
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#6B7268"))
        for y in range(FLOOR, H, 22):
            c.rect(0, y, W, 2, hex_rgba("#4A5248"))
            for x in range(10 + (y % 20), W, 32):
                c.rect(x, y, 2, 22, hex_rgba("#4A5248"))
        for mx, my in [(24, 198), (150, 212), (74, 260), (130, 290)]:
            c.ellipse(mx, my, 10, 4, hex_rgba("#52B788"))

    elif iid == "loc_space_station":
        # Sleek sci-fi observation deck + giant nebula viewport + blinking consoles + metal deck!
        c.rect(0, 0, W, FLOOR, hex_rgba("#2B3445"))
        # Giant panoramic space window
        c.rect(12, 24, W - 24, 116, hex_rgba("#0B0C1E"))
        c.ellipse(72, 74, 46, 28, (140, 60, 220, 95))
        c.ellipse(126, 92, 40, 22, (40, 200, 240, 85))
        for _ in range(55):
            c.set(rng.randint(16, W - 16), rng.randint(28, 136), WHITE)
        # Ringed planet in window
        c.ellipse(134, 66, 14, 14, hex_rgba("#FF9F43"))
        c.ellipse(134, 66, 24, 5, hex_rgba("#FFE066"))
        c.ellipse(134, 66, 13, 13, hex_rgba("#FF9F43"))
        # Window struts & blinking control console
        c.rect(12, 24, W - 24, 4, hex_rgba("#5C6B82"))
        c.rect(12, 138, W - 24, 4, hex_rgba("#5C6B82"))
        c.rect(12, 148, W - 24, 24, hex_rgba("#1E2533"))
        for bx in range(20, W - 20, 14):
            col = "#00F5D4" if bx % 28 == 0 else ("#FF595E" if bx % 3 == 0 else "#FFD447")
            c.rect(bx, 154, 8, 5, hex_rgba(col))
        # Metallic sci-fi floor with glowing cyan strip
        c.rect(0, FLOOR, W, H - FLOOR, hex_rgba("#3D4A5E"))
        c.rect(0, FLOOR + 2, W, 3, hex_rgba("#00F5D4"))
        for y in range(FLOOR + 18, H, 20):
            c.rect(0, y, W, 2, hex_rgba("#2B3445"))
        for x in range(24, W, 48):
            c.rect(x, FLOOR + 6, 2, H - FLOOR, hex_rgba("#2B3445"))

    return c
