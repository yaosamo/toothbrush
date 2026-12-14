#!/usr/bin/env python3
"""Pixel art for the museum pieces in BrushWatch/Data/MuseumPieces.swift. Run it after editing a drawing:

    python3 tools/museum_pieces.py            # rewrites the Swift file
    python3 tools/museum_pieces.py sheet.html # also writes a page showing every piece

Each piece is drawn without its outline, up to 10x10. Rows are padded and centered, and the dark outline ("K")
is added around it, which makes the 12x12 grid the app draws. A row ending in "|" is mirrored (its left half is
given), so symmetrical pieces stay symmetrical.
"""
import os, sys

R, E, L = "rare", "epic", "legendary"
# Shades: a dark, b mid, c light, W white. Others are given per piece.
GOLD = dict(a="B87A14", b="F2BD2E", c="FFF099", W="FFFFFF")
SILVER = dict(a="7E8496", b="C4CAD8", c="F2F5FC", W="FFFFFF")
BONE = dict(a="B09A78", b="E6D8B8", c="FFF8E4", d="5A4A3A")
STONE = dict(s="8E8678", t="A8A090", d="5E574C")

# (id, name, rarity, palette, drawing)
TREASURE = [
 ("crown", "Golden Crown", L, {**GOLD, "r": "E8303A", "g": "3C7FD8"}, """
b...b|
bb.bb|
bbbbb|
cbbbr|
bbgbr|
aaaaa|
"""),
 ("golden_ring", "Ruby Ring", E, {**GOLD, "r": "E8303A", "p": "FFB4B4"}, """
..rp|
..rr|
...r|
..bb|
.bb.|
bc..|
b...|
ab..|
.aaa|
"""),
 ("pocket_watch", "Pocket Watch", E, {**GOLD, "k": "2A2430"}, """
....bb....
....bb....
..bbbbbb..
.bWWkWWWb.
bWWWkWWWWb
bWWWkWWWWb
bWWWkkkWWb
bWWWWWWWWb
.bWWWWWWb.
..aaaaaa..
"""),
 ("silver_key", "Silver Key", R, SILVER, """
.bbb......
bc.bb.....
b...b.....
bb.bbbbbbb
.bbb..a.a.
......a.a.
"""),
 ("golden_key", "Golden Key", E, {**GOLD, "g": "3CB44A"}, """
..bbb.....
.bcbbb....
.bb.bb....
.bbbbb....
..bbb.....
...b......
...b......
...baa....
...b......
...baa....
"""),
 ("goblet", "Royal Goblet", E, {**GOLD, "r": "E8303A"}, """
ccbbb|
.cbbr|
.cbbb|
..abb|
...ab|
....b|
....b|
...ab|
..abb|
"""),
 ("magic_lamp", "Magic Lamp", L, {**GOLD, "p": "A65CF0"}, """
....pp....
....bb....
...bbbb..b
aa.cbbbbb.
.abbbbbb.b
..abbbbbb.
...abbba..
....bb....
...abba...
"""),
 ("treasure_map", "Treasure Map", R, dict(b="E8CC94", a="C09A5C", r="E8303A", g="5CA860", w="5CB8E8"), """
abbbbbbbba
bbggbbbwwb
bgggbbbwwb
bbgb.b.bbb
bb.bbbb.bb
bbbbbbrbrb
bwwbbbbrbb
bwwwbbrbrb
abbbbbbbba
"""),
 ("treasure_chest", "Tiny Chest", E, dict(a="6E4226", b="A8683A", y="F2BD2E", c="FFF099"), """
.abbb|
abbbb|
abbbb|
yyyyy|
bbbyc|
bbbyy|
abbbb|
abbbb|
"""),
 ("compass", "Old Compass", R, {**GOLD, "n": "F4EEE0", "r": "E8303A", "u": "3C7FD8"}, """
...bbbb...
..bnnnnb..
.bnnnnrnb.
bnnnnrrnnb
bnnnrrnnnb
bnnnuunnnb
bnnuunnnnb
.bnunnnnb.
..bnnnnb..
...aaaa...
"""),
 ("silver_bell", "Silver Bell", R, {**SILVER, "y": "F2BD2E"}, """
....b|
...cb|
..cbb|
..cbb|
..cbb|
.cbbb|
aabbb|
....y|
"""),
]

