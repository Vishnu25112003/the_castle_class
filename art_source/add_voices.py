"""Puts recorded voices into the game.

python3 art_source/add_voices.py FOLDER      checks the recordings and adds the good ones
python3 art_source/add_voices.py             only shows which lines are still missing

Every file must have the name of its line, for example c1_s1_hello.wav. Files like c1_s1_hello_2.wav
are other tries, and are left out. The recordings themselves are never changed. Needs ffmpeg.
"""
import os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOICES = os.path.join(ROOT, "audio", "voices")
KINDS = (".wav", ".flac", ".mp3", ".m4a", ".ogg", ".aif", ".aiff")
LOUD = -18.0  # The same middle loudness for every line, in LUFS.


def ffmpeg(*words):
    return subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", "-y", *words], capture_output=True, text=True)


def seconds(path):
    found = re.search(r"Duration: (\d+):(\d+):([\d.]+)", ffmpeg("-i", path).stderr)
    return int(found[1]) * 3600 + int(found[2]) * 60 + float(found[3]) if found else 0.0


def main():
    with open(os.path.join(ROOT, "Plan", "VOICE_LINES.md"), encoding="utf-8") as file:
        needed = re.findall(r"^\| `(\w+)\.ogg`", file.read(), re.M)
    bad = 0
    if len(sys.argv) > 1:
        os.makedirs(VOICES, exist_ok=True)
        for name in sorted(os.listdir(sys.argv[1])):
            title, kind = os.path.splitext(name.lower())
            source = os.path.join(sys.argv[1], name)
            if kind not in KINDS:
                continue
            if title not in needed:
                if re.sub(r"_\d$", "", title) in needed:
                    print(f"other try, left out: {name}")
                else:
                    print(f"NOT A LINE OF THE GAME: {name}")
                    bad += 1
                continue
            peak = re.search(r"max_volume: (-?[\d.]+) dB", ffmpeg("-i", source, "-af", "volumedetect", "-f", "null", "-").stderr)
            if not peak or float(peak[1]) < -45.0:
                print(f"SILENT OR BROKEN: {name}")
                bad += 1
                continue
            if float(peak[1]) >= -0.1:
                print(f"maybe too loud, please listen: {name}")
            goal = os.path.join(VOICES, title + ".ogg")
            # Cuts the silence at both ends, and keeps a short breath of it.
            cut = "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.12"
            result = ffmpeg("-i", source, "-map_metadata", "-1", "-ac", "1", "-af",
                            f"{cut},areverse,{cut},areverse,loudnorm=I={LOUD}:TP=-1.5:LRA=11", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "5", goal)
            if result.returncode or seconds(goal) < 0.15:
                print(f"COULD NOT ADD: {name}")
                bad += 1
                if os.path.exists(goal):
                    os.remove(goal)
                continue
            print(f"added: {title} ({seconds(goal):.1f} s)")
    missing = [title for title in needed if not os.path.exists(os.path.join(VOICES, title + ".ogg"))]
    print(f"{len(needed) - len(missing)} of {len(needed)} lines have a voice.")
    if missing:
        print("Missing: " + ", ".join(missing))
    if bad:
        sys.exit(f"{bad} files need a look.")


if __name__ == "__main__":
    main()
