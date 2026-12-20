"""A person of the valley: soft rounded body, big friendly head, many clothes and haircuts.
Front is -Y. The parts turn at the joints; the game shows the haircut, hat and clothes it wants."""
from style import *
from mathutils.bvhtree import BVHTree

options(density=40, max_atlas=512, ao=0.35, cull=False)

SKIN = flat('#f0c09a', 0.75, name='Skin')
SHIRT = flat('#4f8fb0', 0.9, name='Shirt')
VEST = flat('#8a5a36', 0.85, name='Vest')
PANTS = flat('#55607a', 0.9, name='Pants')
BOOT = flat('#6a4529', 0.6, name='Boots')
SOLE = flat('#3a2a20', 0.8, name='Sole')
HAIR = flat('#6b4128', 0.7, name='Hair')
HAT = flat('#e6c47c', 0.9, name='Hat')
BAND = flat('#e8734f', 0.9, name='Band')
EYE = flat('#2b1c18', 0.12, name='Eye')
GLINT = flat('#ffffff', 0.2, name='Glint')
CHEEK = flat('#f09a80', 0.9, name='Cheek')
MOUTH = flat('#8e3f3a', 0.7, name='Lip')
APRON = flat('#f5ead2', 0.95, name='Apron')
BRASS = flat('#e3b04b', 0.35, 0.4, name='Brass')
RIM = flat('#4b3a33', 0.4, name='Rim')


def soft(ob):
    return shade(ob, 180)


def loop(n):
    return np.linspace(0, math.tau, n + 1)[:-1]


def ring(name, r, t, z, mat, squash=0.75, y=0.0, n=18):
    return soft(tube(name, [(r * math.cos(a), y + r * squash * math.sin(a), z) for a in loop(n)], t, sides=8, closed=True, mat=mat))


# --- body --------------------------------------------------------------------
HIP = 0.74
hips = blob('Hips', [ball((0, 0, 0.755), (0.150, 0.118, 0.095)), ball((0.07, 0.005, 0.71), 0.085), ball((-0.07, 0.005, 0.71), 0.085)], res=0.026, mat=PANTS)


def trunk(g):
    return [ball((0, 0, 0.83), (0.138 * g, 0.105 * g, 0.09)), ball((0, -0.004, 0.94), (0.146 * g, 0.112 * g, 0.12)), ball((0, 0.0, 1.06), (0.160 * g, 0.112 * g, 0.12)),
            ball((0.105, 0.004, 1.125), 0.066 * g), ball((-0.105, 0.004, 1.125), 0.066 * g)]


shirt = blob('shirt', trunk(1.0), res=0.026, mat=SHIRT)


def front_of(ob, x, z, miss):
    bpy.context.view_layer.update()
    hit = BVHTree.FromObject(ob, bpy.context.evaluated_depsgraph_get()).ray_cast(Vector((x, -1, z)), Vector((0, 1, 0)))
    return hit[0].y if hit[0] is not None else miss


neck = soft(cylinder('neck', 0.052, 0.14, at=(0, 0.004, 1.235), sides=12, mat=SKIN))
collar = []
for s in (-1, 1):
    collar.append(soft(tube('col', [(s * 0.012, -0.085, 1.165), (s * 0.052, -0.062, 1.20), (s * 0.075, 0.0, 1.215), (s * 0.045, 0.062, 1.215), (0, 0.078, 1.215)], [0.012, 0.021, 0.021, 0.02, 0.02], sides=8, mat=SHIRT)))
buttons = [sphere('btn', (0.0095, 0.006, 0.0095), at=(0, front_of(shirt, 0, z, -0.11) - 0.002, z), sides=8, mat=BRASS) for z in (1.10, 1.02, 0.94)]
belt = ring('belt', 0.152, 0.020, 0.815, BOOT, 0.79)
buckle = box('buckle', (0.05, 0.014, 0.038), at=(0, -0.138, 0.815), bevel=0.006, segments=2, mat=BRASS)
torso = join('Torso', [shirt, neck, belt, buckle] + collar + buttons)

