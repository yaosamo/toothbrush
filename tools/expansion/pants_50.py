"""50 odd, wild, totally distinct 28x32 fitted panda pants/bottoms."""
from .gfx import Canvas, INK, WHITE, CREAM, hex_rgba, shade

PANTS_50 = [
    {"id": "pants_wooden_barrel", "name": "Wooden Barrel", "category": "bottoms", "rarity": "epic", "glyph": "🛢️", "color": "#9E6334"},
    {"id": "pants_mermaid_tail", "name": "Mermaid Tail", "category": "bottoms", "rarity": "legendary", "glyph": "🧜", "color": "#2EC4B6"},
    {"id": "pants_octopus_legs", "name": "Octopus Legs", "category": "bottoms", "rarity": "epic", "glyph": "🐙", "color": "#E84A7F"},
    {"id": "pants_bouncy_springs", "name": "Spring Legs", "category": "bottoms", "rarity": "epic", "glyph": "🌀", "color": "#A3B4C7"},
    {"id": "pants_clown_balloons", "name": "Clown Bloomers", "category": "bottoms", "rarity": "rare", "glyph": "🤡", "color": "#FF5964"},
    {"id": "pants_dino_tail", "name": "Dino Tail Pants", "category": "bottoms", "rarity": "epic", "glyph": "🦖", "color": "#43A047"},
    {"id": "pants_pirate_pegleg", "name": "Pirate Peg Leg", "category": "bottoms", "rarity": "rare", "glyph": "🏴‍☠️", "color": "#384B6E"},
    {"id": "pants_frog_flippers", "name": "Frog Flippers", "category": "bottoms", "rarity": "rare", "glyph": "🐸", "color": "#58C24A"},
    {"id": "pants_rocket_boots", "name": "Rocket Boots", "category": "bottoms", "rarity": "legendary", "glyph": "🚀", "color": "#E63946"},
    {"id": "pants_cloud_skirt", "name": "Cloud Skirt", "category": "bottoms", "rarity": "epic", "glyph": "☁️", "color": "#F0F6FF"},
    {"id": "pants_banana_skirt", "name": "Banana Skirt", "category": "bottoms", "rarity": "rare", "glyph": "🍌", "color": "#FFE047"},
    {"id": "pants_genie_smoke", "name": "Genie Smoke Tail", "category": "bottoms", "rarity": "legendary", "glyph": "🧞", "color": "#4EA8DE"},
    {"id": "pants_unicycle", "name": "Unicycle Wheel", "category": "bottoms", "rarity": "epic", "glyph": "🛞", "color": "#E63946"},
    {"id": "pants_flowerpot_base", "name": "Potted Plant", "category": "bottoms", "rarity": "epic", "glyph": "🪴", "color": "#C96A3B"},
    {"id": "pants_ufo_beam", "name": "Tractor Beam", "category": "bottoms", "rarity": "legendary", "glyph": "🛸", "color": "#52FF9A"},
    {"id": "pants_knight_greaves", "name": "Steel Greaves", "category": "bottoms", "rarity": "rare", "glyph": "🛡️", "color": "#9AA6B8"},
    {"id": "pants_roller_skates", "name": "Roller Skates", "category": "bottoms", "rarity": "rare", "glyph": "🛼", "color": "#FF69B4"},
    {"id": "pants_wooden_stilts", "name": "Circus Stilts", "category": "bottoms", "rarity": "rare", "glyph": "🎪", "color": "#C48241"},
    {"id": "pants_cardboard_box", "name": "Cardboard Box", "category": "bottoms", "rarity": "common", "glyph": "📦", "color": "#C99A63"},
    {"id": "pants_hula_skirt", "name": "Hula Grass Skirt", "category": "bottoms", "rarity": "common", "glyph": "🌺", "color": "#64B844"},
    {"id": "pants_taco_shell", "name": "Taco Pants", "category": "bottoms", "rarity": "epic", "glyph": "🌮", "color": "#F2C14E"},
    {"id": "pants_flamingo_legs", "name": "Flamingo Legs", "category": "bottoms", "rarity": "rare", "glyph": "🦩", "color": "#FF7AA8"},
    {"id": "pants_shark_tail", "name": "Shark Tail", "category": "bottoms", "rarity": "epic", "glyph": "🦈", "color": "#5C7A99"},
    {"id": "pants_bee_stinger", "name": "Bumblebee Pants", "category": "bottoms", "rarity": "rare", "glyph": "🐝", "color": "#FFD447"},
    {"id": "pants_spider_legs", "name": "Spider Legs", "category": "bottoms", "rarity": "epic", "glyph": "🕷️", "color": "#2E2833"},
    {"id": "pants_snowman_base", "name": "Snowman Bottom", "category": "bottoms", "rarity": "rare", "glyph": "⛄", "color": "#F2F8FF"},
    {"id": "pants_bubble_tub", "name": "Bubble Tub", "category": "bottoms", "rarity": "epic", "glyph": "🛁", "color": "#8CE0FF"},
    {"id": "pants_slime_puddle", "name": "Slime Legs", "category": "bottoms", "rarity": "epic", "glyph": "🟢", "color": "#4CE07A"},
    {"id": "pants_rainbow_tutu", "name": "Rainbow Tutu", "category": "bottoms", "rarity": "epic", "glyph": "🌈", "color": "#FF6B9D"},
    {"id": "pants_checkered_race", "name": "Checkered Pants", "category": "bottoms", "rarity": "common", "glyph": "🏁", "color": "#FFFFFF"},
    {"id": "pants_cowboy_chaps", "name": "Cowboy Chaps", "category": "bottoms", "rarity": "rare", "glyph": "🤠", "color": "#9E5A2B"},
    {"id": "pants_samurai_hakama", "name": "Samurai Hakama", "category": "bottoms", "rarity": "rare", "glyph": "⛩️", "color": "#2D3A54"},
    {"id": "pants_disco_flares", "name": "Disco Flares", "category": "bottoms", "rarity": "rare", "glyph": "🪩", "color": "#9B5DE5"},
    {"id": "pants_wizard_robe", "name": "Starry Robe", "category": "bottoms", "rarity": "epic", "glyph": "✨", "color": "#3C2A7A"},
    {"id": "pants_mummy_wraps", "name": "Mummy Wraps", "category": "bottoms", "rarity": "common", "glyph": "🧻", "color": "#E8DFC8"},
    {"id": "pants_pogo_stick", "name": "Pogo Stick", "category": "bottoms", "rarity": "epic", "glyph": "⬆️", "color": "#FF6B1A"},
    {"id": "pants_skis", "name": "Snow Skis", "category": "bottoms", "rarity": "rare", "glyph": "🎿", "color": "#2A9DF4"},
    {"id": "pants_ice_skates", "name": "Ice Skates", "category": "bottoms", "rarity": "common", "glyph": "⛸️", "color": "#D8F0FF"},
    {"id": "pants_duck_feet", "name": "Webbed Duck Feet", "category": "bottoms", "rarity": "common", "glyph": "🦆", "color": "#FF8C24"},
    {"id": "pants_lobster_tail", "name": "Lobster Tail", "category": "bottoms", "rarity": "epic", "glyph": "🦞", "color": "#E03E2D"},
    {"id": "pants_peacock_skirt", "name": "Peacock Fan", "category": "bottoms", "rarity": "legendary", "glyph": "🦚", "color": "#1E90A8"},
    {"id": "pants_dragon_tail", "name": "Dragon Tail", "category": "bottoms", "rarity": "legendary", "glyph": "🐉", "color": "#D93829"},
    {"id": "pants_pumpkin_bloomers", "name": "Pumpkin Pants", "category": "bottoms", "rarity": "rare", "glyph": "🎃", "color": "#F07824"},
    {"id": "pants_gift_box", "name": "Gift Box Pants", "category": "bottoms", "rarity": "rare", "glyph": "🎁", "color": "#E63946"},
    {"id": "pants_jellyfish_skirt", "name": "Jelly Tendrils", "category": "bottoms", "rarity": "epic", "glyph": "🪼", "color": "#D48CFF"},
    {"id": "pants_moon_boots", "name": "Moon Boots", "category": "bottoms", "rarity": "rare", "glyph": "🥾", "color": "#E8EEF5"},
    {"id": "pants_sushi_wrap", "name": "Nori Wrap", "category": "bottoms", "rarity": "common", "glyph": "🍙", "color": "#27402E"},
    {"id": "pants_pineapple_shorts", "name": "Pineapple Shorts", "category": "bottoms", "rarity": "common", "glyph": "🍍", "color": "#F5C644"},
    {"id": "pants_zebra_legs", "name": "Zebra Pants", "category": "bottoms", "rarity": "common", "glyph": "🦓", "color": "#FFFFFF"},
    {"id": "pants_accordion", "name": "Accordion Legs", "category": "bottoms", "rarity": "epic", "glyph": "🪗", "color": "#D9433B"},
]


