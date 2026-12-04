"""Synthesizes the Piano trick's notes, C4..G5 (writes BrushWatch/Sounds/piano_<note>.wav)."""
import numpy as np, wave, sys
SR = 22050
NAMES = ["C", "Cs", "D", "Ds", "E", "F", "Fs", "G", "Gs", "A", "As", "B"]
out = sys.argv[1] if len(sys.argv) > 1 else "BrushWatch/Sounds"
for midi in range(60, 80):  # C4 .. G5
    name = NAMES[midi % 12] + str(midi // 12 - 1)
    f = 440 * 2 ** ((midi - 69) / 12)
    t = np.arange(int(SR * 1.1)) / SR
    # A soft piano-ish tone: a few harmonics, the higher ones dying faster, a quick hammer attack.
    y = sum(a * np.sin(2 * np.pi * f * k * t * (1 + 0.0004 * k * k)) * np.exp(-t * (2.2 + k * 1.3))
            for k, a in [(1, 1.0), (2, 0.45), (3, 0.22), (4, 0.12), (5, 0.06)])
    y *= np.minimum(1, t / 0.004)
    y[-int(SR * 0.08):] *= np.linspace(1, 0, int(SR * 0.08))
    y = y / np.max(np.abs(y)) * 0.7
    w = wave.open(f"{out}/piano_{name}.wav", "wb")
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((y * 32767).astype("<i2").tobytes()); w.close()
    print(name, end=" ")
