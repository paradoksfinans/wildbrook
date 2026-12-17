"""Crops, forest finds and the new buildings of the farm. One mesh each unless a part must move or hide. Front is -Y."""
import sys
from style import *

kind = sys.argv[sys.argv.index('--') + 1]
options(density=40, max_atlas=512, ao=0.45, cull=False)

STEM = flat('#6a9c45', 0.9, name='Stem')
LEAFD = flat('#4f8a3c', 0.9, name='CropLeaf')
W = flat('#a9713f', 0.9, name='Wood')
WD = flat('#7a4e2d', 0.9, name='WoodDark')
WL = flat('#d3a268', 0.9, name='WoodLight')
CRE = flat('#f3e3c3', 0.9, name='Cream')
RED = flat('#c9553f', 0.85, name='RoofRed')
BLUE = flat('#5f93a8', 0.85, name='RoofBlue')
STO = flat('#b4aea2', 0.95, name='Stone')
MOSS = flat('#7c9a52', 0.95, name='Moss')
obs = []


def soft(ob):
    return shade(ob, 180)


def S(r, at, mat, rot=(0, 0, 0), sides=14):
    return soft(sphere('s', r, at=at, rot=rot, sides=sides, mat=mat))


def T(points, radii, mat, sides=9):
    return soft(tube('t', points, radii, sides=sides, mat=mat))


def X(size, at, mat, rot=(0, 0, 0), bevel=0.02):
    return box('x', size, at=at, rot=rot, bevel=bevel, segments=2, mat=mat)


def leaf(x, y, z, a, length, width, lift, mat=LEAFD):
    """A broad soft leaf that arches outward."""
    c, s = math.cos(a), math.sin(a)
    return S((length * 0.5, width * 0.5, 0.012), (x + c * length * 0.45, y + s * length * 0.45, z + lift * 0.5), mat, rot=(0, -math.degrees(math.atan2(lift, length)), math.degrees(a)), sides=10)


if kind == 'pumpkin':
    P = flat('#ee8a2c', 0.7, name='Fruit')
    for x, y, r in ((0, 0, 0.20), (0.30, 0.14, 0.13)):
        for k in range(8):
            a = math.tau * k / 8
            obs.append(S((r * 0.52, r * 0.52, r * 0.80), (x + r * 0.55 * math.cos(a), y + r * 0.55 * math.sin(a), r * 0.74), P, sides=12))
        obs.append(T([(x, y, r * 1.35), (x + 0.02, y, r * 1.75), (x + 0.06, y, r * 1.9)], [0.03, 0.02, 0.018], STEM))
    for k in range(6):
        obs.append(leaf(0.05, 0, 0.06, k * 1.05 + 0.3, 0.42, 0.24, 0.12))
elif kind == 'cabbage':
    G = flat('#a9d071', 0.9, name='Fruit')
    obs.append(S((0.14, 0.14, 0.13), (0, 0, 0.13), G))
    for k in range(9):
        a = k * 2.4
        obs.append(S((0.13, 0.11, 0.016), (0.135 * math.cos(a), 0.135 * math.sin(a), 0.10 + 0.012 * (k % 3)), LEAFD if k % 2 else G, rot=(0, -48, math.degrees(a)), sides=12))
elif kind == 'strawberry':
    R = flat('#e04a42', 0.5, name='Fruit')
    for k in range(10):
        a = k * 2.4
        obs.append(leaf(0, 0, 0.08, a, 0.22 + 0.05 * (k % 3), 0.15, 0.10 + 0.03 * (k % 2)))
    for k in range(6):
        a = k * 1.05 + 0.4
        obs.append(S((0.032, 0.032, 0.042), (0.21 * math.cos(a), 0.21 * math.sin(a), 0.055), R, sides=10))
        obs.append(S((0.026, 0.026, 0.008), (0.21 * math.cos(a), 0.21 * math.sin(a), 0.094), STEM, sides=8))
