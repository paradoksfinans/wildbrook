from style import *

options(cull=False)
_loft = loft


def loft(name, rings, sides=10, mat=None, arc=None, grow=1.0, cap=True, x=0.0):
    """Soft: every ring shape is rounded once."""
    ob = _loft(name, rings, sides, mat, arc, grow * 1.045, cap, x, False)
    smooth(ob, 1)
    return shade(ob, 180)


def facet(ob):
    return shade(ob, 180)


COAT = flat('#9a5a33', 0.75, name='Coat')
MANE = flat('#3a2418', 0.85, name='Mane')
LEG = flat('#9a5a33', 0.75, name='Leg')
SOCK = flat('#f2ece0', 0.8, name='Sock')
HOOF = flat('#4b4038', 0.6, name='Hoof')
MUZ = flat('#6b4636', 0.8, name='Muzzle')
EYE = flat('#1d1512', 0.15, name='Eye')
GLINT = flat('#ffffff', 0.2, name='Glint')
BLAZE = flat('#f6f1e6', 0.8, name='BlazeMat')
LEATHER = flat('#6a3d22', 0.55, name='Leather')
CLOTH = flat('#e8734f', 0.9, name='Cloth')

BODY = [(0.84, 1.24, 0.09, 0.13), (0.76, 1.23, 0.21, 0.25), (0.58, 1.24, 0.285, 0.31), (0.32, 1.20, 0.285, 0.295),
        (0.05, 1.16, 0.30, 0.305), (-0.22, 1.16, 0.295, 0.325), (-0.46, 1.20, 0.265, 0.33), (-0.64, 1.23, 0.21, 0.27), (-0.75, 1.24, 0.11, 0.15)]
body = loft('Body', BODY, 12, COAT)

# neck with mane
neck = loft('NeckA', [(-0.40, 1.22, 0.19, 0.27), (-0.60, 1.42, 0.165, 0.25), (-0.77, 1.64, 0.13, 0.205), (-0.90, 1.85, 0.105, 0.16), (-0.97, 2.0, 0.085, 0.12)], 10, COAT)
crest = [(-0.36, 1.53), (-0.48, 1.65), (-0.60, 1.78), (-0.71, 1.91), (-0.80, 2.02), (-0.88, 2.10)]
tufts_ = [tube('crest', [(0, y + 0.015, z - 0.01) for y, z in crest], [0.03, 0.055, 0.062, 0.062, 0.055, 0.03], sides=10, mat=MANE)]
for i, (y, z) in enumerate(crest):
    l = [0.22, 0.30, 0.34, 0.34, 0.30, 0.22][i]
    tufts_.append(tube('tuft', [(0.0, y, z), (0.10, y + 0.015, z - 0.05), (0.165, y + 0.05, z - l * 0.6), (0.17, y + 0.085, z - l)], [0.05, 0.068, 0.058, 0.0], sides=8, mat=MANE))
neck = join('Neck', [neck] + [facet(t) for t in tufts_])

HEAD = [(-0.90, 2.02, 0.075, 0.095), (-0.98, 2.02, 0.115, 0.145), (-1.09, 1.935, 0.122, 0.155), (-1.22, 1.80, 0.095, 0.12),
        (-1.35, 1.655, 0.076, 0.088), (-1.44, 1.555, 0.08, 0.086), (-1.50, 1.49, 0.055, 0.055)]
head = loft('HeadA', HEAD, 12, COAT)
paint(head, MUZ, where=lambda p, n: p[:, 1] < -1.385)
bits = [head]
for s in (-1, 1):
    bits.append(sphere('eye', (0.020, 0.040, 0.043), at=(s * 0.116, -1.075, 1.965), sides=14, mat=EYE))
    bits.append(sphere('glint', 0.0115, at=(s * 0.133, -1.090, 1.982), sides=6, mat=GLINT))
    bits.append(sphere('nostril', (0.012, 0.018, 0.02), at=(s * 0.058, -1.475, 1.545), sides=8, mat=EYE))
bits.append(facet(tube('forelock', [(0, -0.90, 2.15), (0.01, -1.02, 2.17), (0.025, -1.13, 2.07), (0.03, -1.17, 1.96)], [0.05, 0.06, 0.045, 0.0], sides=8, mat=MANE)))
head = join('Head', bits)

ears = []
for s, nm in ((1, 'EarL'), (-1, 'EarR')):
    e = loft(nm, [(-0.935, 2.10, 0.034, 0.028), (-0.945, 2.17, 0.042, 0.03), (-0.965, 2.25, 0.026, 0.018), (-0.975, 2.29, 0.004, 0.004)], 6, COAT, x=s * 0.065)
    ears.append(e)

