#!/usr/bin/env python3
"""Generate 50 new foods, 50 new hats, 50 new pants, 50 new gears, and 10 new places,
wire them into BrushWatch/Data/Catalog.json & Assets.xcassets, and build an interactive
browser showcase at tools/expansion_preview.html.
"""
import json
from pathlib import Path

from expansion.gfx import (
    CATALOG_PATH,
    ROOT,
    crop_to_icon_16,
    render_panda_base,
    write_bg_imageset,
    write_sprite_imageset,
)
from expansion.foods_50 import FOODS_50, draw_food_50
from expansion.hats_50 import HATS_50, draw_hat_50
from expansion.pants_50 import PANTS_50, draw_pants_50
from expansion.gears_50 import GEARS_50, NEW_BACK_ACCESSORIES, draw_gear_50
from expansion.places_10 import PLACES_10, draw_place_10
from expansion.gems_20 import GEMS_20, render_gem_canvas


def build_html(foods, hats, pants, gears, places, gems):
    payload = {
        "foods": foods,
        "hats": hats,
        "pants": pants,
        "gears": gears,
        "places": places,
        "gems": gems,
        "backAccessories": sorted(NEW_BACK_ACCESSORIES),
    }
    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>BrushWatch Catalog Expansion — 210 New Items</title>
