"""Builds the doll Aran as separate puppet parts, from the pictures in parts/. Run:
blender --background --factory-startup --python make_aran.py -- <out.glb> <out.blend> <preview.png>
He looks along +x. Each part has its origin at the joint where the game turns it.
Sizes come from parts/01_whole.png: he is 967 pixels high there, and 1.6 m in the game."""
import bpy, bmesh, math, os, random, sys
import numpy as np
from mathutils import Matrix, Vector, noise

GLB, BLEND, SHOT = sys.argv[sys.argv.index("--") + 1:][:3]
PICTURES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "parts")
HIP, KNEE, ANKLE, SHOULDER, ELBOW, HEAD = 0.64, 0.245, 0.10, 0.36, 0.19, 0.715  # The same numbers are in player_model.gd.
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)

# --- Pictures ------------------------------------------------------------------------------------------
N = 256
Y, X = np.mgrid[0:N, 0:N] / N


def soft_noise(cells, seed):
    grid = np.random.RandomState(seed).rand(cells, cells)
    gx, gy = X * cells, Y * cells
    x0, y0 = gx.astype(int), gy.astype(int)
    fx, fy = gx - x0, gy - y0
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    at = lambda a, b: grid[b % cells, a % cells]
    return (at(x0, y0) * (1 - fx) + at(x0 + 1, y0) * fx) * (1 - fy) + (at(x0, y0 + 1) * (1 - fx) + at(x0 + 1, y0 + 1) * fx) * fy


def cloudy(cells, seed):
    return 0.5 * soft_noise(cells, seed) + 0.3 * soft_noise(cells * 2, seed + 1) + 0.2 * soft_noise(cells * 4, seed + 2)


def picture(name, rgb, data=False):
    image = bpy.data.images.new(name, N, N, alpha=False, is_data=data)
    out = np.ones((N, N, 4), np.float32)
    out[..., :3] = np.clip(rgb, 0, 1)
    image.pixels.foreach_set(out.ravel())
    image.pack()
    return image


def bumps(height, strong):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strong
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strong
    long = np.sqrt(dx * dx + dy * dy + 1)
    return np.stack([-dx / long * 0.5 + 0.5, -dy / long * 0.5 + 0.5, 0.5 / long + 0.5], -1)


def look(name, color, height, strong, rough, shade):
    """`shade` 0..1 is multiplied into the color."""
    rgb = np.array(color)[None, None] * shade[..., None]
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.use_backface_culling = False
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    main = next(n for n in nodes if n.type == "BSDF_PRINCIPLED")
    main.inputs["Roughness"].default_value = rough
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = picture(name + "_color", rgb)
    paint = nodes.new("ShaderNodeVertexColor")
    paint.layer_name = "Col"
    mix = nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs[0].default_value = 1.0
    links.new(tex.outputs[0], mix.inputs[6])
    links.new(paint.outputs[0], mix.inputs[7])
    links.new(mix.outputs[2], main.inputs["Base Color"])
    if height is not None:
        bump = nodes.new("ShaderNodeTexImage")
        bump.image = picture(name + "_normal", bumps(height, strong), True)
        turn = nodes.new("ShaderNodeNormalMap")
        links.new(bump.outputs[0], turn.inputs["Color"])
        links.new(turn.outputs[0], main.inputs["Normal"])
    return mat


