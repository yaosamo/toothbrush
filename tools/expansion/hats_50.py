"""50 wild, totally unique 28x32 fitted panda hats (headgear)."""
from .gfx import Canvas, INK, WHITE, CREAM, hex_rgba, shade

HATS_50 = [
    {"id": "head_octopus", "name": "Octopus Hat", "category": "headgear", "rarity": "epic", "glyph": "🐙", "color": "#E84A7F"},
    {"id": "head_bird_nest", "name": "Bird Nest", "category": "headgear", "rarity": "epic", "glyph": "🪺", "color": "#9E6B3B"},
    {"id": "head_santa", "name": "Santa Hat", "category": "headgear", "rarity": "rare", "glyph": "🎅", "color": "#E02E38"},
    {"id": "head_feather_plume", "name": "Feather Plume", "category": "headgear", "rarity": "epic", "glyph": "🪶", "color": "#2AB7CA"},
    {"id": "head_jester", "name": "Jester Hat", "category": "headgear", "rarity": "rare", "glyph": "🃏", "color": "#8E44AD"},
    {"id": "head_knight_helm", "name": "Knight Helmet", "category": "headgear", "rarity": "rare", "glyph": "⚔️", "color": "#9AA6B8"},
    {"id": "head_diving_helm", "name": "Diving Helmet", "category": "headgear", "rarity": "epic", "glyph": "🤿", "color": "#C98B32"},
    {"id": "head_astro_dome", "name": "Astro Bubble", "category": "headgear", "rarity": "epic", "glyph": "🧑‍🚀", "color": "#A3E4FF"},
    {"id": "head_frog_hood", "name": "Frog Hat", "category": "headgear", "rarity": "rare", "glyph": "🐸", "color": "#58C24A"},
    {"id": "head_mushroom_cap", "name": "Toadstool Cap", "category": "headgear", "rarity": "rare", "glyph": "🍄", "color": "#E63946"},
    {"id": "head_ufo_saucer", "name": "Hovering UFO", "category": "headgear", "rarity": "legendary", "glyph": "🛸", "color": "#7E8FA6"},
    {"id": "head_volcano", "name": "Mini Volcano", "category": "headgear", "rarity": "legendary", "glyph": "🌋", "color": "#5E453B"},
    {"id": "head_jellyfish", "name": "Jellyfish Hat", "category": "headgear", "rarity": "epic", "glyph": "🪼", "color": "#D48CFF"},
    {"id": "head_fishbowl", "name": "Goldfish Bowl", "category": "headgear", "rarity": "legendary", "glyph": "🐠", "color": "#7AD7F0"},
    {"id": "head_cactus", "name": "Blooming Cactus", "category": "headgear", "rarity": "rare", "glyph": "🌵", "color": "#43A047"},
    {"id": "head_disco_ball", "name": "Disco Ball", "category": "headgear", "rarity": "epic", "glyph": "🪩", "color": "#C8D6E5"},
    {"id": "head_tv_antenna", "name": "TV Antenna", "category": "headgear", "rarity": "epic", "glyph": "📺", "color": "#576574"},
    {"id": "head_samurai_kabuto", "name": "Samurai Kabuto", "category": "headgear", "rarity": "epic", "glyph": "⛩️", "color": "#2C3A47"},
    {"id": "head_pirate_tricorne", "name": "Pirate Hat", "category": "headgear", "rarity": "rare", "glyph": "🏴‍☠️", "color": "#2E2833"},
    {"id": "head_cheese_wedge", "name": "Cheese Wedge", "category": "headgear", "rarity": "common", "glyph": "🧀", "color": "#F7C948"},
    {"id": "head_banana_peel", "name": "Banana Peel", "category": "headgear", "rarity": "common", "glyph": "🍌", "color": "#FFE047"},
    {"id": "head_plunger", "name": "Toilet Plunger", "category": "headgear", "rarity": "rare", "glyph": "🪠", "color": "#D9433B"},
    {"id": "head_fries_crown", "name": "Fries Box Hat", "category": "headgear", "rarity": "rare", "glyph": "🍟", "color": "#E63939"},
    {"id": "head_witch_hat", "name": "Witch Hat", "category": "headgear", "rarity": "rare", "glyph": "🧙", "color": "#3A2352"},
    {"id": "head_reindeer_antlers", "name": "Reindeer Antlers", "category": "headgear", "rarity": "rare", "glyph": "🦌", "color": "#8C5830"},
    {"id": "head_shark_fin", "name": "Shark Fin", "category": "headgear", "rarity": "rare", "glyph": "🦈", "color": "#5C7A99"},
    {"id": "head_bunny_ears", "name": "Bunny Ears", "category": "headgear", "rarity": "common", "glyph": "🐰", "color": "#FFF5F7"},
    {"id": "head_cat_ears", "name": "Neon Cat Ears", "category": "headgear", "rarity": "common", "glyph": "🐱", "color": "#FF69B4"},
    {"id": "head_unicorn_horn", "name": "Unicorn Horn", "category": "headgear", "rarity": "epic", "glyph": "🦄", "color": "#FFD447"},
    {"id": "head_propeller_cap", "name": "Propeller Cap", "category": "headgear", "rarity": "common", "glyph": "🧢", "color": "#3498DB"},
    {"id": "head_sombrero", "name": "Fiesta Sombrero", "category": "headgear", "rarity": "rare", "glyph": "🌮", "color": "#F2C14E"},
    {"id": "head_pharaoh", "name": "Pharaoh Crown", "category": "headgear", "rarity": "epic", "glyph": "🏺", "color": "#F5C644"},
    {"id": "head_centurion", "name": "Roman Plume", "category": "headgear", "rarity": "epic", "glyph": "🛡️", "color": "#D92B2B"},
    {"id": "head_traffic_cone", "name": "Traffic Cone", "category": "headgear", "rarity": "common", "glyph": "🚧", "color": "#FF6B1A"},
    {"id": "head_watermelon_helm", "name": "Melon Helmet", "category": "headgear", "rarity": "common", "glyph": "🍉", "color": "#3CA648"},
    {"id": "head_beehive", "name": "Beehive Hat", "category": "headgear", "rarity": "epic", "glyph": "🐝", "color": "#F0B429"},
    {"id": "head_teapot", "name": "Teapot Hat", "category": "headgear", "rarity": "rare", "glyph": "🫖", "color": "#48A9A6"},
    {"id": "head_flowerpot", "name": "Daisy Pot", "category": "headgear", "rarity": "rare", "glyph": "🌼", "color": "#C96A3B"},
    {"id": "head_paper_boat", "name": "Origami Boat", "category": "headgear", "rarity": "common", "glyph": "⛵", "color": "#EEF4FA"},
    {"id": "head_raincloud", "name": "Storm Cloud", "category": "headgear", "rarity": "epic", "glyph": "⛈️", "color": "#7F8FA6"},
    {"id": "head_angel_halo", "name": "Golden Halo", "category": "headgear", "rarity": "legendary", "glyph": "😇", "color": "#FFE047"},
    {"id": "head_devil_horns", "name": "Devil Horns", "category": "headgear", "rarity": "rare", "glyph": "😈", "color": "#D92638"},
    {"id": "head_dino_crest", "name": "Dino Hood", "category": "headgear", "rarity": "epic", "glyph": "🦖", "color": "#3FA65C"},
    {"id": "head_mini_panda", "name": "Mini Panda", "category": "headgear", "rarity": "legendary", "glyph": "🐼", "color": "#FFFDF7"},
    {"id": "head_sushi_hat", "name": "Nigiri Hat", "category": "headgear", "rarity": "rare", "glyph": "🍣", "color": "#FF784F"},
    {"id": "head_ice_cream", "name": "Dropped Cone", "category": "headgear", "rarity": "rare", "glyph": "🍦", "color": "#FF94C2"},
    {"id": "head_birthday_cake", "name": "Birthday Cake", "category": "headgear", "rarity": "epic", "glyph": "🎂", "color": "#FFB7CE"},
    {"id": "head_crystal_crown", "name": "Crystal Tiara", "category": "headgear", "rarity": "legendary", "glyph": "💎", "color": "#64E8FF"},
    {"id": "head_pirate_bandana", "name": "Skull Bandana", "category": "headgear", "rarity": "common", "glyph": "☠️", "color": "#C92A2A"},
    {"id": "head_laurel_wreath", "name": "Laurel Wreath", "category": "headgear", "rarity": "rare", "glyph": "🌿", "color": "#52B84A"},
]