GEMS = [
 ("gem_watermelon", "Watermelon Tourmaline", E, dict(g="2E9A50", l="B8F0B0", r="FF5C7A", p="FFB3C4"), """
gggggggggg
gllllllllg
glrrrrrrlg
.glrpprlg.
.glrprrlg.
..glrrlg..
..glrrlg..
...gllg...
....gg....
"""),
 ("gem_snowflake", "Frost Flake", L, dict(b="8CD8FF", c="E4F8FF", W="FFFFFF"), """
....c|
.b..W|
..b.c|
...bc|
cWccW|
cWccW|
...bc|
..b.c|
.b..W|
....c|
"""),
 ("gem_bubblegum", "Bubblegum Pearl", R, dict(a="D8488C", b="FF8CC4", c="FFD0E8", W="FFFFFF"), """
...bbb....
.bbbbbbb..
.bWWcbbb..
bWWcbbbbb.
bWcbbbbba.
bcbbbbbba.
.bbbbbba..
.bbbbbaa..
...aaa....
"""),
 ("gem_peacock", "Peacock Stone", E, dict(g="1A8A5C", b="2AC8A0", u="2850C8", y="FFD447"), """
...gg|
..gbb|
.gbbb|
gbbyy|
gbyuu|
gbyuu|
gbbyy|
.gbbb|
..ggg|
"""),
 ("gem_lava", "Lava Stone", E, dict(k="3A2A30", s="5A4248", r="FF4A1C", y="FFC83C"), """
..kkkk....
.kskkrkk..
kskkryrkk.
kkkryrkkkk
krryyrkksk
kkrykrrkkk
ksrykkryrk
.kkrkkkrk.
..kkkskk..
"""),
 ("gem_cat_eye", "Cat's Eye", E, dict(a="A87814", b="E8B83C", c="FFEE9C", k="241C29", W="FFFFFF"), """
...bbbb...
.bbbkkbbb.
bbWWkkccbb
bbWckkccba
bbcckkccba
bbcckkccaa
.bbbkkbba.
...aaaa...
"""),
 ("gem_lapis", "Starry Lapis", R, dict(a="1A2C7C", b="2C4CC0", c="5C80F0", y="FFD447"), """
..bbbbbb..
.bccbbybb.
bccbbbbbbb
bcbybbbbba
bbbbbbybba
bbybbbbbaa
.bbbbybaa.
..aaaaaa..
"""),
 ("gem_candy_agate", "Candy Agate", R, dict(a="C8507C", b="FF9CB8", c="FFE4EC", o="FFB46C"), """
..aaaaaa..
.abbbbbba.
abccccccba
abcoooocba
abcoccocba
abcoooocba
abccccccba
.abbbbbba.
..aaaaaa..
"""),
 ("gem_thunder", "Thunder Quartz", L, dict(a="D88C14", y="FFD83C", c="FFF6B0"), """
....cyyy
...cyyy.
..cyyy..
.cyyyyyy
.yyyyyya
...yyya.
..yyya..
..yya...
.yya....
.ya.....
"""),
 ("gem_clover", "Lucky Peridot", E, dict(a="3C8A24", b="7CD63C", c="D0FFA0"), """
.bbb.bbb.
bccbbccbb
bcbbbcbba
.bbbbbba.
..bbbba..
.bbbbbba.
bccbbcbba
bcbbbbbba
.baa.aa..
"""),
]