# a waistcoat, open in front
vest = blob('VestA', trunk(1.085), res=0.024, mat=VEST)
pk = [front_of(vest, s * 0.09, 0.90, -0.1) for s in (-1, 1)]
cut(vest, extrude('cv', [(-0.052, 0.60), (0.052, 0.60), (0.038, 0.95), (0.095, 1.30), (-0.095, 1.30), (-0.038, 0.95)], 0.34, at=(0, -0.17, 0), bevel=0.0))
cut(vest, box('low', (0.6, 0.6, 0.2), at=(0, 0, 0.705), bevel=0))
soft(vest)
pocket = [box('pk', (0.058, 0.012, 0.046), at=(s * 0.092, pk[i] - 0.001, 0.90), rot=(0, 0, s * 33), bevel=0.005, segments=2, mat=VEST) for i, s in enumerate((-1, 1))]
vest = join('VestPart', [vest] + pocket)

scarf = ring('sc', 0.072, 0.030, 1.195, BAND, 0.95)
knot = soft(sphere('kn', (0.026, 0.02, 0.022), at=(0.0, -0.095, 1.175), sides=10, mat=BAND))
tips = [soft(tube('tp', [(0, -0.10, 1.175), (s * 0.022, -0.124, 1.135), (s * 0.036, -0.130, 1.085)], [0.010, 0.022, 0.004], sides=7, mat=BAND)) for s in (-1, 1)]
scarf = join('Scarf', [scarf, knot] + tips)

# apron and skirt
apron = blob('ap', [ball((0, -0.004, 0.92), (0.152, 0.124, 0.17)), ball((0, -0.004, 0.72), (0.175, 0.145, 0.14)), ball((0, -0.006, 0.58), (0.185, 0.160, 0.13))], res=0.026, mat=APRON)
py = front_of(apron, 0, 0.77, -0.15)
cut(apron, box('b', (0.8, 0.6, 1.2), at=(0, 0.262, 0.8), bevel=0))
cut(apron, box('b', (0.8, 0.6, 0.2), at=(0, 0, 0.42), bevel=0))
soft(apron)
straps = [soft(tube('st', [(s * 0.075, -0.112, 1.05), (s * 0.085, -0.07, 1.175), (s * 0.080, 0.0, 1.215)], 0.012, sides=6, mat=APRON)) for s in (-1, 1)]
pouch = box('pouch', (0.15, 0.022, 0.09), at=(0, py - 0.002, 0.77), bevel=0.008, segments=2, mat=APRON)
apron = join('Apron', [apron, pouch] + straps)

skirt = lathe('SkirtA', [(0.140, 0.86), (0.158, 0.80), (0.195, 0.68), (0.232, 0.54), (0.252, 0.42), (0.240, 0.415), (0.20, 0.55), (0.14, 0.78)], sides=40, mat=PANTS)


def folds(p):
    a = np.arctan2(p[:, 1], p[:, 0])
    k = np.clip((0.82 - p[:, 2]) / 0.4, 0, 1)
    w = 1 + 0.055 * k * np.sin(a * 10)
    out = p.copy()
    out[:, 0] = p[:, 0] * w
    out[:, 1] = p[:, 1] * w * 0.86
    return out


warp(skirt, folds)
soft(skirt)
hem = soft(tube('hem', [(0.250 * (1 + 0.055 * math.sin(a * 10)) * math.cos(a), 0.215 * (1 + 0.055 * math.sin(a * 10)) * math.sin(a), 0.425) for a in loop(60)], 0.011, sides=6, closed=True, mat=BAND))
skirt = join('Skirt', [skirt, hem])

