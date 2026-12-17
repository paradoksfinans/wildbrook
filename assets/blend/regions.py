"""Things of the new regions, the farm buildings to place, decorations and contest gear. One mesh each. Front is -Y."""
import sys
from style import *

kind = sys.argv[sys.argv.index('--') + 1]
options(density=40, max_atlas=512, ao=0.45, cull=False)

W = flat('#b5763f', 0.9, name='Wood')
WD = flat('#7f4f2d', 0.9, name='WoodDark')
WL = flat('#dcab6c', 0.9, name='WoodLight')
CRE = flat('#fbeccb', 0.9, name='Cream')
WHI = flat('#fdf8ee', 0.85, name='White')
RED = flat('#e0523c', 0.8, name='Red')
ORA = flat('#f28c38', 0.8, name='Orange')
YEL = flat('#f7c93e', 0.8, name='Yellow')
GRE = flat('#5fae4e', 0.9, name='Green')
TEA = flat('#3fa7a0', 0.8, name='Teal')
BLU = flat('#4d8fd1', 0.8, name='Blue')
PUR = flat('#8f65c4', 0.8, name='Purple')
PIN = flat('#f07fa8', 0.8, name='Pink')
STO = flat('#bdb7ab', 0.95, name='Stone')
STD = flat('#8f8b86', 0.95, name='StoneDark')
DARK = flat('#3a2c28', 0.9, name='Hole')
GOLD = flat('#f0b93a', 0.35, 0.35, name='Gold')
PANE = flat('#9fdcec', 0.15, name='Window')
LF = flat('#7fb04a', 0.95, name='Leaf')
ICE = flat('#bfe6f7', 0.25, name='Ice')
SNOW = flat('#f5f9ff', 0.85, name='Snow')
obs = []


def soft(ob):
    return shade(ob, 180)


def S(r, at, mat, rot=(0, 0, 0), sides=14):
    obs.append(soft(sphere('s', r, at=at, rot=rot, sides=sides, mat=mat)))


def T(points, radii, mat, sides=9, closed=False):
    obs.append(soft(tube('t', points, radii, sides=sides, closed=closed, mat=mat)))


def X(size, at, mat, rot=(0, 0, 0), bevel=0.02):
    obs.append(box('x', size, at=at, rot=rot, bevel=bevel, segments=2, mat=mat))


def C(r, h, at, mat, rot=(0, 0, 0), sides=16, bevel=0.02):
    obs.append(soft(cylinder('c', r, h, at=at, rot=rot, sides=sides, bevel=bevel, mat=mat)))


def L(profile, mat, at=(0, 0, 0), sides=18, hard=False):
    o = lathe('l', profile, at=at, sides=sides, mat=mat)
    obs.append(facet(o) if hard else shade(o, 50))


def circle(r, z, n=20, at=(0, 0), squash=1.0):
    return [(at[0] + r * math.cos(a), at[1] + r * squash * math.sin(a), z) for a in np.linspace(0, math.tau, n + 1)[:-1]]


def gem(at, h, r, mat, tilt=(0, 0, 0)):
    o = lathe('g', [(0, 0), (r * 0.8, 0), (r, h * 0.25), (r * 0.72, h * 0.72), (0, h)], at=at, sides=6, rot=tilt, mat=mat)
    obs.append(facet(o))


def house(w, d, h, rise, wall, roof, beam=W, over=0.3, base=True):
    obs.append(gable_wall('wall', w, d, h, rise, mat=wall))
    obs.append(gable('roof', w, d, h, rise, over=over, thick=0.14, mat=roof, mat2=beam))
    if base:
        X((w + 0.16, d + 0.16, 0.36), (0, 0, 0.1), STO, bevel=0.05)
    for sx in (-1, 1):
        for sy in (-1, 1):
            X((0.16, 0.16, h), (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), h / 2), beam)


def door(x, y, mat, w=0.95, h=1.85):
    X((w + 0.24, 0.10, h + 0.14), (x, y - 0.03, h / 2 + 0.14), WHI)
    X((w, 0.12, h), (x, y - 0.06, h / 2 + 0.12), mat)
    S(0.045, (x + w * 0.34, y - 0.15, 1.05), GOLD, sides=8)
    X((w + 0.4, 0.5, 0.12), (x, y - 0.32, 0.06), STO)


def win(x, y, z, w=0.75, h=0.8, flowers=True):
    X((w + 0.2, 0.09, h + 0.2), (x, y - 0.03, z), WHI)
    X((w, 0.10, h), (x, y - 0.05, z), PANE, bevel=0)
    X((0.05, 0.12, h), (x, y - 0.06, z), WHI, bevel=0)
    X((w, 0.12, 0.05), (x, y - 0.06, z), WHI, bevel=0)
    if flowers:
        X((w + 0.16, 0.22, 0.15), (x, y - 0.16, z - h / 2 - 0.15), WD)
        for k in range(5):
            S(0.095, (x - w / 2 + w * k / 4, y - 0.17, z - h / 2 - 0.02), (PIN, YEL, WHI, RED, PUR)[k], sides=8)


def sign(x, y, z, mat, shape):
    """A round shop sign that says what the house is for."""
    C(0.34, 0.08, (x, y - 0.08, z), WHI, rot=(90, 0, 0), sides=20)
    if shape == 'cheese':
        S((0.20, 0.05, 0.12), (x, y - 0.14, z), YEL)
    elif shape == 'flask':
        S((0.13, 0.05, 0.13), (x, y - 0.14, z - 0.05), PUR)
        X((0.07, 0.06, 0.18), (x, y - 0.14, z + 0.12), TEA)
    elif shape == 'yarn':
        S((0.18, 0.06, 0.18), (x, y - 0.14, z), PIN)
    elif shape == 'saw':
        X((0.36, 0.05, 0.07), (x, y - 0.14, z), STD, rot=(0, 35, 0))
        X((0.36, 0.05, 0.07), (x, y - 0.15, z), W, rot=(0, -35, 0))
    elif shape == 'cake':
        X((0.28, 0.06, 0.14), (x, y - 0.14, z - 0.05), PIN)
        S(0.05, (x, y - 0.16, z + 0.08), RED, sides=8)
    elif shape == 'cup':
        S((0.13, 0.05, 0.15), (x, y - 0.14, z + 0.03), GOLD)
        X((0.16, 0.06, 0.05), (x, y - 0.14, z - 0.16), GOLD)