FOSSILS = [
 ("fossil_ammonite", "Ammonite", R, dict(a="8A5A30", b="C88C50", c="F0C890"), """
..bbbbb...
.bcacacb..
bcaaaaacb.
baabbbaabb
bcabcbbacb
baabaabaab
bcaabbbacb
.bcaaaacb.
..bbbbbb..
"""),
 ("fossil_trilobite", "Trilobite", R, dict(a="4E4438", b="8A7860", c="C0AC8C"), """
..bbb|
.bbcc|
bbabc|
baaaa|
bbbcc|
.aaaa|
.bbcc|
..aaa|
..bbc|
...bb|
"""),
 ("fossil_trex_skull", "T-Rex Skull", L, BONE, """
...bbbbb..
.bbccccbb.
bccccddcbb
bcdccddcbb
bcccccccbb
bbbbbbabbb
c.c.c..bb.
......abb.
bcbcbbbb..
.aaaaaa...
"""),
 ("fossil_trike_skull", "Triceratops Skull", L, BONE, """
..b..bbb..
..c.bbcbb.
..cbbccbbb
b..bcccbbb
cb.bdcccbb
.bbbddccb.
.bcccccb..
bbccbbb...
bab.......
"""),
 ("fossil_tooth", "T-Rex Tooth", E, dict(a="C0A070", b="F0E0B8", c="FFFFFF", r="8A6440"), """
..rrrrr
.rrrrrr
.cbbbba
.cbbbba
.cbbbba
cbbbba.
cbbba..
cbba...
bba....
ba.....
"""),
 ("fossil_claw", "Raptor Claw", E, dict(a="2E2622", b="5E5048", c="A09080"), """
.bbbb....
bbccbbb..
bbbbccbb.
.abbbbcb.
...aabbcb
.....abbb
......abb
......abb
......ab.
.....ab..
"""),
 ("fossil_footprint", "Dino Footprint", R, STONE, """
ssssssssss
stttdttttt
stdtdtdtts
stddddddts
sttddddtts
stttdddtts
sttdddttts
sttddtttts
sttttttsss
"""),
 ("fossil_egg", "Dino Egg", E, dict(a="8CA878", b="C8DCB0", c="F0FCE0", s="5C8A50"), """
....b|
...cb|
..cbb|
.ccsb|
.cbbb|
bbbbs|
bsbbb|
abbbb|
.abbs|
..aaa|
"""),
 ("fossil_hatching_egg", "Hatching Egg", L, dict(b="E8DCC0", a="B8A480", g="5CC45C", k="241C29", l="B0F0A0"), """
...gg|
..ggg|
..gkg|
..ggl|
b.bgg|
bbbbb|
bbbbb|
bbabb|
.abbb|
..aaa|
"""),
 ("fossil_bone", "Big Bone", R, BONE, """
......bb..
.....bccb.
.....bcccb
.....bcccb
....bccbb.
.bbbccb...
bcccca....
bccca.....
.bcca.....
..aa......
"""),
 ("fossil_fish", "Fish Fossil", R, {**STONE, "c": "FFF4DC"}, """
tttttttttt
tsssssssst
tsssccsscs
tscccccccs
scdccccccs
sscccccscs
tsssccsscs
tsssssssst
ssssssssss
"""),
 ("fossil_fern", "Stone Fern", R, {**STONE, "g": "4C5C3C"}, """
tttttttts
tttgtttts
tgtgtgtts
ttgggttts
tgtgtgtts
ttgggttts
tgtgtgtts
ttgggttts
tttgtttts
sssssssss
"""),
 ("fossil_amber_bug", "Bug in Amber", E, dict(a="C86414", b="FFA42C", c="FFDC7C", k="3B2214"), """
...bbbb...
.bbcbbbbb.
bckbbbbkbb
bbbkbbkbba
bkkbkkbkka
bbbkkkkbba
bkkbkkbkka
bbbkbbkbba
.bkbbbbka.
...aaaa...
"""),
 ("fossil_mammoth_tusk", "Mammoth Tusk", E, dict(a="C0A070", b="F4E8C8", c="FFFFFF", r="8A6440"), """
........bc
.........b
c.......bb
cb......bb
bb.....bba
bbb...bba.
.bbbbbbba.
.abbbbba..
..raaaa...
.rr.......
"""),
 ("fossil_ribs", "Dino Ribs", R, BONE, """
bbbbc|
b...c|
bbbbc|
b...c|
bbbbc|
b...c|
.bbbc|
....c|
....a|
"""),
 ("fossil_long_neck", "Long-Neck Bones", L, BONE, """
bcb.......
bdcb......
bb.c......
...c......
...cb.....
....ccccb.
....cbcbcb
....bcbcbc
....c...cb
....b...b.
"""),
 ("fossil_stego_plate", "Stego Plate", R, dict(a="8A4A2C", b="D07C48", c="F4B484"), """
....b|
....c|
...cb|
..cbb|
.cbba|
.cbab|
cbbbb|
bbabb|
.aaaa|
"""),
 ("fossil_petrified_wood", "Stone Wood", R, dict(a="6A3A2A", b="B86A48", c="F0B080", r="E05C4C"), """
..aaaaaa..
.abbbbbba.
abbccccbba
abccrrccba
abcrccrcba
abcrcrrcba
abccrcccba
abbccccbba
.abbbbbba.
..aaaaaa..
"""),
 ("fossil_dragonfly", "Dragonfly Stone", E, {**STONE, "w": "E8F0F4", "k": "3A342C"}, """
tttttttttt
tttttkttts
twwwtkwwws
ttwwwkwwts
tttttktttt
twwwwkwwws
ttwwtktwws
tttttkttts
tttttkttts
ssssssssss
"""),
 ("fossil_shark_tooth", "Shark Tooth", R, dict(a="4A5460", b="8C9AA8", c="DCE6EE", r="5E4A3C"), """
.rrrr|
rrrrr|
rrbbb|
.cbbb|
.cbbb|
..cbb|
..cbb|
...cb|
....b|
"""),
 ("fossil_crab", "Crab Fossil", R, dict(b="B0704C", c="E4A47C", a="744028"), """
bb...|
b.b..|
bb...|
.b.bb|
..bbc|
bbbcc|
..bbc|
bb.ab|
b..b.|
"""),
 ("fossil_sea_star", "Star Fossil", R, {**STONE, "c": "F4E0B4"}, """
tttttttts
ttttctttt
ttttcttts
tcccccccs
ttcccccts
tttccctts
ttcctccts
ttcttttcs
sssssssss
"""),
 ("fossil_ptero", "Flying Dino", L, {**STONE, "c": "FFF4DC"}, """
tttttttttt
tctttttttc
tccttttccs
tcccctcccs
ttccccccts
tttccccttt
ttcctccttt
tcctttttts
ttttttttts
ssssssssss
"""),
 ("fossil_dino_horn", "Dino Horn", E, dict(a="9A7A50", b="D8BC8C", c="FFF0CC", r="6A4C34"), """
.b........
.cb.......
.cb.......
..cb......
..cbb.....
...cbba...
...cbbbaa.
....cbbbbr
.....cbbrr
.......rr.
"""),
 ("fossil_golden_ammonite", "Golden Ammonite", L, dict(a="B87A14", b="F2BD2E", c="FFF6B8", p="FF8CC4", u="5CE1E6"), """
...bbbb...
.bbcacabb.
bcauaaapcb
baabbbbaab
bcabccbbac
bpabcabbab
bcaabbbauc
.bcaaaacb.
..bpbubb..
"""),
]

