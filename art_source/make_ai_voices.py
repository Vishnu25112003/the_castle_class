"""Speaks the lines of the game with Qwen3-TTS (Apache 2.0), on this computer, with no account.

It needs its own Python with qwen-tts and faster-whisper, and the models in a folder:
    TOOLS/env/bin/python art_source/make_ai_voices.py design [tries] [name ...]
    TOOLS/env/bin/python art_source/make_ai_voices.py samples
    TOOLS/env/bin/python art_source/make_ai_voices.py speak  [tries] [name ...]
    TOOLS/env/bin/python art_source/make_ai_voices.py choose
    python3 art_source/make_ai_voices.py finish

`design` invents the voices from the words in voice_moods.py, `samples` takes the best sample of each mood.
`speak` records several tries of each line, with these samples, into TOOLS/takes. `choose` listens to all of them with a
second program, takes the best try, and puts it into TOOLS/chosen. `finish` adds the radio, the whisper
under Mr. Kael and the size of the giant, in TOOLS/finished. Then art_source/add_voices.py brings that
folder into the game. A recording by a real actor can replace any line later: it has the same name.
"""
import json, os, re, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_voice_parts as parts
from voice_moods import ACTING, VOICES, voice_and_mood

TOOLS = os.environ.get("VOICE_TOOLS", os.path.expanduser("~/.local/share/castle-voice-tools"))
TAKES = os.path.join(TOOLS, "takes")
CHOSEN = os.path.join(TOOLS, "chosen")

# Better words for the voice maker than the directions for a person.
SPECIAL = {
    "C9_SCREAM": ("false_tara", "She screams at the top of her voice, wild and terrifying."),
    "C9_VOICE_BROTHER": ("tara", "She calls out for her brother, worried and warm."),
    "C6_S9_BEST": ("kael_kind", "Proud and warm, with a real smile."),
    "C8_S13_TIME": ("kael_kind", "Warm, with a small smile."),
    "C8_S13_SAVE": ("kael_kind", "Friendly, but he hides something."),
    "C10_S17_ARJUN": ("kael", "He breaks down and cries. His voice shakes with tears."),
    "END_S18_NILA_1": ("nila", "Just awake. Quiet wonder."),
    "END_S18_NILA_2": ("nila", "Louder and very happy."),
}


def lines():
    """key -> (person, words, how to say it)"""
    import csv
    with open(os.path.join(parts.ROOT, "ui", "text.csv"), encoding="utf-8") as file:
        game = {row[0]: row[1] for row in csv.reader(file) if row}
    with open(os.path.join(parts.ROOT, "Plan", "VOICE_LINES.md"), encoding="utf-8") as file:
        found = re.findall(r"^\| `(\w+)\.ogg` \| (.*?) \|", file.read(), re.M)
    result = {}
    for name, words in found:
        key = name.upper()
        if key == "C3_S5_SHHH":
            continue  # Only breath. make_sounds.py is better at that.
        words = game.get(key, words).replace("(radio noise) ", "").replace("\u2019", "'")
        if key in SPECIAL:
            result[key] = (SPECIAL[key][0], words, SPECIAL[key][1])
        elif key in parts.KAEL:
            result[key] = ("kael", words, parts.KAEL[key])
        elif key in parts.SISTER:
            false = "FALSE" in parts.SISTER[key]
            result[key] = ("false_tara" if false else "tara", words, re.sub(r"^(FALSE VOICE|Real)\. ?|We add the radio noise\.|Say only: .*?\u201d ?", "", parts.SISTER[key]))
        elif key in parts.NILA:
            result[key] = ("nila", words, parts.NILA[key])
        elif key in parts.MOTHER:
            result[key] = ("mother", words, parts.MOTHER[key])
        elif key in parts.WARDEN or key.startswith("C7_COUNT_"):
            result[key] = ("warden", words + ("." if words[-1].isalnum() else ""), parts.WARDEN.get(key, "He counts, slow and sleepy."))
        else:
            how = parts.BOY.get(key) or parts.THINK[int(re.match(r"C(\d+)", key).group(1))]
            result[key] = ("boy", words, how)
    return result


def free_memory():
    """In GB."""
    with open("/proc/meminfo") as file:
        return int(re.search(r"MemAvailable:\s+(\d+)", file.read()).group(1)) / 1e6


def load(folder):
    import torch
    from qwen_tts import Qwen3TTSModel
    torch.set_num_threads(6)
    model = Qwen3TTSModel.from_pretrained(os.path.join(TOOLS, "get", folder), device_map="cpu", dtype=torch.bfloat16, attn_implementation="sdpa")
    model.model.speech_tokenizer.model.float()  # The last step is 50 times slower with small numbers.
    return model


