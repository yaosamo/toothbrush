#!/usr/bin/env python3
"""Record every line the pet says out loud, in its voice.

Uses Chatterbox (Resemble AI, MIT, https://github.com/resemble-ai/chatterbox) on the Mac only: it clones
the pet's voice from `tools/voice_ref_heart.wav` (a Kokoro `af_heart` clip) with high emotion
(exaggeration 1.2, cfg 0.3), then raises the pitch 3 semitones with ffmpeg. The phone only plays the files.

Setup (once):
    uv venv --python 3.11 .tts && VIRTUAL_ENV=.tts uv pip install chatterbox-tts

Export the lines (from `Lines.all` in Voice.swift), then record them:
    TEST_RUNNER_DUMP_LINES=/tmp/lines.json xcodebuild test -scheme BrushWatch -only-testing:BrushWatchTests/VoiceTests ...
    .tts/bin/python tools/generate_voice.py /tmp/lines.json
Writes BrushWatch/Voice/line_<key>.m4a, skipping lines already recorded (use --all to redo).
"""
import argparse, json, os, re, subprocess, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "BrushWatch", "Voice")
REF = os.path.join(ROOT, "tools", "voice_ref_heart.wav")
EXAGGERATION, CFG, SEMITONES = 1.2, 0.3, 3


def spoken(text: str) -> str:
    """What the TTS reads: shouted words in normal case (so they aren't spelled out), stretched sounds kept."""
    t = text.strip()
    t = re.sub(r"\b([A-Z]{2,})\b", lambda m: m.group(1).capitalize(), t)
    t = t.replace("…", "...")
    if t and t[-1] not in ".!?":
        t += "."
    return t


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("lines")
    ap.add_argument("--all", action="store_true")
    a = ap.parse_args()
    import perth, torch, torchaudio as ta
    if perth.PerthImplicitWatermarker is None:  # its native watermarker isn't available on every Mac
        perth.PerthImplicitWatermarker = perth.DummyWatermarker
    from chatterbox.tts import ChatterboxTTS
    model = ChatterboxTTS.from_pretrained(device="mps" if torch.backends.mps.is_available() else "cpu")
    os.makedirs(OUT, exist_ok=True)
    lines = json.load(open(a.lines))
    made = 0
    for line in lines:
        dst = os.path.join(OUT, f"line_{line['key']}.m4a")
        if os.path.exists(dst) and not a.all:
            continue
        wav = model.generate(spoken(line["text"]), audio_prompt_path=REF, exaggeration=EXAGGERATION, cfg_weight=CFG)
        with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
            ta.save(tmp.name, wav, model.sr)
            f = 2 ** (SEMITONES / 12)
            subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", tmp.name, "-af",
                            f"asetrate={model.sr}*{f:.4f},aresample=44100,atempo={1/f:.4f},"
                            "silenceremove=start_periods=1:start_threshold=-50dB,areverse,"
                            "silenceremove=start_periods=1:start_threshold=-50dB,areverse",
                            "-ac", "1", "-c:a", "aac", "-b:a", "48k", dst], check=True)
        made += 1
        print(f"{line['key']}  {spoken(line['text'])}", flush=True)
    print(f"recorded {made}, total {len(lines)}")


if __name__ == "__main__":
    main()