elif kind == 'corn':
    Y = flat('#f2c53d', 0.7, name='Fruit')
    for x, y, h in ((-0.12, 0.02, 1.45), (0.14, 0.05, 1.30), (0.02, -0.13, 1.20)):
        obs.append(T([(x, y, 0), (x, y, h)], [0.026, 0.012], STEM, 7))
        for k in range(5):
            a = k * 2.5 + x * 9
            z = 0.22 + k * 0.2
            obs.append(soft(tube('l', [(x, y, z), (x + 0.16 * math.cos(a), y + 0.16 * math.sin(a), z + 0.20), (x + 0.34 * math.cos(a), y + 0.34 * math.sin(a), z + 0.06)], [0.018, 0.034, 0.0], sides=6, mat=LEAFD)))
        obs.append(S((0.045, 0.045, 0.13), (x + 0.055, y - 0.03, h * 0.62), Y, rot=(0, 14, 0), sides=12))
        obs.append(T([(x + 0.03, y - 0.02, h * 0.5), (x + 0.07, y - 0.045, h * 0.62)], [0.05, 0.02], STEM, 8))
        obs.append(S((0.022, 0.022, 0.09), (x, y, h + 0.05), WL, sides=8))
elif kind == 'sunflower':
    Y = flat('#f6bd2f', 0.8, name='Fruit')
    C = flat('#6b4228', 0.95, name='Seeds')
    for x, y, h in ((0, 0, 1.45), (0.24, 0.10, 1.15)):
        obs.append(T([(x, y, 0), (x + 0.02, y, h * 0.6), (x, y - 0.04, h)], [0.026, 0.022, 0.018], STEM, 7))
        for k in range(4):
            obs.append(leaf(x, y, 0.3 + 0.2 * k, k * 2.2, 0.28, 0.17, 0.08))
        obs.append(S((0.095, 0.035, 0.095), (x, y - 0.075, h + 0.02), C, sides=16))
        for k in range(15):
            a = math.tau * k / 15
            obs.append(S((0.068, 0.012, 0.030), (x + 0.135 * math.cos(a), y - 0.062, h + 0.02 + 0.135 * math.sin(a)), Y, rot=(0, -math.degrees(a), 0), sides=8))
elif kind == 'turnip':
    P = flat('#d66fa0', 0.75, name='Fruit')
    for x, y in ((-0.13, 0.03), (0.13, -0.03)):
        obs.append(S((0.085, 0.085, 0.075), (x, y, 0.04), P))
        for k in range(5):
            a = k * 1.26
            obs.append(soft(tube('l', [(x, y, 0.09), (x + 0.05 * math.cos(a), y + 0.05 * math.sin(a), 0.24), (x + 0.15 * math.cos(a), y + 0.15 * math.sin(a), 0.30)], [0.012, 0.045, 0.0], sides=6, mat=LEAFD)))
elif kind == 'sprout':
    for k in range(3):
        a = k * 2.1
        x, y = 0.07 * math.cos(a), 0.07 * math.sin(a)
        obs.append(T([(x, y, 0), (x, y, 0.09)], [0.009, 0.007], STEM, 6))
        obs.append(leaf(x, y, 0.09, a, 0.10, 0.055, 0.04, STEM))
        obs.append(leaf(x, y, 0.09, a + math.pi, 0.10, 0.055, 0.04, STEM))
elif kind in ('mushroom', 'glowshroom'):
    CAPM = flat('#c9553f' if kind == 'mushroom' else '#7fd8d0', 0.6, name='Fruit')
    DOT = flat('#f8f0e0', 0.8, name='Cream')
    for x, y, h, r in ((0, 0, 0.17, 0.12), (0.17, 0.05, 0.11, 0.085), (-0.11, 0.13, 0.09, 0.07)):
        obs.append(T([(x, y, 0), (x, y, h * 0.6), (x, y, h)], [r * 0.36, r * 0.26, r * 0.28], DOT))
        obs.append(soft(lathe('c', [(0, h), (r * 0.85, h - 0.006), (r, h + r * 0.16), (r * 0.82, h + r * 0.55), (r * 0.42, h + r * 0.80), (0, h + r * 0.86)], at=(x, y, 0), sides=18, mat=CAPM)))
        for k in range(6):
            a = k * 1.05 + x * 5
            q = 0.62 if k % 2 else 0.80
            obs.append(S((r * 0.11, r * 0.11, r * 0.06), (x + r * q * math.cos(a), y + r * q * math.sin(a), h + r * (0.70 if k % 2 else 0.54)), DOT, sides=8))
