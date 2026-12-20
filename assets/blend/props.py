"""Small things of the farm, the village and the track."""
import sys
from style import *

kind = sys.argv[sys.argv.index('--') + 1]
options(density=64)
o = []
if kind == 'fence':            # 2 m long, along X
    for x in (-1.0,):
        o.append(box('p', (0.16, 0.16, 1.25), at=(x, 0, 0.55), bevel=0.03, mat=m(WOOD_L)))
    for z in (0.42, 0.92):
        o.append(box('r', (2.06, 0.07, 0.15), at=(0, 0.0, z), rot=(0, 1.0 if z < 0.5 else -1.0, 0), bevel=0.02, mat=m(WOOD_L)))
elif kind == 'rail':           # white track rail, 3 m along X
    o.append(box('p', (0.10, 0.10, 1.1), at=(-1.45, 0.0, 0.5), bevel=0.02, mat=m(WHITE)))
    o.append(facet(tube('r', [(-1.52, 0, 1.06), (1.52, 0, 1.06)], 0.07, sides=8, mat=m(WHITE))))
elif kind == 'bridge':         # along X
    n = 17
    for k in range(n):
        x = -5.4 + 10.8 * k / (n - 1)
        z = 0.02 + 0.55 * (1 - (x / 5.4) ** 2)
        o.append(box('pl', (0.60, 3.7, 0.12), at=(x, 0, z), rot=(0, math.degrees(math.atan(0.55 * 2 * x / 5.4 ** 2)), 0), bevel=0.025, mat=m(WOOD_L if k % 2 else '#bd8a52')))
    for s in (-1, 1):
        pts = [(x, s * 1.8, 1.05 + 0.55 * (1 - (x / 5.4) ** 2)) for x in np.linspace(-5.2, 5.2, 9)]
        o.append(facet(tube('hr', pts, 0.075, sides=6, mat=m(WOOD))))
        o.append(facet(tube('bm', [(x, s * 1.6, z - 1.2) for x, _, z in pts], 0.14, sides=6, mat=m(WOOD_D))))
        for x, y, z in pts[::2]:
            o.append(box('ps', (0.15, 0.15, 1.35), at=(x, y, z - 0.55), bevel=0.03, mat=m(WOOD)))
elif kind == 'fountain':
    o.append(facet(lathe('basin', [(0, 0), (2.1, 0), (2.1, 0.55), (2.2, 0.62), (2.2, 0.72), (1.85, 0.72), (1.85, 0.25), (0, 0.25)], sides=12, mat=m(STONE))))
    o.append(facet(lathe('col', [(0.5, 0.2), (0.28, 0.5), (0.22, 1.3), (0.75, 1.55), (0.8, 1.66), (0.6, 1.66), (0.15, 1.5), (0.14, 2.0), (0.22, 2.15), (0, 2.35)], sides=10, mat=m('#cfc8ba'))))
    w = flat('#7cc4d8', 0.08, alpha=0.85, name='Water')
    o.append(cylinder('wa', 1.86, 0.02, at=(0, 0, 0.58), sides=12, mat=w))
    o.append(cylinder('wb', 0.62, 0.02, at=(0, 0, 1.63), sides=10, mat=w))
    for k in range(6):
        a = math.tau * k / 6
        o.append(tube('jet', [(0.7 * math.cos(a), 0.7 * math.sin(a), 1.64), (0.98 * math.cos(a), 0.98 * math.sin(a), 1.4), (1.1 * math.cos(a), 1.1 * math.sin(a), 0.58)], [0.05, 0.045, 0.06], sides=5, mat=w))
elif kind == 'haybale':
    o.append(facet(cylinder('b', 0.65, 1.1, at=(0, 0, 0.63), rot=(0, 90, 0), sides=14, bevel=0.05, mat=m(HAY))))
    for x in (-0.28, 0.28):
        o.append(facet(tube('s', [(x, 0.66 * math.cos(a), 0.63 + 0.66 * math.sin(a)) for a in np.linspace(0, math.tau, 15)[:-1]], 0.025, sides=5, closed=True, mat=m(WOOD))))
    for x in (-0.56, 0.56):
        o.append(facet(cylinder('sw', 0.35, 0.03, at=(x, 0, 0.63), rot=(0, 90, 0), sides=12, mat=m('#d6a843'))))
elif kind == 'trough':
    o.append(extrude('t', [(-0.45, 0.55), (-0.32, 0.08), (0.32, 0.08), (0.45, 0.55), (0.36, 0.55), (0.26, 0.17), (-0.26, 0.17), (-0.36, 0.55)], 2.2, rot=(0, 0, 90), mat=m(WOOD)))
    for y in (-1.05, 1.05):
        o.append(extrude('e', [(-0.42, 0.53), (-0.30, 0.0), (0.30, 0.0), (0.42, 0.53)], 0.09, at=(y, 0, 0), rot=(0, 0, 90), mat=m(WOOD_D)))
    o.append(box('w', (2.1, 0.66, 0.02), at=(0, 0, 0.44), bevel=0, mat=flat('#7cc4d8', 0.08, name='Water')))