# --- nature -------------------------------------------------------------------
if kind == 'palm':
    T([(0, 0, -0.3), (0.12, 0, 1.2), (0.42, 0.02, 2.6), (0.95, 0.02, 4.0)], [0.22, 0.16, 0.14, 0.12], flat('#b98a5c', 0.9, name='Bark'), 12)
    for k in range(9):
        z = 0.2 + k * 0.42
        x = 0.95 * (z / 4.0) ** 1.6
        T(circle(0.175 - 0.006 * k, z, 12, (x, 0.01)), 0.022, WD, 5, True)
    for k in range(9):
        a = k * math.tau / 9 + 0.2
        ca, sa = math.cos(a), math.sin(a)
        pts = [(0.95 + ca * r, 0.02 + sa * r, 4.05 + z) for r, z in ((0, 0), (0.6, 0.42), (1.3, 0.38), (1.95, -0.10), (2.3, -0.62))]
        o = tube('lf', pts, [0.05, 0.30, 0.34, 0.20, 0.01], sides=8, mat=LF)
        for v in o.data.vertices:   # leaves are broad and thin
            r = math.hypot(v.co.x - 0.95, v.co.y - 0.02)
            mid = np.interp(r, [0, 0.6, 1.3, 1.95, 2.3], [4.05, 4.47, 4.43, 3.95, 3.43])
            v.co.z = mid + (v.co.z - mid) * 0.22
        obs.append(soft(o))
    for k in range(3):
        a = k * 2.1
        S(0.13, (0.95 + 0.17 * math.cos(a), 0.02 + 0.17 * math.sin(a), 3.88), WD, sides=10)
elif kind == 'lavender':
    for k in range(13):
        a = k * 2.4
        r = 0.05 + 0.032 * k
        x, y = r * math.cos(a), r * math.sin(a)
        h = 0.42 + 0.06 * (k % 3)
        T([(x * 0.5, y * 0.5, 0), (x, y, h)], [0.012, 0.009], GRE, 5)
        S((0.035, 0.035, 0.11), (x * 1.12, y * 1.12, h + 0.06), PUR if k % 3 else PIN, sides=8)
elif kind == 'tulips':
    for k in range(9):
        a = k * 2.4
        r = 0.06 + 0.042 * k
        x, y = r * math.cos(a), r * math.sin(a)
        h = 0.26 + 0.05 * (k % 3)
        T([(x, y, 0), (x, y, h)], [0.014, 0.012], GRE, 5)
        S((0.05, 0.05, 0.065), (x, y, h + 0.04), (RED, YEL, PIN, ORA, WHI)[k % 5], sides=8)
        S((0.03, 0.10, 0.012), (x + 0.04, y, h * 0.35), GRE, rot=(50, 0, k * 40), sides=8)
elif kind == 'crystal':
    cols = [flat('#6fd6ef', 0.15, name='Fruit', glow=0.0) if False else flat('#6fd6ef', 0.15, name='Crystal1'), flat('#b58cf0', 0.15, name='Crystal2'), flat('#f39ad0', 0.15, name='Crystal3')]
    for i, (x, y, h, r, tx, ty) in enumerate(((0, 0, 1.45, 0.26, 4, 0), (0.34, 0.05, 1.0, 0.19, 0, 22), (-0.32, -0.04, 0.9, 0.18, 0, -24), (0.08, -0.32, 0.72, 0.15, 24, 6), (-0.12, 0.30, 0.8, 0.16, -22, -6))):
        gem((x, y, -0.05), h, r, cols[i % 3], (tx, ty, 0))
    S((0.62, 0.55, 0.14), (0, 0, 0.02), STD)
elif kind == 'ore':
    R = flat('#9a9ba6', 0.95, name='Rock')
    obs.append(facet(lump('r1', (1.5, 1.25, 1.2), (0, 0, 0.35), seed=5, mat=R, sub=1, amount=0.14)))
    obs.append(facet(lump('r2', (0.8, 0.7, 0.6), (0.75, -0.2, 0.15), seed=7, mat=R, sub=1, amount=0.14)))
    for i, (x, y, z) in enumerate(((-0.35, -0.55, 0.55), (0.2, -0.60, 0.72), (0.42, -0.50, 0.35), (-0.1, -0.62, 0.28), (-0.6, -0.1, 0.7), (0.1, -0.1, 0.96), (0.60, 0.2, 0.62))):
        obs.append(facet(lump('o', (0.24, 0.2, 0.2), (x, y, z), seed=i, mat=(GOLD, ORA, TEA)[i % 3], sub=1, amount=0.15)))
elif kind == 'bigrock':
    R = flat('#a4a5b2', 0.95, name='Rock')
    R2 = flat('#8e8fa0', 0.95, name='Rock2')
    for i, (s, at) in enumerate((((4.2, 3.2, 4.6), (0, 0, 1.2)), ((2.8, 2.6, 3.0), (1.9, -0.5, 0.6)), ((2.6, 2.4, 2.4), (-1.9, 0.3, 0.5)), ((1.8, 1.6, 3.4), (-0.5, 0.9, 2.4)))):
        obs.append(facet(lump('r%d' % i, s, at, seed=i + 90, mat=R if i % 2 == 0 else R2, sub=2, amount=0.11)))
    S((1.0, 0.8, 0.18), (0.1, -0.1, 3.42), GRE)