elif kind == 'stump':
    obs.append(soft(lathe('b', [(0.48, -0.1), (0.40, 0.05), (0.33, 0.18), (0.32, 0.42), (0.30, 0.45)], sides=16, mat=WD)))
    obs.append(soft(cylinder('t', 0.30, 0.03, at=(0, 0, 0.445), sides=20, bevel=0.01, mat=WL)))
    obs.append(soft(tube('r', [(0.17 * math.cos(a), 0.17 * math.sin(a), 0.462) for a in np.linspace(0, math.tau, 17)[:-1]], 0.007, sides=5, closed=True, mat=W)))
    for k in range(4):
        a = k * 1.6 + 0.3
        obs.append(T([(0.28 * math.cos(a), 0.28 * math.sin(a), 0.14), (0.52 * math.cos(a), 0.52 * math.sin(a), 0.02), (0.66 * math.cos(a), 0.66 * math.sin(a), -0.06)], [0.10, 0.07, 0.03], WD))
elif kind == 'log':
    obs.append(T([(-1.15, 0, 0.26), (-0.3, 0.02, 0.27), (1.15, 0, 0.25)], [0.27, 0.25, 0.23], WD, 14))
    for x, r in ((-1.15, 0.26), (1.15, 0.22)):
        obs.append(soft(cylinder('e', r * 0.94, 0.03, at=(x, 0, 0.255), rot=(0, 90, 0), sides=16, bevel=0.01, mat=WL)))
    obs.append(T([(0.3, 0, 0.45), (0.42, -0.06, 0.72)], [0.07, 0.05], WD))
    for x, y, r in ((-0.6, 0.05, 0.16), (-0.35, -0.05, 0.12), (0.75, 0.06, 0.14)):
        obs.append(S((r * 1.5, r, 0.05), (x, y, 0.49), MOSS))
elif kind == 'bigtree':
    LF = flat('#7fb04a', 0.95, name='Leaf')
    obs.append(T([(0, 0, -0.4), (0.05, 0, 0.6), (0.18, 0.05, 2.4), (0.1, 0.1, 4.6), (0.2, 0.0, 6.4)], [0.95, 0.62, 0.50, 0.40, 0.25], WD, 14))
    for k in range(6):
        a = k * 1.05
        obs.append(T([(0.35 * math.cos(a), 0.35 * math.sin(a), 0.65), (0.95 * math.cos(a), 0.95 * math.sin(a), 0.15), (1.6 * math.cos(a + 0.2), 1.6 * math.sin(a + 0.2), -0.15)], [0.28, 0.20, 0.07], WD))
    for a, z in ((0.4, 3.6), (2.4, 4.2), (4.3, 3.9), (5.4, 4.8)):
        obs.append(T([(0.1, 0.05, z), (1.2 * math.cos(a), 1.2 * math.sin(a), z + 1.0), (2.2 * math.cos(a), 2.2 * math.sin(a), z + 1.7)], [0.26, 0.18, 0.09], WD))
    for i, (s, at) in enumerate([((4.6, 4.4, 3.2), (0.1, 0, 7.2)), ((3.4, 3.2, 2.4), (2.1, 0.9, 5.9)), ((3.3, 3.2, 2.3), (-1.8, 1.6, 6.2)), ((3.2, 3.2, 2.3), (-0.8, -2.1, 5.9)), ((3.0, 2.9, 2.2), (1.5, -1.7, 6.4)), ((2.8, 2.8, 2.1), (0.2, 0.3, 8.7))]):
        obs.append(soft(lump('l%d' % i, s, at, seed=i + 61, mat=LF, amount=0.09)))