elif kind == 'rack':
    for s in (-1, 1):
        for k in range(9):
            x = -0.9 + 0.225 * k
            o.append(box('b', (0.05, 0.05, 1.0), at=(x, s * 0.25, 0.85), rot=(s * 28, 0, 0), mat=m(WOOD_L)))
        o.append(box('t', (2.05, 0.08, 0.08), at=(0, s * 0.48, 1.28), mat=m(WOOD)))
        o.append(box('l', (0.1, 1.0, 0.1), at=(s * 0.98, 0, 1.26), mat=m(WOOD)))
        for y in (-0.42, 0.42):
            o.append(box('leg', (0.1, 0.1, 1.3), at=(s * 0.98, y, 0.65), mat=m(WOOD)))
    o.append(lump('h', (1.8, 0.75, 0.75), (0, 0, 1.12), seed=5, mat=m(HAY), amount=0.12))
elif kind == 'well':
    o.append(facet(lathe('w', [(0, 0), (0.95, 0), (0.9, 0.85), (1.0, 0.9), (1.0, 1.0), (0.72, 1.0), (0.72, 0.5), (0, 0.5)], sides=10, mat=m(STONE))))
    for s in (-1, 1):
        o.append(box('p', (0.14, 0.14, 2.2), at=(s * 0.85, 0, 1.5), mat=m(WOOD)))
    o.append(gable('r', 1.9, 1.5, 2.3, 0.6, over=0.15, thick=0.1, mat=m(TERRA)))
    o.append(facet(cylinder('ax', 0.09, 1.7, at=(0, 0, 1.9), rot=(0, 90, 0), sides=8, mat=m(WOOD_D))))
    o.append(tube('rope', [(0, 0, 1.85), (0, 0, 1.25)], 0.018, sides=5, mat=m(HAY)))
    o.append(facet(lathe('bk', [(0, 1.0), (0.14, 1.0), (0.18, 1.27), (0.15, 1.27), (0.12, 1.05), (0, 1.05)], sides=8, mat=m(WOOD_L))))
elif kind == 'lamp':
    o.append(facet(lathe('b', [(0, 0), (0.2, 0), (0.18, 0.2), (0.07, 0.35), (0.055, 2.5), (0, 2.5)], sides=8, mat=m('#4a5560'))))
    o.append(facet(lathe('g', [(0, 2.5), (0.13, 2.52), (0.19, 2.88), (0, 2.88)], sides=6, mat=flat('#ffe2a0', 0.3, name='LampGlass'))))
    o.append(facet(lathe('t', [(0, 2.86), (0.26, 2.86), (0.1, 3.06), (0.03, 3.16), (0, 3.18)], sides=6, mat=m('#4a5560'))))
elif kind == 'sign':
    o.append(box('p', (0.15, 0.15, 2.1), at=(0, 0, 1.05), bevel=0.03, mat=m(WOOD)))
    o.append(extrude('a', [(-0.15, -0.17), (0.95, -0.17), (1.2, 0), (0.95, 0.17), (-0.15, 0.17)], 0.08, at=(0, -0.1, 1.75), bevel=0.02, mat=m(WOOD_L)))
    o.append(extrude('a', [(0.15, -0.17), (-0.95, -0.17), (-1.2, 0), (-0.95, 0.17), (0.15, 0.17)], 0.08, at=(0, -0.1, 1.3), bevel=0.02, mat=m('#d8a869')))
