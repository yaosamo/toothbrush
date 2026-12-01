#!/usr/bin/env python3
"""Record every line the pet says, in its voice.

Uses Kokoro-82M (Apache 2.0, https://huggingface.co/hexgrad/Kokoro-82M) through kokoro-onnx
(MIT, https://github.com/thewh1teagle/kokoro-onnx), voice `af_heart`, pitched up 4 semitones with ffmpeg.

Setup (once):
    uv venv --python 3.12 .tts && VIRTUAL_ENV=.tts uv pip install kokoro-onnx soundfile
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin

Export the lines (from `Lines.all` in Voice.swift), then record them:
    TEST_RUNNER_DUMP_LINES=/tmp/lines.json xcodebuild test -scheme BrushWatch -only-testing:BrushWatchTests/VoiceTests ...
    .tts/bin/python tools/generate_voice.py /tmp/lines.json --models <dir with the two model files>
Writes BrushWatch/Voice/line_<key>.m4a, skipping lines already recorded (use --all to redo).
"""
import argparse, json, os, re, subprocess, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "BrushWatch", "Voice")
VOICE, SPEED, SEMITONES = "af_heart", 1.05, 4


def spoken(text: str) -> str:
    """What the TTS should read: no asterisks, shouted words in normal case so they aren't spelled out."""
    t = text.replace("*", "").strip()
    t = re.sub(r"\b([A-Z]{2,})\b", lambda m: m.group(1).capitalize(), t)
    t = t.replace("…", "...")
    if t and t[-1] not in ".!?":
        t += "!" if text.startswith("*") else "."
    return t


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("lines")
    ap.add_argument("--models", required=True)
    ap.add_argument("--all", action="store_true")
    a = ap.parse_args()
    import soundfile as sf
    from kokoro_onnx import Kokoro
    k = Kokoro(os.path.join(a.models, "kokoro-v1.0.onnx"), os.path.join(a.models, "voices-v1.0.bin"))
    os.makedirs(OUT, exist_ok=True)
    lines = json.load(open(a.lines))
    made = 0
    for line in lines:
        dst = os.path.join(OUT, f"line_{line['key']}.m4a")
        if os.path.exists(dst) and not a.all:
            continue
        samples, sr = k.create(spoken(line["text"]), voice=VOICE, speed=SPEED, lang="en-us")
        with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
            sf.write(tmp.name, samples, sr)
            f = 2 ** (SEMITONES / 12)
            subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", tmp.name,
                            "-af", f"asetrate={sr}*{f:.4f},aresample=44100,atempo={1/f:.4f},silenceremove=start_periods=1:start_threshold=-50dB",
                            "-ac", "1", "-c:a", "aac", "-b:a", "48k", dst], check=True)
        made += 1
        print(f"{line['key']}  {spoken(line['text'])}")
    print(f"recorded {made}, total {len(lines)}")


if __name__ == "__main__":
    main()