elif kind == 'standstone':
    RUNE = flat('#8fe0d4', 0.6, name='Rune')
    o = extrude('st', [(-0.42, -0.3), (0.42, -0.3), (0.36, 1.2), (0.24, 1.95), (-0.10, 2.15), (-0.33, 1.7)], 0.42, bevel=0.09, mat=STO)
    obs.append(shade(o, 40))
    obs.append(S((0.40, 0.25, 0.07), (0.02, 0, 2.02), MOSS, rot=(0, 18, 0)))
    obs.append(S((0.46, 0.34, 0.10), (0.1, -0.05, 0.02), MOSS))
    ring_ = [(0.15 * math.cos(a), -0.215, 1.25 + 0.15 * math.sin(a)) for a in np.linspace(0, math.tau, 15)[:-1]]
    obs.append(soft(tube('ru', ring_, 0.018, sides=6, closed=True, mat=RUNE)))
    obs.append(S((0.05, 0.02, 0.05), (0, -0.215, 1.25), RUNE))
    for k in range(3):
        obs.append(T([(-0.12, -0.215, 0.94 - 0.12 * k), (0, -0.215, 0.88 - 0.12 * k), (0.12, -0.215, 0.94 - 0.12 * k)], 0.016, RUNE, 6))
elif kind == 'coop':
    for x in (-0.95, 0.95):
        for y in (-0.6, 0.6):
            obs.append(X((0.13, 0.13, 0.6), (x, y, 0.28), WD))
    obs.append(gable_wall('wall', 2.2, 1.5, 1.05, 0.62, mat=CRE))
    obs[-1].location.z = 0.5
    obs.append(X((2.4, 1.7, 0.10), (0, 0, 0.52), W))
    for x in (-1.08, 1.08):
        for y in (-0.72, 0.72):
            obs.append(X((0.11, 0.11, 1.08), (x, y, 1.05), W))
    r = gable('roof', 2.2, 1.5, 1.55, 0.62, over=0.26, thick=0.11, mat=RED, mat2=WD)
    obs.append(r)
    obs.append(X((0.50, 0.06, 0.62), (-0.45, -0.76, 0.90), WD))
    obs.append(X((0.38, 0.05, 0.50), (-0.45, -0.79, 0.87), flat('#3a2a20', 0.9, name='Hole')))
    for k in range(6):
        obs.append(X((0.46, 0.05, 0.035), (-0.45, -0.92 - 0.17 * k, 0.50 - 0.085 * k), W, rot=(-26, 0, 0), bevel=0.008))
    obs.append(X((0.50, 1.18, 0.05), (-0.45, -1.36, 0.25), WL, rot=(26, 0, 0)))
    obs.append(X((0.60, 0.06, 0.46), (0.50, -0.76, 1.10), W))
    obs.append(X((0.46, 0.05, 0.32), (0.50, -0.785, 1.10), flat('#8fc6d6', 0.2, name='Window')))
    obs.append(X((0.70, 0.46, 0.40), (1.40, 0.0, 0.78), W))
    obs.append(X((0.80, 0.56, 0.06), (1.42, 0.0, 1.01), RED, rot=(0, 10, 0)))