def draw_hat_50(item):
    iid = item["id"]
    base = hex_rgba(item["color"])
    hi = shade(base, 1.32)
    dk = shade(base, 0.68)
    gold = hex_rgba("#FFD447")
    red = hex_rgba("#E63946")
    blue = hex_rgba("#38A3E8")
    green = hex_rgba("#52C44B")
    pink = hex_rgba("#FF8BB5")
    orange = hex_rgba("#FF7A24")
    cyan = hex_rgba("#64E8FF")
    brown = hex_rgba("#7A4924")
    purple = hex_rgba("#8E44AD")
    c = Canvas(28, 32)

    if iid == "head_octopus":
        # Big cute pink octopus sitting on head with wiggly tentacles draping down!
        c.ellipse(13.5, 4.5, 4.8, 3.6, base)
        c.ellipse(12.0, 3.2, 2.0, 1.4, hi)
        # Cute octopus eyes
        c.rect(11, 5, 2, 2, WHITE); c.set(12, 6, INK)
        c.rect(15, 5, 2, 2, WHITE); c.set(15, 6, INK)
        # Tentacles curling down around the ears & forehead!
        c.line(9, 7, 6, 10, base); c.line(6, 10, 4, 9, dk)
        c.line(10, 8, 9, 11, base); c.set(8, 11, pink)
        c.line(13, 8, 13, 10, base); c.set(14, 10, pink)
        c.line(17, 8, 18, 11, base); c.set(19, 11, pink)
        c.line(18, 7, 21, 10, base); c.line(21, 10, 23, 9, dk)
    elif iid == "head_bird_nest":
        # Twiggy bird nest on top of head with 2 blue eggs & a tiny yellow baby bird!
        c.ellipse(13.5, 7.5, 6.2, 2.6, base)
        c.ellipse(13.5, 7.0, 4.8, 1.6, dk)
        # Twigs sticking out
        c.line(6, 7, 8, 8, brown); c.line(19, 8, 21, 6, brown)
        c.line(9, 9, 18, 9, brown)
        # Two speckled blue eggs
        c.ellipse(11, 6.2, 1.4, 1.7, cyan); c.set(11, 5, WHITE)
        c.ellipse(14, 6.3, 1.3, 1.6, cyan)
        # Cute little yellow bird perched on right rim!
        c.ellipse(17.5, 4.8, 2.2, 1.8, gold)
        c.set(18, 4, INK)
        c.set(20, 5, orange)  # beak
        c.set(16, 4, shade(gold, 0.8))  # wing
    elif iid == "head_santa":
        # Fluffy white fur brim + tall red hat flopping to right with white pom-pom!
        c.rect(8, 7, 12, 2, WHITE)
        c.poly([(9, 7), (13, 1), (19, 4), (19, 7)], base)
        c.poly([(11, 6), (13, 2), (16, 4)], hi)
        c.rect(18, 4, 3, 3, base)
        c.ellipse(21.5, 7.0, 1.8, 1.8, WHITE)
    elif iid == "head_feather_plume":
        # Vibrant tribal/carnival feathered headdress fanning out in rainbow colors!
        c.rect(8, 7, 12, 2, gold)
        c.set(10, 8, red); c.set(14, 8, cyan); c.set(17, 8, red)
        feathers = [
            (8, 6, 4, 2, red), (10, 6, 7, 1, orange), (12, 6, 11, 0, gold),
            (14, 6, 14, 0, green), (16, 6, 17, 0, cyan), (18, 6, 20, 1, blue),
            (19, 6, 23, 2, purple),
        ]
        for x0, y0, x1, y1, col in feathers:
            c.line(x0, y0, x1, y1, col)
            c.line(x0 + 1, y0, x1 + 1, y1, col)
    elif iid == "head_jester":
        # Three-pronged curved jester cap with jingle bells!
        c.rect(8, 7, 12, 2, gold)
        # Left prong (purple)
        c.poly([(8, 7), (5, 3), (3, 5), (10, 7)], base)
        c.ellipse(3, 5.5, 1.2, 1.2, gold)
        # Center prong (red)
        c.poly([(11, 7), (14, 1), (16, 7)], red)
        c.ellipse(14, 1.2, 1.2, 1.2, gold)
        # Right prong (green)
        c.poly([(16, 7), (22, 3), (24, 5), (19, 7)], green)
        c.ellipse(24, 5.5, 1.2, 1.2, gold)
    elif iid == "head_knight_helm":
        # Steel medieval helmet with visor slit & tall red plume!
        c.ellipse(13.5, 6.5, 5.8, 3.8, base)
        c.rect(8, 7, 12, 3, base)
        c.rect(9, 4, 4, 2, hi)
        c.rect(9, 8, 10, 1, INK)  # visor slit
        c.rect(13, 6, 2, 4, dk)  # nose guard
        c.poly([(12, 3), (14, 0), (19, 1), (16, 3)], red)  # plume
    elif iid == "head_diving_helm":
        # Brass vintage deep-sea diving helmet with glowing round porthole!
        c.ellipse(13.5, 6.0, 5.8, 4.4, base)
        c.rect(8, 8, 12, 2, dk)
        c.ellipse(13.5, 6.0, 2.6, 2.4, cyan)
        c.line(11, 6, 16, 6, dk); c.line(13, 4, 13, 8, dk)
        c.set(12, 5, WHITE)
    elif iid == "head_astro_dome":
        # Translucent glass space helmet dome encircling the head!
        c.ellipse(13.5, 11.5, 10.5, 9.5, (160, 230, 255, 70))
        # Outer rim ring
        for deg in range(0, 360, 4):
            import math
            rx = 13.5 + 10.2 * math.cos(math.radians(deg))
            ry = 11.5 + 9.2 * math.sin(math.radians(deg))
            c.set(rx, ry, cyan)
        c.line(7, 5, 10, 4, WHITE); c.set(6, 7, WHITE)
        c.rect(8, 19, 12, 2, WHITE)  # collar ring
    elif iid == "head_frog_hood":
        # Cute green frog hood with two giant bulging frog eyes on top!
        c.ellipse(13.5, 7.2, 6.2, 2.8, base)
        c.ellipse(9.5, 4.2, 2.4, 2.4, base)
        c.ellipse(17.5, 4.2, 2.4, 2.4, base)
        c.ellipse(9.5, 4.2, 1.4, 1.4, WHITE); c.set(10, 4, INK)
        c.ellipse(17.5, 4.2, 1.4, 1.4, WHITE); c.set(17, 4, INK)
        c.set(12, 7, pink); c.set(15, 7, pink)
    elif iid == "head_mushroom_cap":
        # Huge red Amanita toadstool cap with white polka dots!
        c.ellipse(13.5, 5.5, 8.2, 4.4, base)
        c.rect(7, 8, 14, 2, CREAM)  # gills
        c.ellipse(10, 4.5, 1.5, 1.4, WHITE)
        c.ellipse(15, 3.5, 1.7, 1.4, WHITE)
        c.ellipse(18, 6.2, 1.3, 1.2, WHITE)
        c.ellipse(8, 6.8, 1.1, 1.0, WHITE)
    elif iid == "head_ufo_saucer":
        # Flying saucer hovering ABOVE the head with a glowing green tractor beam!
        c.poly([(11, 5), (16, 5), (19, 9), (8, 9)], (100, 255, 150, 120))
        c.ellipse(13.5, 3.5, 7.2, 2.0, base)
        c.ellipse(13.5, 2.2, 3.6, 1.8, cyan)
        c.set(12, 1, WHITE)
        for lx in (8, 11, 14, 17, 19):
            c.set(lx, 4, gold if lx % 2 == 0 else red)
    elif iid == "head_volcano":
        # Mini smoking mountain volcano erupting orange lava!
        c.poly([(7, 9), (11, 3), (16, 3), (20, 9)], base)
        c.poly([(11, 3), (16, 3), (15, 6), (12, 6)], orange)
        c.line(13, 3, 12, 8, red); c.line(14, 3, 16, 7, orange)
        # Lava sparks flying up
        c.set(12, 1, gold); c.set(14, 0, red); c.set(16, 1, gold); c.set(10, 2, orange)
    elif iid == "head_jellyfish":
        # Translucent glowing purple jellyfish dome + dangling tentacles!
        c.ellipse(13.5, 5.0, 6.4, 3.8, base)
        c.ellipse(12.5, 4.0, 3.0, 1.8, hi)
        c.rect(8, 7, 12, 2, pink)
        for tx in (8, 11, 14, 17, 19):
            c.line(tx, 9, tx + (1 if tx % 2 else -1), 12, cyan)
    elif iid == "head_fishbowl":
        # Round glass bowl on head filled with blue water + tiny orange goldfish!
        c.ellipse(13.5, 4.8, 5.2, 4.2, (140, 230, 255, 170))
        c.ellipse(13.5, 5.5, 4.4, 3.0, blue)
        c.rect(10, 1, 8, 1, WHITE)  # rim
        c.ellipse(14, 5.5, 1.8, 1.1, orange)  # goldfish
        c.set(12, 5, orange); c.set(15, 5, INK)
        c.set(10, 3, WHITE); c.set(16, 3, WHITE)  # bubbles
        c.rect(9, 8, 10, 2, dk)  # wooden stand
    elif iid == "head_cactus":
        # Saguaro cactus with two arms + pink flower on top!
        c.rect(11, 2, 5, 7, base)
        c.rect(8, 4, 3, 2, base); c.rect(8, 2, 2, 3, base)
        c.rect(16, 5, 3, 2, base); c.rect(17, 3, 2, 3, base)
        c.rect(13, 2, 1, 6, hi)
        c.ellipse(13.5, 1.5, 1.6, 1.2, pink); c.set(13, 1, gold)
    elif iid == "head_disco_ball":
        # Sparkling mirror disco ball on head with light rays!
        c.ellipse(13.5, 4.5, 4.4, 4.2, base)
        for y in range(1, 8):
            for x in range(10, 18):
                if c.get(x, y)[3] != 0:
                    c.set(x, y, WHITE if (x + y) % 3 == 0 else (cyan if (x + y) % 3 == 1 else dk))
        c.set(6, 2, gold); c.set(21, 2, pink); c.set(5, 6, cyan); c.set(22, 6, gold)
    elif iid == "head_tv_antenna":
        # Retro CRT television box with bunny-ear antennas & static screen!
        c.rect(8, 2, 12, 7, base)
        c.rect(9, 3, 8, 5, cyan)
        c.rect(10, 4, 2, 2, WHITE)  # glare
        c.set(18, 4, red); c.set(18, 6, gold)  # knobs
        c.line(12, 2, 9, 0, WHITE); c.line(15, 2, 18, 0, WHITE)
    elif iid == "head_samurai_kabuto":
        # Dark samurai helmet with giant golden crescent moon crest!
        c.ellipse(13.5, 6.8, 6.2, 3.0, base)
        c.rect(6, 8, 16, 2, dk)
        c.poly([(13, 5), (8, 1), (10, 4), (13, 6), (17, 4), (19, 1)], gold)
        c.set(13, 6, red)
    elif iid == "head_pirate_tricorne":
        # Wide pirate captain hat with skull & crossbones emblem!
        c.poly([(4, 8), (8, 3), (19, 3), (23, 8)], base)
        c.rect(6, 8, 16, 2, dk)
        c.line(5, 7, 22, 7, gold)  # gold trim
        c.ellipse(13.5, 5.2, 1.5, 1.4, WHITE)  # skull
        c.set(13, 5, INK); c.set(14, 5, INK)
    elif iid == "head_cheese_wedge":
        # Big triangular Swiss cheese wedge with holes!
        c.poly([(7, 8), (19, 8), (19, 3)], base)
        c.poly([(7, 8), (19, 3), (15, 2)], hi)
        c.ellipse(15, 6, 1.2, 1.1, dk)
        c.set(12, 7, dk); c.set(17, 5, dk)
    elif iid == "head_banana_peel":
        # Slapstick splayed yellow banana peel draped on head!
        c.rect(12, 2, 3, 2, brown)  # stem
        c.poly([(12, 4), (15, 4), (10, 9), (7, 8)], base)
        c.poly([(12, 4), (15, 4), (15, 9), (12, 9)], hi)
        c.poly([(13, 4), (16, 4), (20, 8), (18, 9)], base)
    elif iid == "head_plunger":
        # Red rubber plunger stuck right onto the panda's head, wooden handle sticking straight up!
        c.rect(13, 0, 2, 6, brown)
        c.ellipse(13.5, 7.2, 4.4, 2.4, base)
        c.rect(9, 8, 10, 1, dk)
        c.set(11, 6, hi)
    elif iid == "head_fries_crown":
        # Red fast-food carton bursting with golden french fries!
        for fx in (9, 11, 13, 15, 17):
            h = 4 if fx % 2 else 5
            c.rect(fx, 6 - h, 2, h, gold)
            c.set(fx, 6 - h, WHITE)
        c.poly([(8, 5), (19, 5), (18, 9), (9, 9)], base)
        c.rect(12, 6, 4, 2, gold)
    elif iid == "head_witch_hat":
        # Tall crooked witch hat with purple buckle band & tiny star!
        c.ellipse(13.5, 8.2, 8.2, 1.6, base)
        c.poly([(9, 8), (14, 0), (19, 2), (17, 8)], base)
        c.rect(9, 7, 9, 1, orange)
        c.rect(13, 6, 2, 2, gold)
    elif iid == "head_reindeer_antlers":
        # Big branching reindeer antlers + holly leaf!
        c.line(10, 8, 6, 3, base); c.line(8, 5, 5, 5, base); c.line(7, 4, 8, 1, base)
        c.line(17, 8, 21, 3, base); c.line(19, 5, 22, 5, base); c.line(20, 4, 19, 1, base)
        c.rect(9, 7, 10, 2, red)
        c.set(13, 7, green); c.set(14, 7, green); c.set(13, 8, gold)
    elif iid == "head_shark_fin":
        # Shark dorsal fin slicing straight up out of the head!
        c.poly([(9, 9), (13, 1), (18, 3), (16, 9)], base)
        c.poly([(11, 8), (13, 2), (15, 4), (14, 8)], hi)
        c.rect(8, 8, 11, 1, cyan)  # splash rim
    elif iid == "head_bunny_ears":
        # Tall floppy white bunny ears with pink inner ears!
        c.ellipse(10.5, 4.0, 2.0, 4.0, base); c.ellipse(10.5, 4.2, 1.0, 2.8, pink)
        c.ellipse(16.5, 4.0, 2.0, 4.0, base); c.ellipse(16.5, 4.2, 1.0, 2.8, pink)
        c.rect(9, 7, 10, 2, pink)
    elif iid == "head_cat_ears":
        # Glowing neon pink cat ear headphones!
        c.rect(8, 7, 12, 2, INK)
        c.poly([(8, 7), (9, 2), (12, 7)], base); c.set(10, 5, WHITE)
        c.poly([(15, 7), (18, 2), (19, 7)], base); c.set(17, 5, WHITE)
    elif iid == "head_unicorn_horn":
        # Spiraled golden unicorn horn + pastel rainbow mane tuft!
        c.poly([(12, 7), (14, 0), (16, 7)], base)
        c.set(14, 2, WHITE); c.set(13, 4, hi); c.set(15, 5, dk)
        c.ellipse(10, 7.5, 2.4, 1.5, pink)
        c.ellipse(17, 7.5, 2.4, 1.5, cyan)
        c.set(12, 7, purple)
    elif iid == "head_propeller_cap":
        # Multi-colored beanie with spinning yellow propeller on top!
        c.ellipse(13.5, 7.0, 5.6, 2.8, base)
        c.rect(12, 5, 4, 4, red); c.rect(16, 5, 3, 4, gold)
        c.rect(13, 2, 2, 3, dk)
        c.rect(8, 2, 12, 1, gold); c.set(13, 1, red)
    elif iid == "head_sombrero":
        # Giant wide Mexican fiesta sombrero with colorful zigzag trim!
        c.ellipse(13.5, 7.8, 10.5, 2.2, base)
        c.ellipse(13.5, 5.2, 4.6, 3.0, base)
        c.rect(9, 6, 10, 1, red)
        for x in range(5, 23, 2):
            c.set(x, 8, red if (x // 2) % 2 else green)
    elif iid == "head_pharaoh":
        # Royal Egyptian striped Nemes headdress with golden cobra!
        c.poly([(7, 4), (20, 4), (22, 11), (19, 11), (18, 7), (9, 7), (8, 11), (5, 11)], base)
        for y in (5, 7, 9):
            c.line(7, y, 20, y, blue)
        c.rect(13, 3, 2, 3, gold); c.set(13, 2, red)  # cobra
    elif iid == "head_centurion":
        # Brass Roman helmet with sweeping crimson horsehair crest!
        c.ellipse(13.5, 7.0, 5.8, 2.8, gold)
        c.rect(8, 7, 12, 2, shade(gold, 0.75))
        c.ellipse(13.5, 2.5, 6.2, 2.2, base)
        c.rect(10, 3, 8, 2, hi)
    elif iid == "head_traffic_cone":
        # Bright orange road cone with reflective white stripe!
        c.rect(8, 8, 12, 2, base)
        c.poly([(9, 8), (13, 1), (15, 1), (19, 8)], base)
        c.rect(11, 5, 6, 2, WHITE)
    elif iid == "head_watermelon_helm":
        # Carved green striped watermelon shell worn as a helmet!
        c.ellipse(13.5, 6.8, 6.4, 3.8, base)
        c.line(10, 4, 9, 8, dk); c.line(14, 3, 14, 8, dk); c.line(18, 4, 19, 8, dk)
        c.rect(8, 8, 12, 1, red)
    elif iid == "head_beehive":
        # Stacked golden honey beehive with a tiny flying bee!
        c.ellipse(13.5, 7.5, 5.2, 2.0, base)
        c.ellipse(13.5, 5.5, 4.4, 1.8, hi)
        c.ellipse(13.5, 3.5, 3.2, 1.6, base)
        c.ellipse(13.5, 6.8, 1.2, 1.2, INK)  # hole
        # Tiny bee buzzing right
        c.rect(20, 3, 3, 2, gold); c.set(21, 3, INK); c.set(21, 2, WHITE)
    elif iid == "head_teapot":
        # Ceramic teapot with spout on left, handle on right & steam puff!
        c.ellipse(13.5, 6.2, 4.8, 3.2, base)
        c.rect(11, 3, 6, 1, gold)
        c.set(13, 2, gold)
        c.line(8, 6, 5, 4, base); c.line(8, 7, 6, 5, dk)  # spout
        c.rect(18, 5, 2, 3, dk)  # handle
        c.set(4, 2, WHITE); c.set(5, 1, WHITE)  # steam
    elif iid == "head_flowerpot":
        # Terracotta pot perched on head with a big sunny daisy blooming!
        c.poly([(10, 5), (17, 5), (16, 9), (11, 9)], base)
        c.rect(9, 4, 10, 2, hi)
        c.line(13, 2, 13, 4, green); c.set(12, 3, green); c.set(15, 3, green)
        c.ellipse(13.5, 1.5, 2.2, 1.6, WHITE); c.set(13, 1, gold)
    elif iid == "head_paper_boat":
        # Classic folded white origami paper hat/boat!
        c.poly([(6, 8), (21, 8), (19, 5), (14, 2), (9, 5)], base)
        c.line(6, 8, 21, 8, dk)
        c.line(14, 2, 14, 7, dk)
    elif iid == "head_raincloud":
        # Puffy storm cloud hovering over head with a tiny lightning bolt!
        c.ellipse(10, 4.5, 3.2, 2.4, base)
        c.ellipse(14, 3.5, 3.8, 2.8, hi)
        c.ellipse(18, 4.8, 2.8, 2.2, base)
        c.line(14, 6, 12, 8, gold); c.line(12, 8, 15, 9, gold)
        c.set(10, 8, cyan); c.set(17, 8, cyan)
    elif iid == "head_angel_halo":
        # Floating glowing golden ring above the panda's head!
        c.ellipse(13.5, 3.0, 5.8, 1.8, base)
        c.ellipse(13.5, 3.0, 3.8, 0.9, (0, 0, 0, 0))
        c.set(11, 2, WHITE); c.set(16, 2, WHITE)
    elif iid == "head_devil_horns":
        # Curved crimson imp horns!
        c.poly([(9, 7), (6, 2), (10, 4), (11, 7)], base)
        c.poly([(18, 7), (21, 2), (17, 4), (16, 7)], base)
        c.set(7, 3, hi); c.set(20, 3, hi)
    elif iid == "head_dino_crest":
        # Cute green dinosaur hood with spiky orange dorsal plates!
        c.ellipse(13.5, 6.8, 6.2, 3.0, base)
        for sx in (9, 12, 15, 18):
            c.poly([(sx, 5), (sx + 1, 2), (sx + 2, 5)], orange)
        c.set(10, 7, hi); c.set(16, 7, hi)
    elif iid == "head_mini_panda":
        # A tiny adorable baby panda sitting on top of the panda's head!
        c.ellipse(13.5, 5.0, 4.2, 3.2, WHITE)
        c.ellipse(10, 2.5, 1.5, 1.5, INK)
        c.ellipse(17, 2.5, 1.5, 1.5, INK)
        c.rect(11, 4, 2, 2, INK); c.set(11, 4, WHITE)
        c.rect(15, 4, 2, 2, INK); c.set(16, 4, WHITE)
        c.set(13, 6, pink); c.set(14, 6, pink)
    elif iid == "head_sushi_hat":
        # Giant salmon nigiri piece strapped onto the head with nori belt!
        c.ellipse(13.5, 6.8, 6.0, 2.4, WHITE)
        c.ellipse(13.5, 5.0, 6.4, 2.0, base)
        c.line(9, 4, 11, 6, WHITE); c.line(13, 4, 15, 6, WHITE); c.line(17, 4, 18, 6, WHITE)
        c.rect(12, 3, 3, 6, INK)  # nori strap
    elif iid == "head_ice_cream":
        # Upside-down waffle cone with pink melted ice cream dripping down!
        c.ellipse(13.5, 7.2, 5.8, 2.4, base)
        c.set(9, 9, base); c.set(14, 10, base); c.set(18, 9, base)  # drips
        c.poly([(10, 6), (14, 0), (18, 6)], hex_rgba("#D99B52"))
        c.set(13, 4, brown); c.set(15, 4, brown)
    elif iid == "head_birthday_cake":
        # Two-tier frosted birthday cake with 3 lit candles!
        c.rect(8, 6, 12, 3, base)
        c.rect(10, 4, 8, 2, WHITE)
        for cx in (11, 14, 16):
            c.rect(cx, 2, 1, 2, cyan)
            c.set(cx, 1, gold); c.set(cx, 0, orange)
    elif iid == "head_crystal_crown":
        # Jagged glowing cyan ice-crystal crown!
        c.rect(8, 7, 12, 2, dk)
        c.poly([(9, 7), (10, 3), (12, 7)], base)
        c.poly([(12, 7), (14, 1), (16, 7)], WHITE)
        c.poly([(15, 7), (17, 3), (19, 7)], base)
        c.set(14, 4, cyan)
    elif iid == "head_pirate_bandana":
        # Tied red bandana with dangling tails on the side + white skull!
        c.ellipse(13.5, 7.0, 6.2, 2.6, base)
        c.rect(8, 7, 12, 2, dk)
        c.line(19, 7, 23, 9, base); c.line(19, 8, 22, 11, dk)  # knot tails
        c.ellipse(13.5, 6.5, 1.3, 1.2, WHITE)
    elif iid == "head_laurel_wreath":
        # Classic Greek golden-green leafy victory crown!
        for x in range(8, 20, 2):
            c.set(x, 7, base); c.set(x + 1, 6, hi)
            c.set(x, 8, dk)
        c.set(8, 6, gold); c.set(19, 6, gold); c.set(13, 6, gold)

    c.outline(INK)
    return c
