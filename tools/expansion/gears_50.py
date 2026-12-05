"""50 wild, totally unique 28x32 fitted panda gears/accessories."""
from .gfx import Canvas, INK, WHITE, CREAM, hex_rgba, shade

NEW_BACK_ACCESSORIES = {
    "acc_jetpack",
    "acc_bat_wings",
    "acc_butterfly_wings",
    "acc_dragon_wings",
    "acc_fairy_wings",
    "acc_snail_shell",
    "acc_turtle_shell",
    "acc_wizard_cape",
    "acc_royal_cape",
    "acc_peacock_wings",
    "acc_windup_key",
    "acc_propeller_pack",
    "acc_surfboard",
    "acc_arrow_quiver",
}

GEARS_50 = [
    {"id": "acc_shoulder_parrot", "name": "Shoulder Parrot", "category": "accessory", "rarity": "epic", "glyph": "🦜", "color": "#E63946"},
    {"id": "acc_shoulder_nest", "name": "Shoulder Nest", "category": "accessory", "rarity": "epic", "glyph": "🪺", "color": "#9E6B3B"},
    {"id": "acc_ghost_buddy", "name": "Ghost Buddy", "category": "accessory", "rarity": "epic", "glyph": "👻", "color": "#F0F6FF"},
    {"id": "acc_dragon_buddy", "name": "Mini Dragon", "category": "accessory", "rarity": "legendary", "glyph": "🐉", "color": "#3FA65C"},
    {"id": "acc_bee_buddy", "name": "Bee Buddy", "category": "accessory", "rarity": "rare", "glyph": "🐝", "color": "#FFD447"},
    {"id": "acc_ufo_buddy", "name": "Mini UFO Buddy", "category": "accessory", "rarity": "legendary", "glyph": "🛸", "color": "#7E8FA6"},
    {"id": "acc_jetpack", "name": "Rocket Jetpack", "category": "accessory", "rarity": "legendary", "glyph": "🚀", "color": "#E8EEF5"},
    {"id": "acc_bat_wings", "name": "Bat Wings", "category": "accessory", "rarity": "epic", "glyph": "🦇", "color": "#3C2A4D"},
    {"id": "acc_butterfly_wings", "name": "Butterfly Wings", "category": "accessory", "rarity": "epic", "glyph": "🦋", "color": "#FF7AA8"},
    {"id": "acc_dragon_wings", "name": "Dragon Wings", "category": "accessory", "rarity": "legendary", "glyph": "🐲", "color": "#D93829"},
    {"id": "acc_fairy_wings", "name": "Fairy Wings", "category": "accessory", "rarity": "epic", "glyph": "🧚", "color": "#8CE8FF"},
    {"id": "acc_snail_shell", "name": "Snail Shell", "category": "accessory", "rarity": "rare", "glyph": "🐌", "color": "#D9924A"},
    {"id": "acc_turtle_shell", "name": "Turtle Shell", "category": "accessory", "rarity": "rare", "glyph": "🐢", "color": "#43A047"},
    {"id": "acc_wizard_cape", "name": "Starry Cape", "category": "accessory", "rarity": "epic", "glyph": "🧙", "color": "#3C2A7A"},
    {"id": "acc_royal_cape", "name": "Royal Cape", "category": "accessory", "rarity": "legendary", "glyph": "👑", "color": "#C92A3E"},
    {"id": "acc_peacock_wings", "name": "Peacock Fan", "category": "accessory", "rarity": "legendary", "glyph": "🦚", "color": "#1E90A8"},
    {"id": "acc_windup_key", "name": "Wind-Up Key", "category": "accessory", "rarity": "rare", "glyph": "🔑", "color": "#FFD447"},
    {"id": "acc_propeller_pack", "name": "Copter Pack", "category": "accessory", "rarity": "epic", "glyph": "🚁", "color": "#3498DB"},
    {"id": "acc_surfboard", "name": "Surfboard", "category": "accessory", "rarity": "rare", "glyph": "🏄", "color": "#2EC4B6"},
    {"id": "acc_arrow_quiver", "name": "Arrow Quiver", "category": "accessory", "rarity": "rare", "glyph": "🏹", "color": "#9E6334"},
    {"id": "acc_rubber_chicken", "name": "Rubber Chicken", "category": "accessory", "rarity": "epic", "glyph": "🐔", "color": "#FFE047"},
    {"id": "acc_pizza_shield", "name": "Pizza Shield", "category": "accessory", "rarity": "epic", "glyph": "🍕", "color": "#F5C644"},
    {"id": "acc_witch_broom", "name": "Witch Broom", "category": "accessory", "rarity": "rare", "glyph": "🧹", "color": "#9E6B3B"},
    {"id": "acc_fishing_rod", "name": "Fishing Rod", "category": "accessory", "rarity": "rare", "glyph": "🎣", "color": "#8C5830"},
    {"id": "acc_giant_lollipop", "name": "Giant Lollipop", "category": "accessory", "rarity": "common", "glyph": "🍭", "color": "#FF69B4"},
    {"id": "acc_trident", "name": "Golden Trident", "category": "accessory", "rarity": "legendary", "glyph": "🔱", "color": "#FFD447"},
    {"id": "acc_bubble_wand", "name": "Bubble Wand", "category": "accessory", "rarity": "common", "glyph": "🫧", "color": "#FF85D5"},
    {"id": "acc_banjo", "name": "Country Banjo", "category": "accessory", "rarity": "rare", "glyph": "🪕", "color": "#E8C48B"},
    {"id": "acc_telescope", "name": "Brass Spyglass", "category": "accessory", "rarity": "rare", "glyph": "🔭", "color": "#D9A43E"},
    {"id": "acc_magnifying_glass", "name": "Detective Glass", "category": "accessory", "rarity": "common", "glyph": "🔍", "color": "#7AD7F0"},
    {"id": "acc_rainbow_umbrella", "name": "Rainbow Umbrella", "category": "accessory", "rarity": "epic", "glyph": "☂️", "color": "#FF5964"},
    {"id": "acc_boomerang", "name": "Boomerang", "category": "accessory", "rarity": "common", "glyph": "🪃", "color": "#D97A36"},
    {"id": "acc_rubber_ducky", "name": "Rubber Ducky", "category": "accessory", "rarity": "common", "glyph": "🦆", "color": "#FFE047"},
    {"id": "acc_teddy_bear", "name": "Mini Teddy", "category": "accessory", "rarity": "common", "glyph": "🧸", "color": "#BA7B4A"},
    {"id": "acc_treasure_chest", "name": "Treasure Chest", "category": "accessory", "rarity": "legendary", "glyph": "💰", "color": "#A86428"},
    {"id": "acc_lantern", "name": "Glowing Lantern", "category": "accessory", "rarity": "rare", "glyph": "🏮", "color": "#FF5A36"},
    {"id": "acc_torch", "name": "Flaming Torch", "category": "accessory", "rarity": "rare", "glyph": "🔥", "color": "#FF7A1F"},
    {"id": "acc_magic_potion", "name": "Magic Potion", "category": "accessory", "rarity": "rare", "glyph": "🧪", "color": "#A64DFF"},
    {"id": "acc_snow_globe", "name": "Snow Globe", "category": "accessory", "rarity": "epic", "glyph": "🔮", "color": "#8CE8FF"},
    {"id": "acc_boombox", "name": "Retro Boombox", "category": "accessory", "rarity": "epic", "glyph": "📻", "color": "#4A5568"},
    {"id": "acc_plunger_staff", "name": "Plunger Staff", "category": "accessory", "rarity": "rare", "glyph": "🪠", "color": "#D9433B"},
    {"id": "acc_giant_toothbrush", "name": "Giant Brush", "category": "accessory", "rarity": "legendary", "glyph": "🪥", "color": "#2EC4B6"},
    {"id": "acc_monocle", "name": "Gold Monocle", "category": "accessory", "rarity": "rare", "glyph": "🧐", "color": "#FFD447"},
    {"id": "acc_groucho_glasses", "name": "Disguise Mask", "category": "accessory", "rarity": "rare", "glyph": "🥸", "color": "#2E2833"},
    {"id": "acc_snorkel_mask", "name": "Snorkel Mask", "category": "accessory", "rarity": "rare", "glyph": "🤿", "color": "#38A3E8"},
    {"id": "acc_vr_headset", "name": "VR Headset", "category": "accessory", "rarity": "epic", "glyph": "🥽", "color": "#E8EEF5"},
    {"id": "acc_3d_glasses", "name": "3D Glasses", "category": "accessory", "rarity": "common", "glyph": "🕶️", "color": "#FFFFFF"},
    {"id": "acc_heart_shades", "name": "Heart Shades", "category": "accessory", "rarity": "rare", "glyph": "💖", "color": "#FF4D8D"},
    {"id": "acc_star_shades", "name": "Star Shades", "category": "accessory", "rarity": "epic", "glyph": "⭐", "color": "#FFD447"},
    {"id": "acc_gold_chain", "name": "Bling Chain", "category": "accessory", "rarity": "epic", "glyph": "⛓️", "color": "#FFD447"},
]


