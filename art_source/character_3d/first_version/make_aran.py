"""Builds the doll Aran as separate puppet parts. Run:
blender --background --factory-startup --python make_aran.py -- <out.glb> <out.blend> <preview.png>
He looks along +x. Each part has its origin at the joint where the game turns it."""
import bpy, math, random, sys
import numpy as np
from mathutils import Vector, noise

GLB, BLEND, SHOT = sys.argv[sys.argv.index("--") + 1:][:3]
HIP, SHOULDER, ELBOW, HEAD = 0.60, 0.385, 0.21, 0.735  # The same numbers are in player_model.gd.
random.seed(7)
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


# Knitted stitches: rows of small V shapes.
cx, cy = (X * 8) % 1.0, 0
arm_of_v = np.abs(cx - 0.5) * 2
cy = (Y * 12 - arm_of_v * 0.55) % 1.0
knit = np.sin(cy * math.pi) ** 0.7 * np.sin(np.clip(arm_of_v, 0, 1) * math.pi) ** 0.45
weave = 0.5 + 0.25 * np.sin(X * 64 * math.tau) * np.sign(np.sin(Y * 32 * math.tau)) + 0.25 * np.sin(Y * 64 * math.tau)
strands = 0.5 + 0.5 * np.sin((X * 6 + 0.25 * np.sin(Y * math.tau) + 0.2 * cloudy(8, 5)) * math.tau)
twill = 0.5 + 0.5 * np.sin((X * 40 + Y * 40) * math.tau)
RED = look("scarf", (0.62, 0.045, 0.05), knit, 5, 0.95, 0.45 + 0.6 * knit * (0.75 + 0.5 * cloudy(6, 1)))
CLOTH = look("shirt", (0.70, 0.63, 0.51), weave * 0.5 + cloudy(12, 2), 2.5, 0.95, 0.62 + 0.5 * cloudy(4, 3) + 0.08 * weave)
DARK = look("trousers", (0.085, 0.09, 0.14), twill * 0.4 + cloudy(10, 4), 2.5, 0.95, 0.7 + 0.5 * cloudy(5, 6))
HAIR = look("hair", (0.05, 0.047, 0.055), strands, 5, 0.85, 0.5 + 0.7 * strands)
SKIN = look("skin", (0.80, 0.66, 0.50), cloudy(16, 8), 1.2, 0.75, 0.82 + 0.3 * cloudy(6, 9))
SHOE = look("shoe", (0.10, 0.075, 0.06), cloudy(14, 10), 3, 0.7, 0.55 + 0.8 * cloudy(6, 11))
RUST = look("rust", (0.27, 0.13, 0.07), cloudy(20, 12), 4, 0.6, 0.4 + 1.0 * cloudy(8, 13))
flat = np.ones((N, N))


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
THREAD = plain("thread", (0.09, 0.07, 0.06), 0.9)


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
        import bmesh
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


# --- Body: a shirt that is much too big ----------------------------------------------------------------
body = Part("Body", (0, 0, HIP))
SIDES = 32
rows = []
for r in range(15):
    t = r / 14
    z = -0.075 + t * 0.505
    deep = ease([(0, 0.135), (0.25, 0.117), (0.6, 0.1), (0.82, 0.092), (0.93, 0.07), (1, 0.035)], t)
    wide = ease([(0, 0.150), (0.25, 0.130), (0.6, 0.118), (0.82, 0.130), (0.93, 0.115), (1, 0.05)], t)
    ring = []
    for k in range(SIDES):
        a = k / SIDES * math.tau
        fold = 1 + (0.07 * math.sin(a * 5 + 1.1) + 0.035 * math.sin(a * 11)) * (1 - t) ** 1.3 + 0.05 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, z * 9)))
        low = (0.028 * noise.noise(Vector((math.cos(a) * 3.1, math.sin(a) * 3.1, 4))) + (0.012 if k % 3 == 0 else -0.006)) if r == 0 else 0
        ring.append((math.cos(a) * deep * fold, math.sin(a) * wide * fold, z + low))
    rows.append(ring)


def shirt_dirt(t, a):
    d = noise.noise(Vector((math.cos(a * math.tau) * 2, math.sin(a * math.tau) * 2, t * 5)))
    v = min(1.0, 0.58 + 0.55 * t + 0.25 * d)
    return (v, v * 0.97, v * 0.9)