blaze = loft('Blaze', HEAD[1:6], 2, BLAZE, arc=(62, 118), grow=1.05)

tail = facet(tube('Tail', [(0, 0.80, 1.36), (0, 0.90, 1.36), (0, 0.98, 1.24), (0, 1.00, 1.08), (0, 1.00, 1.00)], [0.045, 0.06, 0.082, 0.084, 0.045], sides=10, mat=MANE))
tail2 = facet(tube('Tail2', [(0, 0.985, 1.16), (0, 0.995, 1.09), (0, 1.00, 0.88), (0, 0.97, 0.66), (0, 0.95, 0.48)], [0.055, 0.100, 0.115, 0.085, 0.0], sides=10, mat=MANE))

parts = []
for s, side in ((1, 'L'), (-1, 'R')):
    fu = loft('LegF' + side, [(-0.46, 1.20, 0.10, 0.17), (-0.48, 1.0, 0.095, 0.125), (-0.49, 0.78, 0.072, 0.085), (-0.49, 0.60, 0.058, 0.066), (-0.49, 0.54, 0.055, 0.06)], 8, COAT, x=s * 0.165)
    fl = loft('fl', [(-0.49, 0.63, 0.050, 0.056), (-0.495, 0.57, 0.060, 0.066), (-0.49, 0.48, 0.045, 0.052), (-0.485, 0.30, 0.040, 0.046), (-0.485, 0.19, 0.051, 0.057), (-0.505, 0.11, 0.047, 0.052), (-0.515, 0.085, 0.056, 0.062)], 8, LEG, x=s * 0.165)
    paint(fl, SOCK, where=lambda p, n: p[:, 2] < 0.36)
    fh = _loft('fh', [(-0.512, 0.095, 0.056, 0.062), (-0.53, 0.012, 0.072, 0.085)], 8, HOOF, x=s * 0.165)
    fl = join('LegF' + side + '2', [fl, fh])
    bu = loft('LegB' + side, [(0.50, 1.30, 0.10, 0.20), (0.53, 1.10, 0.13, 0.215), (0.55, 0.90, 0.10, 0.155), (0.62, 0.72, 0.066, 0.092), (0.665, 0.60, 0.055, 0.07)], 8, COAT, x=s * 0.165)
    bl = loft('bl', [(0.675, 0.67, 0.045, 0.055), (0.675, 0.60, 0.058, 0.074), (0.655, 0.49, 0.046, 0.056), (0.63, 0.31, 0.042, 0.048), (0.61, 0.19, 0.052, 0.059), (0.585, 0.11, 0.048, 0.053), (0.575, 0.085, 0.057, 0.063)], 8, LEG, x=s * 0.165)
    paint(bl, SOCK, where=lambda p, n: p[:, 2] < 0.36)
    bh = _loft('bh', [(0.578, 0.095, 0.057, 0.063), (0.56, 0.012, 0.072, 0.085)], 8, HOOF, x=s * 0.165)
    bl = join('LegB' + side + '2', [bl, bh])
    parts.append((s, fu, fl, bu, bl))

# tack
cloth = loft('cl', [BODY[3], BODY[4], BODY[5], (-0.36, 1.18, 0.285, 0.328)], 8, CLOTH, arc=(-8, 188), grow=1.06)
seat = loft('seat', [(0.24, 1.60, 0.12, 0.05), (0.18, 1.545, 0.17, 0.075), (0.02, 1.50, 0.16, 0.07), (-0.14, 1.52, 0.14, 0.07), (-0.22, 1.59, 0.07, 0.05)], 10, LEATHER)
flaps = []
for s in (1, -1):
    flaps.append(box('flap', (0.03, 0.24, 0.30), at=(s * 0.322, -0.02, 1.31), rot=(0, s * -8, 0), mat=LEATHER))
    flaps.append(tube('strap', [(s * 0.335, -0.03, 1.1), (s * 0.34, -0.03, 0.86)], 0.012, sides=8, mat=LEATHER))
    flaps.append(box('stirrup', (0.10, 0.06, 0.02), at=(s * 0.34, -0.03, 0.85), mat=flat('#c9ced2', 0.3, 0.6, name='Metal')))
girth = _loft('girth', [(0.02, 1.165, 0.30, 0.31), (-0.08, 1.165, 0.30, 0.315)], 12, LEATHER, grow=1.065, cap=False)
saddle = join('Saddle', [cloth, seat, girth] + flaps)

br = []
def band(a, b, g=1.05):
    r = [HEAD[a][k] * (1 - b) + HEAD[a + 1][k] * b for k in range(4)]
    r2 = [HEAD[a][k] * (1 - b - 0.16) + HEAD[a + 1][k] * (b + 0.16) for k in range(4)]
    return _loft('band', [tuple(r), tuple(r2)], 12, LEATHER, grow=g * 1.03, cap=False)
