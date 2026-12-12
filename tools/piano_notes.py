"""Synthesizes the Piano trick's notes, C4..B5 (writes BrushWatch/Sounds/piano_<note>.wav). Skips ones already there."""
import array, math, os, sys, wave
SR = 22050
NAMES = ["C", "Cs", "D", "Ds", "E", "F", "Fs", "G", "Gs", "A", "As", "B"]
out = sys.argv[1] if len(sys.argv) > 1 else "BrushWatch/Sounds"
for midi in range(60, 84):  # C4 .. B5
    name = NAMES[midi % 12] + str(midi // 12 - 1)
    path = f"{out}/piano_{name}.wav"
    if os.path.exists(path):
        continue
    f = 440 * 2 ** ((midi - 69) / 12)
    n, fade = int(SR * 1.1), int(SR * 0.08)
    y = []
    for i in range(n):
        t = i / SR
        # A soft piano-ish tone: a few harmonics, the higher ones dying faster, a quick hammer attack.
        v = sum(a * math.sin(2 * math.pi * f * k * t * (1 + 0.0004 * k * k)) * math.exp(-t * (2.2 + k * 1.3))
                for k, a in [(1, 1.0), (2, 0.45), (3, 0.22), (4, 0.12), (5, 0.06)])
        y.append(v * min(1, t / 0.004) * min(1, (n - 1 - i) / (fade - 1)))
    peak = max(map(abs, y))
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(array.array("h", (int(v / peak * 0.7 * 32767) for v in y)).tobytes())
    print(name, end=" ")