body.grid(rows, CLOTH, (4, 3), shade=shirt_dirt)
body.tube([(0, 0, -0.10), (0, 0, -0.03), (0, 0, 0.06)], [0.105, 0.115, 0.09], DARK, 16, (3, 1))
for i in range(3):  # Buttons, and rough stitches on both sides.
    z = 0.0 + i * 0.1
    t = (z + 0.075) / 0.505
    x = ease([(0, 0.135), (0.25, 0.117), (0.6, 0.1), (0.82, 0.092), (1, 0.035)], t) * 1.03
    body.ball((x, 0.012, z), (0.007, 0.013, 0.013), RUST, 8, 5)
for side in (-1, 1):
    for i in range(6):
        z = -0.045 + i * 0.03
        y = side * (ease([(0, 0.150), (0.25, 0.130), (0.6, 0.118), (1, 0.12)], (z + 0.075) / 0.505) * 1.035)
        tilt = 0.007 * (1 if i % 2 else -1)
        body.tube([(-0.012, y, z - tilt), (0, y + side * 0.004, z), (0.016, y, z + tilt)], [0.0028] * 3, THREAD, 5)
body.make()

# --- Arms ----------------------------------------------------------------------------------------------
for side, tag in ((-1, "R"), (1, "L")):  # In the game, R is the side near us when he walks to the right.
    where = (0, side * 0.146, HIP + SHOULDER)
    up = Part("ArmUp" + tag, where)
    up.tube([(0, 0, 0.012), (0, 0, -0.03), (0.002, 0, -0.10), (0, 0, -0.18), (0, 0, -0.225)], [0.036, 0.05, 0.05, 0.052, 0.045], CLOTH, 14, (2, 1.4),
            shade=lambda t, a: 0.92 - 0.12 * t, rough=0.16)
    up.ball((0, 0, -0.008), (0.050, 0.050, 0.045), CLOTH, 14, 8, rough=0.1, shade=lambda t, a: 0.92)
    up.make()
    low = Part("ArmLow" + tag, (0, side * 0.146, HIP + SHOULDER - ELBOW))
    low.tube([(0, 0, 0.02), (0, 0, -0.03), (0, 0, -0.085), (0, 0, -0.118)], [0.042, 0.051, 0.058, 0.064], CLOTH, 16, (2, 1), shade=lambda t, a: 0.86 - 0.2 * t, rough=0.12, caps=False)
    cuff = [(math.cos(k / 16 * math.tau) * 0.063, math.sin(k / 16 * math.tau) * 0.063, -0.105 + 0.005 * math.sin(k * 2.1)) for k in range(17)]
    low.tube(cuff, [0.0135] * 17, CLOTH, 7, (6, 0.4), flat=1.5, shade=lambda t, a: 0.78, up=(0, 0, 1), rough=0.2)
    low.tube([(0, 0, -0.06), (0, 0, -0.13), (0, 0, -0.19)], [0.023, 0.022, 0.026], SKIN, 10)
    low.ball((0.002, 0, -0.218), (0.036, 0.025, 0.040), SKIN, 12, 8, rough=0.08)
    for f in range(4):  # Short thick fingers, a little closed.
        y = (f - 1.5) * 0.0148
        low.tube(curve([(0.012, y, -0.238), (0.025, y, -0.259), (0.040, y * 0.9, -0.261), (0.047, y * 0.85, -0.247)], 2), [0.0104] * 6 + [0.0077], SKIN, 7)
    low.tube([(0.021, -side * 0.014, -0.206), (0.040, -side * 0.024, -0.219), (0.053, -side * 0.020, -0.234)], [0.0116, 0.0112, 0.0083], SKIN, 7)
    low.make()

