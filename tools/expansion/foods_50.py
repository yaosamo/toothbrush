"""50 brand-new handcrafted 16x16 MapleStory-style pixel foods."""
from .gfx import Canvas, INK, WHITE, CREAM, hex_rgba, shade

FOODS_50 = [
    {"id": "food_taiyaki", "name": "Taiyaki", "category": "food", "rarity": "rare", "glyph": "🐟", "color": "#D9924A"},
    {"id": "food_takoyaki", "name": "Takoyaki", "category": "food", "rarity": "common", "glyph": "🧆", "color": "#C97E3B"},
    {"id": "food_matcha_roll", "name": "Matcha Roll", "category": "food", "rarity": "rare", "glyph": "🍵", "color": "#64A84E"},
    {"id": "food_smore", "name": "S'more", "category": "food", "rarity": "common", "glyph": "🍫", "color": "#D49B54"},
    {"id": "food_banana_split", "name": "Banana Split", "category": "food", "rarity": "epic", "glyph": "🍨", "color": "#F7DC59"},
    {"id": "food_lobster", "name": "Lobster", "category": "food", "rarity": "epic", "glyph": "🦞", "color": "#E03E2D"},
    {"id": "food_king_crab", "name": "King Crab", "category": "food", "rarity": "epic", "glyph": "🦀", "color": "#EB5234"},
    {"id": "food_oyster_pearl", "name": "Pearl Oyster", "category": "food", "rarity": "legendary", "glyph": "🦪", "color": "#A3B4C7"},
    {"id": "food_caviar_jar", "name": "Caviar Jar", "category": "food", "rarity": "legendary", "glyph": "🫙", "color": "#2A324B"},
    {"id": "food_black_truffle", "name": "Black Truffle", "category": "food", "rarity": "epic", "glyph": "🍄", "color": "#45393A"},
    {"id": "food_baklava", "name": "Baklava", "category": "food", "rarity": "rare", "glyph": "🍯", "color": "#DFA43E"},
    {"id": "food_cannoli", "name": "Cannoli", "category": "food", "rarity": "common", "glyph": "🥐", "color": "#C98944"},
    {"id": "food_eclair", "name": "Eclair", "category": "food", "rarity": "common", "glyph": "🍫", "color": "#5C3624"},
    {"id": "food_pavlova", "name": "Pavlova", "category": "food", "rarity": "rare", "glyph": "🍓", "color": "#FFF6EB"},
    {"id": "food_crepe", "name": "Berry Crepe", "category": "food", "rarity": "common", "glyph": "🥞", "color": "#F2CF88"},
    {"id": "food_stroopwafel", "name": "Stroopwafel", "category": "food", "rarity": "common", "glyph": "🧇", "color": "#C78A42"},
    {"id": "food_samosa", "name": "Samosa", "category": "food", "rarity": "common", "glyph": "🥟", "color": "#E0A443"},
    {"id": "food_khachapuri", "name": "Khachapuri", "category": "food", "rarity": "rare", "glyph": "🧀", "color": "#E5A94C"},
    {"id": "food_borscht", "name": "Borscht", "category": "food", "rarity": "rare", "glyph": "🥣", "color": "#B82442"},
    {"id": "food_pelmeni", "name": "Pelmeni", "category": "food", "rarity": "common", "glyph": "🥟", "color": "#F0DFB8"},
    {"id": "food_blini", "name": "Blini", "category": "food", "rarity": "common", "glyph": "🥞", "color": "#EAB958"},
    {"id": "food_shakshuka", "name": "Shakshuka", "category": "food", "rarity": "rare", "glyph": "🍳", "color": "#D93D2B"},
    {"id": "food_poke_bowl", "name": "Poke Bowl", "category": "food", "rarity": "rare", "glyph": "🥗", "color": "#F2796B"},
    {"id": "food_bibimbap", "name": "Bibimbap", "category": "food", "rarity": "rare", "glyph": "🍲", "color": "#D95D39"},
    {"id": "food_kimchi_jar", "name": "Kimchi Jar", "category": "food", "rarity": "common", "glyph": "🌶️", "color": "#D63A2F"},
    {"id": "food_katsu_sando", "name": "Katsu Sando", "category": "food", "rarity": "common", "glyph": "🥪", "color": "#F2DFB6"},
    {"id": "food_matcha_latte", "name": "Matcha Latte", "category": "food", "rarity": "common", "glyph": "🍵", "color": "#74B858"},
    {"id": "food_root_beer_float", "name": "Root Beer Float", "category": "food", "rarity": "common", "glyph": "🍺", "color": "#7A3F20"},
    {"id": "food_milkshake", "name": "Pink Milkshake", "category": "food", "rarity": "common", "glyph": "🥤", "color": "#FF9BC0"},
    {"id": "food_boba_parfait", "name": "Boba Parfait", "category": "food", "rarity": "rare", "glyph": "🧋", "color": "#D9A875"},
    {"id": "food_candy_apple", "name": "Candy Apple", "category": "food", "rarity": "common", "glyph": "🍎", "color": "#E82C3E"},
    {"id": "food_gingerbread_man", "name": "Gingerbread Man", "category": "food", "rarity": "rare", "glyph": "🍪", "color": "#BA6F34"},
    {"id": "food_candy_cane", "name": "Candy Cane", "category": "food", "rarity": "common", "glyph": "🍬", "color": "#F23847"},
    {"id": "food_fruit_tart", "name": "Fruit Tart", "category": "food", "rarity": "rare", "glyph": "🥧", "color": "#E0A458"},
    {"id": "food_lemon_meringue", "name": "Lemon Meringue", "category": "food", "rarity": "rare", "glyph": "🍋", "color": "#F7DE59"},
    {"id": "food_pumpkin_pie", "name": "Pumpkin Pie", "category": "food", "rarity": "common", "glyph": "🥧", "color": "#E07828"},
    {"id": "food_cosmic_donut", "name": "Cosmic Donut", "category": "food", "rarity": "epic", "glyph": "🍩", "color": "#5B3FA8"},
    {"id": "food_lava_cake", "name": "Lava Cake", "category": "food", "rarity": "epic", "glyph": "🌋", "color": "#4F2B20"},
    {"id": "food_ice_crystal_pop", "name": "Ice Crystal Pop", "category": "food", "rarity": "epic", "glyph": "🧊", "color": "#6CE5FF"},
    {"id": "food_phoenix_wing", "name": "Phoenix Wing", "category": "food", "rarity": "legendary", "glyph": "🔥", "color": "#FF6B2B"},
    {"id": "food_slime_jelly", "name": "Slime Jelly", "category": "food", "rarity": "rare", "glyph": "🟢", "color": "#4CE07A"},
    {"id": "food_galaxy_swirl", "name": "Galaxy Swirl", "category": "food", "rarity": "legendary", "glyph": "🌌", "color": "#6E3EC4"},
    {"id": "food_golden_croissant", "name": "Gold Croissant", "category": "food", "rarity": "legendary", "glyph": "🥐", "color": "#FFD447"},
    {"id": "food_unicorn_sundae", "name": "Unicorn Sundae", "category": "food", "rarity": "epic", "glyph": "🦄", "color": "#FF85D5"},
    {"id": "food_dragon_roll", "name": "Dragon Roll", "category": "food", "rarity": "rare", "glyph": "🍣", "color": "#62B84A"},
    {"id": "food_poutine", "name": "Poutine", "category": "food", "rarity": "common", "glyph": "🍟", "color": "#E8B74B"},
    {"id": "food_elote", "name": "Street Corn", "category": "food", "rarity": "common", "glyph": "🌽", "color": "#F5D042"},
    {"id": "food_pretzel_dog", "name": "Pretzel Dog", "category": "food", "rarity": "common", "glyph": "🌭", "color": "#B86B2B"},
    {"id": "food_melonpan", "name": "Melonpan", "category": "food", "rarity": "common", "glyph": "🍈", "color": "#F2CE74"},
    {"id": "food_star_macaron", "name": "Star Macaron", "category": "food", "rarity": "epic", "glyph": "⭐", "color": "#FFE066"},
]