def patch(file, x, y, size):
    """A piece of real cloth, clay or leather from a part picture, without its light and without seams."""
    image = bpy.data.images.load(os.path.join(PICTURES, file))
    w, h = image.size
    data = np.empty(w * h * 4, np.float32)
    image.pixels.foreach_get(data)
    data = data.reshape(h, w, 4)[::-1, :, :3]
    half = size // 2
    piece = data[y - half:y + half, x - half:x + half]
    at = (np.linspace(0, piece.shape[0] - 1, N)).astype(int)
    piece = piece[at][:, at].astype(np.float64)
    light = piece.mean(-1)
    soft = light.copy()
    for _ in range(3):
        for axis in (0, 1):
            pad = np.pad(soft, [(24, 24) if a == axis else (0, 0) for a in (0, 1)], mode="edge")
            total = np.cumsum(np.insert(pad, 0, 0, axis), axis)
            soft = (np.take(total, range(48, 48 + N), axis) - np.take(total, range(0, N), axis)) / 48
    piece = piece / soft[..., None] * light.mean()
    for axis in (0, 1):  # Mix with a moved copy near the borders.
        moved = np.roll(piece, N // 2, axis)
        t = np.abs(np.arange(N) / N * 2 - 1)
        t = np.clip((t - 0.62) / 0.3, 0, 1)
        t = (t * t * (3 - 2 * t)).reshape((N, 1, 1) if axis == 0 else (1, N, 1))
        piece = piece * (1 - t) + moved * t
    return np.clip(piece, 0, 1)


def real(name, rgb, strong, rough):
    height = rgb.mean(-1)
    mat = look(name, (1, 1, 1), (height - height.min()) / max(1e-6, height.max() - height.min()), strong, rough, np.ones((N, N)))
    old = bpy.data.images[name + "_color"]
    out = np.ones((N, N, 4), np.float32)
    out[..., :3] = rgb
    old.pixels.foreach_set(out.ravel())
    old.pack()
    return mat


# Knitted stitches: every stitch is two thick threads that make a V.
gx, gy = (X * 5) % 1.0, Y * 8
half = np.where(gx < 0.5, gx * 2, (1 - gx) * 2)
lift = (gy - half * 0.75) % 1.0
thread = np.sqrt(np.clip(1 - ((lift - 0.5) / 0.5) ** 2, 0, 1)) * np.clip(np.sin(np.clip(half * 0.92 + 0.04, 0, 1) * math.pi), 0, 1) ** 0.4
fuzz = cloudy(32, 21) - 0.5
twist = 0.12 * np.sin((lift * 2 + half * 3) * math.tau)
knit = np.clip(thread + twist * thread + 0.25 * fuzz, 0, 1)
strands = np.clip(0.5 + 0.32 * np.sin((X * 5 + 0.3 * np.sin(Y * math.tau)) * math.tau) + 0.5 * (cloudy(24, 5) - 0.5) + 0.2 * np.sin((X * 13 + Y * 2) * math.tau), 0, 1)
RED = look("scarf", (0.70, 0.075, 0.085), knit, 5, 0.95, 0.30 + 0.75 * knit * (0.8 + 0.4 * cloudy(6, 1)))
CLOTH = real("shirt", patch("05_shirt.png", 1438, 411, 190), 3, 0.95)
DARK = real("trousers", patch("07_shorts.png", 215, 505, 130) * 0.85, 3, 0.95)
HAIR = look("hair", (0.175, 0.165, 0.170), strands, 4, 0.9, 0.35 + 0.85 * strands)
SKIN = real("skin", patch("02_head.png", 1465, 435, 260) * 1.08, 1.5, 0.8)
SHOE = real("shoe", patch("09_shoe.png", 1043, 484, 130) * 0.62, 3, 0.75)
RUST = real("rust", patch("10_torch.png", 1473, 202, 110), 3, 0.6)


def plain(name, color, rough, light=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    main = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    main.inputs["Base Color"].default_value = (*color, 1)
    main.inputs["Roughness"].default_value = rough
    if light:
        main.inputs["Emission Color"].default_value = (*color, 1)
        main.inputs["Emission Strength"].default_value = light
    return mat


EYE = plain("eye", (0.008, 0.006, 0.006), 0.12)
SPARK = plain("spark", (0.9, 0.93, 1.0), 0.4, 0.6)
GLASS = plain("glass", (1.0, 0.78, 0.36), 0.3, 2.0)
THREAD = plain("thread", (0.10, 0.065, 0.045), 0.9)
PALE = plain("pale", (0.36, 0.27, 0.18), 0.9)
WOOD = plain("button", (0.13, 0.065, 0.035), 0.6)
LACE = plain("lace", (0.10, 0.065, 0.045), 0.9)


# --- Shapes --------------------------------------------------------------------------------------------
class Part:
    def __init__(self, name, place):
        self.name, self.place = name, Vector(place)
        self.verts, self.faces, self.uvs, self.cols, self.mats, self.used = [], [], [], [], [], []

    def _mat(self, mat):
        if mat not in self.used:
            self.used.append(mat)
        return self.used.index(mat)

    def grid(self, rows, mat, uv=(1, 1), close=True, shade=None):
        """Rings of points become one skin. `uv` is how often the picture repeats around and along."""
        start, wide, m = len(self.verts), len(rows[0]), self._mat(mat)
        for ring in rows:
            self.verts += [Vector(p) for p in ring]
        for r in range(len(rows)):
            for c in range(wide):
                self.cols.append(shade(r / max(1, len(rows) - 1), c / wide) if shade else 1.0)
        for r in range(len(rows) - 1):
            for c in range(wide if close else wide - 1):
                n = (c + 1) % wide
                self.faces.append((start + r * wide + c, start + r * wide + n, start + (r + 1) * wide + n, start + (r + 1) * wide + c))
                u0, u1 = c / wide * uv[0], (c + 1) / wide * uv[0]
                v0, v1 = r / (len(rows) - 1) * uv[1], (r + 1) / (len(rows) - 1) * uv[1]
                self.uvs.append(((u0, v0), (u1, v0), (u1, v1), (u0, v1)))
                self.mats.append(m)

    def tube(self, path, radii, mat, sides=8, uv=(1, 1), flat=1.0, up=None, shade=None, rough=0.0, caps=True):
        path = [Vector(p) for p in path]
        rows = []
        old = Vector(up) if up else None
        if caps:
            path = [path[0]] + path + [path[-1]]
            radii = [0.0001] + list(radii) + [0.0001]
        for i, p in enumerate(path):
            a, b = path[max(0, i - 1)], path[min(len(path) - 1, i + 1)]
            if (b - a).length < 1e-6:
                a, b = path[max(0, i - 2)], path[min(len(path) - 1, i + 2)]
            along = (b - a).normalized()
            if old is None:
                old = Vector((0, 1, 0)) if abs(along.y) < 0.9 else Vector((1, 0, 0))
            side = (old - along * old.dot(along)).normalized()
            old = side
            other = along.cross(side)
            ring = []
            for k in range(sides):
                t = k / sides * math.tau
                off = side * math.cos(t) + other * math.sin(t) * flat
                r = radii[i] * (1 + rough * noise.noise(p * 14 + off * 3))
                ring.append(p + off * r)
            rows.append(ring)
        self.grid(rows, mat, uv, shade=shade)

    def ring(self, middle, wide, deep, z_of, thick, mat, count=20, uv=(1, 6), flat=1.0, sides=8):
        """A closed soft ring, for folded edges."""
        line = [(middle[0] + math.cos(k / count * math.tau) * deep, middle[1] + math.sin(k / count * math.tau) * wide, middle[2] + z_of(k / count * math.tau)) for k in range(count + 1)]
        self.tube(line, [thick] * (count + 1), mat, sides, uv, flat=flat, up=(0, 0, 1), caps=False)

    def stitch(self, a, b, out, mat=None, thick=0.003):
        a, b, out = Vector(a), Vector(b), Vector(out)
        self.tube([a - out * 0.003, a.lerp(b, 0.3) + out * 0.004, a.lerp(b, 0.7) + out * 0.004, b - out * 0.003], [thick] * 4, mat or THREAD, 5)

    def ball(self, middle, size, mat, sides=14, rings=9, uv=(2, 1), rough=0.0, shade=None):
        middle, size, rows = Vector(middle), Vector(size), []
        for r in range(rings + 1):
            h = math.pi * r / rings
            ring = []
            for k in range(sides):
                t = k / sides * math.tau
                d = Vector((math.sin(h) * math.cos(t), math.sin(h) * math.sin(t), -math.cos(h)))
                ring.append(middle + Vector((d.x * size.x, d.y * size.y, d.z * size.z)) * (1 + rough * noise.noise(d * 2.3 + middle * 9)))
            rows.append(ring)
        self.grid(rows, mat, uv, shade=shade)

    def make(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.verts, [], self.faces)
        uv = mesh.uv_layers.new(name="UVMap")
        col = mesh.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
        for i, c in enumerate(self.cols):
            col.data[i].color = (c, c, c, 1) if not isinstance(c, tuple) else (*c, 1)
        for poly in mesh.polygons:
            poly.use_smooth = True
            poly.material_index = self.mats[poly.index]
            for k, loop in enumerate(poly.loop_indices):
                uv.data[loop].uv = self.uvs[poly.index][k]
        for mat in self.used:
            mesh.materials.append(mat)
        b = bmesh.new()
        b.from_mesh(mesh)
        bmesh.ops.dissolve_degenerate(b, dist=1e-5, edges=b.edges)
        bmesh.ops.recalc_face_normals(b, faces=b.faces)
        b.to_mesh(mesh)
        b.free()
        thing = bpy.data.objects.new(self.name, mesh)
        thing.location = self.place
        bpy.context.scene.collection.objects.link(thing)
        return thing


def curve(points, steps):
    """A soft line through the points."""
    points = [Vector(p) for p in points]
    ends = [points[0] * 2 - points[1]] + points + [points[-1] * 2 - points[-2]]
    out = []
    for i in range(1, len(ends) - 2):
        a, b, c, d = ends[i - 1:i + 3]
        for s in range(steps):
            t = s / steps
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [points[-1]]


def ease(points, t):
    """A value from [(place, value), ...]."""
    for (a, va), (b, vb) in zip(points, points[1:]):
        if t <= b:
            k = (t - a) / (b - a)
            return va + (vb - va) * k * k * (3 - 2 * k)
    return points[-1][1]


# --- 05 Shirt ------------------------------------------------------------------------------------------
def shirt_size(z):
    """Half depth and half width at a height above the hip."""
    t = (z + 0.02) / 0.42
    return (ease([(0, 0.138), (0.5, 0.110), (0.8, 0.096), (0.93, 0.075), (1, 0.045)], t),
            ease([(0, 0.178), (0.5, 0.142), (0.8, 0.128), (0.93, 0.105), (1, 0.06)], t))


body = Part("Body", (0, 0, HIP))
SIDES = 60
rows = []
for r in range(16):
    t = r / 15
    z = -0.02 + t * 0.42
    deep, wide = shirt_size(z)
    ring = []
    for k in range(SIDES):
        a = k / SIDES * math.tau
        fold = 1 + (0.045 * math.sin(a * 4 + 0.6) + 0.025 * math.sin(a * 9)) * (1 - t) ** 1.4 + 0.035 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, z * 8)))
        low = 0.0
        if r == 0:  # The torn edge.
            low = 0.022 * noise.noise(Vector((math.cos(a) * 5, math.sin(a) * 5, 2))) - (0.014 if k % 13 == 4 else 0.0) - 0.007 * abs(noise.noise(Vector((k * 0.9, 1, 7))))
        ring.append((math.cos(a) * deep * fold, math.sin(a) * wide * fold, z + low))
    rows.append(ring)