# --- head --------------------------------------------------------------------
HZ = 1.47
skull = blob('skull', [ball((0, 0.012, HZ + 0.035), (0.160, 0.158, 0.152)), ball((0, -0.030, HZ - 0.055), (0.126, 0.112, 0.092)), ball((0.072, -0.065, HZ - 0.045), 0.062), ball((-0.072, -0.065, HZ - 0.045), 0.062)], res=0.022, mat=SKIN)
bpy.context.view_layer.update()
TREE = BVHTree.FromObject(skull, bpy.context.evaluated_depsgraph_get())


def face_y(x, z):
    """Front of the face at x, z."""
    hit = TREE.ray_cast(Vector((x, -1, z)), Vector((0, 1, 0)))
    return hit[0].y if hit[0] is not None else -0.05


bits = [skull, soft(sphere('nose', (0.020, 0.024, 0.018), at=(0, face_y(0, HZ - 0.035) - 0.006, HZ - 0.035), sides=14, mat=SKIN))]
for s in (-1, 1):
    bits.append(soft(sphere('ear', (0.020, 0.034, 0.042), at=(s * 0.160, 0.016, HZ - 0.012), rot=(0, s * 12, 0), sides=12, mat=SKIN)))
    bits.append(soft(sphere('chk', (0.027, 0.006, 0.017), at=(s * 0.094, face_y(s * 0.094, HZ - 0.062) + 0.0015, HZ - 0.062), rot=(0, 0, s * 36), sides=12, mat=CHEEK)))
head = join('Head', bits)

eyes, brows = [], []
WHITE_E = flat('#fbf7f2', 0.35, name='EyeWhite')
IRIS = flat('#5e3720', 0.2, name='Iris')
IRIS_L = flat('#c98f52', 0.25, name='IrisLight')
PUPIL = flat('#1d1311', 0.15, name='Pupil')
for s in (-1, 1):
    # anime eyes: a tall white, a big iris lighter toward the bottom, a dark pupil, two bright glints and a bold lash line
    ex, ez = s * 0.060, HZ + 0.002
    ey = face_y(ex, ez)
    tilt = (0, 0, s * 14)
    eyes.append(soft(sphere('wh', (0.0255, 0.0075, 0.0345), at=(ex, ey - 0.0005, ez), rot=tilt, sides=16, mat=WHITE_E)))
    eyes.append(soft(sphere('ir', (0.0215, 0.0080, 0.0310), at=(ex - s * 0.002, ey - 0.0018, ez - 0.004), rot=tilt, sides=16, mat=IRIS)))
    eyes.append(soft(sphere('il', (0.0135, 0.0060, 0.0110), at=(ex - s * 0.002, ey - 0.0042, ez - 0.0175), rot=tilt, sides=12, mat=IRIS_L)))
    eyes.append(soft(sphere('pu', (0.0105, 0.0060, 0.0155), at=(ex - s * 0.002, ey - 0.0048, ez - 0.002), rot=tilt, sides=12, mat=PUPIL)))
    eyes.append(soft(sphere('gl', (0.0080, 0.0040, 0.0095), at=(ex + s * 0.006, ey - 0.0085, ez + 0.010), sides=10, mat=GLINT)))
    eyes.append(soft(sphere('gl2', (0.0040, 0.0030, 0.0045), at=(ex - s * 0.008, ey - 0.0080, ez - 0.014), sides=8, mat=GLINT)))
    lash = [(ex - s * 0.027, ez + 0.012), (ex - s * 0.012, ez + 0.031), (ex + s * 0.008, ez + 0.034), (ex + s * 0.024, ez + 0.024), (ex + s * 0.033, ez + 0.022)]
    eyes.append(soft(tube('lash', [(x, face_y(x, z) - 0.0045, z) for x, z in lash], [0.0022, 0.0040, 0.0048, 0.0050, 0.0018], sides=6, mat=EYE)))
    bz = HZ + 0.062
    brows.append(soft(tube('br', [(s * 0.034, face_y(s * 0.034, bz) - 0.003, bz - 0.002), (s * 0.062, face_y(s * 0.062, bz + 0.006) - 0.003, bz + 0.007), (s * 0.088, face_y(s * 0.088, bz - 0.002) - 0.002, bz - 0.003)], [0.0045, 0.0075, 0.003], sides=6, mat=HAIR)))
