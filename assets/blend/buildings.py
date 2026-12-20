"""Houses, stable, mill, stand. The front looks to -Y; origin on the ground in the middle."""
import sys
from style import *

kind = sys.argv[sys.argv.index('--') + 1]
PANE = flat('#9fd0dc', 0.15, name='Window')


def window(x, y, z, w=0.85, h=0.95, face=-1, side=False, box_flowers=True, shutter=None):
    """A framed window on the front or back (face), or on a gable side."""
    o = []
    f = face
    fr = m(WHITE)
    o.append(box('pane', (w, 0.06, h), at=(0, f * 0.02, 0), bevel=0, mat=PANE))
    for dx in (-w / 2, w / 2):
        o.append(box('f', (0.09, 0.14, h + 0.14), at=(dx, f * 0.04, 0), mat=fr))
    for dz in (-h / 2, h / 2):
        o.append(box('f', (w + 0.16, 0.15, 0.09), at=(0, f * 0.045, dz), mat=fr))
    o.append(box('f', (0.05, 0.10, h), at=(0, f * 0.04, 0), mat=fr))
    o.append(box('f', (w, 0.10, 0.05), at=(0, f * 0.04, 0), mat=fr))
    if shutter:
        for dx in (-1, 1):
            o.append(box('sh', (0.34, 0.06, h + 0.1), at=(dx * (w / 2 + 0.24), f * 0.05, 0), mat=m(shutter)))
    if box_flowers:
        o.append(box('fb', (w + 0.1, 0.24, 0.18), at=(0, f * 0.17, -h / 2 - 0.14), mat=m(WOOD)))
        for k in range(5):
            c = ('#e8734f', '#f5c84c', '#f3f0ea')[k % 3]
            o.append(lump('fl', (0.2, 0.2, 0.2), (-w / 2 + w * k / 4, f * 0.18, -h / 2 + 0.0), seed=k, mat=m(c), sub=1))
    ob = join('window', o)
    if side:
        ob.rotation_euler = (0, 0, math.radians(90))
    ob.location = (x, y, z)
    bpy.context.view_layer.update()
    return ob


def door(x, y, color, w=1.0, h=2.0):
    o = [planks('door', (w, 0.08, h), n=4, at=(x, y - 0.03, h / 2 + 0.12), along='z', mat=m(color))]
    for dx in (-1, 1):
        o.append(box('df', (0.13, 0.18, h + 0.2), at=(x + dx * (w / 2 + 0.05), y - 0.03, h / 2 + 0.12), mat=m(WHITE)))
    o.append(box('df', (w + 0.36, 0.2, 0.15), at=(x, y - 0.04, h + 0.2), mat=m(WHITE)))
    o.append(sphere('knob', 0.045, at=(x + w * 0.35, y - 0.1, 1.1), sides=8, mat=m('#e3b54a')))
    o.append(box('step', (w + 0.5, 0.6, 0.14), at=(x, y - 0.35, 0.07), bevel=0.03, mat=m(STONE)))
    return o


def round_house(ob, h, rise, belly=0.035):
    """Soft, rounded house: the roof swells into a dome and the walls belly out a little."""
    def fn(p):
        q = p.copy()
        t = np.clip((p[:, 2] - h) / rise, 0, 1)
        q[:, 2] = p[:, 2] + (1 - (1 - t) ** 2 - t) * rise * 0.85
        k = np.clip(p[:, 2] / h, 0, 1)
        b = 1 + belly * np.sin(np.pi * k)
        q[:, 0] *= b
        q[:, 1] *= b
        return q
    warp(ob, fn)
    return ob


def chimney(x, y, z, h=1.5):
    return [box('ch', (0.6, 0.6, h), at=(x, y, z), bevel=0.04, mat=m('#b98a72')), box('cht', (0.74, 0.74, 0.16), at=(x, y, z + h / 2), bevel=0.04, mat=m(STONE_D))]