body.grid(rows, CLOTH, (5, 3), shade=lambda t, a: min(1.0, 0.80 + 0.5 * t))
edge = []  # The front edge with the buttons lies on top.
for i in range(9):
    z = -0.030 + i * 0.045
    deep, _ = shirt_size(max(z, -0.02))
    edge.append([(deep * 1.005, y, z) for y in (-0.020, -0.018, 0.018, 0.020)])
    edge[-1][1] = (edge[-1][1][0] + 0.009, *edge[-1][1][1:])
    edge[-1][2] = (edge[-1][2][0] + 0.009, *edge[-1][2][1:])
body.grid(edge, CLOTH, (0.5, 3), close=False)
for z in (0.070, 0.165, 0.255):
    x = shirt_size(z)[0] * 1.005 + 0.012
    body.ball((x, 0, z), (0.006, 0.0165, 0.0165), WOOD, 12, 6)
    for y, up in ((-0.004, 0.004), (0.004, -0.004), (0.004, 0.004), (-0.004, -0.004)):
        body.ball((x + 0.0055, y, z + up), (0.0015, 0.0022, 0.0022), EYE, 5, 3)
for i in range(6):  # A torn place that somebody closed with thick thread.
    z = 0.0 + i * 0.026
    deep, wide = shirt_size(z)
    a = -0.95
    out = Vector((math.cos(a), math.sin(a), 0))
    p = Vector((math.cos(a) * deep, math.sin(a) * wide, z)) * 1.0 + out * 0.006
    along = Vector((-math.sin(a), math.cos(a), 0))
    body.stitch(p - along * 0.017 + Vector((0, 0, -0.003)), p + along * 0.017 + Vector((0, 0, 0.003)), out)
    if i < 5:
        body.stitch(p, p + Vector((0, 0, 0.026)), out, thick=0.0018)