elif kind == 'cave':
    R = flat('#9a9bab', 0.95, name='Rock')
    R2 = flat('#85879a', 0.95, name='Rock2')
    for k in range(11):
        a = math.pi * k / 10
        obs.append(facet(lump('r%d' % k, (2.0, 2.6, 2.0), (2.6 * math.cos(a), 0, 0.4 + 3.1 * math.sin(a)), seed=k + 40, mat=R if k % 2 else R2, sub=1, amount=0.12)))
    obs.append(facet(lump('back', (7.0, 5.0, 7.6), (0, 2.8, 1.2), seed=3, mat=R, sub=2, amount=0.09)))
    S((2.1, 0.5, 2.9), (0, 0.15, 0.4), DARK, sides=20)
    for s in (-1, 1):
        X((0.26, 0.26, 2.9), (s * 1.55, -0.75, 1.4), WD)
    X((3.6, 0.3, 0.3), (0, -0.75, 2.9), W)
    gem((-2.3, -1.1, 0), 1.1, 0.24, flat('#6fd6ef', 0.15, name='Crystal1'), (12, -10, 0))
    gem((2.5, -1.2, 0), 0.9, 0.2, flat('#b58cf0', 0.15, name='Crystal2'), (14, 12, 0))
elif kind == 'icerock':
    for i, (x, y, h, r, tx, ty) in enumerate(((0, 0, 2.3, 0.5, 3, 4), (0.65, 0.1, 1.5, 0.36, 0, 18), (-0.6, 0.0, 1.6, 0.38, 0, -20), (0.1, -0.6, 1.0, 0.28, 22, 0))):
        gem((x, y, -0.1), h, r, ICE, (tx, ty, 0))
    S((1.15, 1.0, 0.25), (0, 0, 0.02), SNOW)
elif kind == 'igloo':
    L([(0, 2.05), (0.75, 1.92), (1.4, 1.48), (1.82, 0.8), (1.95, 0.0), (1.95, -0.2)], SNOW, sides=24)
    for z, r in ((0.5, 1.90), (1.0, 1.74), (1.45, 1.43)):
        T(circle(r + 0.005, z, 26), 0.022, ICE, 5, True)
    o = cylinder('tn', 0.95, 1.4, at=(0, -2.1, 0.25), rot=(90, 0, 0), sides=20, bevel=0.06, mat=SNOW)
    obs.append(soft(o))
    S((0.66, 0.06, 0.66), (0, -2.79, 0.28), DARK, sides=18)
    T([(0, 0, 1.9), (0, 0, 3.0)], 0.035, WD, 6)
    X((0.75, 0.03, 0.42), (0.40, 0, 2.78), RED)
elif kind == 'shells':
    for i, (x, y, r, c) in enumerate(((0, 0, 0.13, PIN), (0.35, 0.18, 0.10, WHI), (-0.28, 0.22, 0.11, ORA))):
        for k in range(5):
            a = -0.9 + k * 0.45
            S((r * 0.28, r * 0.62, r * 0.30), (x + r * 0.5 * math.sin(a), y - r * 0.5 * math.cos(a), r * 0.2), c, rot=(0, 0, math.degrees(a)), sides=8)
    for k in range(5):
        a = k * math.tau / 5
        S((0.10, 0.04, 0.025), (0.1 + 0.08 * math.cos(a), 0.45 + 0.08 * math.sin(a), 0.03), RED, rot=(0, 0, math.degrees(a)), sides=8)

elif kind == 'wheat':
    for k in range(9):
        a = k * 2.4
        r = 0.03 + 0.030 * k
        x, y = r * math.cos(a), r * math.sin(a)
        h = 0.72 + 0.07 * (k % 3)
        T([(x * 0.5, y * 0.5, 0), (x, y, h)], [0.013, 0.010], flat('#c9a73f', 0.9, name='Straw'), 5)
        for j in range(4):
            S((0.030, 0.030, 0.050), (x * 1.04 + 0.014 * (-1) ** j, y * 1.04, h + 0.02 + 0.052 * j), YEL, sides=7)
elif kind == 'page':
    X((0.52, 0.40, 0.07), (0, 0, 0.36), RED, rot=(28, 0, 0), bevel=0.02)
    X((0.47, 0.35, 0.05), (0, -0.015, 0.395), CRE, rot=(28, 0, 0), bevel=0.01)
    for k in range(4):
        X((0.34, 0.018, 0.01), (0, -0.13 + 0.07 * k, 0.357 + 0.037 * k + 0.012), WD, rot=(28, 0, 0), bevel=0)
    X((0.46, 0.34, 0.24), (0, 0.02, 0.12), STO, bevel=0.04)
    S(0.05, (0.2, -0.17, 0.36), GOLD, sides=8)
elif kind == 'gift':
    X((0.5, 0.5, 0.4), (0, 0, 0.2), RED)
    X((0.56, 0.56, 0.10), (0, 0, 0.42), PIN)
    X((0.12, 0.58, 0.49), (0, 0, 0.235), GOLD, bevel=0)
    X((0.58, 0.12, 0.49), (0, 0, 0.235), GOLD, bevel=0)
    for s in (-1, 1):
        S((0.14, 0.06, 0.09), (s * 0.12, 0, 0.55), GOLD, rot=(0, s * 24, 0), sides=10)
# --- places -------------------------------------------------------------------
elif kind == 'gate':
    for s in (-1, 1):
        X((0.34, 0.34, 3.2), (s * 1.9, 0, 1.5), WD, bevel=0.04)
        X((0.6, 0.6, 0.4), (s * 1.9, 0, 0.15), STO, bevel=0.05)
        S(0.24, (s * 1.9, 0, 3.3), GOLD)
        for k in range(5):
            S(0.16, (s * (1.9 + 0.16 * math.cos(k * 2.4)), -0.22, 0.6 + 0.42 * k), (PIN, WHI, YEL, RED, PUR)[k], sides=8)
            S((0.22, 0.16, 0.2), (s * (1.9 - 0.12 * math.cos(k * 2.4)), -0.14, 0.75 + 0.42 * k), GRE, sides=8)
    T([(-1.9, 0, 2.75), (-1.0, 0, 3.25), (0, 0, 3.4), (1.0, 0, 3.25), (1.9, 0, 2.75)], 0.13, WD, 10)
    X((2.0, 0.12, 0.6), (0, -0.14, 3.0), WL, bevel=0.04)