# --- Legs ----------------------------------------------------------------------------------------------
for side, tag in ((-1, "R"), (1, "L")):
    leg = Part("Leg" + tag, (0, side * 0.068, HIP))
    leg.tube([(0, 0, 0.03), (0, 0, -0.05), (0.004, 0, -0.13), (0.004, 0, -0.21), (0.002, 0, -0.265)], [0.052, 0.066, 0.065, 0.069, 0.076], DARK, 18, (3, 2),
             shade=lambda t, a: 1.0 + 0.25 * math.sin(t * 9 + a * 6), rough=0.2, caps=False)
    hem = [(math.cos(k / 18 * math.tau) * 0.073 + 0.002, math.sin(k / 18 * math.tau) * 0.073, -0.263 + 0.004 * math.sin(k * 1.7)) for k in range(19)]
    leg.tube(hem, [0.009] * 19, DARK, 6, (8, 0.4), up=(0, 0, 1))
    for i in range(5):
        z, y = -0.10 - i * 0.024, side * 0.0705
        leg.tube([(0.012, y, z - 0.004), (0.022, y + side * 0.002, z), (0.034, y - side * 0.002, z + 0.004)], [0.0024] * 3, SKIN, 5, shade=lambda t, a: 0.55)
    leg.tube([(0, 0, -0.2), (0, 0, -0.31), (0.003, 0, -0.41), (0, 0, -0.50)], [0.024, 0.021, 0.024, 0.022], SKIN, 10, (1, 3), shade=lambda t, a: 0.95 - 0.35 * t, rough=0.1)
    # The shoe: a thick sole, a round toe and a high back.
    sole = []
    for z, big in ((-0.600, 0.96), (-0.595, 1.03), (-0.568, 1.03), (-0.562, 0.97)):
        ring = []
        for k in range(22):
            a = k / 22 * math.tau
            c, s = math.cos(a), math.sin(a)
            wide = 0.052 + 0.012 * c
            ring.append((0.042 + c * 0.118 * big, s * wide * big, z))
        sole.append(ring)
    leg.grid(sole, SHOE, (4, 0.4), shade=lambda t, a: 0.62)
    leg.grid([[(0.042, 0, -0.600)] * 22, sole[0]], SHOE, shade=lambda t, a: 0.5)
    leg.ball((0.098, 0, -0.547), (0.060, 0.057, 0.045), SHOE, 16, 10, rough=0.08, shade=lambda t, a: 0.7 + 0.75 * t)
    leg.ball((0.02, 0, -0.540), (0.088, 0.050, 0.048), SHOE, 16, 9, rough=0.08)
    leg.tube([(-0.008, 0, -0.560), (-0.010, 0, -0.505), (-0.008, 0, -0.460), (-0.006, 0, -0.442)], [0.056, 0.052, 0.047, 0.05], SHOE, 16, (2, 1), rough=0.1, caps=False)
    rim = [(math.cos(k / 14 * math.tau) * 0.049 - 0.006, math.sin(k / 14 * math.tau) * 0.049, -0.443) for k in range(15)]
    leg.tube(rim, [0.0085] * 15, SHOE, 6, (4, 0.3), up=(0, 0, 1))
    for i in range(3):
        x, z = 0.046 + i * 0.012, -0.472 - i * 0.017
        leg.tube([(x - 0.012, -0.03, z - 0.006), (x, 0, z + 0.006), (x - 0.012, 0.03, z - 0.006)], [0.0036] * 3, THREAD, 5, shade=lambda t, a: 1)
    for s in (-1, 1):  # The bow.
        leg.tube(curve([(0.045, 0, -0.462), (0.062, s * 0.03, -0.448), (0.064, s * 0.05, -0.470), (0.047, 0, -0.466)], 4), [0.0034] * 13, THREAD, 5)
    leg.make()

# --- Head ----------------------------------------------------------------------------------------------
head = Part("Head", (0, 0, HIP + HEAD))
head.ball((0, 0, 0), (0.166, 0.168, 0.172), SKIN, 24, 15, (2, 1), rough=0.03)
for side in (-1, 1):
    head.ball((-0.018, side * 0.170, -0.030), (0.030, 0.016, 0.040), SKIN, 10, 7, shade=lambda t, a: 0.9)
head.ball((-0.022, 0, 0.036), (0.172, 0.178, 0.164), HAIR, 22, 13, (6, 3), rough=0.05)