# The top of the shorts, under the shirt.
body.tube([(0, 0, -0.055), (0, 0, -0.02), (0, 0, 0.05)], [0.098, 0.118, 0.10], DARK, 20, (4, 1), flat=1.0, up=(0, 1, 0))
body.make()

# --- 05 Sleeves and 06 hands ---------------------------------------------------------------------------
for side, tag in ((-1, "R"), (1, "L")):  # In the game, R is the side near us when he walks to the right.
    where = Vector((0, side * 0.122, HIP + SHOULDER))
    up = Part("ArmUp" + tag, where)
    up.ball((0, 0, -0.004), (0.054, 0.052, 0.050), CLOTH, 16, 9, rough=0.05)
    up.tube([(0, 0, 0.01), (0, 0, -0.04), (0, 0, -0.10), (0, 0, -0.16), (0, 0, -0.205)], [0.045, 0.054, 0.057, 0.060, 0.058], CLOTH, 18, (3, 1.6), rough=0.10)
    up.make()
    low = Part("ArmLow" + tag, where - Vector((0, 0, ELBOW)))
    low.ball((0, 0, 0), (0.0585, 0.0585, 0.055), CLOTH, 16, 9, rough=0.05)
    low.tube([(0, 0, 0.0), (0, 0, -0.05), (0, 0, -0.10), (0, 0, -0.152)], [0.058, 0.064, 0.070, 0.078], CLOTH, 20, (3, 1.3), rough=0.07, caps=False)
    low.ring((0, 0, -0.152), 0.0735, 0.0735, lambda a: 0.003 * math.sin(a * 3), 0.0075, CLOTH, 20, (1, 5))
    low.tube([(0, 0, -0.150), (0, 0, -0.10), (0, 0, -0.06)], [0.071, 0.062, 0.05], CLOTH, 16, (3, 1), caps=False, shade=lambda t, a: 0.45)  # Inside.
    low.ring((0, 0, -0.092), 0.0705, 0.0705, lambda a: 0.002 * math.sin(a * 2), 0.0042, CLOTH, 20, (1, 5))
    for k in range(9):
        a = k / 9 * math.tau
        out = Vector((math.cos(a), math.sin(a), 0))
        turn = Vector((-math.sin(a), math.cos(a), 0))
        p = out * 0.0745 + Vector((0, 0, -0.092))
        low.stitch(p - turn * 0.010, p + turn * 0.010, out)
    low.tube([(0, 0, -0.08), (0, 0, -0.14), (0, 0, -0.195)], [0.024, 0.023, 0.026], SKIN, 12, (1, 1))
    low.make()
    for grip in ((False, True) if tag == "R" else (False,)):
        hand = Part("Hand" + tag + ("Grip" if grip else ""), where - Vector((0, 0, ELBOW)))
        inner = -side  # The palm looks at his body.
        hand.tube([(0, 0, -0.180), (0.001, 0, -0.200), (0.003, 0, -0.222), (0.003, 0, -0.245), (0.002, 0, -0.258)], [0.026, 0.033, 0.040, 0.041, 0.034], SKIN, 16, (1, 0.8), flat=0.62, up=(1, 0, 0))
        for f in range(4):
            x = 0.030 - f * 0.0185
            long = (0.052, 0.060, 0.057, 0.046)[f]
            if grip:
                path = [(x, 0, -0.245), (x, -inner * 0.006, -0.268), (x, inner * 0.012, -0.284), (x, inner * 0.034, -0.272), (x, inner * 0.036, -0.250)]
            else:
                path = [(x, 0, -0.243), (x * 1.06, inner * 0.002, -0.250 - long * 0.42), (x * 1.08, inner * 0.009, -0.250 - long * 0.80), (x * 1.04, inner * 0.018, -0.250 - long * 1.08)]
            line = curve(path, 2)
            hand.tube(line, [0.0118] * (len(line) - 1) + [0.0092], SKIN, 9, (0.4, 0.6))
        if grip:
            thumb = [(0.030, 0, -0.205), (0.046, inner * 0.012, -0.222), (0.044, inner * 0.034, -0.244), (0.028, inner * 0.046, -0.258)]
        else:
            thumb = [(0.028, 0, -0.202), (0.048, inner * 0.006, -0.218), (0.060, inner * 0.012, -0.238), (0.060, inner * 0.016, -0.256)]
        line = curve(thumb, 2)
        hand.tube(line, [0.0145, 0.0145, 0.0138, 0.013, 0.0125, 0.012, 0.0098][:len(line)], SKIN, 9, (0.4, 0.6))
        hand.make()