elif kind == 'barrier':
    X((3.4, 0.12, 0.24), (0, 0, 0.9), RED)
    X((3.4, 0.12, 0.24), (0, 0, 0.45), WHI)
    for k in range(4):
        X((0.42, 0.14, 0.25), (-1.2 + 0.8 * k, 0, 0.9), WHI, bevel=0)
    for s in (-1, 1):
        X((0.16, 0.3, 1.2), (s * 1.3, 0, 0.55), WD)
elif kind == 'boat':
    hull = loft('h', [(-1.55, 0.42, 0.08, 0.10), (-1.2, 0.34, 0.45, 0.30), (-0.4, 0.26, 0.68, 0.36), (0.5, 0.26, 0.68, 0.36), (1.2, 0.32, 0.50, 0.30), (1.45, 0.38, 0.36, 0.24)], sides=16, mat=RED, arc=(180, 360), flat_shade=False)
    hull.modifiers.new('s', 'SOLIDIFY').thickness = 0.07
    obs.append(hull)
    for y in (-0.5, 0.45):
        X((1.2, 0.3, 0.07), (0, y, 0.22), WL)
    for s in (-1, 1):
        T([(s * 0.06, -1.55, 0.44), (s * 0.47, -1.2, 0.36), (s * 0.70, -0.4, 0.28), (s * 0.70, 0.5, 0.28), (s * 0.52, 1.2, 0.34), (s * 0.36, 1.46, 0.40)], 0.045, WHI, 7)
        T([(s * 0.55, 0.1, 0.36), (s * 1.25, -0.5, 0.10)], 0.03, WL, 6)
elif kind == 'parasol':
    T([(0, 0, 0), (0.08, 0, 2.2)], 0.035, WHI, 8)
    for k in range(10):
        a0, a1 = math.tau * k / 10, math.tau * (k + 1) / 10
        me = bpy.data.meshes.new('p')
        rim = [(0.08 + 1.25 * math.cos(a), 1.25 * math.sin(a), 1.82) for a in (a0, a1)]
        top = (0.08, 0, 2.35)
        me.from_pydata([rim[0], rim[1], top, (rim[0][0], rim[0][1], 1.78), (rim[1][0], rim[1][1], 1.78), (0.08, 0, 2.28)], [], [(0, 1, 2), (4, 3, 5), (0, 3, 4, 1)])
        o = bpy.data.objects.new('p', me)
        bpy.context.scene.collection.objects.link(o)
        me.materials.append((ORA, WHI)[k % 2])
        obs.append(o)
    X((0.75, 1.8, 0.06), (0.95, 0, 0.06), BLU)
    X((0.15, 1.8, 0.065), (0.95, 0, 0.062), WHI, bevel=0)
elif kind == 'flag':
    T([(0, 0, 0), (0, 0, 4.6)], [0.06, 0.04], WHI, 8)
    S(0.10, (0, 0, 4.65), GOLD, sides=10)
    for k in range(3):
        X((0.5, 0.04, 0.95 - 0.16 * k), (0.28 + 0.48 * k, 0.05 * math.sin(k * 2.0), 4.0), (PUR, YEL, PUR)[k], rot=(0, 0, 12 * (-1) ** k))
elif kind == 'pavilion':
    for k in range(8):
        a = math.tau * (k + 0.5) / 8
        C(0.13, 3.0, (3.0 * math.cos(a), 3.0 * math.sin(a), 1.9), WHI, sides=12)
    L([(0, 0.0), (3.6, 0.0), (3.6, 0.22), (3.4, 0.22), (3.4, 0.42), (0, 0.42)], STO, sides=8, hard=True)
    L([(0, 5.6), (0.35, 5.2), (1.9, 4.2), (3.7, 3.35), (3.6, 3.2), (0, 3.4)], PUR, sides=8, hard=True)
    T(circle(3.6, 3.32, 16), 0.09, GOLD, 6, True)
    S(0.24, (0, 0, 5.75), GOLD)
elif kind == 'royalgate':
    for s in (-1, 1):
        L([(0, 0), (1.1, 0), (1.1, 0.5), (0.9, 0.6), (0.9, 5.2), (1.15, 5.4), (1.15, 5.9), (0, 5.9)], CRE, (s * 3.6, 0, 0), 12)
        L([(0, 7.9), (1.25, 5.9), (0, 5.85)], PUR, (s * 3.6, 0, 0), 12)
        S(0.18, (s * 3.6, 0, 7.95), GOLD)
        X((0.7, 0.06, 1.9), (s * 3.6, -0.95, 3.4), PUR)
        S((0.2, 0.05, 0.2), (s * 3.6, -1.0, 3.6), GOLD)
    X((5.6, 0.7, 1.1), (0, 0, 5.0), CRE, bevel=0.05)
    X((5.7, 0.8, 0.2), (0, 0, 5.6), GOLD)
    for k in range(3):
        S((0.16, 0.08, 0.22 + 0.10 * (k == 1)), (-0.3 + 0.3 * k, -0.38, 5.05), GOLD)
    X((0.9, 0.1, 0.14), (0, -0.38, 4.82), GOLD)
elif kind == 'manor':
    house(9.0, 5.4, 3.4, 2.4, CRE, TEA, WHI, 0.4)
    obs.append(gable_wall('wing', 3.0, 1.6, 3.8, 1.5, mat=WHI))
    obs[-1].rotation_euler.z += math.radians(90)
    obs[-1].location.y = -2.9
    g = gable('r2', 3.2, 1.6, 3.8, 1.5, over=0.3, thick=0.14, mat=TEA, mat2=WHI)
    g.rotation_euler.z += math.radians(90)
    g.location.y = -2.9
    obs.append(g)
    door(0, -4.42, RED, 1.2, 2.1)
    for x in (-3.4, -2.2, 2.2, 3.4):
        win(x, -2.7, 1.8)
    S((0.35, 0.06, 0.35), (0, -4.48, 4.2), GOLD)
    C(0.3, 1.3, (3.0, 1.0, 5.2), RED)
