# BrushWatch

A simple 2D pixel-art pet game for kids, played on iPhone: brush your teeth to earn gifts, then feed and dress your pet. Art is placeholder for now.

## Game loop

1. **Brush teeth.** A guided 2-minute session. The mouth map lights up the quadrant to brush (top right → top left → bottom left → bottom right, 30 s each), and each quadrant goes outside → inside → chewing tops. A haptic buzz marks each change. On the last stretch waits **King Germ**, a big crowned, caped germ: the brush hits him 5 times (he shrinks and yells) before his crown flies off. The brush counter goes up when you finish.
   **Teeth first.** In the morning (5 am to 2 pm) and evening (from 6 pm), until that brushing is done, the pet asks to brush (out loud, before asking for food or for poop to be cleaned), the drawers and the museum stay shut, and BRUSH TEETH says so. Turn it off with `brushFirst` in Rules.
2. **Gift.** Each finished session drops a gift box from the top of the screen in front of the pet. Tap it to see what's inside. Opening it gives 2–3 kinds of food (1–3 of each) and one new wearable (places and tricks come only in Rainbow Boxes). Rarer items show up less often. Once everything is collected, gifts are all food.
3. **Feed.** Drag food onto the pet. It's hungry twice a day, like brushing: morning (until 2 pm) and evening. Each meal fills its **tummy** a quarter (meter in the top bar) and makes the belly bigger. When it's full the panda is huge, poops a moment later (1–3 piles) and shrinks back, and it won't eat again until the next mealtime (the meter stays full). Each mealtime starts with an empty tummy. Debug menu: "Next mealtime" makes it hungry right away.
   **Rainbow tummy.** About 1 mealtime in 5 (`rainbowTummyChance`) the meter goes rainbow. Then the panda keeps eating past full (it doesn't use up the food) and grows with every bite, out of the top of the screen; at the 10th it stands on the Earth, seen from space. Tap it to make it jump; **Make me small** brings it home.
4. **Clean.** Tap a poop to clean it. A poop left for 30 minutes makes the pet **angry**, and an angry pet refuses food until it's cleaned up.
5. **Dress.** Open the dress drawer and drag an item onto the pet. Tap an item marked ON to take it off. Hats, shirts, pants and gear (sunglasses, katana…).
   **Places.** The places drawer switches the background: tap a place (or drag it into the scene). Bathroom is the default.
6. **Tricks.** 76 unlockable tricks (jump, backflip, fart, barf, kung fu kick, moonwalk, Thunder Fart…). Tap one in the tricks drawer and the pet performs it. An angry pet refuses. The drawer shows what you own and a collected count per tab.
   **Rocket to Space** really goes to space: the pet blasts off the top of the screen, the room becomes space (stars, the moon, the Earth below) and the pet floats there, along with any poop, which drifts and tumbles around it. It stays up there (even after the app closes) until you tap **BACK TO EARTH**; then it drops back into the room and lands. Rocket again while in space is a little boost.

   In space, satellites drift by and stars stream past. Now and then an alien flies over in a saucer and beams down a candy (it goes in the pantry). **Tap the moon** to fly there: the pet floats down onto a cratered surface with the Earth in the distance. The first time, a gift waits there with the Moon's one rare **moon rock** (a random one of 8 designs; `moonRockCount` in Rules). It goes to the **museum**. Space has its own music (an original synthesized loop, `tools/space_music.py`). Rocket on the Moon goes back up into space.

   **Kung fu**: **Palm Strike**, **High Kick** and **Flying Kick** hold real poses (paw out, leg out) while they play, with a punchy hit sound, striking a wooden training dummy that pops up beside the pet and wobbles.

   **Laser Eyes**: the eyes glow red and every tap on the scene fires a beam that burns a pixel hole with flickering, burning edges that fade over 8 s, leaving just the hole. Holes are never removed while it's on; **LASER OFF** clears them. It runs for 15 s in all (`laserSeconds`; the button counts down, and it pauses while something covers the scene), then Laser Eyes is locked until the next evening brushing (after 2 pm) charges it. While it's on, waves of 8 alien ships (our own arcade-style designs) keep swooping in, anywhere: they hold formation, take turns diving at the pet, and leave after ~30 s, with the next wave 2 s later. A zap that crosses or hits a ship blows it up; blast them all for a cheer.
   **Piano**: a rainbow toy keyboard slides up (and a little piano appears by the pet). Pick a Christmas carol (Jingle Bells, We Wish You a Merry Christmas, Deck the Halls, Silent Night, Joy to the World) and its notes fall onto the keys in time, longer ones taller, in the keys' colors with the words on them. Only the keys the song needs are shown, so they're big. A note waits at its key until it's played (the song waits too); good timing earns a star. Or free play, on two rows of an octave each. Finish a song for a BRAVO. Songs, with rhythm and tempo: `Data/Songs.swift`.
   **Art Class**: the panda teaches drawing, step by step: apple, little cat, cube, eye, fish, flower, house, panda, rocket, butterfly, or free drawing (pick a **brush**, marker, crayon or spray, and a **thickness**). Trace the dots (a pencil shows which way), and they go as they're drawn over; then color it in under the lines. The latest drawing of each is kept on its tile. Everyone has this trick from the start. Lessons are in `BrushWatch/Data/ArtLessons.swift`.
   **Treasure Detector**: drag around the room to sweep it; it beeps faster and goes COLD → WARM → HOT as you near what's buried. Dig it up and it goes to the museum. Something new is buried after every brushing, and what it is depends on the place: 24 **seashells** by the sea (Beach, Coral Reef, Pirate Deck), 25 **fossils** in wild places (Forest, Jungle Ruins, Volcano, Winter), 20 **treasures** anywhere else. Once a place has nothing new of its own, the other kinds turn up there.
   **Hidden gemstones**: 30 gems turn up around the game, each spot at most once a day: in a laser hole after a few zaps, out of the toy piano when a song is finished, off the tractor when tapped, out of the kung fu dummy after 5 strikes, and from the last ship of a blasted wave. Tap one to send it to the museum.
   **Museum**: the little museum under the top bar (NEW! when something has arrived; inside, the door of its room and the piece itself are marked too, until that room is visited). Tap it and the pet shrinks, hops in and walks around with a pad. The lobby has a door to a room for each kind of piece, each with its own scenery: the Moon Room, Treasure Vault, Crystal Cave, Dino Dig and Under the Sea. There are 100 pieces to find (1 moon rock, 20 treasures, 30 gems, 25 fossils, 24 seashells), each with its own slot on the tables; a missing one is a "?" with a hint where to look. LOOK (or tap a piece) shows it up close. Leave by the mat at the bottom (a room leads back to the lobby) or the X. Floor plan and collisions: `Data/Museum.swift`; drawing: `Views/MuseumView.swift`, with the rooms' scenery in `Views/MuseumRooms.swift`; most pieces' art: `tools/museum_pieces.py`, which writes `Data/MuseumPieces.swift`.

Now and then a blue tractor drives across the back of the room (tap it and it pops a wheelie). About 1 in 3 breaks down on the way (`tractorBoomChance`): it coughs black smoke, shakes and blows up, wheels bouncing off; a new one comes next time. In the drawers, food you've had before but ran out of shows faded with its name; only things you've never had are dark "???" silhouettes.

All timings and gift sizes live in `BrushWatch/Data/Rules.swift`.

## Voice

The pet speaks with our own recordings (`~/Desktop/Toothbrush/sounds-lines/`, Russian). `tools/process_voice_lines.py` cleans them (trim, denoise, even loudness), raises the pitch (`--pitch`, default +5 semitones) and writes `BrushWatch/Voice/<moment>_NN.m4a` plus `voice.json`; its table maps each recording to a moment (`VoiceLine`) and the subtitle it shows. A random take plays per moment. Trick names are action subtitles in *asterisks*, not spoken.

## Players

Each child on the device has their own player: a name, a color and a separate game (pet, streak, inventory, unlocks). Tap the player chip at the top left to switch, add, rename or delete players. Saves live in `Application Support/BrushWatch/players/<id>.json`, the list in `profiles.json`; a save from before players existed becomes "Player 1". The Sonicare pairing and music setting are shared.

## Rainbow Box

Every 5th brushing (`Rules.rainbowEvery`) earns a Rainbow Box instead of a normal gift: a new place and a new trick (when there are any left) plus the usual food and a wearable. Places and tricks only ever come from Rainbow Boxes. The home screen counts down to the next one.

## Sounds and music

`BrushWatch/Sounds/Sounds.json` groups clips by kind. Farts (when the pet poops; a big fart for several piles) and the giggle (tap the pet) are cut from our recording (`~/Desktop/Toothbrush/sounds.aifc`); farts play nowhere else. The recording has no chewing, so chewing is generated. `tools/sound_candidates/` holds recorded clips not used yet. Germ sounds (one per exit: wheee, splat, zoom, boing, faint), pops (poop cleaned), the Jump boing, the Rocket whoosh and the purr (hold the pet) are generated with ffmpeg. A trick's sound is the `sound` field in `Catalog.json`.

Music (**CC0**, from OpenGameArt): at home, ["Flowerbed Fields [Loop]"](https://opengameart.org/content/flowerbed-fields-loop) by Zane Little Music; while brushing, ["Jump"](https://opengameart.org/content/jump) by ThePixel; in Under the Sea, ["Crystal Cave"](https://opengameart.org/content/crystal-cave-song18) by cynicmusic (trimmed to loop, level matched). In space an original loop plays, generated by `tools/space_music.py`. It crossfades when the brushing screen opens and closes. The ♪ button in the top bar turns music off (remembered).

## Philips Sonicare

Tap the 🪥 pill in the top bar to pick your brush (close the Philips app first). The app stays connected, and **turning the brush on opens the brushing screen by itself**. The 2-minute timer then only runs while the brush is on: turning it off pauses, turning it back on resumes. It reads the brush's handle state (`…4010`) and brushing state (`…4082`) over Bluetooth LE, using the community map from [mtheli/philips_sonicare_ble](https://github.com/mtheli/philips_sonicare_ble). That covers the classic protocol (Sonicare for Kids HX63xx, DiamondClean, ExpertClean…). The newer **Kids HX6600** and Series 7100 use Philips' "Condor" protocol, which isn't supported yet: the pill says "Not supported". Without a brush, the Brush Teeth button works as before; the 🐞 menu and the `-simulateBrushing` launch argument simulate one.

## Drawers

Feed, Dress, Tricks and Places open a tray at the bottom. It scrolls sideways (two rows). **Pull an item up** to lift it out and drag it; sideways movement scrolls instead. Drop food, clothes or tricks on the pet (it grows a little when you're over it); anywhere else, the item flies back. Clothes on the pet can be **dragged off** to remove them (hat, gear, shirt or pants), or tapped in the drawer where they're marked ON. With a drawer open the pet steps back so the tray never covers it.

## Code

| Path | What |
|---|---|
| `Data/Catalog.json` | Every item: 201 foods, 12 hats, 10 shirts, 8 pants, 12 accessories, 13 places, 76 tricks. Each trick names a `motion` (see `Views/PetMotion.swift`) and an `effect` emoji. Add items here. Never rename an `id`, because the save file stores IDs. |
| `Data/GameState.swift` | The save file's contents (JSON in Application Support). New fields need a default so old saves still load. |
| `Logic/GameStore.swift` | All the rules: brushing, gifts, feeding, digestion, poop, mood, wardrobe. Saves after every change. |
| `Logic/RewardEngine.swift` | Rolls what's inside a gift, weighted by rarity. |
| `Logic/BrushingPlan.swift` | The quadrant and surface timeline. |
| `Views/` | SwiftUI screens and placeholder pixel sprites. |

## Art

**Font:** [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) (SIL OFL, `BrushWatch/Fonts/`), used for all text via `Font.pixel(_:)` (sizes scaled by `PixelFont.scale` since it runs wide).

**Backgrounds:** Bathroom (the default), Forest, Beach, Classroom and Temple come from the canvas prototype in `~/Documents/Games/Prototypes/KungFuPanda/index.html`. `tools/render_backgrounds.py` draws each scene there in headless Chrome and extends it to a 192×340 portrait image, with the wall/floor line at 53% of the height so the pet stands on the floor (`HomeView.floorLine` / `feetLine`). Rerun it after changing the prototype. Places without art still use the tinted placeholder.

**The pet** is a chibi pixel panda (big head, tiny body) drawn from text grids in `Views/PetView.swift` (`Panda`): one open-eyed head per mood, a one-second closed-eye grin after eating, an idle bob, and a tucked-legs body while jumping. Shirts and pants recolor its torso and hips. It's our own character: no franchise outfit or name.

Every item has a 16×16 pixel icon (`Assets.xcassets/Sprites/item_<id>`), and every wearable a fitted 28×32 overlay (`worn_<id>`) that `PetView` draws on the panda in layers (back accessory, panda, pants, shirt, hat, front accessory). Both are generated by `tools/generate_sprites.py`. To replace art by hand, add images to `Assets.xcassets`:

- the pet: `pet` or one per mood (`pet_happy`, `pet_okay`, `pet_uneasy`, `pet_angry`)
- items: set `"sprite": "<image name>"` on the item in `Catalog.json`

Images are drawn with nearest-neighbour scaling, so they stay crisp.

## Run it

```bash
xcodegen generate
open BrushWatch.xcodeproj     # pick your iPhone, ⌘R
```

- Launch argument `-fast` sets brushing to 12 s, digestion to 1 s and anger to 20 s.
- Debug builds have a 🐞 menu to finish brushing, add a gift, drop or age a poop, unlock (or re-lock) all tricks, or reset the game. It's hidden: tap the pet 5 times fast, then once, then once more (ta-ta-ta-ta-ta … ta … ta) to show or hide it.
- Tests: `xcodebuild test -scheme BrushWatch -destination 'platform=iOS Simulator,name=iPhone 16'` runs the unit tests and the drawer UI tests (`BrushWatchUITests`), which drive real drags in the simulator. The app runs them with `-uiTesting`: an in-memory game with everything unlocked (`-museum` also fills part of the museum; `-laserSeconds N` changes the laser's charge; `-tractorBooms` blows up every tractor; `-rainbowTummy` starts a rainbow tummy; `-brushFirst` makes it always time to brush).
- Drawer screenshots: add `TEST_RUNNER_SHOT_DIR=/some/dir` to that command and `testScreenshots` saves one PNG per drawer.

The earlier 3D temple scene and Sonicare Bluetooth detection are in git history (`4e3d1c8`) if we want brush auto-detection back.

### Museum room music

Each room has its own theme; returning to the lobby restores its theme and leaving the museum restores home/space music. Tracks crossfade over 0.6 seconds and follow the shared music toggle.

All tracks below are CC0 from OpenGameArt, encoded to AAC at 128 kbps / 44.1 kHz stereo and level matched to the existing Under the Sea track (about −19.15 LUFS using constant gain).

| Room | Track | Artist | Bundled file |
| --- | --- | --- | --- |
| Lobby | [A New Town (RPG Theme)](https://opengameart.org/content/a-new-town-rpg-theme) | The Cynic Project / cynicmusic.com / pixelsphere.org | `music_museum_lobby.m4a` |
| Moon Room | [Magic Space](https://opengameart.org/content/magic-space) | CodeManu | `music_museum_moon.m4a` |
| Treasure Vault | [Treasure Hunter](https://opengameart.org/content/treasure-hunter) | TAD | `music_museum_treasure.m4a` |
| Crystal Cave | [Happy Lullaby (song17)](https://opengameart.org/node/20594) | The Cynic Project / cynicmusic.com / pixelsphere.org | `music_museum_gems.m4a` |
| Dino Dig | [Jungle Simple Style 1](https://opengameart.org/content/jungle-simple-style-1) | Tozan | `music_museum_fossils.m4a` |
| Under the Sea | [Crystal Cave (song18)](https://opengameart.org/content/crystal-cave-song18) | The Cynic Project / cynicmusic.com / pixelsphere.org | `music_crystal_cave.m4a` |

### Art Class music

Opening Art Class picks one of three CC0 tracks from OpenGameArt at random (encoded to 128 kbps AAC / 44.1 kHz stereo and level matched to about −19.15 LUFS), crossfading back to home/space music on exit:

| Track | Artist | Bundled file |
| --- | --- | --- |
| [Calm Piano 1 (Vaporware)](https://opengameart.org/content/calm-piano-1-vaporware) | The Cynic Project / cynicmusic.com / pixelsphere.org | `music_art_calm_piano.m4a` |
| [Apple Cider](https://opengameart.org/content/apple-cider) | Zane Little Music | `music_art_apple_cider.m4a` |
| [Empty Stretch](https://opengameart.org/content/empty-stretch) | Zane Little Music | `music_art_empty_stretch.m4a` |
