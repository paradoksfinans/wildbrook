from style import *

SKIN = flat('#e8b48c', 0.8, name='Skin')
SHIRT = flat('#4f8fb0', 0.9, name='Shirt')
VEST = flat('#8a5a36', 0.85, name='Vest')
PANTS = flat('#55607a', 0.9, name='Pants')
BOOT = flat('#5a3a26', 0.7, name='Boots')
HAIR = flat('#6b4128', 0.85, name='Hair')
HAT = flat('#d9b26a', 0.9, name='Hat')
BAND = flat('#e8734f', 0.9, name='Band')
EYE = flat('#2a1c18', 0.2, name='Eye')
CHEEK = flat('#e0946f', 0.9, name='Cheek')

# torso, narrow at the waist: rings (y, z, half width, half depth)
torso = loft('TorsoA', [(0.0, 0.90, 0.145, 0.10), (0.0, 1.02, 0.135, 0.095), (-0.005, 1.16, 0.155, 0.11), (-0.005, 1.28, 0.185, 0.115), (0.0, 1.365, 0.178, 0.095), (0.005, 1.42, 0.075, 0.068)], 12, SHIRT)
vest = loft('vest', [(0.0, 0.93, 0.145, 0.102), (0.0, 1.02, 0.135, 0.095), (-0.005, 1.16, 0.155, 0.11), (-0.005, 1.28, 0.185, 0.115), (0.0, 1.345, 0.180, 0.10)], 10, VEST, arc=(-60, 240), grow=1.10)
belt = cylinder('belt', 0.152, 0.045, at=(0, 0, 0.945), sides=12, mat=BOOT)
belt.scale = (1, 0.72, 1)
neck = cylinder('neck', 0.05, 0.12, at=(0, 0.005, 1.45), sides=8, mat=SKIN)
scarf = facet(tube('scarf', [(0.075 * math.cos(a), 0.072 * math.sin(a), 1.425) for a in np.linspace(0, math.tau, 11)[:-1]], 0.026, sides=6, closed=True, mat=BAND))
torso = join('Torso', [torso, vest, belt, neck, scarf])
hips = loft('Hips', [(0.0, 0.80, 0.135, 0.10), (0.0, 0.87, 0.15, 0.105), (0.0, 0.94, 0.14, 0.098)], 12, PANTS)

# head: a soft faceted egg with a small nose
head = lump('HeadA', (0.235, 0.25, 0.285), (0, -0.005, 1.625), seed=3, mat=SKIN, sub=2, amount=0.0)
bits = [head, lump('nose', (0.035, 0.05, 0.045), (0, -0.128, 1.61), mat=SKIN, sub=1, amount=0)]
for s in (-1, 1):
    bits.append(sphere('eye', (0.013, 0.009, 0.02), at=(s * 0.047, -0.117, 1.642), sides=8, mat=EYE))
    bits.append(box('brow', (0.042, 0.012, 0.009), at=(s * 0.048, -0.118, 1.682), rot=(0, s * 6, 0), mat=HAIR))
    bits.append(sphere('cheek', (0.02, 0.006, 0.014), at=(s * 0.066, -0.104, 1.598), sides=8, mat=CHEEK))
    bits.append(lump('ear', (0.03, 0.045, 0.06), (s * 0.118, 0.005, 1.62), mat=SKIN, sub=1, amount=0))
bits.append(tube('smile', [(-0.03, -0.112, 1.563), (-0.012, -0.12, 1.556), (0.012, -0.12, 1.556), (0.03, -0.112, 1.563)], 0.005, sides=4, mat=EYE))
head = join('Head', bits)


def cap(name, low, seed):
    """Hair as a shell over the skull, open at the face."""
    o = lump(name, (0.275, 0.285, 0.30), (0, 0.012, 1.645), seed=seed, mat=HAIR, sub=2, amount=0.03)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    kill = [f for f in bm.faces if (f.calc_center_median().y < -0.03 and f.calc_center_median().z < 1.70) or f.calc_center_median().z < low]
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    bm.to_mesh(o.data)
    bm.free()
    return o