br.append(band(1, 0.05))
br.append(band(3, 0.55))
for s in (1, -1):
    br.append(tube('cheek', [(s * 0.122, -0.99, 1.99), (s * 0.128, -1.12, 1.87), (s * 0.095, -1.29, 1.69), (s * 0.085, -1.40, 1.56)], 0.011, sides=8, mat=LEATHER))
bridle = join('Bridle', br)

# --- pony proportions -------------------------------------------------------------
# Short sturdy legs, a round barrel, a short thick neck and a big friendly head. The horse above
# is bent into the pony here, so every part keeps its name and joint.
BODY_Z = 0.80                # middle of the barrel, from 1.2
LEG_Z = (BODY_Z - 0.1) / 1.1


def body_fn(p):
    q = p.copy()
    q[:, 0] *= 1.14
    q[:, 1] *= 0.86
    q[:, 2] = BODY_Z + (p[:, 2] - 1.2) * 1.06
    return q


def leg_fn(cy):
    def f(p):
        q = p.copy()
        sx = np.sign(p[:, 0].mean())
        q[:, 0] = sx * 0.165 * 1.14 + (p[:, 0] - sx * 0.165) * 1.22
        q[:, 1] = cy * 0.86 + (p[:, 1] - cy) * 1.22
        q[:, 2] = np.where(p[:, 2] < 0.1, p[:, 2], 0.1 + (p[:, 2] - 0.1) * LEG_Z)
        return q
    return f


def one(fn, pt):
    return tuple(float(v) for v in fn(np.array([pt], dtype=float))[0])


N0 = np.array([0.0, -0.48, 1.32])
N0_ = np.array(one(body_fn, N0))
H0 = np.array([0.0, -0.95, 2.0])
AXIS = (H0 - N0)[1:] / np.linalg.norm((H0 - N0)[1:])


def neck_fn(p):
    v = p[:, 1:] - N0[1:]
    along = v @ AXIS
    perp = v - np.outer(along, AXIS)
    w = np.outer(along * 0.66, AXIS) + perp * 1.14
    q = p.copy()
    q[:, 0] = p[:, 0] * 1.16
    q[:, 1:] = N0_[1:] + w
    return q


H0_ = np.array(one(neck_fn, H0))


FACE = np.array([-0.55, -0.51]) / np.linalg.norm([-0.55, -0.51])   # forehead to muzzle


def head_fn(p):
    """A big round head with a short muzzle."""
    v = p[:, 1:] - H0[1:]
    along = v @ FACE
    perp = v - np.outer(along, FACE)
    q = p.copy()
    q[:, 0] = p[:, 0] * 1.4
    q[:, 1:] = H0_[1:] + np.outer(along * 0.98, FACE) + perp * 1.4
    return q


T0 = np.array([0.0, 0.80, 1.36])
T0_ = np.array(one(body_fn, T0))


def tail_fn(p):
    return T0_ + (p - T0) * 0.86


warp(body, body_fn)
warp(saddle, body_fn)
warp(neck, neck_fn)
for o in [head, blaze, bridle] + ears:
    warp(o, head_fn)
warp(tail, tail_fn)
warp(tail2, tail_fn)
for s, fu, fl, bu, bl in parts:
    warp(fu, leg_fn(-0.48))
    warp(fl, leg_fn(-0.48))
    warp(bu, leg_fn(0.60))
    warp(bl, leg_fn(0.60))

part(body, one(body_fn, (0, 0, 1.2)))
part(neck, tuple(N0_), body)
part(head, tuple(H0_), neck)
part(blaze, tuple(H0_), head)
part(bridle, tuple(H0_), head)
part(ears[0], one(head_fn, (0.065, -0.935, 2.10)), head)
part(ears[1], one(head_fn, (-0.065, -0.935, 2.10)), head)
part(tail, tuple(T0_), body)
part(tail2, one(tail_fn, (0, 1.0, 1.07)), tail)
part(saddle, one(body_fn, (0, 0, 1.2)), body)
for s, fu, fl, bu, bl in parts:
    part(fu, one(leg_fn(-0.48), (s * 0.165, -0.47, 1.12)), body)
    part(fl, one(leg_fn(-0.48), (s * 0.165, -0.49, 0.58)), fu)
    part(bu, one(leg_fn(0.60), (s * 0.165, 0.53, 1.14)), body)
    part(bl, one(leg_fn(0.60), (s * 0.165, 0.67, 0.62)), bu)
empty('Seat', one(body_fn, (0, 0.02, 1.58)), body)
empty('Mouth', one(head_fn, (0, -1.50, 1.48)), head)