elif kind == 'cabin':
    house(4.6, 3.8, 2.3, 1.9, W, BLU, WD, 0.45)
    for k in range(6):
        for s in (-1, 1):
            C(0.14, 4.7, (0, s * 1.9, 0.4 + 0.33 * k), W if k % 2 else WL, rot=(0, 90, 0), sides=8)
    door(0, -2.0, RED)
    win(-1.45, -2.02, 1.4, 0.6, 0.6, False)
    win(1.45, -2.02, 1.4, 0.6, 0.6, False)
    C(0.25, 1.1, (1.3, 0.6, 3.9), STO)

# --- farm buildings the player places -----------------------------------------
elif kind == 'greenhouse':
    G = flat('#bfeeea', 0.12, name='Window')
    obs.append(gable_wall('g', 4.2, 3.0, 1.7, 1.1, mat=G))
    for x in (-2.1, -1.05, 0, 1.05, 2.1):
        for s in (-1, 1):
            X((0.09, 0.09, 1.7), (x, s * 1.5, 0.85), WHI)
            X((0.09, 1.9, 0.09), (x, s * 0.75, 2.27), WHI, rot=(-s * 36.3, 0, 0))
    X((4.3, 0.12, 0.12), (0, 0, 2.83), WHI)
    for s in (-1, 1):
        X((4.3, 0.12, 0.35), (0, s * 1.5, 0.15), RED)
        X((0.12, 3.1, 0.35), (s * 2.1, 0, 0.15), RED)
    X((0.9, 0.12, 1.5), (0, -1.54, 0.85), WHI)
    X((0.72, 0.14, 1.3), (0, -1.55, 0.85), G, bevel=0)
    for k in range(6):
        S((0.22, 0.22, 0.3), (-1.7 + 0.35 * k if k < 3 else 0.0 + 0.35 * k, -1.8, 0.2), (PIN, YEL, PUR, RED, ORA, PIN)[k], sides=8)
elif kind in ('dairy', 'weaver', 'workshop', 'kitchen', 'lab', 'trophy', 'farmshop', 'pmill'):
    wall, roof, dc, sg = {'dairy': (CRE, YEL, BLU, 'cheese'), 'weaver': (WHI, PIN, PUR, 'yarn'), 'workshop': (WL, TEA, RED, 'saw'), 'kitchen': (CRE, ORA, GRE, 'cake'),
                          'lab': (WHI, PUR, TEA, 'flask'), 'trophy': (CRE, RED, PUR, 'cup'), 'farmshop': (WHI, GRE, ORA, 'cake'), 'pmill': (CRE, RED, BLU, '')}[kind]
    if kind == 'pmill':
        L([(0, 0), (1.7, 0), (1.6, 0.5), (1.15, 3.9), (0, 3.9)], wall, sides=10, hard=True)
        L([(0, 5.2), (0.8, 4.7), (1.45, 3.85), (0, 3.8)], roof, sides=10, hard=True)
        door(0, -1.5, dc, 0.8, 1.5)
        C(0.2, 0.5, (0, -1.45, 3.7), WD, rot=(90, 0, 0))
        for k in range(4):
            a = math.radians(45 + 90 * k)
            X((0.10, 0.08, 2.2), (1.1 * math.cos(a), -1.75, 3.7 + 1.1 * math.sin(a)), WD, rot=(0, 90 - math.degrees(a), 0))
            X((0.62, 0.04, 1.6), (1.35 * math.cos(a) - 0.3 * math.sin(a), -1.76, 3.7 + 1.35 * math.sin(a) + 0.3 * math.cos(a)), (WHI, YEL)[k % 2], rot=(0, 90 - math.degrees(a), 0))
    else:
        house(4.2, 3.4, 2.3, 1.7, wall, roof, WHI if kind in ('lab', 'trophy') else W)
        door(-0.95, -1.72, dc)
        win(0.95, -1.72, 1.35, 0.9, 0.85)
        sign(0, -1.75, 2.75, WHI, sg)
        if kind == 'kitchen':
            C(0.26, 1.4, (1.2, 0.6, 3.7), STO)
        if kind == 'dairy':
            for x in (1.75, 2.15):
                L([(0, 0), (0.17, 0), (0.18, 0.4), (0.10, 0.52), (0.12, 0.62), (0, 0.62)], STD, (x, -2.0, 0))
        if kind == 'lab':
            T([(1.2, 0.4, 3.3), (1.2, 0.4, 4.5)], 0.05, WHI, 6)
            S((0.5, 0.5, 0.16), (1.2, 0.4, 4.5), TEA)
        if kind == 'trophy':
            for s in (-1, 1):
                C(0.14, 2.2, (s * 1.95, -2.2, 1.2), WHI)
            X((4.5, 0.9, 0.16), (0, -2.0, 2.35), GOLD)
        if kind == 'farmshop':
            for k in range(8):
                X((0.5, 1.1, 0.07), (-1.75 + 0.5 * k, -2.2, 2.15), (GRE, WHI)[k % 2], rot=(16, 0, 0))
            X((1.8, 0.6, 0.7), (1.0, -2.4, 0.35), W)
            for k in range(6):
                S(0.14, (0.35 + 0.26 * k, -2.4, 0.78), (RED, ORA, YEL, GRE, PUR, PIN)[k], sides=8)
        if kind == 'workshop':
            for k in range(4):
                C(0.14, 1.6, (2.5, -0.6 + 0.3 * k, 0.15), WD, rot=(0, 90, 0), sides=10)