# --- 07 Shorts, 08 legs and 09 shoes -------------------------------------------------------------------
SOLE = -ANKLE  # The ground, seen from the ankle.
for side, tag in ((-1, "R"), (1, "L")):
    hip = Vector((0, side * 0.086, HIP))
    leg = Part("LegUp" + tag, hip)
    leg.ball((0, 0, -0.012), (0.074, 0.064, 0.058), DARK, 18, 9, (4, 1.5))
    leg.tube([(0, 0, 0.0), (0, 0, -0.06), (0, 0, -0.13), (0, 0, -0.20), (0, 0, -0.232)], [0.068, 0.078, 0.081, 0.082, 0.084], DARK, 22, (4, 2), rough=0.05, caps=False)
    leg.ring((0, 0, -0.218), 0.0835, 0.0835, lambda a: 0.002 * math.sin(a * 3 + side), 0.0190, DARK, 28, (2, 6), flat=0.36)
    leg.tube([(0, 0, -0.234), (0, 0, -0.19), (0, 0, -0.15)], [0.079, 0.074, 0.05], DARK, 18, (4, 1), caps=False, shade=lambda t, a: 0.35)  # Inside.
    leg.tube([(0, 0, -0.10), (0, 0, -0.18), (0, 0, -0.245)], [0.031, 0.029, 0.030], SKIN, 12, (1, 1))
    for i in range(5):
        a = side * (math.pi / 2 - 0.45)
        out = Vector((math.cos(a), math.sin(a), 0))
        turn = Vector((-math.sin(a), math.cos(a), 0))
        p = out * 0.0835 + Vector((0, 0, -0.085 - i * 0.026))
        leg.stitch(p - turn * 0.013, p + turn * 0.013, out, PALE, 0.0026)
    leg.make()

    low = Part("LegLow" + tag, hip - Vector((0, 0, KNEE)))
    low.ball((0.002, 0, 0.0), (0.033, 0.031, 0.034), SKIN, 14, 9, (1, 0.6))
    low.tube([(0, 0, 0.0), (0.002, 0, -0.03), (0, 0, -0.09), (0, 0, -0.17), (0, 0, -0.285)], [0.030, 0.029, 0.026, 0.024, 0.023], SKIN, 14, (1, 1.6), rough=0.05)
    low.make()

    low = Part("Shoe" + tag, hip - Vector((0, 0, HIP - ANKLE)))
    # The sole is long, thick and has a rough edge.
    def outline(big, z, deep_teeth=0.0):
        ring = []
        for k in range(44):
            a = k / 44 * math.tau
            c, s = math.cos(a), math.sin(a)
            x = 0.062 + 0.150 * c
            wide = 0.074 + 0.018 * c - 0.010 * math.cos(2 * a)
            tooth = 1 - deep_teeth * (1 if k % 4 < 2 else 0)
            ring.append(((x - 0.062) * big * tooth + 0.062, s * wide * big * tooth, SOLE + z))
        return ring
    low.grid([outline(0.9, 0.0, 0.03), outline(1.0, 0.004, 0.05), outline(1.02, 0.020, 0.05), outline(1.04, 0.024), outline(1.05, 0.040), outline(0.99, 0.047), outline(0.9, 0.049)], SHOE, (7, 0.8),
             shade=lambda t, a: 0.6 + 0.3 * t)
    low.grid([[(0.062, 0, SOLE + 0.001)] * 44, outline(0.9, 0.0, 0.03)], SHOE, (1, 1), shade=lambda t, a: 0.5)
    low.ball((0.128, 0, SOLE + 0.078), (0.080, 0.083, 0.062), SHOE, 22, 13, (4, 2), rough=0.03)  # The round toe.
    low.ball((0.030, 0, SOLE + 0.082), (0.112, 0.077, 0.074), SHOE, 20, 11, (4, 2), rough=0.03)
    low.tube([(-0.012, 0, SOLE + 0.05), (-0.016, 0, SOLE + 0.11), (-0.012, 0, SOLE + 0.16), (-0.008, 0, SOLE + 0.196)], [0.074, 0.068, 0.061, 0.060], SHOE, 20, (4, 2), rough=0.04, caps=False)
    low.ring((-0.008, 0, SOLE + 0.196), 0.0585, 0.060, lambda a: 0.006 * math.cos(a) , 0.0165, SHOE, 22, (1, 5), flat=1.25)
    low.grid([[(math.cos(k / 16 * math.tau) * r - 0.008, math.sin(k / 16 * math.tau) * r, SOLE + 0.175) for k in range(16)] for r in (0.055, 0.001)], EYE)  # Dark inside.
    low.ring((0.082, 0, SOLE + 0.092), 0.075, 0.012, lambda a: 0.034 * math.cos(2 * a) * 0.2, 0.003, SHOE, 16, (1, 3))
    lace = [(0.052, 0.140), (0.068, 0.126), (0.084, 0.116)]
    for x, z in lace:
        for s in (-1, 1):
            low.tube([(x - 0.012, s * 0.040, SOLE + z - 0.010), (x, s * 0.018, SOLE + z + 0.012), (x + 0.010, -s * 0.014, SOLE + z + 0.012)], [0.0052] * 3, LACE, 7)
    knot = Vector((0.056, 0, SOLE + 0.168))
    low.ball(knot, (0.012, 0.012, 0.010), LACE, 9, 6)
    for s in (-1, 1):
        low.tube(curve([knot, knot + Vector((0.014, s * 0.030, 0.026)), knot + Vector((0.024, s * 0.066, 0.012)), knot + Vector((0.024, s * 0.060, -0.016)), knot + Vector((0.010, s * 0.022, -0.006)), knot], 3), [0.0052] * 16, LACE, 7)
        low.tube(curve([knot, knot + Vector((0.022, s * 0.022, -0.012)), knot + Vector((0.034, s * 0.040, -0.044)), knot + Vector((0.032, s * 0.050, -0.070))], 3), [0.005] * 10, LACE, 7)
    low.make()