SHELLS = [
 ("shell_scallop", "Pink Scallop", R, dict(a="D86C94", b="FF9CBC", c="FFDCE8"), """
..bcb|
.bcbb|
bcbcb|
bcbcb|
bcbcb|
abcbb|
.abcb|
..abc|
.bbab|
"""),
 ("shell_conch", "Giant Conch", E, dict(a="C87848", b="F4B484", c="FFE4C8", p="FF8CA4"), """
...b......
..bcb.....
.bbbbb....
bcbcbcbb..
.bbbbbbbb.
bcppppbbbb
.bpppppbb.
..bpppbb..
...bppb...
.....bb...
"""),
 ("shell_spiral", "Spiral Snail", R, dict(a="9A5C34", b="DC9C60", c="FFDCAC"), """
...bbbb...
..bccbbb..
.bcaaabbb.
.bcabcabb.
bbcabbabba
bbbcaaabba
bbbbbbbbaa
.bbbbbbaa.
ccccaaa...
"""),
 ("shell_turret", "Unicorn Shell", E, dict(p="FFB0DC", y="FFF0A0", u="A0E4FF", v="CDB0FF"), """
........pp
.......yyp
......uuy.
.....vvu..
...ppvv...
..pppp....
.yyyp.....
uuuyy.....
vuuu......
.vv.......
"""),
 ("shell_cowrie", "Cowrie Shell", R, dict(a="8A5C3C", b="D8A878", c="FFF0DC", k="4A2C1C"), """
..bbb|
.bcab|
bcbbk|
babck|
bcbbk|
bback|
bcbbk|
abcbk|
.abbb|
..aaa|
"""),
 ("shell_starfish", "Orange Starfish", R, dict(a="D8581C", b="FF8A3D", c="FFD0A0"), """
....b|
....c|
...bb|
bbbbc|
abcbc|
.abbc|
..bbb|
.bbcb|
.bba.|
.aa..|
"""),
 ("shell_purple_starfish", "Purple Starfish", E, dict(a="6A2CB0", b="A65CF0", c="FFD447"), """
....b|
....c|
...bb|
bbbbc|
abcbb|
.abbc|
..bcb|
.bcbb|
.bba.|
.aa..|
"""),
 ("shell_sand_dollar", "Sand Dollar", R, dict(a="C8B490", b="F0E4C8", d="A08860"), """
..bbb|
.bbbb|
bbbbd|
bbdbd|
bbbdb|
bbbdb|
bbdbd|
abdbb|
.abbb|
..aaa|
"""),
 ("shell_sea_urchin", "Sea Urchin", R, dict(a="5A2478", b="9444C0", c="DC9CFF"), """
b..b.|
.b.bb|
..bbb|
b.bcb|
.bbbc|
bbbcb|
..bbb|
.baba|
b..a.|
"""),
 ("shell_oyster", "Pearl Oyster", L, dict(a="5C6878", b="94A4B8", c="F0D8F0", W="FFFFFF", p="F8F0FF"), """
..abbbba..
.abbbbbba.
abbccccbba
abccccccba
.accWWcca.
.bccWpccb.
bbbcppcbbb
abbbbbbbba
.aabbbbaa.
...aaaa...
"""),
 ("shell_black_pearl", "Black Pearl", L, dict(a="1A1628", b="3C3658", c="7C74B0", W="FFFFFF"), """
...bbb...
.bbbbbbb.
.bWWcbbb.
bbWcbbbba
bbcbbbbba
bbbbbbbca
.bbbbbca.
.abbbcaa.
...aaa...
"""),
 ("shell_red_coral", "Red Coral", E, dict(a="A81C34", b="F04458", c="FFA0A8"), """
b...c...b.
c.b.b.b.c.
bb..bb..bb
.bb.b..bb.
..bbbbbb..
b..abba...
bb..bb..b.
.bbbbbbbb.
...abba...
....bb....
"""),
 ("shell_blue_coral", "Blue Coral", E, dict(a="1E5CB0", b="3CA0F0", c="B0E4FF"), """
.cb....cb.
.bb.cb.bb.
.bb.bb.bb.
.bbbbb.bb.
..abbbbbb.
.c..bbba..
.bb.bb..c.
.abbbbbbb.
...abba...
...aaaa...
"""),
 ("shell_seahorse", "Golden Seahorse", L, dict(a="C87814", b="FFB83C", c="FFE89C", k="241C29"), """
...b.b....
...bbbb...
..bbkbba..
bbbbbbb...
b...bbba..
...cbbbaa.
...ccbba..
....cbb...
..b..bb...
..bbbb....
"""),
 ("shell_sea_glass", "Sea Glass", R, dict(a="2E9A7C", b="70DCB8", c="D0FFEC"), """
..bbbbb...
.bccbbbbb.
bccbbbbbba
bcbbbbbbba
bbbbbbbcba
.bbbbbcba.
..abbbba..
....aa....
"""),
 ("shell_nautilus", "Nautilus", L, dict(a="B4542C", b="FFF0DC", c="F08C54", d="7A3018"), """
...cccb...
.bcbbbcb..
.cbbabbcb.
cbbadabbbb
cbbaaabbbb
.cbbbbbbdd
.bcbbcbddd
..bccbbbd.
....bbbb..
"""),
 ("shell_clam", "Giant Clam", E, dict(a="4C6C9C", b="84B4E0", c="C8E8FF", p="C45CE0", k="3A1C50", W="FFFFFF"), """
..bb.bb.b.
.bcbbcbbcb
bcbcbcbbcb
bcbbcbbcbb
pppppppppp
kkkkWWkkkk
pppppppppp
bcbcbccbcb
.bbabbabb.
..aaaaaa..
"""),
 ("shell_crab", "Red Hermit Crab", E, dict(a="A86C3C", b="E8B078", c="FFE4BC", r="F0503C", k="241C29"), """
...bbbb...
..bcabbb..
.bcaabbbb.
.bcabbabb.
.bbaaabba.
rkrkbbbba.
rrrrrbaa..
.rrrrrr...
rr.r.r.r..
"""),
 ("shell_message_bottle", "Message in a Bottle", L, dict(a="3C9C8C", b="90E4D4", c="E0FFF8", n="FFF0C8", r="E8303A", w="A8683A"), """
....ww....
....ww....
....bb....
...cbba...
..cnnnba..
..cnrnba..
..cnrnba..
..cnnnba..
..cbbbba..
..aaaaaa..
"""),
 ("shell_turtle", "Turtle Charm", E, dict(g="2E8A4C", b="5CC878", l="B8F0A8", s="A8E070", k="241C29"), """
....ss....
....ss....
ss.gggg.ss
.sgblblgs.
..gbbbbg..
..glbblg..
..gbbbbg..
.sgblblgs.
ss.gggg.ss
....ss....
"""),
 ("shell_anchor", "Tiny Anchor", R, dict(a="3C4858", b="74889C", c="C4D4E0"), """
....c|
...c.|
....b|
..cbb|
....b|
....b|
b...b|
bb..b|
.bbbb|
...aa|
"""),
 ("shell_fan_gold", "Golden Fan", L, dict(a="B87A14", b="F2BD2E", c="FFF6B8"), """
b.b.b|
bcbcb|
bcbcb|
abcbc|
.bcbc|
.abcb|
..bcb|
...bc|
..bbb|
"""),
 ("shell_jellyfish", "Jellyfish Charm", E, dict(b="C88CFF", c="F0D8FF", p="FF9CDC", k="241C29"), """
...bb|
.bbcc|
bbccb|
bbkbb|
bbbbb|
bbbbb|
.p.p.|
.p..p|
..p.p|
..p..|
"""),
 ("shell_moon_snail", "Moon Snail", R, dict(a="6C7CA8", b="A8B8DC", c="E4ECFF"), """
...bbbb...
.bbccbbbb.
bbcabbabbb
bcabccbabb
bcabacbabb
bbcabbbabb
bbbcaaabba
.bbbbbbba.
..aaaaaa..
"""),
]