elif kind == 'crate':
    for k, (z, w) in enumerate(((0.12, 0.8), (0.34, 0.8), (0.56, 0.8))):
        for s in (-1, 1):
            o.append(box('a', (0.86, 0.05, 0.18), at=(0, s * 0.33, z), mat=m(WOOD_L)))
            o.append(box('b', (0.05, 0.66, 0.18), at=(s * 0.41, 0, z), mat=m(WOOD_L)))
    o.append(box('fl', (0.8, 0.62, 0.3), at=(0, 0, 0.35), mat=m(WOOD_D)))
    for k in range(8):
        o.append(lump('ap', (0.2, 0.2, 0.19), (-0.27 + 0.18 * (k % 4), -0.14 + 0.28 * (k // 4), 0.6), seed=k, mat=m(['#d8402f', '#e2862c'][k % 2]), sub=1, amount=0.03))
elif kind == 'barrel':
    o.append(facet(lathe('b', [(0, 0), (0.3, 0), (0.37, 0.4), (0.37, 0.5), (0.3, 0.9), (0, 0.9)], sides=12, mat=m(WOOD))))
    for z in (0.2, 0.7):
        o.append(facet(lathe('h', [(0.34, z - 0.04), (0.375, z - 0.04), (0.375, z + 0.04), (0.34, z + 0.04), (0.34, z - 0.04)], sides=12, mat=m(METAL))))
elif kind == 'bench':
    o.append(planks('s', (1.7, 0.45, 0.08), n=3, at=(0, 0, 0.48), along='x', mat=m(WOOD_L)))
    o.append(planks('b', (1.7, 0.07, 0.42), n=2, at=(0, 0.24, 0.82), rot=(-10, 0, 0), along='x', mat=m(WOOD_L)))
    for x in (-0.7, 0.7):
        o.append(box('l', (0.1, 0.46, 0.46), at=(x, 0, 0.23), mat=m(WOOD_D)))
        o.append(box('l', (0.1, 0.08, 0.6), at=(x, 0.24, 0.72), rot=(-10, 0, 0), mat=m(WOOD_D)))
elif kind == 'stall':
    for x in (-1.4, 1.4):
        for y in (-0.7, 0.7):
            o.append(box('p', (0.12, 0.12, 2.4 if y > 0 else 2.15), at=(x, y, 1.15), mat=m(WOOD)))
    o.append(planks('c', (3.0, 0.8, 0.1), n=4, at=(0, -0.5, 1.0), along='x', mat=m(WOOD_L)))
    o.append(planks('cf', (2.9, 0.07, 0.9), n=3, at=(0, -0.82, 0.5), along='x', mat=m(WOOD)))
    for k in range(8):
        o.append(box('r', (0.4, 2.2, 0.06), at=(-1.4 + 0.4 * k, -0.05, 2.38), rot=(10, 0, 0), mat=m('#5f8fae' if k % 2 else WHITE)))
    for k, c in enumerate(('#e2862c', '#d8402f', '#7fb04a', '#e8bf55')):
        for j in range(4):
            o.append(lump('g', (0.17, 0.17, 0.15), (-1.15 + 0.72 * k + 0.16 * (j % 2), -0.6 + 0.18 * (j // 2), 1.12), seed=j, mat=m(c), sub=1, amount=0.04))
elif kind == 'bunting':        # 6 m along X, hung at 3.2 m
    pts = [(x, 0, 3.2 - 0.45 * (1 - (x / 3) ** 2)) for x in np.linspace(-3, 3, 13)]
    o.append(tube('r', pts, 0.015, sides=4, mat=m(WOOD_D)))
    for k, (x, _, z) in enumerate(pts[1:-1]):
        o.append(extrude('f', [(-0.17, 0), (0.17, 0), (0, -0.36)], 0.02, at=(x, 0, z), bevel=0, mat=m(['#e8734f', '#f5c84c', '#5f8fae', '#f6f1e6'][k % 4])))
    for x in (-3, 3):
        o.append(box('p', (0.11, 0.11, 3.3), at=(x, 0, 1.65), mat=m(WOOD)))
elif kind == 'bed':            # a raised garden bed, 3 x 1.2 m
    for s in (-1, 1):
        o.append(box('a', (3.1, 0.1, 0.3), at=(0, s * 0.6, 0.14), mat=m(WOOD_L)))
        o.append(box('b', (0.1, 1.2, 0.3), at=(s * 1.5, 0, 0.14), mat=m(WOOD_L)))
    o.append(dent(box('s', (2.95, 1.15, 0.22), at=(0, 0, 0.13), bevel=0, mat=m('#6b4a35')), 0.03, 0.3, seed=2))
elif kind == 'axe':            # a hand axe: grip at the origin, handle up along Z, blade toward +X
    o.append(facet(tube('h', [(0, 0, -0.10), (0, 0, 0.30), (0.012, 0, 0.66)], [0.028, 0.025, 0.03], sides=6, mat=m(WOOD_L))))
    o.append(extrude('b', [(-0.05, 0.57), (0.07, 0.585), (0.15, 0.53), (0.19, 0.545), (0.205, 0.65), (0.19, 0.755), (0.15, 0.77), (0.07, 0.715), (-0.05, 0.73)], 0.055, bevel=0.012, mat=m(METAL, 0.45)))
    o.append(extrude('e', [(0.175, 0.535), (0.21, 0.55), (0.222, 0.65), (0.21, 0.75), (0.175, 0.765)], 0.06, bevel=0.006, mat=m('#d9dde2', 0.35)))
    o.append(facet(cylinder('k', 0.034, 0.035, at=(0, 0, -0.11), sides=6, mat=m(WOOD_D))))
elif kind == 'podium':
    for x, h, c in ((0, 0.9, HAY), (-1.5, 0.6, '#c5ccd2'), (1.5, 0.4, '#c98a55')):
        o.append(box('b', (1.45, 1.3, h), at=(x, 0, h / 2), bevel=0.04, mat=m(WHITE)))
        o.append(box('t', (1.5, 1.35, 0.1), at=(x, 0, h), bevel=0.03, mat=m(c)))
join(kind.capitalize(), o)