elif kind == 'shed':
    for x in (-2.3, 0, 2.3):
        for y, h in ((-1.3, 2.35), (1.3, 1.85)):
            obs.append(X((0.18, 0.18, h + 0.3), (x, y, h * 0.5 - 0.15), WD))
    for k in range(6):
        obs.append(X((4.75, 0.07, 0.29), (0, 1.40, 0.18 + k * 0.31), W if k % 2 else WL))
        for s in (-1, 1):
            obs.append(X((0.07, 2.6, 0.29), (s * 2.40, 0.05, 0.18 + k * 0.31), WL if k % 2 else W))
    obs.append(X((5.4, 3.6, 0.15), (0, -0.05, 2.28), BLUE, rot=(-10.5, 0, 0), bevel=0.04))
    for k in range(5):
        obs.append(X((5.46, 0.07, 0.06), (0, -1.6 + k * 0.78, 2.645 - k * 0.145), flat('#4f7f94', 0.85, name='RoofBlue2'), rot=(-10.5, 0, 0)))
    HAYM = flat(HAY, 0.95, name='Hay')
    obs.append(S((1.0, 0.55, 0.42), (-1.2, 0.75, 0.12), HAYM))
    obs.append(S((0.7, 0.5, 0.30), (-0.5, 0.85, 0.08), HAYM))
    obs.append(X((1.5, 0.5, 0.36), (1.25, 0.95, 0.26), WD))
    obs.append(S((0.66, 0.2, 0.18), (1.25, 0.95, 0.42), HAYM))
elif kind == 'pier':
    for k in range(9):
        obs.append(X((1.5, 0.36, 0.08), (0.01 * ((k * 7) % 3 - 1), 1.6 - k * 0.40, 0.06), W if k % 2 else WL, bevel=0.015))
    for y in (1.5, -0.1, -1.6):
        for s in (-1, 1):
            obs.append(soft(cylinder('p', 0.085, 2.4 if y < 1 else 1.6, at=(s * 0.70, y, -0.75 if y < 1 else -0.4), sides=10, bevel=0.02, mat=WD)))
    for s in (-1, 1):
        obs.append(S((0.10, 0.10, 0.06), (s * 0.70, -1.6, 0.46), WL))
    obs.append(soft(cylinder('bk', 0.17, 0.30, at=(0.45, -0.4, 0.25), sides=14, bevel=0.02, mat=BLUE)))
elif kind == 'board':
    for s in (-1, 1):
        obs.append(X((0.13, 0.13, 2.1), (s * 0.85, 0, 0.95), WD))
    obs.append(X((1.75, 0.09, 1.05), (0, 0, 1.30), W))
    obs.append(X((2.2, 0.44, 0.09), (0, 0.0, 2.05), RED, rot=(0, 0, 0), bevel=0.03))
    PAP = [flat('#fbf3dc', 0.95, name='Paper'), flat('#f7dfa6', 0.95, name='Paper2'), flat('#dcebe4', 0.95, name='Paper3')]
    for i, (x, z, w, h, r) in enumerate(((-0.52, 1.42, 0.42, 0.52, 4), (0.02, 1.30, 0.40, 0.50, -3), (0.52, 1.44, 0.40, 0.46, 5), (0.50, 0.98, 0.34, 0.24, -4))):
        obs.append(box('pp', (w, 0.012, h), at=(x, -0.055, z), rot=(0, r, 0), bevel=0.003, mat=PAP[i % 3]))
        obs.append(S(0.022, (x, -0.07, z + h * 0.40), RED, sides=8))
        for k in range(3):
            obs.append(box('ln', (w * (0.7 - 0.12 * k), 0.006, 0.022), at=(x, -0.064, z + 0.06 - 0.075 * k), rot=(0, r, 0), bevel=0, mat=WL))
elif kind == 'woodgate':
    for s in (-1, 1):
        obs.append(T([(s * 2.1, 0, -0.4), (s * 2.0, 0.05, 1.2), (s * 1.85, 0, 2.7), (s * 1.3, 0, 3.5), (0, 0.02, 3.85)], [0.34, 0.25, 0.22, 0.19, 0.14], WD, 12))
        obs.append(T([(s * 2.35, 0.2, -0.3), (s * 2.1, -0.12, 1.4), (s * 1.75, 0.1, 2.9)], [0.12, 0.09, 0.05], W, 8))
        obs.append(S((0.5, 0.4, 0.22), (s * 2.1, 0, 0.05), MOSS))
    obs.append(X((1.8, 0.10, 0.50), (0, -0.1, 3.18), WL))
    for s in (-1, 1):
        obs.append(T([(s * 0.7, -0.08, 3.80), (s * 0.7, -0.1, 3.40)], 0.02, WD, 5))
    LF = flat('#7fb04a', 0.95, name='Leaf')
    for i, (x, z, r) in enumerate(((-1.9, 3.0, 0.75), (-1.1, 3.75, 0.8), (0.1, 4.05, 0.85), (1.2, 3.7, 0.8), (1.95, 2.9, 0.7))):
        obs.append(soft(lump('l%d' % i, (r * 1.5, r, r), (x, 0.06, z), seed=i + 80, mat=LF, amount=0.1)))