def design(tries, only):
    """Makes tries of the samples: TOOLS/samples/boy__calm__0.wav ..."""
    import soundfile, torch
    model = load("design")
    out = os.path.join(TOOLS, "samples")
    os.makedirs(out, exist_ok=True)
    for voice, (_, who, moods) in VOICES.items():
        for mood, (words, how) in moods.items():
            names = [os.path.join(out, f"{voice}__{mood}__{take}.wav") for take in range(tries)]
            names = [name for name in names if not os.path.exists(name)]
            if not names or only and voice not in only and f"{voice}__{mood}" not in only:
                continue
            torch.manual_seed(sum(map(ord, os.path.basename(names[0]))))
            start = time.time()
            sounds, rate = model.generate_voice_design(text=[words] * len(names), language=["English"] * len(names),
                                                       instruct=[who + ACTING + how] * len(names), max_new_tokens=60 + 7 * len(words) // 4)
            for name, sound in zip(names, sounds):
                soundfile.write(name, sound, rate)
            print(f"{voice} {mood}: {len(names)} tries, made in {time.time() - start:.0f} s", flush=True)


def speak(tries, only):
    """Every line with the voice of its person and a sample of the right mood."""
    import soundfile, torch
    model = load(os.environ.get("VOICE_MODEL", "base_big"))  # "base" is the small one, for little memory.
    samples = json.load(open(os.path.join(TOOLS, "samples.json")))
    os.makedirs(TAKES, exist_ok=True)
    main = {}
    prompts = {}
    first = int(os.environ.get("VOICE_FIRST", 0))  # Number of the first try, to add tries to a line.
    for key, (person, words, _) in lines().items():
        if only and key.lower() not in only and person not in only:
            continue
        names = [os.path.join(TAKES, f"{key.lower()}__{take}.wav") for take in range(first, first + tries)]
        names = [name for name in names if not os.path.exists(name)]
        if not names:
            continue
        if free_memory() < 0.8:
            sys.exit("Stopped: other programs need the memory. Start it again later, finished lines are kept.")
        voice, mood = voice_and_mood(key, person)
        mood = os.environ.get("VOICE_MOOD", mood)  # Another mood, for a test.

        def sample(which):
            return model.create_voice_clone_prompt(ref_audio=os.path.join(TOOLS, "samples", samples[f"{voice}__{which}"]), ref_text=VOICES[voice][2][which][0])[0]
        if voice not in main:
            main[voice] = sample(next(iter(VOICES[voice][2]))).ref_spk_embedding
        if (voice, mood) not in prompts:
            prompts[voice, mood] = sample(mood)
            prompts[voice, mood].ref_spk_embedding = main[voice]  # The mood of this sample, but always the main voice.
        torch.manual_seed(sum(map(ord, os.path.basename(names[0]))))
        start = time.time()
        sounds, rate = model.generate_voice_clone(text=[words] * len(names), language=["English"] * len(names),
                                                  voice_clone_prompt=[prompts[voice, mood]] * len(names), max_new_tokens=60 + 7 * len(words) // 4)
        for name, sound in zip(names, sounds):
            soundfile.write(name, sound, rate)
        print(f"{key}: {mood}, {', '.join(f'{len(sound) / rate:.1f}' for sound in sounds)} s, made in {time.time() - start:.0f} s", flush=True)


# Sound filters of ffmpeg.
RADIO = "highpass=f=380,lowpass=f=2900,acompressor=threshold=0.08:ratio=6,volume=3,alimiter=limit=0.7:level=disabled[v];anoisesrc=color=pink:amplitude=0.035,highpass=f=500,lowpass=f=3200[n];[v][n]amix=inputs=2:duration=first:normalize=0"
WHISPER = "asplit[a][b];[b]rubberband=pitch=0.72,highpass=f=140,adelay=45,volume=0.32[w];[a][w]amix=inputs=2:duration=longest:normalize=0"
GIANT = "rubberband=pitch=0.84,bass=g=4:f=110"
FAR = "lowpass=f=1500,aecho=0.7:0.6:140|290:0.4|0.25"
MONSTER = "asplit[a][b];[b]rubberband=pitch=0.6,volume=0.8[w];[a][w]amix=inputs=2:duration=longest:normalize=0,acrusher=bits=9:mix=0.25,alimiter=limit=0.85:level=disabled"
SHHH = "anoisesrc=color=white:amplitude=0.15:duration=4.2:sample_rate=48000,highpass=f=1700,equalizer=f=3300:t=q:w=1.1:g=11,equalizer=f=5600:t=q:w=1.6:g=5,lowpass=f=9500,afade=t=in:d=0.35:curve=qsin,afade=t=out:st=2.3:d=1.9:curve=exp,tremolo=f=5.5:d=0.08"


def finish():
    import shutil, subprocess
    out = os.path.join(TOOLS, "finished")
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)

    def ffmpeg(*words):
        subprocess.run(["ffmpeg", "-v", "error", "-y", *words], check=True)
    every = lines()
    for key, (person, _, _) in every.items():
        source, goal = os.path.join(CHOSEN, key.lower() + ".wav"), os.path.join(out, key.lower() + ".wav")
        if not os.path.exists(source):
            continue
        if key.startswith("C5_S8_") and person == "tara" or key in ("C9_END_TARA", "C9_VOICE_RADIO"):
            change = RADIO
        elif key == "C9_SCREAM":
            change = MONSTER
        elif key == "END_S21_CALL_1":
            change = FAR
        elif person == "kael" and key not in ("C8_S13_SON", "C8_S13_BEST", "C8_S13_COME", "C10_S17_ARJUN"):
            change = WHISPER
        elif person == "warden":
            change = GIANT
        else:
            change = "anull"
        ffmpeg("-i", source, "-filter_complex", "[0:a]aresample=48000," + change, "-ar", "48000", goal)
    ffmpeg("-f", "lavfi", "-i", SHHH, os.path.join(out, "c3_s5_shhh.wav"))
    print(len(os.listdir(out)), "lines finished in", out)


if __name__ == "__main__":
    words = [each.lower() for each in sys.argv[2:]]
    tries = int(words.pop(0)) if words else 4
    if sys.argv[1:2] == ["design"]:
        design(tries, set(words))
    elif sys.argv[1:2] == ["samples"]:
        from choose_voices import choose_samples
        choose_samples(TOOLS)
    elif sys.argv[1:2] == ["speak"]:
        speak(tries, set(words))
    elif sys.argv[1:2] == ["choose"]:
        from choose_voices import choose
        choose(TOOLS, lines())
    elif sys.argv[1:2] == ["finish"]:
        finish()
    else:
        sys.exit(__doc__)
