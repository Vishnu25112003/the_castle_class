"""Used by make_ai_voices.py: listens to every try and takes the best one.

Good means: the right words (heard by faster-whisper), the same voice as the main sample of this person
(compared by the voice model itself), a pitch that fits the person, and a normal speed.
"""
import difflib, glob, json, os, re, shutil

from voice_moods import VOICES, voice_and_mood

NUMBERS = {str(i): word for i, word in enumerate("zero one two three four five six seven eight nine ten eleven twelve".split())}
SAME_SOUND = {"arran": "aran", "aaron": "aran", "erin": "aran", "arun": "aran", "arjuna": "arjun", "kyle": "kael", "kale": "kael", "neela": "nila", "neila": "nila"}


def plain(words):
    words = re.sub(r"[^a-z0-9' ]", " ", words.lower().replace("\u2019", "'")).replace("'", "")
    return " ".join(SAME_SOUND.get(NUMBERS.get(word, word), NUMBERS.get(word, word)) for word in words.split())


def right(wanted, heard):
    return difflib.SequenceMatcher(None, plain(wanted), plain(heard)).ratio()


def print_voice(model, sound):
    """Numbers that tell who is speaking."""
    import torch
    from qwen_tts.core.models.modeling_qwen3_tts import mel_spectrogram
    mels = mel_spectrogram(torch.from_numpy(sound).unsqueeze(0), n_fft=1024, num_mels=128, sampling_rate=24000, hop_size=256, win_size=1024, fmin=0, fmax=12000)
    return model.speaker_encoder(mels.transpose(1, 2).float())[0].numpy().ravel()


def listen(tools, folder):
    """file name -> what was heard. Remembers old answers, so only new files take time."""
    import librosa, numpy, soundfile
    memory = os.path.join(tools, folder + "_heard.json")
    heard = json.load(open(memory)) if os.path.exists(memory) else {}
    files = {f"{os.path.basename(path)} {os.path.getmtime(path)}": path for path in sorted(glob.glob(os.path.join(tools, folder, "*.wav")))}
    new = [name for name in files if name not in heard]
    if new:
        import torch
        from faster_whisper import WhisperModel
        from qwen_tts import Qwen3TTSModel
        torch.set_num_threads(6)
        ear = WhisperModel(os.path.join(tools, "get", "whisper"), device="cpu", compute_type="int8", cpu_threads=6)
        voice = Qwen3TTSModel.from_pretrained(os.path.join(tools, "get", "base"), device_map="cpu", dtype=torch.bfloat16)
        voice.model.speaker_encoder.float()  # Only this small part is used.
        for name in new:
            sound, rate = soundfile.read(files[name], dtype="float32")
            small = librosa.resample(sound, orig_sr=rate, target_sr=16000)
            found, _ = ear.transcribe(small, language="en", beam_size=3, condition_on_previous_text=False)
            with torch.no_grad():
                print_of = print_voice(voice.model, sound if len(sound) > rate else numpy.pad(sound, (0, rate)))
            tone, spoken, _ = librosa.pyin(small, fmin=40, fmax=600, sr=16000, hop_length=512)
            tone = tone[spoken]
            loud = numpy.abs(sound)
            speaking = numpy.nonzero(loud > max(0.02, loud.max() * 0.05))[0]
            heard[name] = {"words": " ".join(part.text.strip() for part in found), "print": [round(float(x), 5) for x in print_of / numpy.linalg.norm(print_of)],
                           "pitch": float(numpy.median(tone)) if len(tone) > 4 else 0.0,
                           "seconds": float(speaking[-1] - speaking[0]) / rate if len(speaking) else 0.0, "peak": float(loud.max())}
            if len(heard) % 10 == 0:
                json.dump(heard, open(memory, "w"))  # So that it can go on after a break.
        json.dump(heard, open(memory, "w"))
    return {name.rsplit(" ", 1)[0]: dict(heard[name], path=files[name]) for name in files}


def pitch_fault(pitch, low, high):
    """0 = fits this person, 1 = half an octave away."""
    import math
    if pitch <= 0:
        return 0.0
    return 2 * max(0.0, math.log2(low / pitch), math.log2(pitch / high))


def choose_samples(tools):
    import numpy
    tries = listen(tools, "samples")
    middle = numpy.mean([one["print"] for one in tries.values()], axis=0)

    def same(a, b):
        a, b = numpy.array(a["print"]) - middle, numpy.array(b["print"]) - middle
        return float(a @ b / numpy.linalg.norm(a) / numpy.linalg.norm(b))
    chosen = {}
    for voice, ((low, high), _, moods) in VOICES.items():
        main = None
        for mood, (words, _) in moods.items():
            wide = 1.0 if main is None else 1.25  # Fear and shouting are higher.
            best = None
            for name, one in tries.items():
                if not name.startswith(f"{voice}__{mood}__"):
                    continue
                others = [other for other_name, other in tries.items() if other_name.startswith(voice + "__") and other is not one]
                like = same(one, main) if main else sum(same(one, other) for other in others) / len(others)
                points = 2 * right(words, one["words"]) + like - 1.5 * pitch_fault(one["pitch"], low, high * wide)
                if best is None or points > best[0]:
                    best = (points, name, one, like)
            if best is None:
                print(f"{voice} {mood}: no sample yet")
                continue
            main = main or best[2]
            chosen[f"{voice}__{mood}"] = best[1]
            print(f"{voice} {mood}: {best[1]}, right {right(words, best[2]['words']):.2f}, same voice {best[3]:.2f}, {best[2]['pitch']:.0f} Hz, {best[2]['seconds']:.1f} s")
    json.dump(chosen, open(os.path.join(tools, "samples.json"), "w"), indent=1)


def choose(tools, lines):
    import numpy
    samples = json.load(open(os.path.join(tools, "samples.json")))
    known = listen(tools, "samples")
    tries = listen(tools, "takes")
    middle = numpy.mean([one["print"] for one in known.values()], axis=0)
    out = os.path.join(tools, "chosen")
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    weak, missing = [], 0
    for key, (person, words, _) in lines.items():
        voice, mood = voice_and_mood(key, person)
        (low, high), _, moods = VOICES[voice]
        main = numpy.array(known[samples[f"{voice}__{next(iter(moods))}"]]["print"]) - middle
        best = None
        for name, one in tries.items():
            if name.split("__")[0] != key.lower():
                continue
            mine = numpy.array(one["print"]) - middle
            one["right"], one["same"] = right(words, one["words"]), float(mine @ main / numpy.linalg.norm(mine) / numpy.linalg.norm(main))
            one["fault"] = pitch_fault(one["pitch"], low * 0.9, high * 1.3)
            pace = len(words) / max(one["seconds"], 0.1)
            one["score"] = 2 * one["right"] + 0.7 * one["same"] - one["fault"] - (0.6 if pace > 24 or pace < 3.5 and len(words) > 12 else 0.0) - (1.0 if one["peak"] < 0.03 else 0.0)
            if best is None or one["score"] > best["score"]:
                best = one
        if best is None:
            missing += 1
            continue
        shutil.copy(best["path"], os.path.join(out, key.lower() + ".wav"))
        if best["right"] < 0.9 or best["same"] < 0.3 or best["fault"] > 0.3:
            weak.append(f"{key} ({voice} {mood}): right {best['right']:.2f}, same voice {best['same']:.2f}, {best['pitch']:.0f} Hz, {best['seconds']:.1f} s, heard: {best['words']}")
    print(f"{len(lines) - missing} of {len(lines)} lines chosen, {missing} not recorded, {len(weak)} weak")
    print("\n".join(weak))