def draw_pants_50(item):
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

    if iid == "pants_wooden_barrel":
        # Cartoon wooden barrel worn as pants with suspenders!
        c.ellipse(13.5, 27.5, 6.2, 3.2, base)
        c.rect(8, 25, 12, 5, base)
        c.rect(7, 26, 14, 1, hex_rgba("#6E7B8B"))  # metal hoop 1
        c.rect(7, 29, 14, 1, hex_rgba("#6E7B8B"))  # metal hoop 2
        c.line(11, 25, 11, 30, dk); c.line(16, 25, 16, 30, dk)
        c.line(9, 22, 9, 25, red); c.line(18, 22, 18, 25, red)  # suspenders
    elif iid == "pants_mermaid_tail":
        # Shimmering teal mermaid tail curving out to the right with forked fin!
        c.rect(9, 25, 10, 4, base)
        c.poly([(9, 28), (19, 28), (22, 30), (14, 31)], dk)
        c.poly([(21, 29), (26, 26), (25, 31)], hi)  # tail fin
        c.set(11, 26, hi); c.set(14, 27, hi); c.set(17, 26, hi)  # scales
    elif iid == "pants_octopus_legs":
        # 5 wiggly pink octopus tentacles instead of legs!
        c.rect(8, 25, 12, 2, base)
        for tx, ex in ((8, 4), (11, 8), (14, 14), (17, 19), (19, 24)):
            c.line(tx, 27, ex, 30, base)
            c.set(ex, 29, pink)
    elif iid == "pants_bouncy_springs":
        # Coiled metal zig-zag springs for legs!
        c.rect(8, 25, 12, 2, red)  # waist belt
        for sx in (9, 16):
            c.line(sx, 27, sx + 3, 28, base)
            c.line(sx + 3, 28, sx, 29, hi)
            c.line(sx, 29, sx + 3, 30, base)
            c.rect(sx, 30, 4, 1, dk)
    elif iid == "pants_clown_balloons":
        # Giant puffy polka-dot clown balloon bloomers!
        c.ellipse(10, 27.5, 4.2, 2.8, base)
        c.ellipse(17.5, 27.5, 4.2, 2.8, blue)
        c.set(9, 27, gold); c.set(11, 28, WHITE)
        c.set(17, 27, gold); c.set(19, 28, WHITE)
        c.rect(8, 25, 12, 1, gold)
    elif iid == "pants_dino_tail":
        # Scaly green dino pants with a big spiky tail sticking out right!
        c.rect(8, 25, 12, 4, base)
        c.rect(9, 28, 4, 3, base); c.rect(15, 28, 4, 3, base)
        c.poly([(18, 26), (26, 25), (25, 28), (18, 29)], base)
        c.set(20, 25, orange); c.set(23, 24, orange); c.set(25, 25, orange)
    elif iid == "pants_pirate_pegleg":
        # Torn navy pirate breeches + wooden peg leg on right!
        c.rect(8, 25, 12, 3, base)
        c.rect(9, 27, 4, 4, dk)  # left boot
        c.rect(16, 27, 2, 4, brown); c.set(16, 30, gold)  # peg leg!
        c.rect(8, 25, 12, 1, red)  # sash
    elif iid == "pants_frog_flippers":
        # Green frog trunks + giant splayed webbed flipper feet!
        c.rect(8, 25, 12, 3, base)
        c.poly([(6, 30), (12, 28), (12, 31)], hi)
        c.poly([(15, 28), (22, 30), (15, 31)], hi)
        c.set(7, 30, dk); c.set(20, 30, dk)
    elif iid == "pants_rocket_boots":
        # Chunky red jet boots blasting bright orange/yellow flames!
        c.rect(8, 25, 12, 2, hex_rgba("#4A5568"))
        c.rect(8, 27, 5, 3, base); c.rect(15, 27, 5, 3, base)
        c.rect(9, 30, 3, 2, orange); c.set(10, 31, gold)
        c.rect(16, 30, 3, 2, orange); c.set(17, 31, gold)
    elif iid == "pants_cloud_skirt":
        # Fluffy floating cumulus cloud puff around the waist!
        c.ellipse(8, 27.5, 3.2, 2.2, base)
        c.ellipse(13.5, 27.0, 4.2, 2.5, WHITE)
        c.ellipse(19, 27.5, 3.2, 2.2, base)
        c.set(11, 29, cyan); c.set(16, 29, cyan)
    elif iid == "pants_banana_skirt":
        # Ring of hanging yellow bananas like a tropical fruit skirt!
        c.rect(8, 25, 12, 1, green)
        for bx in (7, 10, 13, 16, 19):
            c.rect(bx, 26, 2, 4, base)
            c.set(bx, 29, brown)
    elif iid == "pants_genie_smoke":
        # Swirling magical cyan genie smoke tail tapering to a curl!
        c.ellipse(13.5, 26.5, 5.5, 2.0, base)
        c.ellipse(15.0, 28.5, 3.6, 1.8, hi)
        c.line(16, 29, 22, 30, cyan); c.set(23, 29, WHITE)
        c.rect(8, 25, 12, 1, gold)
    elif iid == "pants_unicycle":
        # Red saddle + single big circus unicycle wheel underneath!
        c.rect(9, 25, 10, 2, base)
        c.rect(13, 26, 2, 3, WHITE)
        c.ellipse(13.5, 29.0, 3.2, 2.8, INK)
        c.ellipse(13.5, 29.0, 1.8, 1.6, base)
        c.set(13, 29, gold)
    elif iid == "pants_flowerpot_base":
        # Panda standing inside a terracotta flowerpot with green leaves!
        c.rect(7, 25, 14, 2, hi)
        c.poly([(8, 27), (19, 27), (18, 31), (9, 31)], base)
        c.set(7, 24, green); c.set(20, 24, green); c.set(14, 25, green)
    elif iid == "pants_ufo_beam":
        # Glowing neon alien tractor-beam skirt floating off the ground!
        c.rect(8, 25, 12, 1, WHITE)
        c.poly([(8, 26), (19, 26), (23, 31), (4, 31)], (82, 255, 154, 175))
        c.set(10, 28, WHITE); c.set(17, 29, WHITE); c.set(13, 30, cyan)
    elif iid == "pants_knight_greaves":
        # Armored steel plate leg guards with gold knee rivets!
        c.rect(8, 25, 12, 2, dk)
        c.rect(8, 27, 5, 4, base); c.rect(15, 27, 5, 4, base)
        c.set(10, 28, gold); c.set(17, 28, gold)
        c.rect(9, 27, 1, 3, hi); c.rect(16, 27, 1, 3, hi)
    elif iid == "pants_roller_skates":
        # Cute shorts + retro pink roller skates with yellow wheels!
        c.rect(8, 25, 12, 3, cyan)
        c.rect(8, 28, 5, 2, base); c.rect(15, 28, 5, 2, base)
        c.set(8, 30, gold); c.set(12, 30, gold); c.set(15, 30, gold); c.set(19, 30, gold)
    elif iid == "pants_wooden_stilts":
        # Striped circus shorts + tall wooden stilts!
        c.rect(8, 25, 12, 2, red); c.rect(11, 25, 2, 2, WHITE); c.rect(15, 25, 2, 2, WHITE)
        c.rect(9, 27, 2, 5, base); c.rect(17, 27, 2, 5, base)
        c.rect(8, 28, 4, 1, gold); c.rect(16, 28, 4, 1, gold)
    elif iid == "pants_cardboard_box":
        # Boxy brown shipping box worn as pants with tape & flaps!
        c.rect(7, 25, 14, 6, base)
        c.rect(7, 25, 14, 1, hi)
        c.rect(13, 25, 2, 6, CREAM)  # packing tape
        c.rect(9, 28, 3, 2, WHITE)  # shipping label
    elif iid == "pants_hula_skirt":
        # Swaying green grass hula skirt with pink hibiscus flowers!
        c.rect(8, 25, 12, 1, pink)
        for gx in range(7, 21):
            c.line(gx, 26, gx + (-1 if gx < 14 else 1), 30, base if gx % 2 else hi)
        c.set(10, 25, gold); c.set(17, 25, gold)
    elif iid == "pants_taco_shell":
        # Giant crunchy U-shaped taco shell stuffed with lettuce & cheese!
        c.ellipse(13.5, 28.0, 7.5, 3.2, base)
        c.rect(7, 25, 14, 2, green)  # lettuce
        c.set(9, 26, red); c.set(14, 26, red); c.set(18, 26, red)  # tomatoes
        c.set(11, 25, gold); c.set(16, 25, gold)  # cheese
    elif iid == "pants_flamingo_legs":
        # Pink feathery tuft + skinny bent flamingo legs!
        c.ellipse(13.5, 26.2, 6.0, 1.8, base)
        c.line(10, 27, 10, 31, pink); c.line(10, 31, 8, 31, orange)
        c.line(17, 27, 19, 29, pink); c.line(19, 29, 16, 30, orange)  # bent leg!
    elif iid == "pants_shark_tail":
        # Sleek blue-grey shark lower body with forked tail fin!
        c.rect(8, 25, 12, 4, base)
        c.rect(10, 26, 8, 3, WHITE)  # shark belly
        c.poly([(19, 27), (26, 25), (23, 28), (26, 31), (19, 29)], dk)
    elif iid == "pants_bee_stinger":
        # Round black-and-yellow striped bumblebee abdomen with pointy stinger!
        c.ellipse(13.5, 27.5, 6.2, 3.0, base)
        c.rect(8, 26, 12, 1, INK); c.rect(8, 28, 12, 1, INK)
        c.poly([(19, 27), (24, 28), (19, 29)], INK)  # stinger
    elif iid == "pants_spider_legs":
        # Six creepy-cute spider legs splaying out from both sides!
        c.rect(8, 25, 12, 3, base)
        for ly in (26, 27, 28):
            c.line(8, ly, 3, ly + 2, base); c.set(3, ly + 2, red)
            c.line(19, ly, 24, ly + 2, base); c.set(24, ly + 2, red)
    elif iid == "pants_snowman_base":
        # Big round snowball bottom with coal buttons!
        c.ellipse(13.5, 28.0, 6.8, 3.4, base)
        c.set(13, 27, INK); c.set(13, 29, INK)
        c.ellipse(11, 26.5, 2.0, 1.0, WHITE)
    elif iid == "pants_bubble_tub":
        # Mini claw-foot bathtub overflowing with soap bubbles!
        c.rect(6, 26, 16, 4, WHITE)
        c.rect(7, 30, 2, 1, gold); c.rect(19, 30, 2, 1, gold)  # claw feet
        for bx in (7, 10, 13, 16, 19):
            c.ellipse(bx, 25.5, 1.8, 1.4, base)
            c.set(bx, 25, WHITE)
    elif iid == "pants_slime_puddle":
        # Gooey neon green melting slime skirt oozing into a puddle!
        c.ellipse(13.5, 29.8, 8.2, 1.6, base)
        c.rect(8, 25, 12, 5, base)
        c.set(10, 27, hi); c.set(15, 26, WHITE); c.set(18, 29, hi)
    elif iid == "pants_rainbow_tutu":
        # Wide frilly 6-color rainbow ballet tutu!
        cols = [red, orange, gold, green, cyan, purple]
        for idx, col in enumerate(cols):
            c.rect(5 + idx * 3, 26, 3, 3, col)
        c.rect(8, 25, 12, 1, WHITE)
    elif iid == "pants_checkered_race":
        # Bold black-and-white racing flag checkered pants!
        for y in range(25, 31):
            for x in range(8, 20):
                if y >= 28 and 13 <= x <= 14:
                    continue
                c.set(x, y, WHITE if (x // 2 + y) % 2 == 0 else INK)
    elif iid == "pants_cowboy_chaps":
        # Western leather chaps with side fringe & golden spurs!
        c.rect(8, 25, 12, 2, blue)
        c.rect(8, 26, 5, 5, base); c.rect(15, 26, 5, 5, base)
        for y in (27, 29):
            c.set(7, y, hi); c.set(20, y, hi)  # fringe
        c.set(8, 30, gold); c.set(19, 30, gold)  # spurs
    elif iid == "pants_samurai_hakama":
        # Wide pleated navy samurai hakama trousers with gold obi sash!
        c.poly([(8, 25), (19, 25), (22, 31), (5, 31)], base)
        c.line(13, 27, 13, 31, INK); c.line(10, 26, 9, 31, dk); c.line(17, 26, 18, 31, dk)
        c.rect(8, 25, 12, 1, gold)
    elif iid == "pants_disco_flares":
        # 70s purple bell-bottom flares with sparkly silver stars!
        c.poly([(8, 25), (13, 25), (13, 31), (5, 31)], base)
        c.poly([(14, 25), (19, 25), (22, 31), (14, 31)], base)
        c.set(7, 30, gold); c.set(20, 30, gold); c.set(10, 27, WHITE); c.set(17, 27, cyan)
    elif iid == "pants_wizard_robe":
        # Flowing midnight-blue wizard robe hem covered in golden stars & moons!
        c.poly([(8, 25), (19, 25), (21, 31), (6, 31)], base)
        c.rect(6, 30, 16, 1, gold)
        c.set(10, 27, gold); c.set(16, 28, gold); c.set(13, 26, WHITE)
    elif iid == "pants_mummy_wraps":
        # Crisscrossed ancient linen mummy bandages with a loose dangling strip!
        c.rect(8, 25, 12, 3, base)
        c.rect(9, 28, 4, 3, base); c.rect(15, 28, 4, 3, base)
        c.line(8, 26, 19, 27, dk); c.line(9, 29, 12, 28, dk); c.line(15, 29, 18, 28, dk)
        c.line(19, 27, 23, 30, WHITE)  # loose bandage
    elif iid == "pants_pogo_stick":
        # Panda riding a bright orange pogo stick!
        c.rect(8, 25, 12, 2, blue)
        c.rect(13, 25, 2, 6, base)
        c.rect(10, 28, 8, 1, INK)  # foot pegs
        c.set(13, 31, gold); c.set(14, 31, gold)
    elif iid == "pants_skis":
        # Winter snow pants + long blue downhill skis pointing forward!
        c.rect(8, 25, 12, 4, red)
        c.rect(4, 30, 20, 1, base); c.set(23, 29, base); c.set(24, 28, hi)
        c.rect(9, 28, 4, 2, INK); c.rect(15, 28, 4, 2, INK)
    elif iid == "pants_ice_skates":
        # Cute frosty shorts + white figure skates with shiny steel blades!
        c.rect(8, 25, 12, 3, hex_rgba("#5C8CE6"))
        c.rect(9, 28, 4, 2, WHITE); c.rect(15, 28, 4, 2, WHITE)
        c.rect(8, 30, 6, 1, base); c.rect(14, 30, 6, 1, base)
    elif iid == "pants_duck_feet":
        # Yellow duck shorts + big flat orange webbed duck feet!
        c.rect(8, 25, 12, 3, gold)
        c.poly([(6, 31), (12, 29), (13, 31)], base)
        c.poly([(14, 31), (15, 29), (21, 31)], base)
    elif iid == "pants_lobster_tail":
        # Segmented red armored lobster tail with fan fins!
        c.rect(8, 25, 12, 3, base)
        c.rect(10, 28, 9, 2, dk)
        c.poly([(18, 28), (24, 27), (25, 30), (19, 30)], hi)
        c.line(8, 27, 19, 27, dk)
    elif iid == "pants_peacock_skirt":
        # Glorious wide fanned peacock tail feathers with golden eyespots!
        c.ellipse(13.5, 28.0, 9.5, 3.0, base)
        for ex in (6, 10, 14, 18, 21):
            c.set(ex, 28, gold); c.set(ex, 27, green)
        c.rect(8, 25, 12, 2, dk)
    elif iid == "pants_dragon_tail":
        # Crimson dragon-scale leggings with a flaming spade tail!
        c.rect(8, 25, 12, 3, base)
        c.rect(9, 28, 4, 3, dk); c.rect(15, 28, 4, 3, dk)
        c.line(19, 27, 25, 26, base); c.line(19, 28, 24, 27, dk)
        c.poly([(24, 25), (27, 26), (24, 28)], gold)
    elif iid == "pants_pumpkin_bloomers":
        # Round ribbed Halloween pumpkin bottom with green leaf belt!
        c.ellipse(13.5, 28.0, 6.8, 3.2, base)
        c.line(11, 25, 11, 31, dk); c.line(16, 25, 16, 31, dk)
        c.rect(8, 25, 12, 1, green)
    elif iid == "pants_gift_box":
        # Red wrapped Christmas present box with golden ribbon & bow!
        c.rect(7, 25, 14, 6, base)
        c.rect(13, 25, 2, 6, gold)
        c.rect(7, 27, 14, 2, gold)
        c.set(12, 25, WHITE); c.set(15, 25, WHITE)
    elif iid == "pants_jellyfish_skirt":
        # Translucent glowing lilac jellyfish skirt with dangling neon tendrils!
        c.ellipse(13.5, 26.5, 6.6, 2.0, base)
        for tx in (8, 11, 14, 17, 19):
            c.line(tx, 28, tx, 31, cyan if tx % 2 else pink)
    elif iid == "pants_moon_boots":
        # Chunky white Apollo astronaut moon boots with orange soles!
        c.rect(8, 25, 12, 2, base)
        c.rect(7, 27, 6, 3, WHITE); c.rect(15, 27, 6, 3, WHITE)
        c.rect(7, 30, 6, 1, orange); c.rect(15, 30, 6, 1, orange)
    elif iid == "pants_sushi_wrap":
        # Crisp dark-green seaweed wrap with white rice peeking out!
        c.rect(8, 25, 12, 5, base)
        c.rect(9, 25, 10, 1, WHITE)
        c.rect(9, 30, 4, 1, WHITE); c.rect(15, 30, 4, 1, WHITE)
    elif iid == "pants_pineapple_shorts":
        # Crisscrossed golden pineapple shorts with leafy green waistband!
        c.rect(8, 25, 12, 1, green)
        c.rect(8, 26, 12, 4, base)
        c.line(9, 26, 12, 29, dk); c.line(14, 26, 17, 29, dk)
        c.line(12, 26, 9, 29, dk); c.line(17, 26, 14, 29, dk)
    elif iid == "pants_zebra_legs":
        # Bold zebra-striped trousers!
        c.rect(8, 25, 12, 3, WHITE)
        c.rect(9, 28, 4, 3, WHITE); c.rect(15, 28, 4, 3, WHITE)
        c.line(8, 26, 12, 27, INK); c.line(15, 26, 19, 27, INK)
        c.line(9, 29, 12, 29, INK); c.line(15, 29, 18, 29, INK)
    elif iid == "pants_accordion":
        # Stretchy pleated red-and-white musical accordion bellows pants!
        c.rect(7, 25, 14, 6, base)
        for y in (26, 28, 30):
            c.rect(8, y, 12, 1, WHITE)
        c.set(8, 27, gold); c.set(19, 27, gold)

    c.outline(INK)
    return c