def draw_food_50(item):
    iid = item["id"]
    base = hex_rgba(item["color"])
    hi = shade(base, 1.32)
    dk = shade(base, 0.68)
    red = hex_rgba("#E83B3B")
    pink = hex_rgba("#FF8BB5")
    gold = hex_rgba("#FFD447")
    green = hex_rgba("#52B84A")
    cyan = hex_rgba("#62E0FF")
    brown = hex_rgba("#6E3D22")
    tan = hex_rgba("#E8C48B")
    c = Canvas(16, 16)

    if iid == "food_taiyaki":
        # Fish-shaped golden waffle pastry
        c.ellipse(7, 8, 4.8, 3.2, base)
        c.ellipse(6.5, 7, 2.5, 1.5, hi)
        c.poly([(11, 8), (14, 5), (14, 11)], dk)
        c.set(5, 7, INK)
        c.set(8, 8, dk); c.set(9, 7, dk); c.set(9, 9, dk)
    elif iid == "food_takoyaki":
        # Boat tray with 3 round octopus balls + sauce drizzle + green flakes
        c.poly([(2, 10), (14, 10), (12, 13), (4, 13)], tan)
        for cx in (5, 8, 11):
            c.ellipse(cx, 8, 2.0, 2.0, base)
            c.set(cx, 7, brown)
            c.set(cx + 1, 7, green)
        c.line(12, 4, 11, 7, tan)  # toothpick
    elif iid == "food_matcha_roll":
        # Swiss roll cake slice with cream spiral
        c.ellipse(8, 8, 4.8, 4.2, base)
        c.ellipse(8, 8, 3.4, 2.8, WHITE)
        c.ellipse(8, 8, 2.0, 1.6, base)
        c.set(8, 8, WHITE)
        c.set(6, 5, hi)
    elif iid == "food_smore":
        # Graham cracker + melted chocolate + marshmallow + graham cracker
        c.rect(3, 4, 10, 2, base); c.rect(4, 4, 8, 1, hi)
        c.rect(4, 6, 8, 3, WHITE)
        c.rect(3, 9, 10, 2, brown)
        c.set(5, 10, brown); c.set(11, 10, brown)
        c.rect(3, 11, 10, 2, dk)
    elif iid == "food_banana_split":
        # Boat dish, yellow banana halves, 3 ice cream scoops + cherry
        c.ellipse(8, 11, 5.5, 2.0, WHITE)
        c.ellipse(8, 10, 5.0, 1.5, base)
        c.ellipse(5, 8, 2.0, 2.0, pink)
        c.ellipse(8, 7, 2.2, 2.2, CREAM)
        c.ellipse(11, 8, 2.0, 2.0, brown)
        c.set(8, 4, red); c.set(8, 5, red)
    elif iid == "food_lobster":
        # Bright red lobster with two big claws & tail fan
        c.ellipse(8, 9, 2.6, 3.8, base)
        c.rect(6, 12, 4, 2, dk)
        c.ellipse(4, 5, 1.8, 2.2, hi)
        c.ellipse(12, 5, 1.8, 2.2, hi)
        c.line(6, 6, 4, 3, dk); c.line(10, 6, 12, 3, dk)
        c.set(7, 6, INK); c.set(9, 6, INK)
    elif iid == "food_king_crab":
        # Wide crab shell with big raised pincers & legs
        c.ellipse(8, 9, 4.2, 2.8, base)
        c.ellipse(8, 8, 2.5, 1.2, hi)
        c.line(4, 9, 2, 12, dk); c.line(12, 9, 14, 12, dk)
        c.line(5, 11, 3, 13, dk); c.line(11, 11, 13, 13, dk)
        c.ellipse(4, 5, 1.8, 1.8, red); c.ellipse(12, 5, 1.8, 1.8, red)
        c.set(7, 8, INK); c.set(9, 8, INK)
    elif iid == "food_oyster_pearl":
        # Open scalloped shell with gleaming pearl inside
        c.ellipse(8, 10, 5.2, 3.0, base)
        c.ellipse(8, 6, 4.6, 2.6, hi)
        c.ellipse(8, 9, 3.6, 1.8, dk)
        c.ellipse(8, 8.5, 2.0, 2.0, WHITE)
        c.set(7, 7, cyan)
    elif iid == "food_caviar_jar":
        # Fancy tin with gold lid & dark glossy caviar pearls
        c.rect(4, 7, 8, 6, base)
        c.rect(3, 5, 10, 2, gold)
        c.rect(5, 8, 6, 4, dk)
        for x in (6, 8, 10):
            c.set(x, 9, WHITE); c.set(x - 1, 11, hex_rgba("#607090"))
    elif iid == "food_black_truffle":
        # Knobby prized gourmet truffle with sparkle
        c.ellipse(8, 9, 4.2, 3.6, base)
        c.ellipse(6, 7, 2.2, 2.0, hi)
        c.ellipse(10, 10, 2.0, 2.0, dk)
        c.set(7, 9, dk); c.set(9, 7, dk)
        c.set(12, 4, gold); c.set(13, 3, WHITE)
    elif iid == "food_baklava":
        # Diamond layered pastry with green pistachio crumbs
        c.poly([(8, 4), (13, 8), (8, 12), (3, 8)], base)
        c.poly([(8, 5), (12, 8), (8, 10), (4, 8)], hi)
        c.line(4, 9, 8, 12, dk); c.line(12, 9, 8, 12, dk)
        c.set(7, 7, green); c.set(9, 7, green); c.set(8, 6, green)
    elif iid == "food_cannoli":
        # Diagonal crispy pastry tube with cream ends + chocolate chips
        for i in range(6):
            c.rect(4 + i, 9 - i // 2, 3, 4, base)
        c.ellipse(4, 10, 1.6, 1.8, WHITE)
        c.ellipse(11, 7, 1.6, 1.8, WHITE)
        c.set(4, 10, brown); c.set(11, 7, brown)
    elif iid == "food_eclair":
        # Long glazed chocolate pastry with glossy highlight
        c.ellipse(8, 9, 5.5, 2.8, tan)
        c.ellipse(8, 7.5, 5.2, 2.0, base)
        c.line(5, 6, 10, 6, WHITE)
    elif iid == "food_pavlova":
        # Fluffy meringue nest topped with strawberries & kiwi
        c.ellipse(8, 10, 5.0, 3.2, base)
        c.ellipse(8, 8.5, 4.2, 2.2, CREAM)
        c.ellipse(6, 7, 1.5, 1.5, red)
        c.ellipse(10, 7, 1.5, 1.5, green)
        c.ellipse(8, 6, 1.5, 1.5, red)
    elif iid == "food_crepe":
        # Folded crepe cone with cream & strawberries popping out
        c.poly([(8, 14), (3, 6), (13, 6)], base)
        c.ellipse(8, 6, 4.2, 2.2, WHITE)
        c.ellipse(6, 5, 1.4, 1.4, red)
        c.ellipse(10, 5, 1.4, 1.4, red)
    elif iid == "food_stroopwafel":
        # Round checkered caramel wafer
        c.ellipse(8, 8, 4.8, 4.8, base)
        for k in (5, 8, 11):
            c.line(4, k, 12, k, dk)
            c.line(k, 4, k, 12, dk)
        c.set(6, 6, hi); c.set(9, 6, hi)
    elif iid == "food_samosa":
        # Golden triangular fried pastry with mint chutney dip
        c.poly([(8, 3), (13, 12), (3, 12)], base)
        c.poly([(8, 5), (11, 11), (5, 11)], hi)
        c.line(3, 12, 13, 12, dk)
        c.ellipse(12, 12, 1.6, 1.2, green)
    elif iid == "food_khachapuri":
        # Bread boat filled with melted cheese & sunny egg yolk
        c.poly([(2, 9), (5, 6), (11, 6), (14, 9), (11, 12), (5, 12)], base)
        c.ellipse(8, 9, 3.8, 2.0, CREAM)
        c.ellipse(8, 9, 1.8, 1.5, gold)
        c.set(7, 8, WHITE)
    elif iid == "food_borscht":
        # Bowl of vibrant ruby beet soup with sour cream swirl & dill
        c.ellipse(8, 10, 5.2, 3.2, WHITE)
        c.ellipse(8, 8, 4.6, 2.2, base)
        c.ellipse(8, 8, 1.8, 1.0, WHITE)
        c.set(7, 7, green); c.set(9, 8, green)
    elif iid == "food_pelmeni":
        # 3 plump pinched dumplings on a plate
        c.ellipse(8, 11, 5.5, 2.2, hex_rgba("#A8C5E8"))
        for cx, cy in ((5, 9), (10, 9), (8, 7)):
            c.ellipse(cx, cy, 2.2, 1.7, base)
            c.set(cx, cy - 1, WHITE)
    elif iid == "food_blini":
        # Stack of golden crepes with butter pat & berry jam
        for y in (11, 9, 7):
            c.ellipse(8, y, 4.8, 1.8, base)
            c.ellipse(8, y - 0.5, 4.0, 1.0, hi)
        c.rect(7, 5, 2, 2, gold)
        c.set(10, 6, red)
    elif iid == "food_shakshuka":
        # Cast iron skillet with red tomato sauce & 2 poached eggs
        c.ellipse(8, 9, 5.0, 4.0, INK)
        c.rect(12, 8, 3, 2, INK)
        c.ellipse(8, 9, 4.0, 3.0, base)
        c.ellipse(6, 8, 1.5, 1.5, WHITE); c.set(6, 8, gold)
        c.ellipse(10, 10, 1.5, 1.5, WHITE); c.set(10, 10, gold)
        c.set(8, 7, green)
    elif iid == "food_poke_bowl":
        # Bowl with salmon cubes, avocado, edamame & rice
        c.ellipse(8, 10, 5.2, 3.4, hex_rgba("#384B6E"))
        c.ellipse(8, 7.5, 4.5, 2.4, WHITE)
        c.rect(5, 6, 2, 2, base); c.rect(8, 6, 2, 2, base)
        c.rect(10, 7, 2, 2, green); c.set(6, 8, green)
    elif iid == "food_bibimbap":
        # Stone pot with colorful radial veggies & fried egg center
        c.ellipse(8, 10, 5.2, 3.4, hex_rgba("#3E383C"))
        c.ellipse(8, 8, 4.4, 2.5, WHITE)
        c.rect(4, 7, 2, 2, green); c.rect(10, 7, 2, 2, base)
        c.rect(6, 6, 4, 1, brown)
        c.ellipse(8, 8, 1.6, 1.3, WHITE); c.set(8, 8, gold)
    elif iid == "food_kimchi_jar":
        # Glass jar packed with spicy red kimchi
        c.rect(4, 5, 8, 8, base)
        c.rect(5, 6, 6, 6, hi)
        c.rect(5, 3, 6, 2, gold)
        c.set(6, 7, green); c.set(9, 9, green); c.set(6, 10, WHITE)
    elif iid == "food_katsu_sando":
        # Thick white bread sandwich with crispy pork cutlet & dark sauce
        c.rect(3, 4, 10, 8, WHITE)
        c.rect(3, 6, 10, 4, hex_rgba("#C77A32"))
        c.rect(3, 6, 10, 1, brown)
        c.rect(3, 9, 10, 1, green)
    elif iid == "food_matcha_latte":
        # Tall iced cup with green matcha layer, white milk swirl & straw
        c.rect(5, 5, 6, 8, WHITE)
        c.rect(5, 5, 6, 4, base)
        c.rect(5, 10, 6, 3, hi)
        c.rect(4, 4, 8, 1, CREAM)
        c.line(8, 2, 8, 5, green)
    elif iid == "food_root_beer_float":
        # Mug of dark soda with foamy ice cream scoop overflowing
        c.rect(4, 6, 7, 7, base)
        c.rect(11, 7, 2, 4, CREAM)
        c.ellipse(7.5, 5.5, 3.4, 2.2, WHITE)
        c.set(6, 4, CREAM); c.set(9, 5, CREAM)
    elif iid == "food_milkshake":
        # Tall retro diner glass, pink shake, whipped cream, cherry & straw
        c.poly([(5, 6), (11, 6), (10, 13), (6, 13)], base)
        c.ellipse(8, 5.5, 3.2, 2.0, WHITE)
        c.set(8, 3, red)
        c.line(10, 2, 9, 6, red)
    elif iid == "food_boba_parfait":
        # Layered dessert cup with tapioca pearls at bottom
        c.poly([(5, 5), (11, 5), (10, 13), (6, 13)], base)
        c.rect(6, 5, 4, 3, WHITE)
        for bx in (6, 8, 9):
            c.set(bx, 11, INK); c.set(bx, 12, INK)
        c.line(8, 2, 8, 5, pink)
    elif iid == "food_candy_apple":
        # Glossy red candied apple on wooden stick
        c.line(8, 2, 8, 6, tan)
        c.ellipse(8, 9.5, 4.2, 4.0, base)
        c.set(6, 7, WHITE); c.set(6, 8, WHITE)
    elif iid == "food_gingerbread_man":
        # Cute pixel gingerbread cookie with icing buttons
        c.ellipse(8, 4.5, 2.2, 2.2, base)
        c.rect(4, 7, 8, 2, base)
        c.rect(6, 7, 4, 4, base)
        c.rect(5, 11, 2, 3, base); c.rect(9, 11, 2, 3, base)
        c.set(7, 4, WHITE); c.set(9, 4, WHITE)
        c.set(8, 8, red); c.set(8, 10, green)
    elif iid == "food_candy_cane":
        # Classic red & white striped J-hook candy cane
        pts = [(9, 13), (9, 12), (9, 11), (9, 10), (9, 9), (9, 8), (9, 7), (9, 6), (9, 5), (8, 4), (7, 4), (6, 4), (5, 5), (5, 6)]
        for idx, (x, y) in enumerate(pts):
            col = base if idx % 2 == 0 else WHITE
            c.rect(x, y, 2, 1, col)
    elif iid == "food_fruit_tart":
        # Scalloped golden tart shell with custard & berries
        c.rect(3, 9, 10, 4, base)
        c.rect(4, 8, 8, 2, CREAM)
        c.set(5, 7, red); c.set(8, 7, hex_rgba("#4A6EE8")); c.set(10, 7, green)
        c.set(6, 8, red); c.set(9, 8, gold)
    elif iid == "food_lemon_meringue":
        # Pie slice with yellow lemon curd & fluffy white meringue peaks
        c.poly([(3, 12), (13, 12), (13, 8), (3, 9)], base)
        c.rect(3, 12, 10, 1, tan)
        c.ellipse(6, 7.5, 2.5, 2.0, WHITE)
        c.ellipse(10, 7, 2.6, 2.4, WHITE)
        c.set(10, 5, tan)
    elif iid == "food_pumpkin_pie":
        # Orange pie slice with crust & whipped cream dollop
        c.poly([(3, 12), (13, 12), (13, 7), (4, 8)], base)
        c.rect(12, 6, 2, 6, tan)
        c.ellipse(8, 7, 2.0, 1.5, WHITE)
    elif iid == "food_cosmic_donut":
        # Galaxy purple glazed donut with starry white & cyan sprinkles
        c.ellipse(8, 8, 5.2, 4.6, tan)
        c.ellipse(8, 7.5, 4.8, 4.0, base)
        c.ellipse(8, 8, 1.8, 1.5, (0, 0, 0, 0))
        c.set(5, 6, cyan); c.set(11, 6, gold); c.set(7, 5, WHITE); c.set(10, 10, pink)
    elif iid == "food_lava_cake":
        # Dark chocolate dome with glowing molten orange lava pouring out
        c.ellipse(8, 10, 4.6, 3.6, base)
        c.rect(4, 9, 8, 4, base)
        c.ellipse(8, 7, 2.6, 1.4, hex_rgba("#FF5A1F"))
        c.rect(7, 7, 2, 6, hex_rgba("#FF7A1F"))
        c.set(8, 8, gold); c.set(8, 10, gold)
    elif iid == "food_ice_crystal_pop":
        # Faceted cyan ice crystal popsicle on stick
        c.line(8, 11, 8, 14, tan)
        c.poly([(8, 2), (12, 6), (10, 11), (6, 11), (4, 6)], base)
        c.poly([(8, 3), (10, 6), (8, 9), (6, 6)], WHITE)
    elif iid == "food_phoenix_wing":
        # Flaming golden-red mythical wing snack
        c.poly([(3, 11), (6, 5), (13, 3), (11, 9), (7, 12)], base)
        c.poly([(5, 10), (7, 6), (11, 5), (9, 9)], gold)
        c.set(12, 3, WHITE); c.set(8, 6, WHITE)
    elif iid == "food_slime_jelly":
        # Wobbly translucent green slime pudding with cute eyes!
        c.ellipse(8, 10, 4.8, 3.6, base)
        c.ellipse(7, 8.5, 2.2, 1.4, hi)
        c.set(6, 10, INK); c.set(10, 10, INK)
        c.set(6, 8, WHITE)
    elif iid == "food_galaxy_swirl":
        # Glowing cosmic spiral lollipop on silver stick
        c.line(8, 10, 8, 14, WHITE)
        c.ellipse(8, 6.5, 4.4, 4.4, base)
        c.ellipse(8, 6.5, 3.0, 3.0, cyan)
        c.ellipse(8, 6.5, 1.6, 1.6, pink)
        c.set(8, 6, WHITE); c.set(12, 4, gold)
    elif iid == "food_golden_croissant":
        # Sparkling solid-gold curved croissant
        c.ellipse(8, 9, 5.2, 3.2, base)
        c.ellipse(8, 11, 3.2, 1.8, (0, 0, 0, 0))
        c.line(6, 6, 6, 10, dk); c.line(10, 6, 10, 10, dk)
        c.set(7, 7, WHITE); c.set(12, 4, WHITE)
    elif iid == "food_unicorn_sundae":
        # Pastel sundae cup with golden unicorn horn & rainbow scoops
        c.poly([(5, 9), (11, 9), (10, 13), (6, 13)], cyan)
        c.ellipse(6, 8, 2.2, 2.2, pink)
        c.ellipse(10, 8, 2.2, 2.2, hex_rgba("#A97AFF"))
        c.ellipse(8, 6.5, 2.4, 2.0, WHITE)
        c.poly([(8, 2), (9, 6), (7, 6)], gold)
    elif iid == "food_dragon_roll":
        # Sushi roll topped with overlapping green avocado scales & orange roe
        c.ellipse(8, 9, 5.2, 3.2, WHITE)
        c.ellipse(8, 7.5, 5.0, 2.2, base)
        c.set(5, 7, hi); c.set(8, 6, hi); c.set(11, 7, hi)
        c.set(7, 8, hex_rgba("#FF6E2B")); c.set(9, 8, hex_rgba("#FF6E2B"))
    elif iid == "food_poutine":
        # Paper boat of golden fries smothered in brown gravy & white cheese curds
        c.poly([(3, 10), (13, 10), (11, 13), (5, 13)], red)
        for x in (4, 6, 8, 10, 11):
            c.rect(x, 5, 1, 5, base)
        c.rect(4, 7, 8, 3, brown)
        c.set(6, 7, WHITE); c.set(9, 8, WHITE); c.set(7, 9, WHITE)
    elif iid == "food_elote":
        # Mexican street corn on a stick with mayo, chili & lime
        c.line(8, 11, 8, 14, tan)
        c.ellipse(8, 7, 2.8, 4.4, base)
        c.rect(6, 5, 4, 4, CREAM)
        c.set(7, 6, red); c.set(9, 8, red); c.set(7, 8, green)
    elif iid == "food_pretzel_dog":
        # Hot dog wrapped in dark twisted pretzel dough
        c.ellipse(8, 8, 5.5, 2.2, red)
        c.rect(4, 6, 8, 4, base)
        c.line(6, 6, 7, 10, dk); c.line(9, 6, 10, 10, dk)
        c.set(5, 7, WHITE); c.set(8, 7, WHITE); c.set(11, 8, WHITE)
    elif iid == "food_melonpan":
        # Round Japanese cookie-crust bun with diamond scoring
        c.ellipse(8, 8.5, 4.8, 4.2, base)
        c.line(5, 6, 11, 10, dk); c.line(5, 10, 11, 6, dk)
        c.line(7, 5, 12, 9, dk); c.line(4, 8, 9, 11, dk)
        c.set(6, 6, hi)
    elif iid == "food_star_macaron":
        # Star-shaped golden macaron with pink berry filling
        c.poly([(8, 2), (10, 6), (14, 6), (11, 9), (12, 13), (8, 11), (4, 13), (5, 9), (2, 6), (6, 6)], base)
        c.rect(4, 8, 8, 2, pink)
        c.set(8, 5, WHITE)

    c.outline(INK)
    return c