def lock(start, way, long, thick, drop, flick, bends=6):
    """One thick string of wool. It lies on the head, hangs down, and its end stands away."""
    p, d = Vector(start), Vector(way).normalized()
    line, sizes = [p.copy()], [thick * 0.7]
    for i in range(1, bends + 1):
        t = i / bends
        d = (d + Vector((0, 0, -drop))).normalized()
        if t > 0.66:
            out = Vector((p.x + 0.018, p.y, 0)).normalized()
            d = (d + out * flick).normalized()
        p = p + d * long / bends
        q = Vector(((p.x + 0.014) / 0.186, p.y / 0.190, (p.z - 0.012) / 0.186))  # Never inside the head.
        if q.length < 1.0:
            q.normalize()
            p = Vector((q.x * 0.186 - 0.014, q.y * 0.190, q.z * 0.186 + 0.012))
        line.append(p.copy())
        sizes.append(thick * (1.0 if t < 0.5 else 1.0 - 0.8 * ((t - 0.5) / 0.5) ** 1.4))
    tone = random.uniform(0.7, 1.4)
    head.tube(line, sizes, HAIR, 6, (1, 3), flat=0.7, shade=lambda t, a: tone * (0.8 + 0.45 * t), rough=0.18)


for ring, (count, high, long, thick) in enumerate([(8, 0.98, 0.25, 0.031), (14, 0.86, 0.25, 0.030), (19, 0.62, 0.225, 0.028), (22, 0.30, 0.175, 0.026), (20, 0.02, 0.12, 0.024)]):
    for i in range(count):
        a = (i + 0.5 * (ring % 2) + random.uniform(-0.3, 0.3)) / count * math.tau
        c, s = math.cos(a), math.sin(a)
        if ring >= 3 and c > (0.25 if ring == 3 else -0.05):
            continue  # The face stays free under the fringe.
        flat_part = math.sqrt(max(0.0, 1 - high * high))
        start = (-0.022 + c * flat_part * 0.172, s * flat_part * 0.178, 0.036 + high * 0.164)
        size = long * random.uniform(0.85, 1.2)
        if c > 0.3:  # Untidy strings end over the eyes.
            size = [0.29, 0.255, 0.165][ring] * random.uniform(0.85, 1.12) * (0.60 if -0.85 < s < -0.02 else 0.78)
        lock(start, (c, s, 0.25 if ring < 2 else -0.2), size, thick * random.uniform(0.85, 1.15), random.uniform(0.7, 1.1),
             random.uniform(0.0, 0.2) if c > 0.3 else random.uniform(0.05, 0.5))
for y, size in ((0.030, 0.235), (0.050, 0.215), (0.105, 0.215), (0.008, 0.215), (-0.015, 0.185), (-0.130, 0.235)):  # More hair over one eye.
    lock((0.085, y * 0.8, 0.165), (0.8, y * 3, 0.0), size, 0.026, 0.5, 0.05)
for a in (0.5, 2.2, 3.4, 4.6, 5.5):  # A few strings stand up.
    lock((-0.03 + math.cos(a) * 0.03, math.sin(a) * 0.03, 0.192), (math.cos(a), math.sin(a), 0.75), 0.13, 0.019, 0.22, 0.3)
head.make()
for side, tag in ((-1, "R"), (1, "L")):
    eye = Part("Eye" + tag, (0.146, side * 0.070, HIP + HEAD - 0.022))
    eye.ball((0, 0, 0), (0.018, 0.021, 0.027), EYE, 14, 9)
    eye.ball((0.0150, side * 0.003 - 0.003, 0.010), (0.0035, 0.0042, 0.0048), SPARK, 8, 5)
    eye.make()

# --- Scarf ---------------------------------------------------------------------------------------------
wrap = Part("ScarfWrap", (0, 0, HIP))
line, sizes = [], []
TURNS, STEPS = 4.0, 26
for i in range(int(TURNS * STEPS) + 1):
    t = i / (TURNS * STEPS)
    a = math.pi + i / STEPS * math.tau
    wide = 0.128 + 0.034 * math.sin(t * math.pi * 0.62) + 0.007 * math.sin(a * 3 + t * 9)
    z = 0.415 + 0.240 * t - 0.016 * math.cos(a) + 0.008 * math.sin(a + 0.6) + 0.008 * math.sin(a * 2 + t * 7)
    line.append((0.012 + math.cos(a) * wide, math.sin(a) * wide * 0.98, z))
    sizes.append(0.049 * (1 + 0.14 * math.sin(a * 2.3 + 1)) * (1 - 0.18 * t))