MOON_ROCKS = [
 ("lunar_cheese_rock", "Moon Cheese Rock", R, dict(a="C88A1A", b="F4C838", c="FFF08A", d="8C5A0E"), """
..cccccc..
.ccbbdbbc.
cbbdbbbbbc
cbbbbbddbc
bbdbbbbbba
bbbbddbbba
bbdbbbbbba
abbbbbdbba
.abbbddba.
..aaaaaa..
"""),
 ("eclipse_stone", "Eclipse Stone", E, dict(a="1E1A30", b="322C4E", y="FFE25A", o="FF8A3D", W="FFFFFF"), """
..Wyy|
.yoaa|
yoaaa|
yaaab|
yaabb|
yaabb|
oaaba|
oaaaa|
.yoaa|
..oyy|
"""),
 ("nebula_orb", "Nebula Orb", E, dict(a="3A1C6E", b="8A3CE8", p="FF6BC8", c="5CE8FF", W="FFFFFF"), """
..abbbba..
.abppWcca.
abpppcccca
bppWbbccca
bppbWWbcca
abbbWWppba
acccbbppba
acccWppbba
.accppppa.
..aabbaa..
"""),
 ("saturn_pebble", "Ringed Asteroid", R, dict(a="8C5236", b="C47A52", c="E8A87C", y="FFE28A", g="D4A44C"), """
...ccbb...
..ccbbbb..
.cbbbbba.y
.bbbbbbyy.
.bbbbgyy..
..bgyyaa..
.gyybaa...
yy.aaaa...
g.........
"""),
 ("alien_egg_rock", "Alien Egg Rock", E, dict(a="2E7838", b="5CD85A", c="B8FF8A", W="FFFFFF", s="5A586A", t="828096"), """
...cb|
..cWb|
.cbcb|
.bbab|
.babb|
.baba|
tbaab|
tssss|
.ssss|
"""),
 ("meteor_iron", "Iron Meteorite", R, dict(a="4E5262", b="7C8296", c="B4BAC8", o="FF7A2E", y="FFE05A"), """
....bb....
...bccb...
..bbccbb..
.abbbbbb..
abbbabbb.o
abbbabboyy
aabbbboyo.
.aaaboyo..
..aaaoo...
"""),
 ("solar_flare_shard", "Solar Flare Rock", L, dict(r="D82E2E", o="FF7A24", y="FFE24A", W="FFFFFF"), """
....y.....
...yWy....
..yoWoy...
.ryoWoyr..
.roWWWor..
.roWWWor..
..roWor...
..rroor...
...ror....
....r.....
"""),
 ("void_basalt", "Lunar Basalt", R, dict(a="2E3042", b="4E526A", c="868CA8", d="B8C0D8"), """
....cc....
...cdcb...
.ccbbba...
cdcbba.cc.
bbbaaa.dcb
bbbaaa.bba
bbbaaa.bba
aaaaaa.baa
aaaaaa.aaa
"""),
 ("stardust_cluster", "Stardust Cluster", L, dict(a="262248", b="423C74", y="FFD83A", c="FFF6A8", W="FFFFFF"), """
....y|
...yW|
.yyyW|
..yWW|
..yWc|
.yyaa|
bbaaa|
aaaaa|
.aaaa|
"""),
 ("frozen_comet_ice", "Glacier Comet", R, dict(a="3C8EC8", b="7CD0FA", c="C8F2FF", W="FFFFFF"), """
....c.....
...cWc....
..cbWbc...
.cWbbbbc..
.cbbWWbb..
abbbWWbba.
abbbbbbaa.
.aabbbba..
..aaaaa...
"""),
 ("plasma_core", "Plasma Core", E, dict(a="2E2440", b="4E4068", c="4AF0FF", p="FF62D8", W="FFFFFF"), """
..bbccbb..
.bbacWabb.
bbacWWpabb
bacWppWcab
acWppWWcba
bcWWppWbaa
.baappcab.
.bapaccab.
..bbabbb..
"""),
 ("galaxy_fossil", "Galaxy Spiral", L, dict(a="28245E", b="5842B8", p="E858C8", c="58D8FF", y="FFE66A", W="FFFFFF"), """
..aaccca..
.accbbcca.
acbbppbcca
abppWWbbca
abpWWWWpba
abpWWWWpba
acbbWWppba
accbppbcca
.accbbcca.
..aaccca..
"""),
]