def draw_gear_50(item):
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

    if iid == "acc_shoulder_parrot":
        # Colorful tropical macaw parrot perched right on the panda's right shoulder!
        c.ellipse(23, 18, 2.5, 3.0, base)  # red body
        c.ellipse(23, 14.5, 2.0, 2.0, base)  # head
        c.set(22, 14, WHITE); c.set(22, 14, INK)  # eye
        c.poly([(20, 14), (21, 16), (22, 15)], gold)  # curved beak
        c.rect(23, 17, 2, 3, blue); c.set(23, 17, gold)  # blue/gold wing
        c.line(24, 21, 26, 25, green); c.line(23, 21, 25, 25, blue)  # long tail!
        c.set(22, 21, orange); c.set(23, 21, orange)  # claws on shoulder
    elif iid == "acc_shoulder_nest":
        # Cozy twig bird nest sitting on the left shoulder with 2 eggs & peeking chick!
        c.ellipse(4.5, 20.5, 3.5, 1.8, base)
        c.ellipse(4.5, 20.0, 2.5, 1.0, dk)
        c.line(1, 20, 3, 21, brown); c.line(6, 21, 8, 20, brown)
        c.ellipse(3.5, 18.8, 1.1, 1.3, cyan)  # egg
        c.ellipse(5.5, 18.2, 1.5, 1.5, gold)  # baby chick
        c.set(6, 18, INK); c.set(7, 18, orange)
    elif iid == "acc_ghost_buddy":
        # Cute little floating white ghost hovering beside the panda!
        c.ellipse(23.5, 14.5, 3.0, 3.5, base)
        c.rect(21, 16, 6, 3, base)
        c.set(21, 19, base); c.set(23, 19, base); c.set(26, 19, base)
        c.set(22, 14, INK); c.set(25, 14, INK)
        c.set(23, 16, pink)
    elif iid == "acc_dragon_buddy":
        # Tiny green flying dragon floating beside the panda breathing a spark!
        c.ellipse(23.5, 14.5, 2.5, 2.0, base)
        c.ellipse(22, 12.5, 1.8, 1.6, base)
        c.set(21, 12, gold)  # eye
        c.poly([(24, 13), (27, 10), (26, 14)], orange)  # wing
        c.line(25, 16, 27, 18, dk)  # tail
        c.set(19, 13, orange); c.set(18, 12, gold)  # fire spark
    elif iid == "acc_bee_buddy":
        # Plump striped bumblebee buzzing beside the panda's ear!
        c.ellipse(23.5, 12.5, 2.6, 2.0, base)
        c.rect(22, 11, 1, 4, INK); c.rect(24, 11, 1, 4, INK)
        c.ellipse(23, 10, 1.4, 1.2, WHITE); c.ellipse(25, 10, 1.2, 1.0, WHITE)
        c.set(21, 12, INK)
    elif iid == "acc_ufo_buddy":
        # Tiny silver flying saucer orbiting beside the panda!
        c.ellipse(23.5, 12.5, 3.5, 1.3, base)
        c.ellipse(23.5, 11.2, 1.8, 1.2, cyan)
        c.set(21, 13, gold); c.set(23, 13, red); c.set(26, 13, green)
        c.poly([(22, 14), (25, 14), (26, 17), (21, 17)], (100, 255, 150, 130))
    elif iid == "acc_jetpack":
        # Twin metallic rocket thrusters behind the panda blasting orange flames!
        c.rect(4, 19, 4, 7, base); c.rect(20, 19, 4, 7, base)
        c.rect(4, 18, 4, 2, red); c.rect(20, 18, 4, 2, red)
        c.poly([(4, 26), (7, 26), (5, 31)], orange); c.set(5, 28, gold)
        c.poly([(20, 26), (23, 26), (22, 31)], orange); c.set(22, 28, gold)
    elif iid == "acc_bat_wings":
        # Spooky scalloped purple-black bat wings spreading wide behind!
        c.poly([(9, 21), (2, 14), (1, 22), (4, 21), (6, 24), (9, 24)], base)
        c.poly([(18, 21), (25, 14), (26, 22), (23, 21), (21, 24), (18, 24)], base)
        c.line(9, 21, 2, 15, hi); c.line(18, 21, 25, 15, hi)
    elif iid == "acc_butterfly_wings":
        # Big vibrant pink & cyan monarch butterfly wings behind!
        c.ellipse(4.5, 19.5, 3.8, 3.2, base); c.ellipse(5.5, 24.5, 2.8, 2.4, purple)
        c.ellipse(23.5, 19.5, 3.8, 3.2, base); c.ellipse(22.5, 24.5, 2.8, 2.4, purple)
        c.set(4, 19, cyan); c.set(23, 19, cyan); c.set(5, 24, gold); c.set(22, 24, gold)
    elif iid == "acc_dragon_wings":
        # Huge crimson spiked dragon wings behind!
        c.poly([(9, 21), (1, 13), (2, 25), (9, 25)], base)
        c.poly([(18, 21), (26, 13), (25, 25), (18, 25)], base)
        c.poly([(8, 22), (3, 17), (4, 24), (8, 24)], orange)
        c.poly([(19, 22), (24, 17), (23, 24), (19, 24)], orange)
    elif iid == "acc_fairy_wings":
        # Translucent shimmering cyan fairy wings with sparkle dust!
        c.ellipse(5, 19, 3.6, 2.2, (140, 232, 255, 190))
        c.ellipse(23, 19, 3.6, 2.2, (140, 232, 255, 190))
        c.ellipse(6, 23, 2.6, 1.8, (255, 180, 230, 190))
        c.ellipse(22, 23, 2.6, 1.8, (255, 180, 230, 190))
        c.set(3, 17, WHITE); c.set(25, 17, WHITE)
    elif iid == "acc_snail_shell":
        # Giant spiraled golden-brown snail shell peeking out behind the panda!
        c.ellipse(5.5, 22.0, 4.2, 4.5, base)
        c.ellipse(22.5, 22.0, 4.2, 4.5, base)
        c.ellipse(5.5, 22.0, 2.2, 2.4, hi); c.set(5, 22, dk)
        c.ellipse(22.5, 22.0, 2.2, 2.4, hi); c.set(22, 22, dk)
    elif iid == "acc_turtle_shell":
        # Chunky green hexagonal turtle shell on the panda's back!
        c.ellipse(13.5, 23.0, 9.5, 5.2, base)
        c.rect(5, 22, 18, 2, CREAM)  # shell rim
        c.set(6, 20, dk); c.set(21, 20, dk)
    elif iid == "acc_wizard_cape":
        # Billowing starry midnight-blue wizard cape behind!
        c.poly([(8, 19), (19, 19), (25, 30), (2, 30)], base)
        c.set(5, 26, gold); c.set(22, 25, gold); c.set(4, 29, WHITE); c.set(23, 28, cyan)
    elif iid == "acc_royal_cape":
        # Plush crimson king's cape with white & black-spotted ermine fur trim!
        c.poly([(8, 19), (19, 19), (25, 30), (2, 30)], base)
        c.rect(2, 29, 24, 2, WHITE)
        for x in (4, 8, 20, 24):
            c.set(x, 30, INK)
    elif iid == "acc_peacock_wings":
        # Huge dramatic peacock feather fan spreading behind the whole panda!
        c.ellipse(13.5, 18.0, 12.0, 9.0, base)
        for fx, fy in ((4, 15), (7, 11), (20, 11), (23, 15), (3, 21), (24, 21)):
            c.ellipse(fx, fy, 1.5, 1.5, gold)
            c.set(fx, fy, blue)
    elif iid == "acc_windup_key":
        # Giant golden toy wind-up key sticking out behind!
        c.rect(19, 21, 4, 2, base)
        c.ellipse(24.5, 19.5, 2.2, 2.2, base); c.ellipse(24.5, 19.5, 1.0, 1.0, (0, 0, 0, 0))
        c.ellipse(24.5, 24.5, 2.2, 2.2, base); c.ellipse(24.5, 24.5, 1.0, 1.0, (0, 0, 0, 0))
    elif iid == "acc_propeller_pack":
        # Blue backpack with a tall spinning helicopter rotor rising above!
        c.rect(5, 20, 3, 6, base); c.rect(20, 20, 3, 6, base)
        c.rect(21, 14, 2, 7, WHITE)
        c.rect(17, 13, 10, 2, gold)
    elif iid == "acc_surfboard":
        # Bright teal tropical surfboard strapped diagonally across the back!
        c.poly([(22, 10), (26, 12), (7, 30), (3, 28)], base)
        c.line(24, 11, 5, 29, gold)  # racing stripe
    elif iid == "acc_arrow_quiver":
        # Leather archer's quiver with 3 red-feathered arrows peeking over shoulder!
        c.poly([(20, 16), (25, 17), (22, 25), (18, 24)], base)
        for ax in (21, 23, 25):
            c.line(ax, 12, ax - 1, 16, CREAM)
            c.set(ax, 12, red); c.set(ax + 1, 13, red)
    elif iid == "acc_rubber_chicken":
        # Hilarious screaming yellow rubber chicken held in right paw!
        c.ellipse(23, 21, 2.2, 2.8, base)
        c.rect(22, 16, 2, 4, base)
        c.ellipse(23, 15, 1.8, 1.6, base)
        c.set(22, 14, INK); c.set(24, 15, red)  # open beak
        c.set(23, 13, red)  # comb
        c.line(22, 24, 21, 26, orange); c.line(24, 24, 25, 26, orange)
    elif iid == "acc_pizza_shield":
        # Giant pepperoni pizza slice held as a knight's shield!
        c.poly([(19, 19), (26, 19), (23, 27)], base)
        c.rect(19, 18, 8, 2, hex_rgba("#C77A32"))  # crust
        c.set(21, 21, red); c.set(24, 21, red); c.set(23, 24, red)  # pepperoni
    elif iid == "acc_witch_broom":
        # Wooden witch's broomstick with straw bristles!
        c.line(20, 27, 25, 11, base)
        c.poly([(17, 26), (23, 26), (24, 30), (16, 30)], gold)
        c.rect(18, 26, 5, 1, red)
    elif iid == "acc_fishing_rod":
        # Curved fishing pole with a tiny blue fish dangling on the line!
        c.line(20, 24, 25, 11, base)
        c.line(25, 11, 25, 21, WHITE)
        c.ellipse(25, 22.5, 1.6, 2.2, cyan)  # dangling fish!
        c.set(25, 24, blue)
    elif iid == "acc_giant_lollipop":
        # Oversized pink-and-white swirl carnival lollipop!
        c.line(22, 20, 22, 27, WHITE)
        c.ellipse(22.5, 16.5, 3.8, 3.8, base)
        c.ellipse(22.5, 16.5, 2.2, 2.2, WHITE)
        c.ellipse(22.5, 16.5, 1.1, 1.1, cyan)
    elif iid == "acc_trident":
        # Tall gleaming golden Poseidon trident!
        c.line(23, 13, 23, 28, base)
        c.rect(20, 14, 7, 2, base)
        c.rect(20, 10, 1, 5, hi); c.rect(23, 9, 1, 6, WHITE); c.rect(26, 10, 1, 5, hi)
    elif iid == "acc_bubble_wand":
        # Pink bubble wand blowing floating iridescent bubbles!
        c.line(21, 25, 23, 19, base)
        c.ellipse(23.5, 17.5, 1.8, 1.8, base); c.ellipse(23.5, 17.5, 0.8, 0.8, (0, 0, 0, 0))
        c.ellipse(25, 13, 1.5, 1.5, cyan); c.set(24, 12, WHITE)
        c.ellipse(21, 11, 1.1, 1.1, pink)
    elif iid == "acc_banjo":
        # Round country banjo with long neck & strings!
        c.ellipse(22.5, 23.5, 3.2, 3.2, base)
        c.ellipse(22.5, 23.5, 2.2, 2.2, WHITE)
        c.line(23, 20, 26, 12, brown)
        c.set(22, 23, brown); c.set(23, 23, brown)
    elif iid == "acc_telescope":
        # Collapsible golden pirate brass spyglass!
        c.line(20, 24, 26, 16, base)
        c.line(21, 24, 27, 16, hi)
        c.rect(25, 15, 2, 2, cyan)
    elif iid == "acc_magnifying_glass":
        # Detective magnifying glass with gleaming cyan lens!
        c.line(21, 25, 23, 21, brown)
        c.ellipse(23.5, 18.0, 3.0, 3.0, gold)
        c.ellipse(23.5, 18.0, 2.0, 2.0, base)
        c.set(22, 17, WHITE)
    elif iid == "acc_rainbow_umbrella":
        # Open colorful rainbow umbrella held over the right side!
        c.line(22, 15, 22, 25, brown); c.set(21, 25, brown)
        c.poly([(16, 15), (22, 10), (27, 15)], base)
        c.rect(18, 13, 2, 2, gold); c.rect(20, 12, 2, 3, green); c.rect(23, 13, 2, 2, blue)
    elif iid == "acc_boomerang":
        # Curved wooden boomerang with red stripe!
        c.line(20, 24, 22, 18, base); c.line(22, 18, 26, 16, base)
        c.line(21, 24, 23, 19, hi); c.line(23, 19, 26, 17, hi)
        c.set(22, 18, red); c.set(25, 16, WHITE)
    elif iid == "acc_rubber_ducky":
        # Cute little yellow bath duck held in right paw!
        c.ellipse(23, 22.5, 2.8, 2.0, base)
        c.ellipse(22, 19.5, 1.8, 1.8, base)
        c.set(21, 19, INK); c.rect(19, 20, 2, 1, orange)
    elif iid == "acc_teddy_bear":
        # Adorable tiny brown plush teddy bear!
        c.ellipse(23, 23, 2.4, 2.6, base)
        c.ellipse(23, 19.5, 2.0, 1.8, base)
        c.set(21, 18, base); c.set(25, 18, base)
        c.set(22, 19, INK); c.set(24, 19, INK); c.set(23, 20, CREAM)
        c.set(23, 22, red)  # bow tie
    elif iid == "acc_treasure_chest":
        # Mini open pirate chest overflowing with gold coins & ruby!
        c.rect(19, 22, 7, 5, base)
        c.rect(19, 20, 7, 2, dk)
        c.rect(20, 21, 5, 2, gold)
        c.set(22, 21, red); c.set(24, 21, cyan)
    elif iid == "acc_lantern":
        # Glowing red-gold Japanese paper lantern hanging from a stick!
        c.line(20, 23, 24, 16, brown)
        c.ellipse(24, 20, 2.6, 3.0, base)
        c.ellipse(24, 20, 1.4, 1.6, gold)
        c.rect(23, 17, 2, 1, INK); c.rect(23, 23, 2, 1, INK)
    elif iid == "acc_torch":
        # Adventurer's wooden torch with flickering orange/gold flame!
        c.rect(22, 19, 2, 8, brown)
        c.ellipse(23, 17, 2.4, 2.8, base)
        c.ellipse(23, 17.5, 1.4, 1.8, gold)
        c.set(23, 14, WHITE)
    elif iid == "acc_magic_potion":
        # Glowing purple alchemist's flask with cork & sparkles!
        c.ellipse(23, 23, 2.8, 2.6, base)
        c.rect(22, 19, 2, 2, WHITE)
        c.rect(22, 18, 2, 1, brown)
        c.set(22, 22, WHITE); c.set(25, 19, cyan)
    elif iid == "acc_snow_globe":
        # Glass snow globe with tiny pine tree & snowflakes inside!
        c.ellipse(23, 20.5, 3.2, 3.2, base)
        c.poly([(23, 18), (21, 22), (25, 22)], green)  # mini pine
        c.set(22, 19, WHITE); c.set(24, 20, WHITE)
        c.rect(20, 23, 6, 2, brown)
    elif iid == "acc_boombox":
        # Classic 80s silver-and-dark boombox resting on shoulder!
        c.rect(18, 17, 9, 5, base)
        c.rect(20, 15, 5, 2, WHITE)  # handle
        c.ellipse(20, 19.5, 1.5, 1.5, INK); c.set(20, 19, cyan)
        c.ellipse(25, 19.5, 1.5, 1.5, INK); c.set(25, 19, cyan)
        c.rect(22, 19, 2, 2, gold)
    elif iid == "acc_plunger_staff":
        # Mighty toilet plunger held like a royal scepter!
        c.rect(22, 17, 2, 10, brown)
        c.ellipse(23, 15.5, 2.8, 2.0, base)
        c.set(22, 14, hi)
    elif iid == "acc_giant_toothbrush":
        # Comically giant mint-teal sonic toothbrush with sparkling foam!
        c.rect(22, 12, 2, 16, base)
        c.rect(24, 12, 3, 5, WHITE)  # bristles
        c.rect(24, 12, 3, 1, cyan); c.rect(24, 14, 3, 1, cyan)
        c.set(26, 11, WHITE); c.set(21, 13, gold)
    elif iid == "acc_monocle":
        # Dapper golden monocle over the right eye with dangling chain!
        c.ellipse(18.5, 14.0, 2.6, 2.4, base)
        c.ellipse(18.5, 14.0, 1.6, 1.5, (180, 240, 255, 110))
        c.line(21, 15, 22, 21, gold)
    elif iid == "acc_groucho_glasses":
        # Classic silly disguise: thick glasses, big pink nose & bushy mustache!
        c.rect(6, 12, 16, 2, base)
        c.ellipse(13.5, 15.5, 2.0, 1.6, pink)  # fake nose
        c.ellipse(11.5, 17.5, 2.4, 1.2, base)  # mustache L
        c.ellipse(15.5, 17.5, 2.4, 1.2, base)  # mustache R
    elif iid == "acc_snorkel_mask":
        # Blue diving goggles + curved yellow snorkel tube on right!
        c.rect(6, 12, 16, 4, base)
        c.rect(7, 13, 6, 2, cyan); c.rect(15, 13, 6, 2, cyan)
        c.set(8, 13, WHITE); c.set(16, 13, WHITE)
        c.rect(22, 8, 2, 8, gold); c.set(23, 8, orange)  # snorkel tube
    elif iid == "acc_vr_headset":
        # Sleek futuristic white VR visor with glowing neon cyan lightbar!
        c.rect(5, 11, 18, 6, base)
        c.rect(6, 12, 16, 4, INK)
        c.rect(7, 13, 14, 2, cyan)
        c.rect(9, 13, 4, 1, WHITE)
    elif iid == "acc_3d_glasses":
        # Retro white cardboard 3D cinema glasses (one red lens, one cyan lens)!
        c.rect(5, 12, 18, 4, WHITE)
        c.rect(6, 13, 6, 2, red)
        c.rect(16, 13, 6, 2, cyan)
    elif iid == "acc_heart_shades":
        # Glamorous hot-pink heart-shaped sunglasses!
        for cx in (9, 18):
            c.ellipse(cx - 1, 13, 1.6, 1.5, base)
            c.ellipse(cx + 1, 13, 1.6, 1.5, base)
            c.poly([(cx - 3, 13), (cx + 3, 13), (cx, 16)], base)
            c.set(cx - 1, 12, WHITE)
        c.rect(12, 13, 4, 1, gold)
    elif iid == "acc_star_shades":
        # Rockstar oversized golden star-shaped sunglasses!
        for cx in (9, 18):
            c.poly([(cx, 10), (cx + 1, 12), (cx + 3, 13), (cx + 1, 14), (cx + 2, 16),
                    (cx, 15), (cx - 2, 16), (cx - 1, 14), (cx - 3, 13), (cx - 1, 12)], base)
            c.set(cx, 13, WHITE)
        c.rect(12, 13, 4, 1, orange)
    elif iid == "acc_gold_chain":
        # Chunky golden rapper chain with gleaming diamond medallion!
        c.line(9, 20, 13, 24, base); c.line(18, 20, 14, 24, base)
        c.ellipse(13.5, 24.5, 2.0, 2.0, base)
        c.set(13, 24, cyan); c.set(14, 24, WHITE)

    c.outline(INK)
    return c