# --- 02 Head -------------------------------------------------------------------------------------------
head = Part("Head", (0, 0, HIP + HEAD))
head.ball((0, 0, 0), (0.156, 0.158, 0.150), SKIN, 26, 16, (3, 1.5), rough=0.02)
for side in (-1, 1):
    ear = curve([(-0.004, side * 0.150, 0.012), (-0.024, side * 0.170, 0.016), (-0.034, side * 0.176, -0.008), (-0.022, side * 0.168, -0.036), (-0.004, side * 0.152, -0.040)], 3)
    head.tube(ear, [0.013] * len(ear), SKIN, 8, (0.5, 1))
    head.ball((-0.014, side * 0.158, -0.012), (0.020, 0.010, 0.026), SKIN, 10, 7, (0.5, 0.5), shade=lambda t, a: 0.8)
head.make()

# --- 03 Hair: thick strings that lie on a round shape, with ends that curl away --------------------------
hair = Part("Hair", (0, 0, HIP + HEAD))
MID, BIG = Vector((-0.022, 0, 0.030)), Vector((0.196, 0.202, 0.166))
hair.ball(MID + Vector((-0.006, 0, 0.018)), BIG * 0.86, HAIR, 20, 11, (8, 4), shade=lambda t, a: 0.5 + 0.35 * t)


def string(turn, start, end, drift, thick, curl, lift, layer):
    """`start` and `end` are angles from the top. The last part leaves the head and curls up."""
    line, sizes, steps = [], [], 8
    wave = random.uniform(0, math.tau)
    for i in range(steps + 1):
        t = i / steps
        down = start + (end - start) * t
        a = turn + drift * t + 0.05 * math.sin(t * 5 + wave)
        away = 1.0 + layer + 0.05 * math.sin(t * math.pi) + curl * max(0.0, t - 0.55) ** 1.6 * 2.2
        d = Vector((math.sin(down) * math.cos(a) * BIG.x, math.sin(down) * math.sin(a) * BIG.y, math.cos(down) * BIG.z)) * away
        d.z += lift * max(0.0, t - 0.62) ** 1.5
        line.append(MID + d)
        sizes.append(thick * (0.55 + 0.45 * min(1, t * 4)) * (1.0 if t < 0.45 else 1.0 - 0.80 * ((t - 0.45) / 0.55) ** 1.5))
    tone = random.uniform(0.75, 1.3)
    hair.tube(line, sizes, HAIR, 6, (1.5, 3), flat=0.8, shade=lambda t, a: tone * (0.72 + 0.4 * t), rough=0.12)


for count, start, end, thick, layer in ((22, 1.10, 2.50, 0.036, -0.03), (20, 0.85, 2.12, 0.038, 0.01), (17, 0.50, 1.78, 0.040, 0.05), (12, 0.12, 1.32, 0.040, 0.09)):
    for i in range(count):
        a = (i + random.uniform(-0.28, 0.28)) / count * math.tau + layer * 40
        front = math.cos(a)
        stop = end + random.uniform(-0.12, 0.16)
        if front > 0.30:  # Over his face. The eye near us stays free, and the other one is behind his hair.
            near = math.sin(a) < 0.06
            stop = min(stop, (1.70 if near else 2.02) + random.uniform(-0.06, 0.10))
        elif front > 0.0:
            stop = min(stop, 2.12)
        begin = min(start, stop - 0.6)
        string(a, begin, stop, random.uniform(-0.28, 0.28), thick * random.uniform(0.85, 1.15), random.uniform(0.25, 0.80) * (0.3 if front > 0.3 else 1.0), random.uniform(0.05, 0.42) * (0.3 if front > 0.3 else 1.0), layer)
for a, stop, w in ((0.05, 1.95, 0.036), (0.30, 2.10, 0.036), (0.52, 2.14, 0.034), (0.78, 2.10, 0.032), (-0.16, 1.84, 0.032), (-0.74, 1.80, 0.028), (-1.0, 2.05, 0.031)):
    string(a, 0.7, stop, random.uniform(-0.1, 0.1), w, 0.08, 0.0, 0.03)