elif kind == 'beehive':
    for s in (-1, 1):
        X((0.08, 0.5, 0.4), (s * 0.28, 0, 0.2), WD)
    for k in range(3):
        X((0.72, 0.62, 0.3), (0, 0, 0.55 + 0.31 * k), (YEL, WHI, ORA)[k], bevel=0.03)
    X((0.86, 0.76, 0.10), (0, 0, 1.38), TEA)
    X((0.3, 0.05, 0.06), (0, -0.32, 0.48), DARK)
elif kind == 'perch':
    X((0.18, 0.18, 2.2), (0, 0, 1.1), WD)
    obs.append(gable_wall('pw', 1.1, 0.9, 0.8, 0.45, mat=WHI))
    obs[-1].location.z = 2.1
    g = gable('pr', 1.1, 0.9, 2.9, 0.45, over=0.16, thick=0.08, mat=BLU, mat2=WD)
    obs.append(g)
    for s in (-1, 0, 1):
        C(0.11, 0.05, (s * 0.33, -0.46, 2.45), DARK, rot=(90, 0, 0), sides=14)
    X((1.2, 0.35, 0.06), (0, -0.55, 2.22), W)

# --- decoration ---------------------------------------------------------------
elif kind == 'flowerbed':
    X((2.0, 1.0, 0.22), (0, 0, 0.08), WD, bevel=0.04)
    X((1.84, 0.84, 0.08), (0, 0, 0.18), flat('#5a3a28', 1.0, name='Soil'))
    for i in range(5):
        for j in range(3):
            x, y, h = -0.72 + 0.36 * i, -0.28 + 0.28 * j, 0.42 + 0.06 * ((i * 3 + j) % 3)
            T([(x, y, 0.2), (x, y, h)], 0.014, GRE, 5)
            S((0.10, 0.10, 0.06), (x, y, h), (RED, YEL, PIN, PUR, WHI)[(i + j * 2) % 5], sides=10)
            S(0.04, (x, y, h + 0.045), YEL if (i + j * 2) % 5 != 1 else ORA, sides=8)
elif kind == 'flowerpot':
    L([(0, 0), (0.2, 0), (0.28, 0.36), (0.32, 0.36), (0.32, 0.44), (0, 0.44)], ORA)
    S((0.34, 0.34, 0.28), (0, 0, 0.62), GRE)
    for k in range(9):
        a = k * 2.4
        z = 0.58 + 0.03 * k
        r = 0.34 * math.sqrt(max(0.05, 1 - ((z - 0.62) / 0.30) ** 2))
        S(0.075, (r * math.cos(a), r * math.sin(a), z), (PIN, WHI, PUR)[k % 3], sides=8)
elif kind == 'rosearch':
    T([(-1.1, 0, 0), (-1.1, 0, 1.7), (-0.75, 0, 2.5), (0, 0, 2.85), (0.75, 0, 2.5), (1.1, 0, 1.7), (1.1, 0, 0)], 0.07, WHI, 8)
    for k in range(26):
        t = k / 25
        a = math.pi * (1 - t)
        x = 1.1 * math.cos(a)
        z = 1.5 + 1.35 * math.sin(a) if 0.12 < t < 0.88 else 0.3 + 1.2 * ((t if t < 0.5 else 1 - t) / 0.12)
        S((0.2, 0.16, 0.18), (x, 0.06 * (-1) ** k, z), GRE, sides=8)
        S(0.10, (x * 1.02, -0.16 * (-1) ** k, z + 0.05), (PIN, RED, WHI)[k % 3], sides=8)
elif kind == 'minifountain':
    L([(0, 0), (1.2, 0), (1.25, 0.42), (1.05, 0.42), (1.0, 0.18), (0, 0.18)], STO, sides=20)
    L([(0, 0.1), (0.18, 0.1), (0.14, 0.9), (0.55, 1.08), (0.6, 1.18), (0, 1.12)], STO, sides=18)
    L([(0, 0.33), (1.02, 0.33), (1.02, 0.28), (0, 0.28)], flat('#63cfe0', 0.1, name='WaterFlat'), sides=20)
    S((0.10, 0.10, 0.30), (0, 0, 1.35), flat('#a8ecf5', 0.1, name='Splash'))
elif kind == 'picnic':
    X((1.9, 0.8, 0.09), (0, 0, 0.76), W)
    for s in (-1, 1):
        X((1.9, 0.3, 0.08), (0, s * 0.75, 0.45), W)
        for x in (-0.7, 0.7):
            X((0.1, 0.9, 0.1), (x, s * 0.35, 0.38), WD, rot=(s * 48, 0, 0))
    X((0.8, 0.82, 0.02), (0, 0, 0.815), RED)
    for k in range(3):
        S(0.09, (-0.2 + 0.2 * k, 0.05, 0.9), (ORA, GRE, YEL)[k], sides=10)