def house(w, d, h, rise, wall, roof, doorc, shutter, chim=True):
    o = [dent(gable_wall('wall', w, d, h, rise, mat=m(wall)), 0, 0.6),
         box('base', (w + 0.16, d + 0.16, 0.5), at=(0, 0, 0.1), bevel=0.05, mat=m(STONE)),
         dent(gable('roof', w, d, h, rise, mat=m(roof), mat2=m(roof)), 0, 0.6)]
    # rows of tiles as soft steps, beams at the corners
    for s in (-1, 1):
        for k in range(1, 4):
            t = k / 4
            yy = s * (d / 2 + 0.35) * t
            zz = h + rise - rise / (d / 2) * abs(yy) + 0.16
            o.append(box('row', (w + 0.72, 0.16, 0.07), at=(0, yy, zz), rot=(-s * math.degrees(math.atan2(rise, d / 2)), 0, 0), mat=m(roof)))
        for x in (-1, 1):
            o.append(box('post', (0.2, 0.2, h), at=(x * (w / 2 - 0.02), s * (d / 2 - 0.02), h / 2), mat=m(WOOD)))
        o.append(box('beam', (0.16, d + 0.05, 0.18), at=(s * (w / 2 + 0.0), 0, h), mat=m(WOOD)))
    o += door(0, -d / 2, doorc)
    if chim:
        o += chimney(w * 0.28, d * 0.18, h + rise * 0.85)
    return o


if kind == 'farmhouse':
    w, d, h, r = 7.4, 5.6, 2.9, 2.3
    o = house(w, d, h, r, CREAM, TERRA, '#5f8f86', '#5f8f86')
    for x in (-2.3, 2.3):
        o.append(window(x, -d / 2, 1.65, shutter='#5f8f86'))
        o.append(window(x, d / 2, 1.65, face=1, shutter='#5f8f86'))
    o.append(window(w / 2, 0, 1.65, face=-1, side=True))
    o.append(window(-w / 2, 0, 1.65, face=1, side=True))
    o.append(window(w / 2, 0, 3.75, 0.7, 0.7, face=-1, side=True, box_flowers=False))
    # porch
    o.append(planks('deck', (4.2, 1.9, 0.14), n=8, at=(0, -d / 2 - 1.0, 0.17), along='x', mat=m(WOOD_L)))
    for x in (-1.95, 1.95):
        o.append(box('pp', (0.16, 0.16, 2.3), at=(x, -d / 2 - 1.8, 1.3), mat=m(WHITE)))
        o.append(box('rail', (0.08, 1.6, 0.08), at=(x, -d / 2 - 1.0, 1.0), mat=m(WHITE)))
    o.append(box('pr', (4.6, 2.2, 0.14), at=(0, -d / 2 - 1.0, 2.6), rot=(12, 0, 0), bevel=0.03, mat=m(TERRA)))
    o.append(box('st', (1.5, 0.45, 0.12), at=(0, -d / 2 - 2.15, 0.06), mat=m(STONE)))
    round_house(join('Farmhouse', o), h, r)
    empty('Smoke', (w * 0.28, d * 0.18, h + r * 0.85 + 0.9))
elif kind == 'stable':
    w, d, h, r = 10.5, 6.2, 3.0, 2.4
    o = [dent(gable_wall('wall', w, d, h, r, mat=m(BARN)), 0, 0.6), box('base', (w + 0.16, d + 0.16, 0.4), at=(0, 0, 0.05), bevel=0.05, mat=m(STONE)),
         dent(gable('roof', w, d, h, r, over=0.5, mat=m('#6d6f78')), 0, 0.6)]
    for x in np.linspace(-w / 2 + 0.4, w / 2 - 0.4, 15):
        for s in (-1, 1):
            o.append(box('bat', (0.07, 0.06, h - 0.3), at=(float(x), s * (d / 2 + 0.02), h / 2 + 0.1), mat=m('#ae4534')))
    # three boxes with half doors
    for i, x in enumerate((-3.4, 0.0, 3.4)):
        o.append(box('hole', (1.9, 0.1, 2.3), at=(x, -d / 2 - 0.01, 1.3), bevel=0, mat=m('#3b2a22')))
        for dx in (-1.02, 1.02):
            o.append(box('fr', (0.18, 0.2, 2.5), at=(x + dx, -d / 2 - 0.06, 1.35), mat=m(WHITE)))
        o.append(box('fr', (2.25, 0.2, 0.18), at=(x, -d / 2 - 0.06, 2.55), mat=m(WHITE)))
        o.append(planks('hd', (1.82, 0.1, 1.15), n=5, at=(x, -d / 2 - 0.1, 0.75), along='z', mat=m(WOOD)))
        for rot in (32, -32):
            o.append(box('x', (2.05, 0.05, 0.12), at=(x, -d / 2 - 0.17, 0.75), rot=(0, rot, 0), mat=m(WHITE)))
    # hay loft on the gable, lantern, horseshoe
    for s in (-1, 1):
        o.append(box('loft', (0.1, 1.2, 1.2), at=(s * (w / 2 + 0.02), 0, 3.7), mat=m(WHITE)))
        o.append(box('loft2', (0.12, 0.95, 0.95), at=(s * (w / 2 + 0.04), 0, 3.7), mat=m('#3b2a22')))
        o.append(lump('hay', (0.4, 0.85, 0.5), (s * (w / 2 + 0.05), 0, 3.45), seed=2, mat=m(HAY)))
    o.append(facet(tube('shoe', [(0.28 * math.cos(a), -d / 2 - 0.12, 2.95 + 0.3 * math.sin(a)) for a in np.linspace(math.radians(-60), math.radians(240), 12)], 0.05, sides=6, mat=m(HAY))))
    round_house(join('Stable', o), h, r, 0.025)