<style>
  :root {{
    --bg: #14111c;
    --panel: #1e192b;
    --card: #272138;
    --card-hover: #322a47;
    --accent: #ff6b9d;
    --accent2: #5ce1e6;
    --text: #f7f4ff;
    --muted: #a69ec2;
    --common: #8d99ae;
    --rare: #4ea8de;
    --epic: #b565f2;
    --legendary: #ffd447;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: var(--bg); color: var(--text);
  }}
  header {{
    padding: 18px 24px; border-bottom: 1px solid #2e2742;
    display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px;
    background: linear-gradient(90deg, #1d1630, #23193b);
  }}
  header h1 {{ margin: 0; font-size: 20px; letter-spacing: 0.3px; }}
  header .sub {{ color: var(--muted); font-size: 13px; margin-top: 2px; }}
  .layout {{
    display: grid; grid-template-columns: 320px 1fr; min-height: calc(100vh - 70px);
  }}
  @media (max-width: 900px) {{ .layout {{ grid-template-columns: 1fr; }} }}
  .stage-col {{
    padding: 20px; border-right: 1px solid #2e2742; background: var(--panel);
    position: sticky; top: 0; align-self: start; height: 100vh; overflow-y: auto;
  }}
  .stage-wrap {{
    position: relative; width: 240px; height: 425px; margin: 0 auto 14px;
    border-radius: 18px; overflow: hidden; border: 3px solid #3a3154;
    box-shadow: 0 14px 40px rgba(0,0,0,0.45);
    background: #232030;
  }}
  .stage-wrap img {{
    image-rendering: pixelated; image-rendering: crisp-edges;
  }}
  .stage-bg {{
    position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover;
  }}
  .panda-stack {{
    position: absolute; left: 50%; top: 44%; transform: translate(-50%, -22%);
    width: 168px; height: 192px;
    animation: bob 1.1s steps(2, end) infinite;
  }}
  @keyframes bob {{ 0% {{ transform: translate(-50%, -22%); }} 100% {{ transform: translate(-50%, -25%); }} }}
  .panda-stack img {{
    position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none;
  }}
  .controls {{ display: flex; gap: 8px; justify-content: center; margin-bottom: 14px; }}
  button {{
    background: var(--card); color: var(--text); border: 1px solid #443a63;
    border-radius: 10px; padding: 8px 12px; font-weight: 600; cursor: pointer; font-size: 13px;
  }}
  button:hover {{ background: var(--card-hover); }}
  button.primary {{ background: linear-gradient(135deg, #ff5e92, #ff8f5e); border: none; color: #190e1d; }}
  .equipped {{
    font-size: 12px; background: var(--card); border-radius: 12px; padding: 10px 12px;
    display: grid; gap: 6px;
  }}
  .eq-row {{ display: flex; justify-content: space-between; gap: 8px; }}
  .eq-row span:first-child {{ color: var(--muted); }}
  .catalog-col {{ padding: 20px 24px; }}
  .tabs {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 18px; }}
  .tab {{
    padding: 9px 14px; border-radius: 12px; background: var(--card); cursor: pointer;
    font-weight: 600; font-size: 14px; border: 2px solid transparent;
  }}
  .tab.active {{ border-color: var(--accent2); background: #2c2445; color: var(--accent2); }}
  .grid {{
    display: grid; grid-template-columns: repeat(auto-fill, minmax(136px, 1fr)); gap: 12px;
  }}
  .grid.places-grid {{
    grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 16px;
  }}
  .card {{
    background: var(--card); border-radius: 14px; padding: 10px; text-align: center;
    border: 2px solid transparent; cursor: pointer; transition: transform .12s, border-color .12s;
  }}
  .card:hover {{ transform: translateY(-2px); background: var(--card-hover); }}
  .card.selected {{ border-color: var(--accent); box-shadow: 0 0 0 2px rgba(255,107,157,0.25); }}
  .preview-box {{
    width: 84px; height: 96px; margin: 0 auto 8px; position: relative;
    background: #f2eee4; border-radius: 10px; overflow: hidden;
    display: flex; align-items: center; justify-content: center;
  }}
  .preview-box.food-box {{ width: 72px; height: 72px; background: #221c33; }}
  .preview-box.gem-box {{
    width: 84px; height: 84px; background: radial-gradient(circle at 50% 45%, #2f2647, #161124);
    border: 1px solid #3c3159;
  }}
  .preview-box.gem-box img {{ width: 64px; height: 64px; position: absolute; }}
  .preview-box.gem-box .gem-blink {{ animation: gemBlink 0.9s steps(2, end) infinite; }}
  .preview-box.gem-box .gem-sparkle {{
    position: absolute; top: 6px; right: 8px; font-size: 14px; pointer-events: none;
    animation: gemSparkle 1.1s steps(2, end) infinite;
  }}
  @keyframes gemBlink {{ 0% {{ opacity: 0; }} 50% {{ opacity: 1; }} 100% {{ opacity: 0; }} }}
  @keyframes gemSparkle {{ 0% {{ opacity: 0.25; transform: scale(0.85); }} 50% {{ opacity: 1; transform: scale(1.15); }} 100% {{ opacity: 0.25; transform: scale(0.85); }} }}
  .preview-box.place-box {{ width: 168px; height: 220px; background: #100e18; }}
  .preview-box img {{ image-rendering: pixelated; image-rendering: crisp-edges; }}
  .preview-box.wearable img {{ position: absolute; inset: 0; width: 100%; height: 100%; }}
  .preview-box.food-box img {{ width: 64px; height: 64px; }}
  .preview-box.place-box img {{ width: 100%; height: 100%; object-fit: cover; }}
  .name {{ font-size: 13px; font-weight: 600; margin-bottom: 4px; }}
  .rarity {{
    display: inline-block; font-size: 10px; font-weight: 700; text-transform: uppercase;
    padding: 2px 7px; border-radius: 999px; letter-spacing: 0.5px;
  }}
  .rarity.common {{ background: rgba(141,153,174,0.22); color: var(--common); }}
  .rarity.rare {{ background: rgba(78,168,222,0.22); color: var(--rare); }}
  .rarity.epic {{ background: rgba(181,101,242,0.22); color: var(--epic); }}
  .rarity.legendary {{ background: rgba(255,212,71,0.24); color: var(--legendary); }}
</style>
</head>
<body>
<header>
  <div>
    <h1>🐼 BrushWatch Catalog Expansion</h1>
    <div class="sub">20 Blinking Gemstones · 50 Hats · 50 Pants · 50 Gears · 50 Foods · 10 Places — Click any wearable or place to try it on!</div>
  </div>
  <div class="controls" style="margin:0">
    <button class="primary" onclick="randomize()">🎲 Random Crazy Outfit</button>
    <button onclick="clearOutfit()">Reset</button>
  </div>
</header>

<div class="layout">
  <aside class="stage-col">
    <div class="stage-wrap">
      <img id="stage-bg" class="stage-bg" alt="Place" />
      <div class="panda-stack">
        <img id="layer-back" style="display:none" />
        <img id="layer-panda" src="expansion_panda.png" />
        <img id="layer-pants" style="display:none" />
        <img id="layer-hat" style="display:none" />
        <img id="layer-front" style="display:none" />
      </div>
    </div>
    <div class="controls">
      <button class="primary" onclick="randomize()">🎲 Randomize</button>
      <button onclick="clearOutfit()">Clear</button>
    </div>
    <div class="equipped">
      <div class="eq-row"><span>Place</span><strong id="eq-place">—</strong></div>
      <div class="eq-row"><span>Hat</span><strong id="eq-hat">—</strong></div>
      <div class="eq-row"><span>Pants</span><strong id="eq-pants">—</strong></div>
      <div class="eq-row"><span>Gear</span><strong id="eq-gear">—</strong></div>
    </div>
  </aside>

  <main class="catalog-col">
    <div class="tabs" id="tabs"></div>
    <div class="grid" id="grid"></div>
  </main>
</div>

<script>
const DATA = {json.dumps(payload)};
const BACK = new Set(DATA.backAccessories);
const SPRITE_ROOT = "../BrushWatch/Assets.xcassets/Sprites/";
const BG_ROOT = "../BrushWatch/Assets.xcassets/";

const state = {{
  tab: "gems",
  hat: DATA.hats[0],
  pants: DATA.pants[0],
  gear: DATA.gears[0],
  place: DATA.places[0],
}};

const TABS = [
  ["gems", "💎 Gemstones (20)"],
  ["hats", "🎩 Hats (50)"],
  ["pants", "👖 Pants (50)"],
  ["gears", "🦜 Gears (50)"],
  ["foods", "🍣 Foods (50)"],
  ["places", "🌍 Places (10)"],
];

function wornSrc(id) {{ return `${{SPRITE_ROOT}}worn_${{id}}.imageset/worn_${{id}}.png`; }}
function iconSrc(id) {{ return `${{SPRITE_ROOT}}item_${{id}}.imageset/item_${{id}}.png`; }}
function bgSrc(sprite) {{ return `${{BG_ROOT}}${{sprite}}.imageset/${{sprite}}.png`; }}

function updateStage() {{
  document.getElementById("stage-bg").src = bgSrc(state.place.sprite);
  const hatEl = document.getElementById("layer-hat");
  const pantsEl = document.getElementById("layer-pants");
  const backEl = document.getElementById("layer-back");
  const frontEl = document.getElementById("layer-front");

  if (state.hat) {{ hatEl.src = wornSrc(state.hat.id); hatEl.style.display = "block"; }}
  else hatEl.style.display = "none";

  if (state.pants) {{ pantsEl.src = wornSrc(state.pants.id); pantsEl.style.display = "block"; }}
  else pantsEl.style.display = "none";

  if (state.gear && BACK.has(state.gear.id)) {{
    backEl.src = wornSrc(state.gear.id); backEl.style.display = "block";
    frontEl.style.display = "none";
  }} else if (state.gear) {{
    frontEl.src = wornSrc(state.gear.id); frontEl.style.display = "block";
    backEl.style.display = "none";
  }} else {{
    backEl.style.display = "none"; frontEl.style.display = "none";
  }}

  document.getElementById("eq-place").textContent = state.place ? state.place.name : "None";
  document.getElementById("eq-hat").textContent = state.hat ? state.hat.name : "None";
  document.getElementById("eq-pants").textContent = state.pants ? state.pants.name : "None";
  document.getElementById("eq-gear").textContent = state.gear ? state.gear.name : "None";
}}

function renderTabs() {{
  const el = document.getElementById("tabs");
  el.innerHTML = "";
  for (const [key, label] of TABS) {{
    const d = document.createElement("div");
    d.className = "tab" + (state.tab === key ? " active" : "");
    d.textContent = label;
    d.onclick = () => {{ state.tab = key; renderTabs(); renderGrid(); }};
    el.appendChild(d);
  }}
}}

function renderGrid() {{
  const grid = document.getElementById("grid");
  grid.className = "grid" + (state.tab === "places" ? " places-grid" : "");
  grid.innerHTML = "";
  const list = DATA[state.tab];

  for (const item of list) {{
    const card = document.createElement("div");
    const isSel =
      (state.tab === "hats" && state.hat?.id === item.id) ||
      (state.tab === "pants" && state.pants?.id === item.id) ||
      (state.tab === "gears" && state.gear?.id === item.id) ||
      (state.tab === "places" && state.place?.id === item.id);
    card.className = "card" + (isSel ? " selected" : "");

    const box = document.createElement("div");
    if (state.tab === "gems") {{
      box.className = "preview-box gem-box";
      const baseImg = document.createElement("img");
      baseImg.src = `gems/${{item.id}}.png`;
      const blinkImg = document.createElement("img");
      blinkImg.src = `gems/${{item.id}}_blink.png`;
      blinkImg.className = "gem-blink";
      blinkImg.style.animationDelay = `${{(list.indexOf(item) % 5) * 0.17}}s`;
      box.appendChild(baseImg);
      box.appendChild(blinkImg);
      if (item.rarity === "epic" || item.rarity === "legendary") {{
        const sp = document.createElement("span");
        sp.className = "gem-sparkle";
        sp.textContent = "✦";
        sp.style.color = item.rarity === "legendary" ? "#ffd447" : "#a8f0ff";
        sp.style.animationDelay = `${{(list.indexOf(item) % 4) * 0.22}}s`;
        box.appendChild(sp);
      }}
    }} else if (state.tab === "foods") {{
      box.className = "preview-box food-box";
      const img = document.createElement("img");
      img.src = iconSrc(item.id);
      box.appendChild(img);
    }} else if (state.tab === "places") {{
      box.className = "preview-box place-box";
      const img = document.createElement("img");
      img.src = bgSrc(item.sprite);
      box.appendChild(img);
    }} else {{
      box.className = "preview-box wearable";
      const isBack = BACK.has(item.id);
      if (isBack) {{
        const w = document.createElement("img"); w.src = wornSrc(item.id); box.appendChild(w);
        const p = document.createElement("img"); p.src = "expansion_panda.png"; box.appendChild(p);
      }} else {{
        const p = document.createElement("img"); p.src = "expansion_panda.png"; box.appendChild(p);
        const w = document.createElement("img"); w.src = wornSrc(item.id); box.appendChild(w);
      }}
    }}
    card.appendChild(box);

    const nm = document.createElement("div");
    nm.className = "name";
    nm.textContent = item.name;
    card.appendChild(nm);

    const rb = document.createElement("span");
    rb.className = "rarity " + item.rarity;
    rb.textContent = item.rarity;
    card.appendChild(rb);

    card.onclick = () => {{
      if (state.tab === "hats") state.hat = (state.hat?.id === item.id) ? null : item;
      else if (state.tab === "pants") state.pants = (state.pants?.id === item.id) ? null : item;
      else if (state.tab === "gears") state.gear = (state.gear?.id === item.id) ? null : item;
      else if (state.tab === "places") state.place = item;
      updateStage();
      renderGrid();
    }};
    grid.appendChild(card);
  }}
}}

function pick(arr) {{ return arr[Math.floor(Math.random() * arr.length)]; }}
function randomize() {{
  state.hat = pick(DATA.hats);
  state.pants = pick(DATA.pants);
  state.gear = pick(DATA.gears);
  state.place = pick(DATA.places);
  updateStage();
  renderGrid();
}}
function clearOutfit() {{
  state.hat = null; state.pants = null; state.gear = null;
  updateStage();
  renderGrid();
}}

renderTabs();
updateStage();
renderGrid();
</script>
</body>
</html>
"""
    (ROOT / "tools" / "expansion_preview.html").write_text(html, encoding="utf-8")


def main():
    assert len(FOODS_50) == 50, f"Expected 50 foods, got {len(FOODS_50)}"
    assert len(HATS_50) == 50, f"Expected 50 hats, got {len(HATS_50)}"
    assert len(PANTS_50) == 50, f"Expected 50 pants, got {len(PANTS_50)}"
    assert len(GEARS_50) == 50, f"Expected 50 gears, got {len(GEARS_50)}"
    assert len(PLACES_10) == 10, f"Expected 10 places, got {len(PLACES_10)}"

    data = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    items = data["items"]
    existing_ids = {x["id"] for x in items}

    # 1. Generate 50 foods
    for food in FOODS_50:
        icon = draw_food_50(food)
        sprite = f"item_{food['id']}"
        write_sprite_imageset(sprite, icon)
        entry = dict(food, sprite=sprite)
        if entry["id"] not in existing_ids:
            items.append(entry)
            existing_ids.add(entry["id"])

    # 2. Generate 50 hats, 50 pants, 50 gears
    for group, fn in ((HATS_50, draw_hat_50), (PANTS_50, draw_pants_50), (GEARS_50, draw_gear_50)):
        for it in group:
            worn = fn(it)
            icon = crop_to_icon_16(worn)
            sprite = f"item_{it['id']}"
            write_sprite_imageset(f"worn_{it['id']}", worn)
            write_sprite_imageset(sprite, icon)
            entry = dict(it, sprite=sprite)
            if entry["id"] not in existing_ids:
                items.append(entry)
                existing_ids.add(entry["id"])

    # 3. Generate 10 places
    for place in PLACES_10:
        bg = draw_place_10(place)
        write_bg_imageset(place["sprite"], bg)
        if place["id"] not in existing_ids:
            items.append(dict(place))
            existing_ids.add(place["id"])

    # 4. Save Catalog.json
    CATALOG_PATH.write_text(json.dumps(data, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")

    # 5. Render 20 blinking gemstones for preview
    gems_dir = ROOT / "tools" / "gems"
    gems_dir.mkdir(parents=True, exist_ok=True)
    gems_meta = []
    for gem in GEMS_20:
        gid, name, rarity, _, _, _ = gem
        render_gem_canvas(gem, blink_frame=False).save(gems_dir / f"{gid}.png")
        render_gem_canvas(gem, blink_frame=True).save(gems_dir / f"{gid}_blink.png")
        gems_meta.append({"id": gid, "name": name, "rarity": rarity})

    # 6. Save base panda + interactive browser preview
    render_panda_base().save(ROOT / "tools" / "expansion_panda.png")
    build_html(FOODS_50, HATS_50, PANTS_50, GEARS_50, PLACES_10, gems_meta)

    print(
        f"SUCCESS! Added 50 foods, 50 hats, 50 pants, 50 gears, 10 places, and 20 blinking gemstones. "
        f"Catalog now has {len(items)} total items."
    )


if __name__ == "__main__":
    main()
