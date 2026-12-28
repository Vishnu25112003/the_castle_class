"""Makes the three shared surfaces: stone, wood and paint. Own work, no outside pictures.

    blender -b --factory-startup -P art_source/make_surfaces.py

Every picture repeats without a seam. Grey only: the game gives the colour.
"""
from pathlib import Path

import bpy
import numpy as np

OUT = Path(__file__).resolve().parents[1] / "props" / "surfaces"
N = 512
rng = np.random.default_rng(7)


def cloud(low, high, stretch=(1.0, 1.0)):
    """Soft noise that repeats. low and high: how many waves fit in the picture."""
    fy, fx = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N, indexing="ij")
    size = np.hypot(fx * stretch[0], fy * stretch[1])
    keep = np.where((size >= low) & (size <= high), 1.0 / np.maximum(size, 1.0), 0.0)
    wave = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * keep).real
    return wave / wave.std()


def cracks(count, width):
    """Lines between cells, with a crooked edge."""
    y, x = np.meshgrid(np.arange(N), np.arange(N), indexing="ij")
    x = x + 7 * cloud(3, 24)
    y = y + 7 * cloud(3, 24)
    first, second = np.full((N, N), 1e9), np.full((N, N), 1e9)
    for px, py in rng.random((count, 2)) * N:
        dx, dy = (x - px + N / 2) % N - N / 2, (y - py + N / 2) % N - N / 2
        away = np.hypot(dx, dy)
        second = np.where(away < first, first, np.minimum(second, away))
        first = np.minimum(first, away)
    return np.clip(1 - (second - first) / width, 0, 1)


def save(name, picture, color=False):
    data = np.ones((N, N, 4), dtype=np.float32)
    data[..., :3] = picture if color else np.clip(picture, 0, 1)[..., None]
    image = bpy.data.images.new(name, N, N, alpha=False)
    image.colorspace_settings.name = "Non-Color"
    image.pixels.foreach_set(data[::-1].ravel())
    image.filepath_raw, image.file_format = str(OUT / (name + ".png")), "PNG"
    image.save()


def surface(name, shade, height, strength):
    save(name, shade)
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    normal = np.stack([-dx, dy, np.ones_like(dx)], -1)
    normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
    save(name + "_normal", normal * 0.5 + 0.5, True)


OUT.mkdir(parents=True, exist_ok=True)
crack = cracks(11, 3.5) * np.clip(cloud(1, 5) * 0.9 + 0.35, 0, 1)
dirt = cloud(1, 7)
grain = cloud(30, 160)
pits = np.clip(cloud(14, 50) - 1.5, 0, 1)
surface("stone", 0.83 + 0.075 * dirt + 0.03 * grain - 0.4 * crack - 0.16 * pits,
        0.25 * cloud(4, 40) + 0.12 * grain - 1.6 * crack - 0.9 * pits, 1.1)

rings = cloud(2, 70, (7.0, 1.0))
line = np.abs(np.sin(rings * 2.2 + 0.4 * cloud(1, 3)))
fine = cloud(20, 200, (12.0, 1.0))
seam = np.zeros((N, N))
for row in (0, 128, 256, 384):
    seam[row:row + 3] = 1.0
surface("wood", 0.8 + 0.13 * (line - 0.6) + 0.045 * fine + 0.05 * cloud(1, 4) - 0.45 * seam,
        0.5 * line + 0.22 * fine - 2.0 * seam, 0.7)
scratch = np.clip(cloud(20, 120, (1.0, 9.0)) - 2.1, 0, 1) + np.clip(cloud(20, 120, (9.0, 1.0)) - 2.3, 0, 1)
surface("paint", 0.88 + 0.045 * cloud(1, 9) + 0.02 * grain - 0.22 * np.clip(scratch, 0, 1),
        0.12 * cloud(6, 60) - 0.6 * np.clip(scratch, 0, 1), 0.7)