eyes = join('Eyes', eyes)
brows = join('Brows', brows)
mz = HZ - 0.083
smile = soft(tube('Smile', [(x, face_y(x, mz + 6.5 * x * x) - 0.0015, mz + 6.5 * x * x) for x in np.linspace(-0.036, 0.036, 9)], [0.002, 0.004, 0.0052, 0.006, 0.0062, 0.006, 0.0052, 0.004, 0.002], sides=6, mat=MOUTH))
talk = soft(sphere('Talk', (0.022, 0.006, 0.019), at=(0, face_y(0, mz) - 0.001, mz), sides=12, mat=MOUTH))


# --- hair --------------------------------------------------------------------
def cap(extra=(), low=HZ - 0.02, front=1.0):
    """A soft shell of hair over the skull, with the face carved free."""
    h = blob('cap', [ball((0, 0.022, HZ + 0.045), (0.180, 0.172, 0.168))] + list(extra), res=0.024, mat=HAIR)
    cut(h, sphere('f', (0.142, 0.16, 0.140 * front), at=(0, -0.165, HZ - 0.035), sides=20))
    cut(h, box('l', (0.8, 0.8, 0.4), at=(0, 0, low - 0.2), bevel=0))
    return soft(h)


def lock(points, r):
    return soft(tube('lock', points, r, sides=8, mat=HAIR))


def bangs():
    out = []
    for x0, x1, dz in ((0.03, 0.135, 0.02), (0.015, 0.085, 0.052), (0.0, 0.03, 0.072), (-0.01, -0.06, 0.066), (-0.02, -0.135, 0.02)):
        w = abs(x1)
        out.append(lock([(x0, -0.02, HZ + 0.212), (x0 + (x1 - x0) * 0.4, -0.125, HZ + 0.175), (x1 * 0.92, -0.170 + w * 0.25, HZ + 0.115), (x1 * 1.08, -0.160 + w * 0.42, HZ + dz)], [0.045, 0.052, 0.042, 0.0]))
    return out


short = cap(low=HZ - 0.035)
sl = [lock([(0.02, 0.0, HZ + 0.20), (-0.04, -0.10, HZ + 0.185), (-0.10, -0.155, HZ + 0.125), (-0.125, -0.150, HZ + 0.075)], [0.05, 0.055, 0.042, 0.0]),
      lock([(0.06, 0.0, HZ + 0.20), (0.03, -0.12, HZ + 0.18), (-0.02, -0.175, HZ + 0.130), (-0.05, -0.176, HZ + 0.088)], [0.05, 0.055, 0.040, 0.0]),
      lock([(0.06, 0.02, HZ + 0.20), (0.09, -0.10, HZ + 0.165), (0.11, -0.145, HZ + 0.115), (0.10, -0.155, HZ + 0.078)], [0.05, 0.052, 0.036, 0.0]),
      lock([(0.0, 0.05, HZ + 0.20), (0.03, 0.07, HZ + 0.235), (0.07, 0.06, HZ + 0.245)], [0.05, 0.034, 0.0]),
      lock([(-0.04, 0.10, HZ + 0.17), (-0.06, 0.15, HZ + 0.195), (-0.09, 0.17, HZ + 0.19)], [0.05, 0.034, 0.0])]
for s in (-1, 1):
    sl.append(lock([(s * 0.165, -0.04, HZ + 0.07), (s * 0.172, -0.055, HZ + 0.01), (s * 0.160, -0.062, HZ - 0.035)], [0.026, 0.026, 0.0]))