WINGS = [("newMoonRocks", "Found in gifts on the Moon.", MOON_ROCKS),
         ("newTreasures", "Dug up with the Treasure Detector.", TREASURE),
         ("newGems", "More hidden gemstones.", GEMS),
         ("fossils", "Dug up in wild places.", FOSSILS),
         ("shells", "Dug up by the sea.", SHELLS)]


def grid(drawing):
    rows = drawing.strip("\n").split("\n")
    rows = [r[:-1] + r[:-1][::-1] if r.endswith("|") else r for r in rows]
    w = max(map(len, rows))
    assert w <= 10 and len(rows) <= 10, (w, len(rows))
    rows = [r.ljust(w, ".") for r in rows]
    left, top = (12 - w) // 2, (12 - len(rows) + 1) // 2
    g = [["."] * 12 for _ in range(12)]
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            g[y + top][x + left] = ch
    out = [r[:] for r in g]
    for y in range(12):
        for x in range(12):
            if g[y][x] == "." and any(0 <= y + dy < 12 and 0 <= x + dx < 12 and g[y + dy][x + dx] != "."
                                      for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out[y][x] = "K"
    return ["".join(r) for r in out]


def main():
    seen = set()
    swift = ["// Generated by tools/museum_pieces.py. Edit the drawings there.", "import SwiftUI", "", "extension MoonRock {"]
    html = ["<body style='margin:0;background:#5A2C82;color:#fff;font:11px sans-serif'>"]
    for var, doc, pieces in WINGS:
        swift += [f"    /// {doc}", f"    static let {var}: [MoonRock] = ["]
        html.append(f"<h3 style='margin:6px'>{var} ({len(pieces)})</h3><div style='display:flex;flex-wrap:wrap'>")
        for id, name, rarity, pal, drawing in pieces:
            assert id not in seen, id
            seen.add(id)
            g = grid(drawing)
            used = {c for r in g for c in r} - {".", "K"}
            assert used <= set(pal), (id, used - set(pal))
            colors = ", ".join(f'"{k}": Color(hex: "{pal[k]}")' for k in sorted(used))
            swift.append(f'        MoonRock(id: "{id}", name: "{name}", rarity: .{rarity}, palette: [{colors}], rows: [')
            swift += [f'            "{r}",' for r in g]
            swift.append("        ]),")
            px = "".join(f"<rect x='{x}' y='{y}' width='1.02' height='1.02' fill='#{'1B1B2A' if c == 'K' else pal[c]}'/>"
                         for y, r in enumerate(g) for x, c in enumerate(r) if c != ".")
            html.append(f"<div style='width:108px;text-align:center;margin:4px 2px'><svg width=84 height=84 viewBox='0 0 12 12'>{px}</svg><br>{name}</div>")
        swift += ["    ]", ""]
        html.append("</div>")
    swift[-1] = "}"
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "../BrushWatch/Data/MuseumPieces.swift"), "w") as f:
        f.write("\n".join(swift) + "\n")
    if len(sys.argv) > 1:
        with open(sys.argv[1], "w") as f:
            f.write("\n".join(html))
    print({var: len(p) for var, _, p in WINGS}, len(seen))


main()
