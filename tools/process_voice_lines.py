#!/usr/bin/env python3
"""Turn our recorded voice lines into the pet's voice.

Reads the recordings (default ~/Desktop/Toothbrush/sounds-lines/), cleans each one (trim silence,
reduce noise, even loudness), raises the pitch by PITCH semitones so it sounds like the pet, and writes
BrushWatch/Voice/<group>_NN.m4a plus BrushWatch/Voice/voice.json: {group: [{"file", "text"}]}.
The app picks a random clip from a group and shows its text as the subtitle.

    python3 tools/process_voice_lines.py [recordings dir] [--pitch 5]
"""
import argparse, json, os, subprocess, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "BrushWatch", "Voice")

# recording (by number) -> (group, subtitle: what's actually said)
LINES = {
    1: ("foodThanks", "Ммм, вкусно, спасибо!"),
    2: ("foodThanks", "О, спасибо!"),
    3: ("foodThanks", "Вкуснотааа!"),
    4: ("foodThanks", "Лепота!"),
    5: ("foodThanks", "Ммм, красота!"),
    6: ("foodThanks", "О да, спасибо!"),
    7: ("brushPrompt", "Давай почистим зубки!"),
    8: ("brushPrompt", "Давай почистим зубы!"),
    9: ("brushPrompt", "Ну что, ты готов почистить зубы?"),
    10: ("poopUneasy", "Фууу! Можешь это убрать?"),
    11: ("poopUneasy", "Ты можешь это убрать?"),
    12: ("poopUneasy", "Фу-у-у, что это?"),
    13: ("poopUneasy", "Ох, что это? Убери это, пожалуйста."),
    14: ("poopUneasy", "Фу, убери, пожалуйста."),
    15: ("poopUneasy", "Ой, что это так пахнет?"),
    16: ("poopAngry", "Ну! Убери это всё!"),
    17: ("poopAngry", "Нужно убрать это всё. Я весь в какашках!"),
    18: ("poopAngry", "Нужно всё убрать. Кругом какашки!"),
    19: ("poopOne", "Ой-ой… хи-хи!"),
    20: ("poopMany", "Кажется, я пукнул… две кучи! Ой, девять куч!"),
    21: ("relief", "Ааааах…"),
    22: ("relief", "Ну вот, так лучше."),
    23: ("refusePoop", "Буэээ!"),
    24: ("refusePoop", "Нет, никогда! Ни за что, ни за что! Нет!"),
    25: ("refusePoop", "Фу, это же какашка!"),
    26: ("refusePoop", "Противно!"),
    27: ("refusePoop", "Нет, нет, нет!"),
    28: ("cleanFirst", "Убери сначала всё!"),
    29: ("hungry", "Положи мне в рот!"),
    30: ("hungry", "Давай в рот! Ааа… Я голодный!"),
    31: ("hungry", "Положи мне в рот еду. Ам-ням-ням, я голодный!"),
    32: ("hungry", "Накорми меня! Ааа…"),
    33: ("cleanFirst", "Сначала убери всё вокруг!"),
    34: ("full", "Ооо, я так наелся!"),
    35: ("full", "Ммм, я такой толстенький, наелся. Хорошо!"),
    36: ("dressNice", "О, какой я модный!"),
    37: ("dressNice", "О, е-е!"),
    38: ("dressAsk", "А ну-ка, надень на меня это!"),
    39: ("dressAsk", "А ну-ка, надень на меня!"),
    40: ("dressAsk", "Давай, надевай!"),
    41: ("dressAsk", "Давай, одень меня!"),
    42: ("teleport", "О, классное место! Смотри, как тут всё интересно!"),
    43: ("teleport", "О, где я?"),
    44: ("teleport", "Что это? Что произошло?"),
    45: ("teleport", "Я телепортировался!"),
    46: ("locked", "Почисти зубки, чтобы разблокировать!"),
    47: ("locked", "Почисти зубы, и тогда это откроется!"),
    48: ("locked", "Просто чисти зубы, и ты увидишь больше вещей!"),
    49: ("notUntilClean", "Нет, пока ты не уберёшь какашки! Нет!"),
    50: ("notUntilClean", "Пока ты не почистишь всю мою комнату!"),
    51: ("purr", "*мурррр*"),
    52: ("purr", "*мурррр*"),
    53: ("purr", "*мурррр*"),
    54: ("purr", "*мурррр*"),
    55: ("giggle", "Хи-хи-хи!"),
    56: ("giggle", "Хе-хе-хе!"),
    57: ("giggle", "Хи-хи!"),
    58: ("giggle", "Хи-хи-хи!"),
    59: ("tickle", "Хи-хи! Щекотно!"),
    60: ("brushGrab", "Бери свою зубную щётку, Sonic Brush!"),
    61: ("brushGrab", "Бери свою зубную щётку, и начнём!"),
    62: ("brushStart", "Давай почистим эти зубы! О, е!"),
    63: ("brushStart", "Давай почистим все зубы!"),
    64: ("brushDone", "Чистенькие зубки! Посмотри, какие беленькие!"),
    65: ("brushDone", "Зубки блестят!"),
}


def process(src, dst, pitch):
    k = 2 ** (pitch / 12)
    shift = f",asetrate=48000*{k:.4f},aresample=48000,atempo={1/k:.4f}" if pitch else ""
    # Light denoise only (heavier denoise made it sound muffled); a presence/clarity lift; loud.
    af = ("aformat=channel_layouts=mono,aresample=48000,highpass=f=90,afftdn=nf=-45,"
          "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.05,areverse,"
          "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.08,areverse"
          f"{shift},equalizer=f=250:t=q:w=1:g=-3,equalizer=f=3500:t=q:w=1.2:g=5,"
          "highshelf=f=7000:g=3,dynaudnorm=f=150:g=7:p=0.9:m=20,"
          "acompressor=threshold=-22dB:ratio=4:attack=3:release=60:makeup=4,"
          "volume=6dB,alimiter=limit=0.89:attack=2:release=40:level=false,aresample=44100")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", src, "-af", af,
                    "-c:a", "aac", "-b:a", "128k", dst], check=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src", nargs="?", default=os.path.expanduser("~/Desktop/Toothbrush/sounds-lines"))
    ap.add_argument("--pitch", type=float, default=5)
    a = ap.parse_args()
    os.makedirs(OUT, exist_ok=True)
    for old in glob.glob(os.path.join(OUT, "*.m4a")):
        os.remove(old)
    manifest, counts = {}, {}
    for f in sorted(glob.glob(os.path.join(a.src, "*.m4a"))):
        n = int(os.path.basename(f).split("-")[0])
        if n not in LINES:
            print("skipping (not in the table):", os.path.basename(f)); continue
        group, text = LINES[n]
        counts[group] = counts.get(group, 0) + 1
        name = f"{group}_{counts[group]:02d}.m4a"
        process(f, os.path.join(OUT, name), a.pitch)
        manifest.setdefault(group, []).append({"file": name, "text": text})
    json.dump(manifest, open(os.path.join(OUT, "voice.json"), "w"), ensure_ascii=False, indent=1)
    print({g: len(v) for g, v in manifest.items()})


if __name__ == "__main__":
    main()