short = join('HairShort', [short] + sl)

lng = cap(low=HZ - 0.05)
tail = lock([(0, 0.165, HZ + 0.10), (0, 0.245, HZ + 0.085), (0.01, 0.275, HZ - 0.02), (0.015, 0.250, HZ - 0.15), (0.03, 0.225, HZ - 0.24)], [0.04, 0.066, 0.070, 0.054, 0.0])
tie = soft(tube('tie', [(0.032 * math.cos(a), 0.196, HZ + 0.098 + 0.032 * math.sin(a)) for a in loop(10)], 0.014, sides=7, closed=True, mat=BAND))
side = [lock([(s * 0.155, -0.075, HZ + 0.09), (s * 0.172, -0.075, HZ + 0.0), (s * 0.158, -0.072, HZ - 0.085)], [0.028, 0.028, 0.0]) for s in (-1, 1)]
lng = join('HairLong', [lng, tail, tie] + side + bangs())

bob = cap(extra=[ball((0, 0.055, HZ - 0.045), (0.178, 0.135, 0.13)), ball((0.125, 0.0, HZ - 0.07), (0.062, 0.095, 0.09)), ball((-0.125, 0.0, HZ - 0.07), (0.062, 0.095, 0.09))], low=HZ - 0.15)
bob = join('HairBob', [bob] + bangs())

br = cap(low=HZ - 0.05)
bl = []
for s in (-1, 1):
    pts = [(s * 0.150, 0.06, HZ - 0.03), (s * 0.168, 0.02, HZ - 0.12), (s * 0.160, -0.045, HZ - 0.20), (s * 0.135, -0.105, HZ - 0.28), (s * 0.120, -0.125, HZ - 0.35)]
    for k in range(8):
        t = k / 8 * 4
        i = int(t)
        f = t - i
        p = [pts[i][j] * (1 - f) + pts[i + 1][j] * f for j in range(3)]
        bl.append(soft(sphere('b', (0.034 - k * 0.0016, 0.031 - k * 0.0015, 0.030), at=tuple(p), rot=(0, (25 if k % 2 else -25), 0), sides=10, mat=HAIR)))
    bl.append(soft(sphere('t', (0.022, 0.022, 0.013), at=(s * 0.122, -0.122, HZ - 0.345), sides=10, mat=BAND)))
    bl.append(lock([(s * 0.122, -0.122, HZ - 0.345), (s * 0.118, -0.128, HZ - 0.375), (s * 0.114, -0.128, HZ - 0.41)], [0.018, 0.024, 0.0]))
braids = join('HairBraids', [br] + bl + bangs())

bun = cap(low=HZ - 0.045)
bn = soft(sphere('bn', (0.078, 0.07, 0.072), at=(0, 0.155, HZ + 0.165), sides=14, mat=HAIR))
bun = join('HairBun', [bun, bn] + [lock([(s * 0.155, -0.075, HZ + 0.09), (s * 0.170, -0.075, HZ + 0.01), (s * 0.160, -0.07, HZ - 0.05)], [0.026, 0.024, 0.0]) for s in (-1, 1)]
           + [lock([(0.0, -0.02, HZ + 0.212), (s * 0.06, -0.12, HZ + 0.175), (s * 0.125, -0.13, HZ + 0.10), (s * 0.155, -0.09, HZ + 0.03)], [0.045, 0.052, 0.04, 0.0]) for s in (-1, 1)])