# The one thick curl on top.
curl = curve([(-0.02, 0.0, 0.175), (-0.012, 0.012, 0.215), (0.014, 0.022, 0.244), (0.048, 0.020, 0.250), (0.074, 0.012, 0.232)], 3)
hair.tube(curl, [0.030 * (1 - 0.82 * (i / (len(curl) - 1)) ** 1.3) for i in range(len(curl))], HAIR, 8, (1.5, 2), rough=0.1)
for a in (1.4, 2.6, 3.9, 5.0):
    string(a, 0.15, 0.95, 0.2, 0.030, 0.45, 0.30, 0.08)
hair.make()
for side, tag in ((-1, "R"), (1, "L")):
    eye = Part("Eye" + tag, (0.129, side * 0.082, HIP + HEAD - 0.030))
    eye.ball((0, 0, 0), (0.017, 0.0225, 0.0245), EYE, 18, 11)
    eye.ball((0.0142, side * 0.006 - 0.004, 0.0085), (0.0035, 0.0045, 0.0050), SPARK, 8, 5)
    eye.make()

# --- 04 Scarf: higher in front than behind --------------------------------------------------------------
wrap = Part("ScarfWrap", (0, 0, HIP))
line, sizes = [], []
TURNS, STEPS = 4.0, 30
for i in range(int(TURNS * STEPS) + 1):
    t = i / (TURNS * STEPS)
    a = math.pi + i / STEPS * math.tau
    wide = 0.128 + 0.020 * math.sin(t * math.pi) + 0.006 * t + 0.008 * math.sin(a * 2 + t * 11)
    z = 0.380 + 0.212 * t + 0.036 * math.cos(a) + 0.009 * math.sin(a * 2 + t * 5)
    line.append((0.010 + math.cos(a) * wide, math.sin(a) * wide, z))
    sizes.append(0.054 * (1 + 0.09 * math.sin(a * 1.7 + 1)) * (1 - 0.12 * t))
wrap.tube(line, sizes, RED, 14, (3, 26), flat=0.86, up=(0, 0, 1), rough=0.16)
wrap.make()


def tail(name, place, long, wide, lean, holes, seed):
    """A flat knitted piece with holes and loose threads at its end."""
    rnd = random.Random(seed)
    part = Part(name, place)
    rows, across, count = [], 15, 40
    teeth = [rnd.uniform(-0.03, 0.07) for _ in range(across)]
    for r in range(count + 1):
        t = r / count
        ring = []
        half = wide * (0.72 + 0.34 * t) * (1 + 0.05 * math.sin(t * 15 + seed))
        for loop in (1, -1):
            for k in range(across):
                m = k if loop == 1 else across - 1 - k
                u = m / (across - 1) * 2 - 1
                fold = 0.012 * math.sin(u * 4 + t * 3 + seed) * (0.4 + t) + loop * 0.0085 * (1 - abs(u) ** 5)
                end = teeth[m] * max(0.0, (t - 0.86) / 0.14)
                ring.append((fold - 0.018 * math.sin(min(t * 6, 1) * math.pi / 2), u * half + lean * t, -t * long + end))
        rows.append(ring)
    before = len(part.faces)
    part.grid(rows, RED, (5, long * 9), shade=lambda t, a: 1.0 - 0.18 * t)
    keep = []
    for n, face in enumerate(part.faces[before:]):
        r, c = divmod(n, across * 2)
        c = c if c < across else 2 * across - 2 - c
        if not any(abs((r + 0.5) / count - hr) / hh + abs((c + 0.5) / (across - 1) - hc) / hw < 1 for hr, hc, hh, hw in holes):
            keep.append(before + n)
    for name_ in ("faces", "uvs", "mats"):
        setattr(part, name_, getattr(part, name_)[:before] + [getattr(part, name_)[k] for k in keep])
    for i in range(8):  # Loose threads.
        u = (i + 0.5) / 8 * 2 - 1
        top = Vector((0, u * wide * 1.0 + lean, -long + 0.045))
        l = rnd.uniform(0.05, 0.12)
        part.tube([top, top + Vector((0.004, u * 0.010, -l * 0.4)), top + Vector((-0.004, u * 0.016 + rnd.uniform(-0.01, 0.01), -l * 0.75)), top + Vector((0, u * 0.02 + rnd.uniform(-0.012, 0.012), -l))],
                  [0.0065, 0.0055, 0.0042, 0.0022], RED, 6, (1, 2), rough=0.2, shade=lambda t, a: 0.85)
    for i in range(5):
        s, r = rnd.choice((-1, 1)), rnd.uniform(0.45, 0.9)
        top = Vector((0, s * wide * (0.70 + 0.34 * r) + lean * r, -long * r))
        part.tube([top, top + Vector((0, s * 0.014, -0.014)), top + Vector((0, s * 0.018, -0.040))], [0.0045, 0.0035, 0.0015], RED, 6, (1, 1))
    return part.make()


tail("ScarfTailA", (-0.142, 0.078, HIP + 0.375), 0.70, 0.056, 0.022, [(0.60, 0.42, 0.075, 0.22)], 3)
tail("ScarfTailB", (-0.142, -0.078, HIP + 0.375), 0.68, 0.056, -0.022, [(0.55, 0.60, 0.07, 0.20), (0.76, 0.30, 0.06, 0.18)], 8)

