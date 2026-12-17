"""Trees, bushes, stones, flowers: one mesh each, coloured by named flat materials."""
import sys
from style import *

kind = sys.argv[sys.argv.index('--') + 1]
_lump = lump


def lump(*a, **k):
    """Foliage and fruit: round and soft."""
    return shade(_lump(*a, **k), 180)

LEAFM = flat('#7fb04a', 0.95, name='Leaf')
BARK = flat('#8a5f3f', 0.95, name='Bark')
ROCK = flat('#b4aea2', 0.95, name='Rock')


def trunk(pts, radii, sides=7):
    return shade(tube('trunk', pts, radii, sides=sides + 3, mat=BARK), 180)


obs = []
if kind == 'oak':
    obs.append(trunk([(0, 0, -0.2), (0.02, 0, 0.5), (0.08, 0.03, 1.4), (0.05, 0.05, 2.5)], [0.36, 0.23, 0.19, 0.13]))
    obs.append(trunk([(0.06, 0.03, 1.3), (0.55, 0.1, 2.1), (0.9, 0.12, 2.6)], [0.12, 0.09, 0.05], 6))
    obs.append(trunk([(0.06, 0.03, 1.5), (-0.4, -0.2, 2.2), (-0.7, -0.3, 2.6)], [0.11, 0.08, 0.05], 6))
    for i, (s, at) in enumerate([((2.7, 2.6, 2.1), (0, 0, 3.6)), ((1.9, 1.9, 1.5), (1.15, 0.2, 3.0)), ((1.9, 1.8, 1.5), (-1.1, -0.35, 2.95)),
                                 ((1.6, 1.6, 1.3), (0.1, -1.05, 2.9)), ((1.6, 1.6, 1.3), (-0.1, 1.05, 3.0)), ((1.6, 1.6, 1.2), (0.35, -0.1, 4.6))]):
        obs.append(lump('leaf%d' % i, s, at, seed=i + 1, mat=LEAFM, amount=0.10))
elif kind == 'birch':
    BARK2 = flat('#eee7da', 0.9, name='BirchBark')
    obs.append(facet(tube('trunk', [(0, 0, -0.2), (0.03, 0, 1.2), (-0.04, 0.03, 2.8), (0.0, 0.02, 4.2)], [0.17, 0.12, 0.10, 0.05], sides=7, mat=BARK2)))
    for z, r in ((0.7, 0.135), (1.3, 0.125), (1.75, 0.12)):
        obs.append(box('mark', (0.10, 0.03, 0.05), at=(0.02, -r, z), mat=BARK))
    for i, (s, at) in enumerate([((1.6, 1.6, 1.9), (0, 0, 3.0)), ((1.4, 1.4, 1.7), (0.35, 0.2, 3.9)), ((1.1, 1.1, 1.5), (-0.25, -0.1, 4.7)), ((1.1, 1.1, 1.1), (-0.6, 0.2, 3.4))]):
        obs.append(lump('leaf%d' % i, s, at, seed=i + 11, mat=LEAFM, amount=0.10))
elif kind == 'pine':
    obs.append(trunk([(0, 0, -0.2), (0, 0, 1.4)], [0.24, 0.17]))
    z = 0.9
    for i, (r, h) in enumerate([(1.45, 1.7), (1.2, 1.55), (0.93, 1.4), (0.62, 1.25)]):
        o = lathe('leaf%d' % i, [(0, z + 0.22), (r, z), (r * 0.52, z + h * 0.5), (0, z + h)], sides=14, rot=(0, 0, i * 23), mat=LEAFM)
        obs.append(shade(dent(o, 0.0, 9.0), 75))
        z += h * 0.60
elif kind == 'apple':
    APPLE = flat('#d8402f', 0.5, name='Fruit')
    obs.append(trunk([(0, 0, -0.2), (0.04, 0, 0.6), (0.0, 0.03, 1.5)], [0.24, 0.16, 0.11]))
    obs.append(trunk([(0.02, 0, 1.0), (0.4, 0.05, 1.6)], [0.08, 0.05], 6))
    for i, (s, at) in enumerate([((1.9, 1.9, 1.45), (0, 0, 2.15)), ((1.2, 1.2, 1.0), (0.62, 0.1, 1.85)), ((1.2, 1.2, 1.0), (-0.6, -0.15, 1.9))]):
        obs.append(lump('leaf%d' % i, s, at, seed=i + 21, mat=LEAFM, amount=0.09))
    fruit = []
    rng = np.random.default_rng(5)
    for i in range(11):
        a = i * 2.4
        z = 1.65 + 0.8 * float(rng.random())
        r = 0.98 * math.sqrt(max(0.05, 1 - ((z - 2.1) / 0.85) ** 2))
        fruit.append(lump('f', (0.17, 0.17, 0.16), (r * math.cos(a), r * math.sin(a), z), mat=APPLE, sub=1, amount=0))
    part(join('Fruits', fruit), (0, 0, 2))