elif kind == 'swing':
    for s in (-1, 1):
        for t in (-1, 1):
            T([(s * 1.4, t * 0.75, 0), (s * 1.25, 0, 2.5)], 0.07, (BLU, YEL)[(s + 1) // 2], 8)
    T([(-1.35, 0, 2.5), (1.35, 0, 2.5)], 0.07, RED, 8)
    for x in (-0.6, 0.6):
        for dx in (-0.22, 0.22):
            T([(x + dx, 0, 2.5), (x + dx, 0, 0.55)], 0.016, STD, 5)
        X((0.56, 0.26, 0.06), (x, 0, 0.53), W)
elif kind == 'scarecrow':
    T([(0, 0, 0), (0, 0, 1.6)], 0.05, WD, 7)
    T([(-0.75, 0, 1.25), (0.75, 0, 1.25)], 0.045, WD, 7)
    S((0.32, 0.18, 0.42), (0, 0, 1.0), RED)
    for s in (-1, 1):
        T([(s * 0.2, 0, 1.25), (s * 0.62, 0, 1.22)], [0.13, 0.11], RED, 9)
        S((0.10, 0.09, 0.13), (s * 0.72, 0, 1.2), YEL, sides=8)
        S(0.03, (s * 0.08, -0.2, 1.72), DARK, sides=8)
    S((0.22, 0.21, 0.23), (0, 0, 1.67), CRE)
    L([(0, 1.80), (0.44, 1.78), (0.42, 1.84), (0.22, 1.86), (0.12, 2.2), (0, 2.22)], YEL)
    T(circle(0.225, 1.86, 14), 0.03, BLU, 6, True)
elif kind == 'lantern':
    T([(0, 0, 0), (0, 0, 1.5)], 0.04, WD, 7)
    L([(0, 1.5), (0.14, 1.5), (0.18, 1.65), (0.14, 1.82), (0, 1.82)], flat('#ffe2a0', 0.4, name='LampGlass'))
    L([(0, 2.0), (0.22, 1.82), (0, 1.8)], RED)
elif kind == 'gnome':
    S((0.17, 0.15, 0.2), (0, 0, 0.2), BLU)
    S(0.13, (0, 0, 0.44), flat('#f3c6a3', 0.8, name='Skin'))
    L([(0, 0.95), (0.06, 0.78), (0.15, 0.5), (0, 0.48)], RED)
    S((0.12, 0.08, 0.16), (0, -0.09, 0.34), WHI)
    S(0.035, (0, -0.135, 0.44), PIN, sides=8)
    for s in (-1, 1):
        S((0.07, 0.10, 0.045), (s * 0.08, -0.06, 0.04), WD, sides=8)
        S(0.016, (s * 0.045, -0.118, 0.48), DARK, sides=6)
elif kind == 'windspin':
    T([(0, 0, 0), (0, 0, 1.5)], 0.03, WHI, 6)
    for k in range(8):
        a = math.tau * k / 8
        S((0.24, 0.02, 0.10), (0.28 * math.cos(a), -0.08, 1.5 + 0.28 * math.sin(a)), (RED, YEL, GRE, BLU, PUR, ORA, PIN, TEA)[k], rot=(18, -math.degrees(a), 0), sides=8)
    S(0.07, (0, -0.11, 1.5), WHI, sides=10)
elif kind == 'hedge':
    for i, (x, r) in enumerate(((-0.7, 0.5), (0, 0.55), (0.7, 0.5))):
        obs.append(soft(lump('h%d' % i, (r * 1.9, r * 1.5, r * 1.9), (x, 0, 0.42), seed=i + 5, mat=LF, amount=0.06)))
    for k in range(10):
        a = k * 2.4
        S(0.065, (-0.9 + 0.2 * k, -0.36 - 0.05 * math.sin(a), 0.4 + 0.22 * math.sin(a)), (PIN, WHI)[k % 2], sides=8)
elif kind == 'statue':
    X((1.0, 1.4, 0.7), (0, 0, 0.35), STO, bevel=0.06)
    X((1.2, 1.6, 0.15), (0, 0, 0.08), STD)
    obs.append(blob('b', [ball((0, 0.1, 1.45), (0.22, 0.45, 0.25)), *limb([(0, -0.25, 1.55), (0, -0.5, 2.05)], [0.2, 0.12]), ball((0, -0.66, 2.1), (0.10, 0.22, 0.11)),
                           *limb([(0.13, -0.2, 1.4), (0.13, -0.5, 1.15), (0.13, -0.35, 0.85)], [0.09, 0.07, 0.06]), *limb([(-0.13, -0.2, 1.4), (-0.13, -0.18, 1.05), (-0.13, -0.2, 0.7)], [0.09, 0.07, 0.06]),
                           *limb([(0.14, 0.45, 1.4), (0.14, 0.5, 1.05), (0.14, 0.42, 0.7)], [0.12, 0.08, 0.06]), *limb([(-0.14, 0.45, 1.4), (-0.14, 0.5, 1.05), (-0.14, 0.42, 0.7)], [0.12, 0.08, 0.06]),
                           *limb([(0, 0.55, 1.6), (0, 0.8, 1.5), (0, 0.85, 1.1)], [0.09, 0.10, 0.05])], res=0.05, mat=GOLD))

# --- contest gear -------------------------------------------------------------
elif kind == 'tunnel':
    for k in range(7):
        T(circle(0.62, 0, 18), 0.085, (BLU, YEL)[k % 2], 7, True)
        obs[-1].rotation_euler = (math.radians(90), 0, 0)
        obs[-1].location = (0, -1.2 + 0.4 * k, 0.58)
    o = cylinder('tb', 0.60, 2.4, at=(0, 0, 0.58), rot=(90, 0, 0), sides=20, mat=BLU)
    o.data.polygons[0].select = False
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if len(f.verts) > 4], context='FACES')
    bm.to_mesh(o.data)
    bm.free()
    obs.append(soft(o))
elif kind == 'slalom':
    for s in (0,):
        T([(0, 0, 0), (0, 0, 1.2)], 0.045, RED, 8)
        for k in range(3):
            C(0.052, 0.18, (0, 0, 0.25 + 0.36 * k), WHI, sides=10, bevel=0)
        X((0.4, 0.4, 0.05), (0, 0, 0.02), YEL)
elif kind == 'jump':
    for s in (-1, 1):
        X((0.12, 0.5, 0.9), (s * 0.95, 0, 0.42), BLU)
        S(0.10, (s * 0.95, 0, 0.94), YEL, sides=10)
    for z in (0.28, 0.5):
        for k in range(6):
            C(0.045, 0.32, (-0.78 + 0.312 * k, 0, z), (RED, WHI)[k % 2], rot=(0, 90, 0), sides=10, bevel=0)
elif kind == 'seesaw':
    X((0.7, 3.0, 0.08), (0, 0, 0.42), YEL, rot=(-12, 0, 0))
    for y in (-1.25, 1.25):
        X((0.72, 0.4, 0.085), (0, y, 0.42 - y * 0.2126), RED, rot=(-12, 0, 0))
    for s in (-1, 1):
        X((0.1, 0.5, 0.5), (s * 0.4, 0, 0.22), BLU)