short = cap('HairShort', 1.60, 4)
fringe = facet(tube('fr', [(-0.10, -0.085, 1.72), (0.0, -0.125, 1.745), (0.10, -0.08, 1.715)], [0.02, 0.035, 0.018], sides=5, mat=HAIR))
short = join('HairShort', [short, fringe])
lng = cap('HairLong', 1.55, 7)
tailh = facet(tube('pony', [(0, 0.13, 1.68), (0, 0.20, 1.64), (0, 0.20, 1.50), (0, 0.165, 1.36)], [0.035, 0.055, 0.05, 0.0], sides=6, mat=HAIR))
fr2 = facet(tube('fr', [(0.11, -0.07, 1.66), (0.07, -0.115, 1.73), (-0.05, -0.12, 1.75), (-0.115, -0.06, 1.65)], [0.012, 0.032, 0.032, 0.012], sides=5, mat=HAIR))
lng = join('HairLong', [lng, tailh, fr2])

hat = join('Hat', [facet(lathe('brim', [(0, 1.735), (0.25, 1.725), (0.262, 1.742), (0.15, 1.765), (0, 1.765)], sides=14, mat=HAT)),
                   facet(lathe('crown', [(0.146, 1.74), (0.135, 1.83), (0.10, 1.875), (0, 1.885)], sides=12, mat=HAT)),
                   facet(lathe('bandh', [(0.149, 1.755), (0.146, 1.79), (0.135, 1.79), (0.135, 1.755), (0.149, 1.755)], sides=12, mat=BAND))])
helmet = lump('Helmet', (0.30, 0.32, 0.31), (0, 0.005, 1.655), mat=BAND, sub=2, amount=0)
bm = bmesh.new()
bm.from_mesh(helmet.data)
bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.calc_center_median().z < 1.665], context='FACES')
bm.to_mesh(helmet.data)
bm.free()
helmet = join('Helmet', [helmet, facet(box('peak', (0.19, 0.10, 0.014), at=(0, -0.175, 1.685), rot=(8, 0, 0), mat=BAND))])

limbs = []
for s, side in ((1, 'L'), (-1, 'R')):
    ua = loft('Arm' + side, [(0.0, 1.395, 0.026, 0.03), (0.0, 1.365, 0.054, 0.058), (0.0, 1.29, 0.060, 0.064), (0.0, 1.16, 0.045, 0.048), (0.0, 1.09, 0.042, 0.045)], 8, SHIRT, x=s * 0.205)
    fa = loft('fa', [(0.0, 1.12, 0.043, 0.046), (0.0, 1.0, 0.037, 0.04), (0.0, 0.90, 0.032, 0.034)], 8, SHIRT, x=s * 0.205)
    hand = lump('hand', (0.06, 0.075, 0.10), (s * 0.205, -0.004, 0.855), mat=SKIN, sub=1, amount=0)
    fa = join('Arm' + side + '2', [fa, hand])
    ul = loft('Leg' + side, [(0.0, 0.87, 0.075, 0.09), (0.0, 0.70, 0.073, 0.082), (0.0, 0.52, 0.058, 0.064), (0.0, 0.45, 0.054, 0.06)], 8, PANTS, x=s * 0.078)
    ll = loft('ll', [(0.0, 0.49, 0.054, 0.06), (0.0, 0.40, 0.056, 0.062), (0.0, 0.36, 0.052, 0.058)], 8, PANTS, x=s * 0.078)
    bt = loft('bt', [(0.0, 0.37, 0.062, 0.068), (0.0, 0.22, 0.056, 0.062), (0.0, 0.08, 0.052, 0.06), (0.0, 0.03, 0.054, 0.064)], 8, BOOT, x=s * 0.078)
    ft = box('ft', (0.105, 0.235, 0.075), at=(s * 0.078, -0.045, 0.038), bevel=0.022, mat=BOOT)
    ll = join('Leg' + side + '2', [ll, bt, facet(ft)])
    limbs.append((s, ua, fa, ul, ll))

def big(p):
    c = np.array([0, 0.005, 1.46])
    return c + (p - c) * 1.17


for ob in (head, short, lng, hat, helmet):
    warp(ob, big)
part(hips, (0, 0, 0.88))
part(torso, (0, 0, 0.93), hips)
part(head, (0, 0.005, 1.48), torso)
for h in (short, lng, hat, helmet):
    part(h, (0, 0.005, 1.48), head)
for s, ua, fa, ul, ll in limbs:
    part(ua, (s * 0.195, 0, 1.345), torso)
    part(fa, (s * 0.205, 0, 1.11), ua)
    part(ul, (s * 0.078, 0, 0.85), hips)
    part(ll, (s * 0.078, 0, 0.47), ul)