elif kind.startswith('cottage'):
    n = int(kind[-1])
    wall = ['#f3e3c3', '#f0d2b8', '#dfe8e0', '#f4ead2'][n]
    roof = [ROOF_BLUE, TERRA, '#b5654a', ROOF_GREEN][n]
    dc = ['#d9694a', '#4f7f8f', '#5f8f5a', '#a9713f'][n]
    w, d, h, r = [(5.6, 4.8, 2.7, 2.3), (5.0, 5.0, 3.0, 2.6), (6.4, 4.8, 2.7, 2.1), (5.8, 5.0, 2.8, 2.4)][n]
    o = house(w, d, h, r, wall, roof, dc, dc)
    for x in (-w / 2 + 1.1, w / 2 - 1.1):
        o.append(window(x, -d / 2, 1.6, 0.75, 0.9, shutter=dc if n != 2 else None))
        o.append(window(x, d / 2, 1.6, 0.75, 0.9, face=1))
    for s, f in ((1, -1), (-1, 1)):
        o.append(window(s * w / 2, 0, 1.6, face=f, side=True))
        o.append(window(s * w / 2, 0, 3.5, 0.6, 0.6, face=f, side=True, box_flowers=False))
    if n == 3:   # the shop: an awning and a counter with goods
        for k in range(8):
            o.append(box('aw', (0.5, 1.5, 0.07), at=(-1.75 + 0.5 * k, -d / 2 - 0.75, 2.45), rot=(16, 0, 0), mat=m(TERRA if k % 2 else WHITE)))
        for x in (-1.95, 1.95):
            o.append(cylinder('ap', 0.05, 2.2, at=(x, -d / 2 - 1.4, 1.1), sides=8, mat=m(WOOD)))
    round_house(join('Cottage%d' % n, o), h, r)
    empty('Smoke', (w * 0.28, d * 0.18, h + r * 0.85 + 0.9))