elif kind == 'bush':
    for i, (s, at) in enumerate([((1.1, 1.0, 0.9), (0, 0, 0.38)), ((0.8, 0.8, 0.65), (0.5, 0.1, 0.27)), ((0.75, 0.75, 0.6), (-0.45, -0.12, 0.25))]):
        obs.append(lump('leaf%d' % i, s, at, seed=i + 31, mat=LEAFM, amount=0.10))
elif kind == 'rock':
    obs.append(facet(lump('r1', (1.2, 1.0, 0.85), (0, 0, 0.25), seed=41, mat=ROCK, sub=1, amount=0.16)))
    obs.append(facet(lump('r2', (0.6, 0.55, 0.45), (0.68, -0.25, 0.1), seed=43, mat=ROCK, sub=1, amount=0.16)))
elif kind == 'flower':
    STEM = flat('#5f9440', 0.9, name='Stem')
    PETAL = flat('#ffffff', 0.8, name='Petal')
    CORE = flat('#f2b632', 0.8, name='Core')
    for x, y, h, sc in ((0, 0, 0.34, 1.0), (0.13, 0.08, 0.26, 0.85), (-0.10, 0.11, 0.23, 0.8)):
        obs.append(tube('stem', [(x, y, 0), (x * 1.1, y, h)], [0.012, 0.009], sides=4, mat=STEM))
        for k in range(5):
            a = math.tau * k / 5
            obs.append(facet(lump('p', (0.075 * sc, 0.075 * sc, 0.025), (x * 1.1 + 0.048 * sc * math.cos(a), y + 0.048 * sc * math.sin(a), h), mat=PETAL, sub=1, amount=0)))
        obs.append(lump('c', (0.05 * sc, 0.05 * sc, 0.04), (x * 1.1, y, h + 0.012), mat=CORE, sub=1, amount=0))
elif kind == 'carrot':
    STEM = flat('#5f9f3f', 0.9, name='Stem')
    OR = flat('#ee8533', 0.8, name='Fruit')
    obs.append(facet(tube('c', [(0, 0, 0.07), (0, 0, 0.0), (0, 0, -0.10)], [0.05, 0.055, 0.02], sides=8, mat=OR)))
    for k in range(6):
        a = math.tau * k / 6
        obs.append(facet(tube('l', [(0, 0, 0.06), (0.06 * math.cos(a), 0.06 * math.sin(a), 0.22), (0.16 * math.cos(a), 0.16 * math.sin(a), 0.30)], [0.012, 0.035, 0.0], sides=4, mat=STEM)))
elif kind == 'reed':
    STEM = flat('#7fa050', 0.9, name='Stem')
    CAT = flat('#7a4b2c', 0.9, name='Cat')
    rng = np.random.default_rng(8)
    for k in range(7):
        x, y = rng.uniform(-0.28, 0.28, 2)
        h = float(rng.uniform(0.8, 1.35))
        obs.append(tube('s', [(x, y, -0.1), (x * 1.2, y * 1.2, h)], [0.016, 0.008], sides=4, mat=STEM))
        if k % 2 == 0:
            obs.append(facet(cylinder('cat', 0.032, 0.18, at=(x * 1.2, y * 1.2, h), sides=6, mat=CAT)))
        obs.append(facet(tube('bl', [(x, y, -0.05), (x * 1.6, y * 1.6, h * 0.6), (x * 2.6, y * 2.6, h * 0.8)], [0.02, 0.028, 0.0], sides=4, mat=STEM)))
elif kind == 'mountain':
    SNOW = flat('#f4f6f8', 0.9, name='Snow')
    ROCKB = flat('#8fa3b0', 1.0, name='FarRock')
    bm = bmesh.new()
    rng = np.random.default_rng(12)
    rings = [(60, -4), (46, 12), (33, 26), (21, 40), (11, 52)]
    sides = 11
    rows = []
    for k, (r, z) in enumerate(rings):
        rows.append([bm.verts.new((r * (1 + rng.uniform(-0.17, 0.17)) * math.cos(math.tau * (i + 0.5 * (k % 2)) / sides), 0.8 * r * (1 + rng.uniform(-0.17, 0.17)) * math.sin(math.tau * (i + 0.5 * (k % 2)) / sides), z + rng.uniform(-3, 3))) for i in range(sides)])
    top = bm.verts.new((2, 0, 64))
    for k in range(len(rows) - 1):
        for i in range(sides):
            a, b = rows[k][i], rows[k][(i + 1) % sides]
            if k % 2 == 0:
                c, d = rows[k + 1][i], rows[k + 1][(i - 1) % sides]
                bm.faces.new((a, b, c)); bm.faces.new((a, c, d))
            else:
                c, d = rows[k + 1][(i + 1) % sides], rows[k + 1][i]
                bm.faces.new((a, b, c)); bm.faces.new((a, c, d))
    for i in range(sides):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % sides], top))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('mountain')
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new('mountain', me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(ROCKB)
    paint(ob, SNOW, where=lambda p, n: p[:, 2] > 41)
    obs.append(shade(ob, 0))
join(kind.capitalize(), obs)