beard = blob('bd', [ball((0, -0.062, HZ - 0.098), (0.118, 0.092, 0.082)), ball((0.10, -0.02, HZ - 0.05), (0.052, 0.07, 0.075)), ball((-0.10, -0.02, HZ - 0.05), (0.052, 0.07, 0.075)), ball((0, -0.08, HZ - 0.155), (0.07, 0.06, 0.05))], res=0.022, mat=HAIR)
cut(beard, sphere('f', (0.088, 0.14, 0.072), at=(0, -0.165, HZ - 0.030), sides=18))
soft(beard)
must = [lock([(s * 0.003, face_y(0, HZ - 0.06) - 0.012, HZ - 0.060), (s * 0.034, face_y(0.034, HZ - 0.064) - 0.010, HZ - 0.066), (s * 0.066, face_y(0.066, HZ - 0.07) - 0.004, HZ - 0.062)], [0.013, 0.016, 0.0]) for s in (-1, 1)]
beard = join('Beard', [beard] + must)
must2 = join('Moustache', [lock([(s * 0.003, face_y(0, HZ - 0.06) - 0.012, HZ - 0.058), (s * 0.034, face_y(0.034, HZ - 0.064) - 0.011, HZ - 0.066), (s * 0.074, face_y(0.07, HZ - 0.06) - 0.006, HZ - 0.052)], [0.015, 0.019, 0.0]) for s in (-1, 1)])

gl = []
for s in (-1, 1):
    gy = face_y(s * 0.06, HZ) - 0.016
    gl.append(soft(tube('gr', [(s * 0.060 + 0.036 * math.cos(a), gy + 0.18 * max(s * 0.036 * math.cos(a), 0), HZ + 0.002 + 0.035 * math.sin(a)) for a in loop(16)], 0.0045, sides=6, closed=True, mat=RIM)))
    gl.append(soft(tube('ga', [(s * 0.096, gy + 0.008, HZ + 0.008), (s * 0.160, -0.06, HZ + 0.014), (s * 0.172, 0.02, HZ + 0.006)], 0.004, sides=5, mat=RIM)))
gl.append(soft(tube('gb', [(-0.024, gy, HZ + 0.008), (0, gy - 0.005, HZ + 0.013), (0.024, gy, HZ + 0.008)], 0.0045, sides=5, mat=RIM)))
glasses = join('Glasses', gl)


# --- headwear ----------------------------------------------------------------
def brim(p):
    out = p.copy()
    r = np.hypot(p[:, 0], p[:, 1])
    k = np.clip((r - 0.19) / 0.16, 0, 1) ** 2
    out[:, 2] += k * (0.045 * (p[:, 0] / np.maximum(r, 1e-4)) ** 2 - 0.022)
    return out


H0 = HZ + 0.118
hat = join('Hat', [lathe('brim', [(0.0, H0 + 0.004), (0.190, H0), (0.27, H0 - 0.004), (0.335, H0 - 0.002), (0.345, H0 + 0.007), (0.335, H0 + 0.016), (0.27, H0 + 0.014), (0.195, H0 + 0.020), (0.0, H0 + 0.02)], sides=36, mat=HAT),
                   lathe('crown', [(0.196, H0 + 0.010), (0.192, H0 + 0.06), (0.180, H0 + 0.115), (0.150, H0 + 0.150), (0.09, H0 + 0.160), (0.0, H0 + 0.148)], sides=30, mat=HAT),
                   lathe('bandh', [(0.200, H0 + 0.014), (0.204, H0 + 0.020), (0.200, H0 + 0.054), (0.190, H0 + 0.058), (0.190, H0 + 0.014)], sides=30, mat=BAND)])
warp(hat, brim)
shade(hat, 60)

helmet = blob('hm', [ball((0, 0.010, HZ + 0.065), (0.202, 0.205, 0.175))], res=0.026, mat=BAND)
cut(helmet, box('b', (0.8, 0.8, 0.4), at=(0, 0, HZ + 0.062 - 0.2), bevel=0))
shade(helmet, 60)
peak = soft(sphere('pk', (0.120, 0.105, 0.014), at=(0, -0.175, HZ + 0.078), sides=20, mat=BAND))
strap = [soft(tube('hs', [(s * 0.188, -0.01, HZ + 0.06), (s * 0.170, -0.045, HZ - 0.05), (s * 0.09, -0.08, HZ - 0.135), (0, -0.095, HZ - 0.15)], 0.008, sides=6, mat=BOOT)) for s in (-1, 1)]
helmet = join('Helmet', [helmet, peak, soft(sphere('kn', (0.018, 0.018, 0.012), at=(0, 0.01, HZ + 0.24), sides=10, mat=BAND))] + strap)