wrap.tube(line, sizes, RED, 12, (2, 16), flat=0.8, up=(0, 0, 1), rough=0.22, shade=lambda t, a: 0.72 + 0.35 * t)
wrap.make()


def tail(name, place, long, wide, lean):
    part = Part(name, place)
    rows, across = [], 9
    count = 16
    for r in range(count + 1):
        t = r / count
        ring = []
        half = wide * (0.62 + 0.45 * t) * (1 + 0.10 * math.sin(t * 17))
        for loop in (1, -1):
            for k in range(across):
                u = k / (across - 1) * 2 - 1
                u *= loop
                fold = 0.017 * math.sin(u * 5.2 + t * 2) * (0.5 + t) + loop * 0.007 * (1 - abs(u) ** 4)
                end = 0.0
                if r == count:  # Torn ends.
                    end = [0.05, -0.015, 0.03, -0.045, 0.02, -0.03, 0.045, -0.01, 0.035][k if loop == 1 else across - 1 - k]
                elif r == count - 1:
                    end = [0.02, 0, 0.012, -0.015, 0.008, -0.01, 0.018, 0, 0.012][k if loop == 1 else across - 1 - k]
                ring.append((fold, u * half + lean * t, -t * long + end))
        rows.append(ring)
    part.grid(rows, RED, (3, long * 5), shade=lambda t, a: 1.0 - 0.3 * t)
    return part.make()


tail("ScarfTailA", (-0.150, 0.045, HIP + 0.455), 0.72, 0.085, 0.03)
tail("ScarfTailB", (-0.158, -0.050, HIP + 0.460), 0.54, 0.072, -0.02)

# --- Torch: it points down from the hand, so it points forward when the arm is bent ---------------------
torch = Part("Torch", (0, -0.146, HIP + SHOULDER - ELBOW - 0.225))
torch.tube([(0.012, 0, 0.055), (0.012, 0, 0.05), (0.012, 0, -0.05), (0.012, 0, -0.062), (0.012, 0, -0.085), (0.012, 0, -0.112), (0.012, 0, -0.118)],
           [0.014, 0.0165, 0.0165, 0.021, 0.034, 0.036, 0.031], RUST, 14, (2, 2), shade=lambda t, a: 0.8 + 0.4 * math.sin(t * 14))
torch.ball((0.012, 0, -0.116), (0.029, 0.029, 0.007), GLASS, 14, 5)
torch.ball((0.030, 0, -0.02), (0.005, 0.006, 0.010), RUST, 7, 5)
torch.make()

total = 0
for thing in bpy.context.scene.objects:
    thing.data.calc_loop_triangles()
    total += len(thing.data.loop_triangles)
    print("PART", thing.name, len(thing.data.loop_triangles))
print("PART all", total)
bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_animations=False, export_cameras=False, export_lights=False)

# --- A picture to look at ------------------------------------------------------------------------------
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 24
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 520, 720
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
back = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
back.inputs[0].default_value = (0.03, 0.045, 0.09, 1)


def lamp(place, power, color, size):
    data = bpy.data.lights.new("lamp", "AREA")
    data.energy, data.color, data.size = power, color, size
    thing = bpy.data.objects.new("lamp", data)
    thing.location = place
    thing.rotation_euler = (Vector((0, 0, 0.9)) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(thing)


lamp((2.2, -2.2, 2.2), 85, (1, 0.86, 0.68), 1.2)
lamp((-2.4, -0.6, 2.4), 70, (0.4, 0.6, 1), 1.0)
lamp((-0.5, -3, 1), 18, (0.7, 0.8, 1), 2)
eye = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
eye.data.lens = 92
scene.collection.objects.link(eye)
scene.camera = eye
bpy.ops.wm.save_as_mainfile(filepath=BLEND)
for name, place in (("side", (0, -4.6, 1.0)), ("near", (2.9, -3.5, 1.15)), ("front", (4.6, 0, 1.05)), ("back", (-3.4, -3.0, 1.3))):
    eye.location = place
    eye.rotation_euler = (Vector((0, 0, 0.82)) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = SHOT.replace(".png", "_%s.png" % name)
    bpy.ops.render.render(write_still=True)
