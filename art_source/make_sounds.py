"""Makes every sound and all music of the game. Own work: no outside files.

    blender -b --factory-startup -P art_source/make_sounds.py

It only needs numpy, which Blender has, and ffmpeg. The recorded voices of the
actors are not made here.
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

OUT = Path(__file__).resolve().parents[1] / "audio"
R = 32000
rng = np.random.default_rng(11)
TAU = 2 * np.pi

# Arjun's music box song: eight notes. Only at home, in Scene 20, is it complete
# and calm. Everywhere else the last note is missing.
SONG = [76, 72, 74, 69, 71, 72, 74, 72]


def hz(note):
    return 440.0 * 2 ** ((note - 69) / 12)


def t_of(seconds):
    return np.arange(int(seconds * R)) / R


def hiss(seconds):
    return rng.standard_normal(int(seconds * R))


def band(x, low, high, soft=0.35):
    """Keeps the part between two pitches. The result can repeat without a click."""
    f = np.fft.rfftfreq(len(x), 1 / R) + 1e-6
    keep = 1 / (1 + np.exp(-(np.log(f / low)) / soft * 3)) / (1 + np.exp((np.log(f / high)) / soft * 3))
    y = np.fft.irfft(np.fft.rfft(x) * keep, len(x))
    return y / (np.abs(y).max() + 1e-9)


def tone(pitch, seconds=None):
    """A clean tone. pitch can change with time."""
    pitch = np.full(int(seconds * R), pitch, float) if np.isscalar(pitch) else pitch
    return np.sin(TAU * np.cumsum(pitch) / R)


def voice(pitch, forms, rough=0.0, breath=0.0):
    """A throat: many overtones, louder near the pitches of a mouth."""
    phase = TAU * np.cumsum(pitch * (1 + rough * band(hiss(len(pitch) / R), 20, 90))) / R
    out = np.zeros(len(pitch))
    for k in range(1, 34):
        f = pitch * k
        gain = sum(a * np.exp(-((f - c) / w) ** 2) for c, w, a in forms) + 0.02
        out += np.sin(k * phase) * gain * (f < R * 0.45) / k ** 0.35
    out /= np.abs(out).max() + 1e-9
    if breath:
        air = sum(a * band(hiss(len(pitch) / R), max(60, c - w), c + w) for c, w, a in forms)
        out = out * (1 - breath) + breath * air / np.abs(air).max()
    return out


def put(base, sound, at, loud=1.0, wrap=False):
    start = int(at * R)
    if wrap:
        np.add.at(base, (start + np.arange(len(sound))) % len(base), sound * loud)
    else:
        end = min(len(base), start + len(sound))
        if end > start:
            base[start:end] += sound[: end - start] * loud


def room(x, seconds=0.9, wet=0.3, tail=True):
    n = int(seconds * R)
    echo = hiss(seconds) * np.exp(-np.arange(n) / R * 6.5 / seconds)
    echo[: int(0.012 * R)] = 0
    size = len(x) + (n if tail else 0)
    y = np.fft.irfft(np.fft.rfft(x, 2 * size) * np.fft.rfft(echo, 2 * size), 2 * size)[:size]
    z = np.zeros(size)
    z[: len(x)] = x
    return z + wet * y / (np.abs(y).max() + 1e-9) * np.abs(x).max()


def ends(x, start=0.004, stop=0.03):
    a, b = int(start * R), int(stop * R)
    x = x.copy()
    x[:a] *= np.linspace(0, 1, a)
    x[-b:] *= np.linspace(1, 0, b)
    return x


def save(name, x, peak=0.8, loop=False):
    x = x - x.mean()
    x = np.tanh(1.15 * x / (np.abs(x).max() + 1e-9)) / np.tanh(1.15) * peak
    if not loop:
        x = ends(x)
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "one.wav"
        with wave.open(str(path), "wb") as file:
            file.setnchannels(1)
            file.setsampwidth(2)
            file.setframerate(R)
            file.writeframes((x * 32767).astype("<i2").tobytes())
        (OUT / name).parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(path), "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
                        "-c:a", "libvorbis", "-q:a", "4", str(OUT / f"{name}.ogg")], check=True)


# --- Single sounds -------------------------------------------------------------------------------

def knock(pitch, seconds, fall, dull=1.0):
    t = t_of(seconds)
    body = sum(a * tone(pitch * m * (1 + 0.25 * np.exp(-40 * t))) * np.exp(-fall * m ** 0.6 * t) for m, a in ((1, 1), (1.62, 0.5), (2.41, 0.3), (3.3, 0.18)))
    return body + dull * band(hiss(seconds), 80, 1800) * np.exp(-fall * 3.2 * t) * 0.6


def thud(seconds=0.9):
    t = t_of(seconds)
    return tone(46 + 46 * np.exp(-26 * t)) * np.exp(-6.5 * t) + 0.3 * band(hiss(seconds), 40, 420) * np.exp(-16 * t)


def metal(pitch, seconds, fall, parts=((1, 1), (2.76, 0.6), (5.4, 0.35), (8.93, 0.2))):
    t = t_of(seconds)
    return sum(a * np.sin(TAU * pitch * m * t + m) * np.exp(-fall * m ** 0.5 * t) for m, a in parts)


def box_note(note, seconds=1.5, off=0.0):
    f = hz(note + 12 + off)
    t = t_of(seconds)
    return (np.sin(TAU * f * t) * np.exp(-3.2 * t) + 0.35 * np.sin(TAU * f * 3.01 * t) * np.exp(-7 * t) + 0.16 * np.sin(TAU * f * 6.3 * t) * np.exp(-15 * t)
            + 0.12 * band(hiss(seconds), 3000, 8000) * np.exp(-160 * t))


def piano(note, seconds=2.6, soft=1.0):
    f = hz(note)
    t = t_of(seconds)
    out = np.zeros(len(t))
    for k in range(1, 11):
        fk = f * k * np.sqrt(1 + 0.00035 * k * k)
        for tune in (0.9994, 1.0007):
            out += np.sin(TAU * fk * tune * t + k) * np.exp(-(0.9 + 0.55 * k) * t) / k ** (1.1 + 0.5 * soft)
    return out * (1 - np.exp(-t * 380)) + 0.05 * band(hiss(seconds), 100, 900) * np.exp(-60 * t)


def strings(note, seconds):
    t = t_of(seconds)
    out = np.zeros(len(t))
    for tune in (-0.07, 0.0, 0.06):
        f = hz(note + tune) * (1 + 0.004 * np.sin(TAU * 5.2 * t + tune * 40))
        phase = TAU * np.cumsum(f) / R
        out += sum(np.sin(k * phase) / k ** 1.25 for k in range(1, 12))
    return out * np.minimum(1, t / 0.18) * np.minimum(1, (seconds - t) / 0.25)


def effects():
    t = t_of(1.6)
    x = np.zeros(int(1.0 * R))
    put(x, thud(0.5), 0.0)
    put(x, thud(0.5), 0.27, 0.7)
    # Small speakers cannot play the deep part, so each beat also has a soft knock.
    put(x, knock(430, 0.12, 42, 0.8), 0.0, 0.42)
    put(x, knock(380, 0.12, 42, 0.8), 0.27, 0.3)
    save("heartbeat", x, 0.9)
    # The one TV noise. It is the same in the first second and in Scene 21.
    save("noise", band(hiss(2.0), 500, 9000) + 0.35 * band(hiss(2.0), 2500, 4200), 0.5, True)
    save("radio", band(hiss(3.0), 300, 3200) * (0.75 + 0.25 * np.sin(TAU * 2 * t_of(3.0) / 3)) + 0.08 * tone(np.full(3 * R, 1000.0)) * np.sin(TAU * t_of(3.0) / 3) ** 2, 0.45, True)
    s = t_of(2.0)
    nails = np.zeros(len(s))
    for at in (0.05, 0.42, 0.78, 1.22, 1.55):
        d = t_of(0.3)
        pitch = 2300 + 500 * np.sin(TAU * 2 * d + at) + 60 * np.sin(TAU * 43 * d)
        put(nails, (0.45 * tone(pitch) + band(hiss(0.3), 1800, 5200)) * np.sin(np.pi * d / 0.3) ** 0.7 * (0.6 + 0.4 * np.sign(np.sin(TAU * 61 * d))), at)
    save("scratch", nails, 0.55, True)
    save("chalk", sum_at(2.4, [(0.25 * i + 0.03 * (i % 3), band(hiss(0.17), 1500, 6500) * np.sin(np.pi * t_of(0.17) / 0.17) * (0.7 + 0.3 * (i % 2))) for i in range(9)]), 0.45)
    c = t_of(1.1)
    stick = np.sign(np.sin(TAU * np.cumsum(38 + 30 * np.sin(np.pi * c / 1.1) + 14 * band(hiss(1.1), 2, 9)) / R))
    save("creak", room(band(np.diff(stick, prepend=0) * 3 + 0.02 * hiss(1.1), 260, 2400, 0.6) * np.sin(np.pi * c / 1.1) ** 0.5, 0.5, 0.25), 0.6)
    save("tick", knock(1750, 0.09, 70, 0.5) + 0.5 * knock(3100, 0.09, 110, 0), 0.75)
    save("bell", room(metal(523, 2.4, 1.6, ((0.5, 0.5), (1, 1), (1.19, 0.6), (1.5, 0.45), (2, 0.6), (2.74, 0.3), (4.1, 0.15))), 1.4, 0.25), 0.6)
    save("board", room(knock(150, 0.45, 15) + 0.4 * np.pad(knock(240, 0.2, 26), (int(0.05 * R), int(0.2 * R)))[: int(0.45 * R)], 0.5, 0.2), 0.7)
    heavy = thud(0.8)
    put(heavy, knock(95, 0.35, 16, 1.2), 0.0, 0.8)
    put(heavy, band(hiss(0.2), 700, 3000) * np.exp(-22 * t_of(0.2)), 0.05, 0.22)  # Old leather.
    put(heavy, knock(520, 0.14, 38, 0.8), 0.0, 0.4)  # The heel, for small speakers.
    save("step", room(heavy, 0.8, 0.22), 0.9)
    b = t_of(3.0)
    save("breath", band(hiss(3.0), 380, 1500) * np.maximum(0, np.sin(TAU * b / 1.5)) ** 1.4 * np.where(b % 3 < 1.5, 1.0, 0.65), 0.5, True)
    p = t_of(0.55)
    save("page", band(hiss(0.55), 900, 7000) * (np.exp(-((p - 0.12) / 0.06) ** 2) + 0.7 * np.exp(-((p - 0.33) / 0.09) ** 2)) * (0.7 + 0.3 * np.sin(TAU * 31 * p)), 0.4)
    h = t_of(1.9)
    save("hush", room(band(hiss(1.9), 1900, 6200) * np.minimum(1, h / 0.12) * np.minimum(1, (1.9 - h) / 1.1), 1.0, 0.25), 0.42)
    save("click", knock(620, 0.12, 48, 1.2) + np.pad(knock(980, 0.06, 70, 0.6), (int(0.03 * R), int(0.03 * R)))[: int(0.12 * R)], 0.8)
    save("laugh", children(), 0.5)
    save("chain", room(sum_at(1.1, [(0.085 * i + 0.02 * (i % 3), metal(1150 + 260 * ((i * 5) % 4), 0.25, 17) * (0.5 + 0.5 * ((i * 3) % 4) / 3)) for i in range(11)]), 0.6, 0.2), 0.5)
    save("clap", room(band(hiss(0.12), 700, 3800) * np.exp(-42 * t_of(0.12)), 0.35, 0.35), 0.75)
    z = t_of(0.6)
    save("buzz", (np.sign(np.sin(TAU * 100 * z)) * 0.4 + band(hiss(0.6), 1500, 8000) * (rng.random(len(z)) > 0.4)) * np.exp(-5 * z) * (0.6 + 0.4 * np.sign(np.sin(TAU * 23 * z))), 0.5)
    save("bubbles", sum_at(2.0, [(1.9 * ((i * 0.381) % 1), drop(260 + 420 * ((i * 0.617) % 1), 0.16)) for i in range(17)], True), 0.5, True)
    save("glass", room(band(hiss(1.1), 2500, 11000) * np.exp(-16 * t_of(1.1)) + 0.6 * sum_at(1.1, [(0.03 + 0.045 * i, metal(1900 + 640 * ((i * 7) % 9), 0.4, 15) * 0.9 ** i) for i in range(17)]), 0.6, 0.15), 0.62)
    save("thump", thud(), 0.92)
    save("wind", wind(9.0), 0.5, True)
    b = t_of(0.7)
    save("bird", tone(3000 + 800 * np.sin(TAU * 6.5 * b) + 500 * b) * np.maximum(0, np.sin(TAU * 6.5 * b + 0.6)) ** 1.5 * np.minimum(1, (0.7 - b) / 0.2), 0.3)
    save("solved", room(sum_at(2.4, [(0.0, piano(SONG[0], 2.2)), (0.24, piano(SONG[1], 2.1)), (0.5, piano(SONG[2], 1.9))]), 1.2, 0.25), 0.5)
    save("whispers", crowd(4.0), 0.45, True)
    save("thunder", room(band(hiss(3.6), 28, 210) * np.exp(-0.9 * t_of(3.6)) * (0.5 + 0.5 * np.abs(band(hiss(3.6), 1, 7))) + 0.4 * band(hiss(3.6), 200, 2500) * np.exp(-7 * t_of(3.6)), 1.6, 0.4), 0.85)
    # Aran's own steps, for each floor.
    for i in range(3):
        soft = band(hiss(0.16), 500, 2600) * np.exp(-34 * t_of(0.16))
        save(f"foot_stone_{i}", 0.7 * knock(170 + 22 * i, 0.16, 46, 0.7) + 0.5 * soft, 0.5)
        save(f"foot_wood_{i}", knock(115 + 17 * i, 0.22, 26, 0.6), 0.55)
        sand = t_of(0.2)
        save(f"foot_sand_{i}", band(hiss(0.2), 900 + 120 * i, 5200) * np.sin(np.pi * sand / 0.2) ** 1.4 * (0.6 + 0.4 * rng.random(len(sand))), 0.3)


def sum_at(seconds, parts, wrap=False):
    out = np.zeros(int(seconds * R))
    for at, sound in parts:
        put(out, sound, at, 1.0, wrap)
    return out


def drop(pitch, seconds):
    t = t_of(seconds)
    return tone(pitch * (1 + 1.4 * t / seconds)) * np.sin(np.pi * t / seconds) * np.exp(-6 * t)


def wind(seconds):
    t = t_of(seconds)
    slow = 0.6 + 0.4 * np.sin(TAU * t / seconds) * np.sin(TAU * 2 * t / seconds + 1)
    return band(hiss(seconds), 70, 480) * slow + 0.25 * band(hiss(seconds), 520, 760, 0.12) * np.maximum(0, np.sin(TAU * 2 * t / seconds)) ** 2


CHILD = ((900, 260, 1.0), (1500, 300, 0.7), (3300, 500, 0.4))
OPEN = ((750, 200, 1.0), (1200, 240, 0.8), (2700, 420, 0.5))
DARK = ((420, 150, 1.0), (900, 200, 0.5), (2300, 350, 0.2))


def giggle(pitch, count=6, slow=1.0):
    parts = []
    for i in range(count):
        d = t_of(0.12 * slow)
        parts.append((i * 0.165 * slow, voice(pitch * (1.12 - 0.035 * i) * (1 + 0.12 * np.sin(np.pi * d / d[-1])), CHILD, 0.01, 0.25) * np.sin(np.pi * d / d[-1]) ** 0.8 * (1 - 0.1 * i)))
    return sum_at(count * 0.165 * slow + 0.1, parts)


def children():
    out = np.zeros(int(1.5 * R))
    for i, pitch in enumerate((430, 510, 370)):
        put(out, giggle(pitch), 0.09 * i, 1 - 0.2 * i)
    return room(out, 0.9, 0.3)


def crowd(seconds, count=30):
    """Many people whisper together. No word is clear."""
    out = np.zeros(int(seconds * R))
    for _ in range(count):
        d = rng.uniform(0.12, 0.34)
        c = rng.uniform(900, 3800)
        put(out, band(hiss(d), c * 0.7, c * 1.4) * np.sin(np.pi * t_of(d) / d), rng.uniform(0, seconds), rng.uniform(0.3, 1), True)
    return out


# --- The horror characters: one warning and one scream each --------------------------------------------

def monsters():
    t = t_of(1.5)
    fall = np.minimum(1, t / 0.03) * np.exp(-1.7 * t)
    tear = sum(a * tone(f * (1 + 0.5 * np.exp(-5 * t) + 0.05 * band(hiss(1.5), 5, 40))) for f, a in ((610, 1), (897, 0.8), (1433, 0.7), (2111, 0.4)))
    save("scream", room((np.tanh(3 * tear) + 0.8 * band(hiss(1.5), 900, 5200)) * fall, 0.8, 0.25), 0.72)
    # Zombies: wet, slow breathing.
    b = t_of(4.0)
    wet = voice(np.full(len(b), 64.0) + 7 * np.sin(TAU * b / 2), DARK, 0.35, 0.55) * np.maximum(0, np.sin(TAU * b / 2)) ** 1.2
    save("zombie_warning", wet + 0.3 * sum_at(4.0, [(0.15 * i + 0.7, band(hiss(0.09), 200, 900)) for i in range(16)]), 0.6, True)
    save("zombie_scream", room(np.tanh(2.4 * (voice(np.linspace(150, 82, len(t)), OPEN, 0.4, 0.35) + 0.6 * voice(np.linspace(190, 100, len(t)), DARK, 0.4, 0.3))) * np.minimum(1, t / 0.05) * np.exp(-1.5 * t), 0.8, 0.25), 0.74)
    # The Spider: fast dry clicking, then a sharp hiss.
    save("spider_warning", sum_at(2.0, [(0.052 * i + 0.012 * (i % 3), knock(1500 + 420 * (i % 4), 0.03, 170, 0.8) * (0.35 + 0.65 * abs(np.sin(i * 0.31)))) for i in range(38)]), 0.5, True)
    save("spider_scream", room(band(hiss(1.5), 2200, 8500) * np.minimum(1, t / 0.02) * np.exp(-1.6 * t) * (0.75 + 0.25 * np.sign(np.sin(TAU * 37 * t))) + 0.35 * np.tanh(3 * tone(1300 - 500 * t)) * fall, 0.6, 0.2), 0.62)
    save("hands_warning", crowd(4.0, 60), 0.5, True)
    save("hands_scream", room(band(crowd(1.5, 70), 500, 5000) * np.exp(-1.2 * t) + 0.8 * voice(np.linspace(260, 175, len(t)), OPEN, 0.25, 0.6) * fall, 0.9, 0.35), 0.72)
    # The Ghost Girl: crying under water, then a long high scream.
    c = t_of(4.0)
    sob = voice(430 + 45 * np.sin(TAU * c / 2) + 14 * np.sin(TAU * 6 * c), CHILD, 0.02, 0.25) * np.maximum(0, np.sin(TAU * 1.0 * c)) ** 1.5
    save("ghost_warning", band(sob, 150, 850) * (0.75 + 0.25 * np.sin(TAU * 7 * c)) + 0.12 * sum_at(4.0, [(0.33 * i, drop(300 + 60 * (i % 4), 0.12)) for i in range(12)]), 0.5, True)
    g = t_of(2.1)
    save("ghost_scream", room(voice(900 + 330 * np.minimum(1, g / 0.25) - 130 * g + 26 * np.sin(TAU * 8 * g), ((1300, 500, 1), (2600, 600, 0.6)), 0.04, 0.3) * np.minimum(1, g / 0.06) * np.exp(-0.9 * g), 1.4, 0.35), 0.62)
    # The Stone Giant: more felt than heard, with a little high sound for phone speakers.
    d = t_of(4.0)
    save("giant_warning", band(hiss(4.0), 26, 85) * (0.6 + 0.4 * np.sin(TAU * d / 2)) + 0.22 * sum_at(4.0, [(3.9 * ((i * 0.618) % 1), knock(420 + 90 * (i % 5), 0.1, 50)) for i in range(26)]), 0.75, True)
    crash = band(hiss(1.9), 30, 160) * np.exp(-1.7 * t_of(1.9)) + 0.5 * sum_at(1.9, [(0.05 * i, knock(130 + 55 * (i % 6), 0.3, 18, 1.3) * 0.92 ** i) for i in range(24)])
    save("giant_scream", room(crash + 0.5 * np.pad(voice(np.linspace(58, 36, len(t)), DARK, 0.3, 0.3), (0, len(crash) - len(t))), 1.2, 0.35), 0.85)
    save("bone_warning", sum_at(2.4, [(at, knock(880 + 60 * i, 0.09, 55, 0.5)) for i, at in enumerate((0.0, 0.36, 0.72, 1.3, 1.66, 2.02))]), 0.55, True)
    save("bone_scream", room(sum_at(1.5, [(0.034 * i, knock(620 + 210 * ((i * 5) % 7), 0.12, 44, 0.6) * (1 - i / 48)) for i in range(40)]) + 0.35 * tear * fall, 0.7, 0.25), 0.7)
    # The Broken Doll: a child's laugh that becomes slow and deep.
    joke, at = np.zeros(int(2.5 * R)), 0.0
    for i in range(8):
        d = t_of(0.1 * 1.22 ** i)
        put(joke, voice(520 * 0.8 ** i * (1 + 0.1 * np.sin(np.pi * d / d[-1])), CHILD if i < 3 else OPEN if i < 6 else DARK, 0.03 * i, 0.2) * np.sin(np.pi * d / d[-1]) ** 0.7, at)
        at += 0.125 * 1.2 ** i
    save("doll_scream", room(np.tanh(2 * joke), 0.8, 0.25), 0.72)
    w = t_of(1.8)
    save("watcher_breath", room(band(hiss(1.8), 130, 900) * np.sin(np.pi * w / 1.8) ** 1.5 + 0.4 * voice(np.full(len(w), 48.0), DARK, 0.3, 0.4) * np.sin(np.pi * w / 1.8) ** 2, 1.4, 0.3), 0.75)


# --- Music ---------------------------------------------------------------------------------------------

def music():
    # Near the doll: slow and out of tune, and the last note does not come.
    off = [0, -0.3, 0.22, -0.5, 0.1, -0.35, 0.5]
    save("toy", sum_at(6.4, [(0.78 * i + 0.05 * (i % 2), box_note(SONG[i] - 1, 1.6, off[i])) for i in range(7)], True), 0.45, True)
    box = room(sum_at(4.6, [(0.46 * i, box_note(SONG[i])) for i in range(7)]), 0.8, 0.15)
    save("song_box", box, 0.5)
    save("song_back", box[::-1], 0.5)
    save("song_memory", room(sum_at(6.0, [(0.0, piano(SONG[0], 3)), (0.75, piano(SONG[1], 3)), (1.5, piano(SONG[2], 3)), (2.4, piano(SONG[3], 3.4)), (2.4, piano(SONG[3] - 24, 3.4) * 0.5)]), 1.8, 0.35), 0.45)
    # At home: calm, and complete for the first time.
    beat, bars = 0.86, [(45, 52, 60), (41, 53, 57), (43, 50, 59), (48, 52, 55)]
    calm = np.zeros(int(beat * 32 * R))
    for turn in range(2):
        for i, note in enumerate(SONG):
            at = (turn * 16 + i * 2) * beat
            put(calm, piano(note, 3.2, 1.3), at, 0.9, True)
            chord = bars[i // 2]
            put(calm, piano(chord[0], 3.4, 1.6), at, 0.5 if i % 2 == 0 else 0.0, True)
            put(calm, piano(chord[1], 2.4, 1.6), at + 0.5 * beat, 0.3, True)
            put(calm, piano(chord[2], 2.4, 1.6), at + beat, 0.3, True)
            put(calm, piano(chord[1] + 12, 2.2, 1.6), at + 1.5 * beat, 0.2, True)
    save("song_home", calm, 0.42, True)
    # The final fight: drums and strings.
    beat = 0.42
    fight = np.zeros(int(beat * 64 * R))
    for turn in range(2):
        for i in range(8):
            at = (turn * 32 + i * 4) * beat
            last = i == 7
            put(fight, strings(SONG[i] - 12, beat * 4), at, 0.0 if last else 0.32, True)
            put(fight, strings(SONG[i], beat * 4), at, 0.0 if last or turn == 0 else 0.22, True)
            root = bars[i // 2][0]
            for k in range(8):
                put(fight, strings(root + (0, 0, 12, 0, 0, 12, 0, 7)[k], beat * 0.48), at + k * beat / 2, 0.2, True)
            for k, loud in ((0, 1.0), (1.5, 0.6), (2, 0.9), (3.5, 0.5)):
                put(fight, thud(0.7), at + k * beat, 0.9 * loud, True)
            for k in range(4):
                put(fight, band(hiss(0.1), 1200, 6000) * np.exp(-40 * t_of(0.1)), at + (k + 0.5) * beat, 0.22, True)
    save("song_fight", fight, 0.6, True)


# --- The surroundings of every chapter: long and quiet, and they repeat without a click ----------------------

def beds():
    n = 24.0

    def base(low=60, high=300, loud=0.35):
        t = t_of(n)
        return band(hiss(n), low, high) * loud * (0.75 + 0.25 * np.sin(TAU * t / n * 3))

    def far(sound, dark=900):
        return band(room(sound, 1.8, 0.8), 60, dark)

    def bed(number, x, parts):
        for at, sound, loud in parts:
            put(x, sound, at, loud, True)
        save(f"place_{number}", x, 0.5, True)

    water = lambda p: room(drop(p, 0.09), 1.4, 0.5)
    creak = far(band(np.diff(np.sign(np.sin(TAU * np.cumsum(45 + 20 * np.sin(np.pi * t_of(1.2))) / R)), prepend=0), 260, 1800))
    bell = far(metal(262, 3.5, 1.0), 1200)
    shoe = far(thud(0.6), 300)
    bed(1, wind(n) * 0.5, [(2.0, water(900), 0.3), (6.7, water(760), 0.25), (9.1, water(930), 0.3), (15.2, water(820), 0.28), (19.8, water(700), 0.2), (12.5, creak, 0.25), (21.0, far(knock(80, 0.5, 9)), 0.3)])
    bed(2, base(), [(3.0, bell, 0.35), (9.5, creak, 0.35), (17.0, creak[::-1], 0.25)] + [(12.0 + i * 0.95, shoe, 0.4 - 0.05 * i) for i in range(6)])
    turn = band(hiss(0.5), 900, 5000) * np.sin(np.pi * t_of(0.5) / 0.5) ** 2
    shh = band(hiss(1.6), 1900, 5200) * np.sin(np.pi * t_of(1.6) / 1.6) ** 0.7
    bed(3, base(50, 200, 0.25), [(1.4 + 2.7 * i + 0.6 * (i % 3), room(turn, 1.5, 0.4), 0.13 + 0.05 * (i % 2)) for i in range(8)] + [(11.0, room(shh, 2.0, 0.7), 0.13)])
    pens = np.zeros(int(n * R))
    for i in range(420):
        d = 0.06 + 0.09 * ((i * 0.37) % 1)
        put(pens, band(hiss(d), 1700, 5200) * np.sin(np.pi * t_of(d) / d), n * ((i * 0.6180339) % 1), 0.05 + 0.08 * ((i * 0.77) % 1), True)
    bed(4, base(45, 160, 0.3) + pens, [])
    bed(5, wind(n) * 0.65, [(5.0, far(sum_at(1.0, [(0.12 * i, metal(900 + 200 * (i % 3), 0.2, 18)) for i in range(7)]), 2600), 0.16), (15.5, far(children(), 1500), 0.13)])
    t = t_of(n)
    hum = 0.13 * (tone(100, n) + 0.5 * tone(200, n) + 0.25 * tone(300, n))
    bed(6, hum + base(80, 260, 0.12), [(n * ((i * 0.618) % 1), drop(220 + 300 * ((i * 0.37) % 1), 0.17), 0.1) for i in range(48)]
        + [(4.0, band(hiss(2.2), 300, 1300) * np.sin(np.pi * t_of(2.2) / 2.2) ** 2, 0.1), (16.0, band(hiss(2.2), 300, 1300) * np.sin(np.pi * t_of(2.2) / 2.2) ** 2, 0.1)])
    sleep = np.zeros(int(n * R))
    for child in range(6):
        long = n / (6 + child % 3)
        sleep += band(hiss(n), 260 + 50 * child, 1000 + 120 * child) * np.maximum(0, np.sin(TAU * t / long + child)) ** 2 * 0.09
    bed(7, sleep + base(40, 140, 0.22), [(13.0, creak, 0.13)])
    storm = band(hiss(3.5), 28, 170) * np.exp(-1.0 * t_of(3.5)) * np.minimum(1, t_of(3.5) / 0.2)
    bed(8, wind(n) * 0.7, [(6.0, storm, 0.45), (18.0, storm[::-1] * 0.5 + storm * 0.6, 0.35), (13.0, bell, 0.2)])
    rain = band(hiss(n), 1100, 6500) * 0.13 + base(70, 260, 0.12)
    bed(9, rain, [(4.0 + 1.1 * i, far(box_note(SONG[i] - 1, 1.6), 2600), 0.07) for i in range(7)] + [(n * ((i * 0.618) % 1), drop(900 + 500 * ((i * 0.31) % 1), 0.05), 0.05) for i in range(70)])
    deep = 0.4 * tone(41, n) + 0.22 * tone(82.5, n) * (0.7 + 0.3 * np.sin(TAU * t / 4)) + 0.08 * tone(165, n) * (0.5 + 0.5 * np.sin(TAU * t / 6))
    bed(10, deep + base(90, 420, 0.1), [(n * ((i * 0.618) % 1), metal(1300 + 300 * (i % 5), 0.6, 9), 0.012) for i in range(24)])
    tweet = lambda p: tone(p + 600 * np.sin(TAU * 6 * t_of(0.5))) * np.maximum(0, np.sin(TAU * 6 * t_of(0.5))) * np.minimum(1, (0.5 - t_of(0.5)) / 0.2)
    bed(11, band(hiss(n), 250, 1400) * 0.07 * (0.7 + 0.3 * np.sin(TAU * t / 8)), [(1.0 + 2.9 * i + 0.8 * (i % 2), tweet(2700 + 420 * (i % 4)), 0.05 + 0.03 * (i % 3)) for i in range(8)])


if __name__ == "__main__":
    effects()
    monsters()
    music()
    beds()
