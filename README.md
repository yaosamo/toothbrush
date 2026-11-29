# BrushWatch

A simple 2D pixel-art pet game for kids, played on iPhone: brush your teeth to earn gifts, then feed and dress your pet. Art is placeholder for now.

## Game loop

1. **Brush teeth.** A guided 2-minute session. The mouth map lights up the quadrant to brush (top right → top left → bottom left → bottom right, 30 s each), and each quadrant goes outside → inside → chewing tops. A haptic buzz marks each change. The brush counter goes up when you finish.
2. **Gift.** Each finished session earns a gift box. Opening it gives 2–3 kinds of food (1–3 of each) and one wearable or location you don't own yet. Rarer items show up less often. Once everything is collected, gifts are all food.
3. **Feed.** Open the food drawer and drag a food onto the pet. It poops about 2 seconds later.
4. **Clean.** Tap a poop to clean it. A poop left for 30 minutes makes the pet **angry**, and an angry pet refuses food until it's cleaned up.
5. **Dress.** Open the dress drawer and drag an item onto the pet (drag places into the scene). Tap an item marked ON to take it off. Hats, shirts, pants, gear (sunglasses, katana…) and places (the background). The drawer shows what you own and a collected count per tab.

All timings and gift sizes live in `BrushWatch/Data/Rules.swift`.

## Code

| Path | What |
|---|---|
| `Data/Catalog.json` | Every item: 201 foods, 12 hats, 10 shirts, 8 pants, 12 accessories, 11 places. Add items here. Never rename an `id`, because the save file stores IDs. |
| `Data/GameState.swift` | The save file's contents (JSON in Application Support). New fields need a default so old saves still load. |
| `Logic/GameStore.swift` | All the rules: brushing, gifts, feeding, digestion, poop, mood, wardrobe. Saves after every change. |
| `Logic/RewardEngine.swift` | Rolls what's inside a gift, weighted by rarity. |
| `Logic/BrushingPlan.swift` | The quadrant and surface timeline. |
| `Views/` | SwiftUI screens and placeholder pixel sprites. |

## Art

Placeholders are emoji plus pixel sprites drawn from text grids (`PixelSprite`). To use real art, add images to `Assets.xcassets`:

- the pet: `pet` or one per mood (`pet_happy`, `pet_okay`, `pet_uneasy`, `pet_angry`)
- items: set `"sprite": "<image name>"` on the item in `Catalog.json`

Images are drawn with nearest-neighbour scaling, so they stay crisp.

## Run it

```bash
xcodegen generate
open BrushWatch.xcodeproj     # pick your iPhone, ⌘R
```

- Launch argument `-fast` sets brushing to 12 s, digestion to 1 s and anger to 20 s.
- Debug builds have a 🐞 menu to finish brushing, add a gift, drop or age a poop, or reset the game.
- Tests: `xcodebuild test -scheme BrushWatch -destination 'platform=iOS Simulator,name=iPhone 16'`

The earlier 3D temple scene and Sonicare Bluetooth detection are in git history (`4e3d1c8`) if we want brush auto-detection back.