elif kind == 'hurdle':
    for s in (-1, 1):
        obs.append(X((0.16, 0.30, 1.05), (s * 1.75, 0, 0.5), CRE))
        obs.append(S(0.11, (s * 1.75, 0, 1.08), RED))
    for k, z in enumerate((0.34, 0.60)):
        for i in range(7):
            obs.append(soft(cylinder('b', 0.06, 0.485, at=(-1.455 + i * 0.485, 0, z), rot=(0, 90, 0), sides=12, mat=RED if (i + k) % 2 else CRE)))
    for i in range(5):
        obs.append(S((0.36, 0.22, 0.17), (-1.2 + i * 0.6, 0, 0.10), LEAFD))
elif kind == 'basket':
    obs.append(soft(lathe('b', [(0.0, 0.02), (0.24, 0.02), (0.32, 0.26), (0.34, 0.28), (0.31, 0.28), (0.23, 0.06), (0, 0.06)], sides=20, mat=WL)))
    for z, r in ((0.10, 0.270), (0.19, 0.305), (0.28, 0.335)):
        obs.append(soft(tube('r', [(r * math.cos(a), r * math.sin(a), z) for a in np.linspace(0, math.tau, 21)[:-1]], 0.018, sides=6, closed=True, mat=W)))
elif kind == 'egg':
    obs.append(S((0.045, 0.045, 0.058), (0, 0, 0.055), flat('#f6e4c8', 0.5, name='Fruit')))
elif kind == 'doghouse':
    obs.append(gable_wall('wall', 1.1, 1.0, 0.62, 0.42, mat=W))
    obs[-1].rotation_euler.z += math.radians(90)
    r = gable('roof', 1.1, 1.0, 0.62, 0.42, over=0.16, thick=0.09, mat=RED, mat2=WD)
    r.rotation_euler.z += math.radians(90)
    obs.append(r)
    obs.append(soft(cylinder('h', 0.24, 0.05, at=(0, -0.56, 0.40), rot=(90, 0, 0), sides=20, mat=flat('#3a2a20', 0.9, name='Hole'))))
    obs.append(X((0.48, 0.05, 0.40), (0, -0.56, 0.20), flat('#3a2a20', 0.9, name='Hole')))
elif kind == 'snowman':
    SN = flat('#f6f8fa', 0.8, name='Snow')
    COAL = flat('#2b2422', 0.7, name='Coal')
    for z, r in ((0.38, 0.45), (0.98, 0.33), (1.44, 0.24)):
        obs.append(S((r, r, r * 0.93), (0, 0, z), SN, sides=18))
    obs.append(T([(0, -0.22, 1.46), (0, -0.46, 1.43)], [0.035, 0.0], flat('#ee8533', 0.8, name='Fruit')))
    for s in (-1, 1):
        obs.append(S(0.028, (s * 0.08, -0.215, 1.52), COAL, sides=8))
        obs.append(T([(s * 0.28, 0, 1.05), (s * 0.62, -0.05, 1.28), (s * 0.80, -0.05, 1.30)], [0.028, 0.02, 0.01], WD, 6))
    for z in (1.12, 0.98, 0.84):
        obs.append(S(0.030, (0, -0.32, z), COAL, sides=8))
    obs.append(soft(tube('sc', [(0.225 * math.cos(a), 0.225 * math.sin(a), 1.25) for a in np.linspace(0, math.tau, 17)[:-1]], 0.055, sides=8, closed=True, mat=RED)))
join(kind.capitalize(), obs)