# --- 10 Torch: he holds the handle, and the head looks along his arm -------------------------------------
torch = Part("Torch", (0, -0.122, HIP + SHOULDER - ELBOW))
at = Vector((0, 0.018, -0.262))
handle = [(-0.092, 0.019), (-0.086, 0.0215), (-0.072, 0.0215), (-0.070, 0.0185)]
for i in range(9):
    handle += [(-0.062 + i * 0.013, 0.0185), (-0.057 + i * 0.013, 0.0168)]
handle += [(0.056, 0.0185), (0.060, 0.0215), (0.074, 0.0215), (0.078, 0.019)]
torch.tube([at + Vector((x, 0, 0)) for x, _ in handle], [r for _, r in handle], RUST, 16, (2, 3))
top = at + Vector((0.098, 0, 0))
wide = [(0.034, 0.018), (0.030, 0.024), (0.006, 0.026), (-0.014, 0.028), (-0.018, 0.033), (-0.030, 0.034), (-0.034, 0.031), (-0.066, 0.043), (-0.070, 0.049), (-0.086, 0.050), (-0.088, 0.045)]
torch.tube([top + Vector((0, 0, z)) for z, _ in wide], [r for _, r in wide], RUST, 20, (3, 2), caps=False)
torch.grid([[top + Vector((math.cos(k / 16 * math.tau) * r, math.sin(k / 16 * math.tau) * r, 0.034)) for k in range(16)] for r in (0.018, 0.0005)], RUST)
torch.ball(top + Vector((0, 0, -0.080)), (0.0455, 0.0455, 0.010), GLASS, 18, 7)
torch.ball(at + Vector((0.030, 0, -0.021)), (0.013, 0.007, 0.005), RUST, 9, 5)
torch.make()

# --- Soft shadows in the folds, painted into each part ---------------------------------------------------
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 48
world = bpy.data.worlds.new("w")
scene.world = world
world.light_settings.distance = 0.09
parts = [thing for thing in scene.objects if thing.type == "MESH"]
for thing in parts:
    if thing.name.startswith("Eye"):
        continue
    for other in parts:
        other.hide_render = other is not thing
    bpy.ops.object.select_all(action="DESELECT")
    thing.select_set(True)
    bpy.context.view_layer.objects.active = thing
    mesh = thing.data
    mesh.color_attributes.new("AO", "FLOAT_COLOR", "POINT")
    mesh.color_attributes.active_color = mesh.color_attributes["AO"]
    bpy.ops.object.bake(type="AO", target="VERTEX_COLORS")
    shadow = np.empty(len(mesh.vertices) * 4, np.float32)
    mesh.color_attributes["AO"].data.foreach_get("color", shadow)
    paint = np.empty_like(shadow)
    mesh.color_attributes["Col"].data.foreach_get("color", paint)
    shadow = shadow.reshape(-1, 4)[:, :1]
    paint = paint.reshape(-1, 4)
    paint[:, :3] *= 0.30 + 0.70 * np.clip(shadow, 0, 1) ** 0.9
    mesh.color_attributes["Col"].data.foreach_set("color", paint.ravel())
    mesh.color_attributes.remove(mesh.color_attributes["AO"])
    mesh.color_attributes.active_color = mesh.color_attributes["Col"]
for thing in parts:
    thing.hide_render = False

total = 0
for thing in bpy.context.scene.objects:
    thing.data.calc_loop_triangles()
    total += len(thing.data.loop_triangles)
    print("PART", thing.name, len(thing.data.loop_triangles))
print("PART all", total)
bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_animations=False, export_cameras=False, export_lights=False)

# --- A picture to look at ------------------------------------------------------------------------------
scene.cycles.samples = 20
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 560, 760
scene.view_settings.view_transform = "Standard"
for name in ("Torch", "HandRGrip"):  # The preview shows his open hands.
    bpy.data.objects[name].hide_render = True
world.use_nodes = True
back = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
back.inputs[0].default_value = (0.32, 0.32, 0.33, 1)


def lamp(place, power, color, size):
    data = bpy.data.lights.new("lamp", "AREA")
    data.energy, data.color, data.size = power, color, size
    thing = bpy.data.objects.new("lamp", data)
    thing.location = place
    thing.rotation_euler = (Vector((0, 0, 0.9)) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(thing)


lamp((2.6, -2.6, 2.6), 70, (1, 0.97, 0.92), 2.5)
lamp((-2.6, -1.5, 2.4), 35, (0.92, 0.96, 1), 2.5)
eye = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
eye.data.lens = 92
scene.collection.objects.link(eye)
scene.camera = eye
bpy.ops.wm.save_as_mainfile(filepath=BLEND)
for thing in parts:
    if thing.name[:3] in ("Arm", "Han"):
        s = 1 if thing.location.y > 0 else -1
        joint = Vector((0, s * 0.122, HIP + SHOULDER))
        turn = Matrix.Rotation(s * 0.34, 4, "X")
        thing.matrix_world = Matrix.Translation(joint) @ turn @ Matrix.Translation(thing.location - joint)
for name, place in (("side", (0, -4.6, 1.0)), ("near", (2.9, -3.5, 1.15)), ("front", (4.6, 0, 1.05)), ("back", (-4.6, 0, 1.05))):
    eye.location = place
    eye.rotation_euler = (Vector((0, 0, 0.82)) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = SHOT.replace(".png", "_%s.png" % name)
    bpy.ops.render.render(write_still=True)
