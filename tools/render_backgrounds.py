#!/usr/bin/env python3
"""Render the pixel backgrounds from the KungFuPanda canvas prototype into portrait PNGs for the app.

Usage: tools/render_backgrounds.py [path/to/index.html]

Draws each scene with the prototype's own drawBackground() in headless Chrome (no panda, no UI),
then extends the 192x144 scene to 192x340: the wall/floor line lands at 53% of the height
(HomeView.floorLine), the floor is extended down by tiling its repeating rows and the top by
the per-scene rule in `topFill`. Renders day and night. Writes BrushWatch/Assets.xcassets/bg_<name>[_night].imageset.
"""
import base64, json, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/Documents/Games/Prototypes/KungFuPanda/index.html")
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
NAMES = {"school": "classroom"}  # prototype scene -> asset name

JS = r"""    // Portrait composite: original scene placed so its wall/floor line sits at FLOOR_AT of the height,
    // extended up by tiling the repeating top rows and down by tiling the repeating floor rows.
    const OUT_H = 340, FLOOR_AT = 0.53;
    const boundary = { bathroom: 102, forest: 100, beach: 102, school: 104, temple: 100 };
    // How to extend upward: repeat the first N rows, or fill with the most common color of row 0.
    const topFill = { bathroom: 10, forest: 'solid', beach: 1, school: 1, temple: 1 };
    // Floors whose repeat can't be detected reliably (night lighting): the checker is 2 tiles of 7 rows.
    const floorPeriod = { bathroom: 14 };
    // At night the bathroom lamp's glow reaches the top rows, so extend with plain wall instead.
    const topFillNight = { bathroom: 'solid' };
    function commonColor(img) {
      const counts = {};
      for (let x = 0; x < W; x++) { const k = [0,1,2].map(c => img.data[x * 4 + c]).join(','); counts[k] = (counts[k] || 0) + 1; }
      const best = Object.entries(counts).sort((a, b) => b[1] - a[1])[0][0];
      return `rgb(${best})`;
    }
    function rowDiff(img, a, b) {
      let d = 0;
      for (let x = 0; x < W; x++) for (let c = 0; c < 3; c++) d += Math.abs(img.data[(a * W + x) * 4 + c] - img.data[(b * W + x) * 4 + c]);
      return d;
    }
    // Smallest period p (rows) that repeats (near-)exactly over a 16-row window at the edge,
    // or the best-matching one when nothing repeats exactly (e.g. random sand dots).
    function period(img, fromTop) {
      const N = 16, scores = [];
      for (let p = 1; p <= 36; p++) {
        let score = 0;
        for (let i = 0; i < N; i++) {
          const a = fromTop ? i : H - 1 - i, b = fromTop ? i + p : H - 1 - i - p;
          score += rowDiff(img, a, b);
        }
        scores.push([p, score]);
      }
      const exact = scores.find(s => s[1] < W * 3 * 4);
      if (exact) return exact[0];
      const candidates = scores.filter(s => s[0] >= 4);
      const min = Math.min(...candidates.map(s => s[1]));
      return candidates.find(s => s[1] === min)[0];
    }
    const out = {};
    const tall = document.createElement('canvas'); tall.width = W; tall.height = OUT_H;
    const tctx = tall.getContext('2d');
    for (const night of [false, true])
    for (const bg of Object.keys(boundary)) {
      state.bg = bg; state.isNight = night; state.timeIndex = night ? 1 : 0; state.tick = 0;
      ctx.clearRect(0, 0, W, H);
      drawBackground(PALETTES[TIME_ORDER[state.timeIndex]]);
      const img = ctx.getImageData(0, 0, W, H);
      const top = Math.round(OUT_H * FLOOR_AT - boundary[bg]);
      tctx.clearRect(0, 0, W, OUT_H);
      tctx.drawImage(canvas, 0, top);
      const pb = floorPeriod[bg] || period(img, false), pt = (night && topFillNight[bg]) || topFill[bg];
      if (pt === 'solid') { tctx.fillStyle = commonColor(img); tctx.fillRect(0, 0, W, top); }
      else for (let y = top - pt; y > -pt; y -= pt) tctx.drawImage(canvas, 0, 0, W, pt, 0, y, W, pt);
      for (let y = top + H; y < OUT_H; y += pb) tctx.drawImage(canvas, 0, H - pb, W, pb, 0, y, W, pb);
      const key = bg + (night ? '_night' : '');
      out[key] = tall.toDataURL('image/png');
      out[key + '_periods'] = [pt, pb, top];
    }
    const pre = document.createElement('pre'); pre.id = 'bgout'; pre.textContent = JSON.stringify(out);
    document.body.appendChild(pre);"""

html = open(SRC).read()
tail = "    setBg('bathroom');\n    render();"
assert tail in html, "prototype changed: can't find the startup lines to replace"
html = html.replace(tail, JS)

with tempfile.TemporaryDirectory() as tmp:
    page = os.path.join(tmp, "render.html")
    open(page, "w").write(html)
    dom = subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--virtual-time-budget=3000",
                          "--dump-dom", "file://" + page], capture_output=True, text=True).stdout
data = json.loads(re.search(r'<pre id="bgout">(.*?)</pre>', dom, re.S).group(1)
                  .replace("&quot;", '"').replace("&amp;", "&"))
for key, url in data.items():
    if key.endswith("_periods"):
        continue
    base, night = (key[:-6], "_night") if key.endswith("_night") else (key, "")
    name = "bg_" + NAMES.get(base, base) + night
    d = os.path.join(ROOT, "BrushWatch", "Assets.xcassets", name + ".imageset")
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, name + ".png"), "wb").write(base64.b64decode(url.split(",")[1]))
    json.dump({"images": [{"idiom": "universal", "filename": name + ".png", "scale": "1x"}],
               "info": {"author": "xcode", "version": 1}}, open(os.path.join(d, "Contents.json"), "w"))
    print("wrote", name)