elif kind == 'hoop':
    T(circle(1.0, 0, 26), 0.12, YEL, 9, True)
    obs[-1].rotation_euler = (math.radians(90), 0, 0)
    for k in range(8):
        a = math.tau * k / 8
        S((0.17, 0.15, 0.17), (1.0 * math.cos(a), 0, 1.0 * math.sin(a)), (RED, WHI)[k % 2], sides=10)
elif kind == 'plank':
    X((2.0, 3.0, 0.22), (0, 0, -0.11), WL, bevel=0.05)
    for k in range(4):
        X((1.96, 0.04, 0.02), (0, -1.1 + 0.73 * k, 0.005), W, bevel=0)
    X((2.1, 0.12, 0.26), (0, -1.46, -0.11), RED)
    X((2.1, 0.12, 0.26), (0, 1.46, -0.11), RED)
elif kind == 'pen':
    for k in range(4):
        X((0.12, 0.12, 1.0), (-1.5 + k, 0, 0.45), WHI)
    for z in (0.35, 0.72):
        X((3.1, 0.06, 0.14), (0, 0, z), (WHI, YEL)[z > 0.5])

# --- festivals ----------------------------------------------------------------
elif kind == 'tent':
    for k in range(12):
        a0, a1 = math.tau * k / 12, math.tau * (k + 1) / 12
        me = bpy.data.meshes.new('p')
        v = [(2.3 * math.cos(a), 2.3 * math.sin(a), z) for a in (a0, a1) for z in (0.0, 2.1)] + [(0, 0, 4.0)]
        faces = [(1, 3, 4)] + ([] if k in (8, 9) else [(0, 2, 3, 1)])
        me.from_pydata(v, [], faces)
        o = bpy.data.objects.new('p', me)
        bpy.context.scene.collection.objects.link(o)
        me.materials.append((RED, WHI)[k % 2])
        o.modifiers.new('s', 'SOLIDIFY').thickness = 0.05
        obs.append(o)
    T(circle(2.32, 2.1, 24), 0.07, GOLD, 6, True)
    T([(0, 0, 4.0), (0, 0, 4.9)], 0.03, WHI, 6)
    X((0.6, 0.03, 0.32), (0.32, 0, 4.7), YEL)
elif kind == 'maypole':
    T([(0, 0, 0), (0, 0, 6.0)], [0.12, 0.08], WHI, 10)
    for k in range(10):
        a = math.tau * k / 10
        T([(0, 0, 5.6), (1.1 * math.cos(a), 1.1 * math.sin(a), 4.0), (1.9 * math.cos(a), 1.9 * math.sin(a), 1.2)], 0.045, (RED, YEL, GRE, BLU, PUR)[k % 5], 6)
    T(circle(0.8, 5.3, 20), 0.15, GRE, 8, True)
    for k in range(8):
        a = math.tau * k / 8
        S(0.13, (0.8 * math.cos(a), 0.8 * math.sin(a), 5.38), (PIN, YEL, WHI, RED)[k % 4], sides=8)
elif kind == 'lampion':
    G = flat('#ff9d3c', 0.5, name='LampGlass')
    S((0.42, 0.42, 0.36), (0, 0, 0.36), G, sides=16)
    for k in range(8):
        a = math.tau * k / 8
        T([(0.05 * math.cos(a), 0.05 * math.sin(a), 0.71), (0.43 * math.cos(a), 0.43 * math.sin(a), 0.36), (0.1 * math.cos(a), 0.1 * math.sin(a), 0.01)], 0.02, ORA, 5)
    T([(0, 0, 0.7), (0.05, 0, 0.88)], [0.05, 0.03], GRE, 7)
    for s in (-1, 1):
        S((0.07, 0.03, 0.08), (s * 0.15, -0.40, 0.44), DARK, sides=8)
    S((0.17, 0.03, 0.06), (0, -0.40, 0.24), DARK, sides=10)
elif kind == 'xmastree':
    C(0.22, 0.9, (0, 0, 0.4), WD)
    z = 0.8
    for i, (r, h) in enumerate(((1.9, 2.0), (1.5, 1.8), (1.1, 1.6), (0.7, 1.4))):
        o = lathe('lf', [(0, z + 0.25), (r, z), (r * 0.5, z + h * 0.55), (0, z + h)], sides=16, rot=(0, 0, i * 20), mat=flat('#2f8a56', 0.95, name='Fir'))
        obs.append(shade(o, 60))
        for k in range(8):
            a = math.tau * k / 8 + i
            S(0.11, (r * 0.93 * math.cos(a), r * 0.93 * math.sin(a), z + 0.06), (RED, GOLD, BLU, PIN)[(k + i) % 4], sides=8)
        z += h * 0.6
    S((0.26, 0.08, 0.26), (0, 0, z + 0.95), flat('#ffd75a', 0.4, name='LampGlass'))
    for i, (x, y, c, b) in enumerate(((1.0, -1.1, RED, GOLD), (-0.9, -1.2, BLU, WHI), (0.1, -1.6, GRE, RED))):
        X((0.5, 0.5, 0.4), (x, y, 0.2), c)
        X((0.52, 0.1, 0.41), (x, y, 0.2), b, bevel=0)
        X((0.1, 0.52, 0.41), (x, y, 0.2), b, bevel=0)
        S((0.12, 0.08, 0.07), (x, y, 0.44), b, sides=8)
elif kind == 'eggs':
    for i, (x, y, c, d) in enumerate(((0, 0, PIN, WHI), (0.32, 0.12, BLU, YEL), (-0.28, 0.14, YEL, RED))):
        S((0.14, 0.14, 0.19), (x, y, 0.17), c)
        T(circle(0.137, 0.2, 14, (x, y)), 0.018, d, 5, True)
    for k in range(10):
        a = k * 2.4
        T([(0.4 * math.cos(a), 0.35 * math.sin(a) + 0.05, 0), (0.5 * math.cos(a), 0.45 * math.sin(a) + 0.05, 0.2)], [0.03, 0.0], GRE, 4)
else:
    raise SystemExit('unknown kind ' + kind)
join(kind.capitalize(), obs)