elif kind == 'mill':
    o = [facet(lathe('tower', [(0, 0), (2.5, 0), (2.35, 1.2), (1.75, 6.2), (1.7, 6.4), (0, 6.4)], sides=10, mat=m(CREAM))),
         facet(lathe('base', [(0, -0.2), (2.75, -0.2), (2.65, 0.8), (2.4, 0.9), (0, 0.9)], sides=10, mat=m(STONE))),
         facet(lathe('cap', [(0, 6.3), (2.1, 6.3), (2.05, 6.6), (1.2, 7.7), (0, 8.4)], sides=10, mat=m(TERRA))),
         facet(lathe('ring', [(1.95, 4.2), (2.15, 4.25), (2.15, 4.4), (1.9, 4.45), (1.95, 4.2)], sides=10, mat=m(WOOD)))]
    o += door(0, -2.38, '#5f8f86', 1.0, 1.9)
    o.append(window(0, -2.0, 3.5, 0.6, 0.8, box_flowers=False))
    o.append(cylinder('axle', 0.16, 1.1, at=(0, -2.15, 6.9), rot=(90, 0, 0), sides=8, mat=m(WOOD_D)))
    join('Mill', o)
    b = [facet(cylinder('hub', 0.32, 0.35, at=(0, -2.75, 6.9), rot=(90, 0, 0), sides=10, mat=m(WOOD_D)))]
    for k in range(4):
        a = math.radians(90 * k + 20)
        c, s = math.cos(a), math.sin(a)
        def P(u, v):
            return (u * c - v * s, 6.9 + u * s + v * c)
        ux, uz = P(2.35, 0)
        b.append(box('spar', (4.5, 0.12, 0.14), at=(ux, -2.75, uz), rot=(0, -math.degrees(a), 0), mat=m(WOOD_D)))
        ux, uz = P(2.75, 0.45)
        b.append(box('sail', (3.4, 0.05, 0.8), at=(ux, -2.75, uz), rot=(0, -math.degrees(a), 0), mat=m(WHITE)))
        for j in range(5):
            ux, uz = P(1.2 + 0.78 * j, 0.42)
            b.append(box('rib', (0.07, 0.09, 0.9), at=(ux, -2.77, uz), rot=(0, -math.degrees(a), 0), mat=m(WOOD)))
    part(join('Blades', b), (0, -2.75, 6.9))
elif kind == 'stand':
    o = []
    w = 14.0
    for k in range(4):
        o.append(box('tier', (w, 1.1, 0.5 + 0.5 * k), at=(0, -1.6 + 1.1 * k, 0.25 + 0.25 * k), bevel=0.03, mat=m(WOOD_L)))
        o.append(planks('seat', (w - 0.4, 0.42, 0.08), n=2, at=(0, -1.4 + 1.1 * k, 0.9 + 0.5 * k), along='x', mat=m(['#e8734f', '#f3e3c3', '#5f8fae', '#f3e3c3'][k])))
        for x in np.linspace(-w / 2 + 0.6, w / 2 - 0.6, 7):
            o.append(box('leg', (0.1, 0.3, 0.4), at=(float(x), -1.4 + 1.1 * k, 0.7 + 0.5 * k), mat=m(WOOD)))
    for x in (-w / 2 + 0.2, -w / 6, w / 6, w / 2 - 0.2):
        o.append(box('post', (0.2, 0.2, 5.4), at=(x, 2.35, 2.7), mat=m(WHITE)))
        o.append(box('post', (0.16, 0.16, 4.6), at=(x, -2.2, 2.3), mat=m(WHITE)))
    for k in range(14):
        o.append(box('rf', (w / 14 + 0.02, 5.6, 0.12), at=(-w / 2 + w / 14 * (k + 0.5), 0.1, 5.0), rot=(8, 0, 0), bevel=0.01, mat=m(TERRA if k % 2 else WHITE)))
    o.append(box('back', (w, 0.12, 2.6), at=(0, 2.4, 1.3), mat=m(WOOD)))
    join('Stand', o)
elif kind == 'arch':
    o = []
    for x in (-7.6, 7.6):
        o.append(box('p', (0.5, 0.5, 5.4), at=(x, 0, 2.7), bevel=0.05, mat=m(WHITE)))
        o.append(box('pb', (0.9, 0.9, 0.7), at=(x, 0, 0.35), bevel=0.06, mat=m(STONE)))
        o.append(facet(lathe('ball', [(0, 5.4), (0.3, 5.6), (0.3, 5.8), (0, 6.0)], at=(x, 0, 0), sides=8, mat=m(HAY))))
    o.append(box('beam', (15.4, 0.35, 1.25), at=(0, 0, 4.8), bevel=0.05, mat=m(TERRA)))
    for k in range(16):
        for j in range(2):
            o.append(box('chk', (0.5, 0.03, 0.5), at=(-3.75 + 0.5 * k, -0.19, 4.55 + 0.5 * j), bevel=0, mat=m(WHITE if (k + j) % 2 else '#33302e')))
            o.append(box('chk', (0.5, 0.03, 0.5), at=(-3.75 + 0.5 * k, 0.19, 4.55 + 0.5 * j), bevel=0, mat=m(WHITE if (k + j) % 2 else '#33302e')))
    join('Arch', o)