capa = blob('flatcap', [ball((0, 0.02, HZ + 0.135), (0.205, 0.200, 0.085)), ball((0, -0.10, HZ + 0.125), (0.165, 0.11, 0.06))], res=0.024, mat=HAT)
capa = join('Cap', [soft(capa), soft(sphere('cp', (0.125, 0.080, 0.013), at=(0, -0.185, HZ + 0.098), sides=20, mat=HAT)), soft(sphere('cb', (0.016, 0.016, 0.010), at=(0, 0.03, HZ + 0.222), sides=10, mat=HAT))])

# --- limbs -------------------------------------------------------------------
limbs = []
for s, side_ in ((1, 'L'), (-1, 'R')):
    x = s * 0.196
    ua = blob('ua', limb([(s * 0.168, 0.002, 1.128), (x, 0, 1.05), (x, 0, 0.955)], [0.060, 0.056, 0.050]), res=0.022, mat=SHIRT)
    cuff = soft(tube('cf', [(x + 0.050 * math.cos(a), 0.052 * math.sin(a), 0.936) for a in loop(12)], 0.013, sides=7, closed=True, mat=SHIRT))
    ua = join('Arm' + side_, [ua, cuff])
    fa = blob('Arm' + side_ + '2', list(limb([(x, 0, 0.955), (x, -0.004, 0.86), (x, -0.006, 0.795)], [0.041, 0.038, 0.030])) + [ball((x, -0.010, 0.735), (0.030, 0.040, 0.048)), ball((x - s * 0.010, -0.018, 0.700), (0.024, 0.032, 0.030)),
              ball((x - s * 0.022, -0.046, 0.745), (0.014, 0.018, 0.026))], res=0.015, mat=SKIN)
    lx = s * 0.082
    ul = blob('Leg' + side_, limb([(lx, 0, 0.70), (lx, -0.002, 0.55), (lx, 0, 0.40)], [0.084, 0.076, 0.066]), res=0.024, mat=PANTS)
    ll = blob('ll', limb([(lx, 0, 0.40), (lx, 0.004, 0.30), (lx, 0.004, 0.235)], [0.066, 0.063, 0.060]), res=0.024, mat=PANTS)
    boot = blob('bt', list(limb([(lx, 0.006, 0.255), (lx, 0.006, 0.12)], [0.064, 0.058])) + [ball((lx, -0.010, 0.072), (0.056, 0.090, 0.055)), ball((lx, -0.075, 0.058), (0.056, 0.072, 0.045))], res=0.02, mat=BOOT)
    top_ = soft(tube('tp', [(lx + 0.064 * math.cos(a), 0.006 + 0.064 * math.sin(a), 0.268) for a in loop(14)], 0.014, sides=7, closed=True, mat=BOOT))
    sole = box('so', (0.104, 0.222, 0.026), at=(lx, -0.034, 0.016), bevel=0.010, segments=2, mat=SOLE)
    ll = join('Leg' + side_ + '2', [ll, boot, top_, sole])
    limbs.append((s, ua, fa, ul, ll))

# --- chibi proportions ----------------------------------------------------------
# A big head on a short, round body. The shapes above are bent into it here, so every part
# keeps its name and joint and the game turns them as before.
HP = (0, 0.005, 1.27)
GROW = 1.12                  # the whole figure stands a little larger in the compact valley
FOOT = 0.12                  # boots keep most of their height
LEG_TOP = 0.47               # the hip joint, from 0.74
LEGK = (LEG_TOP - FOOT * 0.9) / (HIP - FOOT)
BODYK = 0.80
HEADK = 1.62
WIDE = 1.10
HEAD_LOW = 1.31              # this height of the head lands on the top of the neck


def fz(z):
    z = np.asarray(z, dtype=float)
    return np.where(z < FOOT, z * 0.9, np.where(z < HIP, FOOT * 0.9 + (z - FOOT) * LEGK, LEG_TOP + (z - HIP) * BODYK))


def arm_z(z):
    return LEG_TOP + (np.asarray(z, dtype=float) - HIP) * BODYK


NZ = float(fz(HEAD_LOW))


def body_fn(p):
    q = p.copy()
    q[:, 0] *= WIDE
    q[:, 1] *= WIDE
    q[:, 2] = fz(p[:, 2])
    return q * GROW


def limb_fn(cx, k, zf):
    def f(p):
        q = p.copy()
        q[:, 0] = cx * WIDE + (p[:, 0] - cx) * k
        q[:, 1] = p[:, 1] * k
        q[:, 2] = zf(p[:, 2])
        return q * GROW
    return f


def head_fn(p):
    q = (p - np.array([0.0, 0.005, HEAD_LOW])) * HEADK
    q[:, 1] += 0.005
    q[:, 2] += NZ
    return q * GROW


def big_eyes(p):
    """Rounder, larger eyes before the head grows."""
    q = p.copy()
    for s in (-1, 1):
        on = (p[:, 0] * s) > 0
        c = np.array([s * 0.060, HZ + 0.004])
        q[on, 0] = c[0] + (p[on, 0] - c[0]) * 1.28
        q[on, 2] = c[1] + (p[on, 2] - c[1]) * 1.32
    return q


def at(fn, pt):
    return tuple(float(v) for v in fn(np.array([pt], dtype=float))[0])


warp(eyes, big_eyes)
for o in (hips, torso, vest, scarf, apron, skirt):
    warp(o, body_fn)
for o in (head, eyes, brows, smile, talk, short, lng, bob, braids, bun, beard, must2, glasses, hat, helmet, capa):
    warp(o, head_fn)
for s, ua, fa, ul, ll in limbs:
    arm = limb_fn(s * 0.196, 1.14, arm_z)
    leg = limb_fn(s * 0.082, 1.16, fz)
    warp(ua, arm)
    warp(fa, arm)
    warp(ul, leg)
    warp(ll, leg)

part(hips, at(body_fn, (0, 0, HIP)))
part(torso, at(body_fn, (0, 0, 0.79)), hips)
for o in (vest, scarf, apron):
    part(o, at(body_fn, (0, 0, 0.79)), torso)
part(skirt, at(body_fn, (0, 0, 0.80)), hips)
part(head, at(head_fn, HP), torso)
part(eyes, at(head_fn, (0, -0.14, HZ + 0.004)), head)
part(brows, at(head_fn, (0, -0.14, HZ + 0.056)), head)
part(smile, at(head_fn, (0, -0.14, mz)), head)
part(talk, at(head_fn, (0, -0.14, mz)), head)
for h in (short, lng, bob, braids, bun, beard, must2, glasses, hat, helmet, capa):
    part(h, at(head_fn, HP), head)
for s, ua, fa, ul, ll in limbs:
    arm = limb_fn(s * 0.196, 1.14, arm_z)
    leg = limb_fn(s * 0.082, 1.16, fz)
    part(ua, at(arm, (s * 0.172, 0, 1.115)), torso)
    part(fa, at(arm, (s * 0.196, 0, 0.945)), ua)
    part(ul, at(leg, (s * 0.082, 0, 0.70)), hips)
    part(ll, at(leg, (s * 0.082, 0, 0.40)), ul)
empty('HandR', at(limb_fn(-0.196, 1.14, arm_z), (-0.196, -0.02, 0.72)), limbs[1][2])
