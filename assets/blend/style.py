"""Shared look of all Wildbrook models: soft low-poly, plain warm colours."""
from wasd_model import *

options(density=40, max_atlas=512, ao=0.55)

CREAM = '#f3e3c3'
WHITE = '#f6f1e6'
TERRA = '#d9694a'
ROOF_BLUE = '#5f8fae'
ROOF_GREEN = '#7aa35a'
WOOD = '#a9713f'
WOOD_D = '#7a4e2d'
WOOD_L = '#c9975e'
STONE = '#b9b3a6'
STONE_D = '#8f8a80'
BARN = '#c4523d'
HAY = '#e8bf55'
LEAF = '#7fb04a'
METAL = '#8f9aa3'


def m(color, rough=0.9):
    return material('plain', color, wear=0.0, dirt=0.25, rough=rough, bump=0.0)


def loft(name, rings, sides=10, mat=None, arc=None, grow=1.0, cap=True, x=0.0, flat_shade=True):
    """Rings along a path in the YZ plane: (y, z, half width, half height). arc=(a0, a1) in degrees
    keeps only part of each ring (90 is the top), as for a saddle cloth."""
    n = len(rings)
    verts, faces = [], []
    for i, (y, z, rx, ru) in enumerate(rings):
        a = rings[max(i - 1, 0)]
        b = rings[min(i + 1, n - 1)]
        t = Vector((0.0, b[0] - a[0], b[1] - a[1])).normalized()
        up = Vector((0.0, -t.z, t.y))
        if t.y < 0:
            up = -up
        if abs(t.y) < 0.35:
            up = Vector((0.0, -1.0, 0.0)) if abs(t.y) < 0.02 else (up if up.y < 0 else -up)
        c = Vector((x, y, z))
        count = sides if arc is None else sides + 1
        for k in range(count):
            if arc is None:
                ang = math.radians(90.0) + math.tau * k / sides
            else:
                ang = math.radians(arc[0] + (arc[1] - arc[0]) * k / sides)
            p = c + Vector((1, 0, 0)) * (math.cos(ang) * rx * grow) + up * (math.sin(ang) * ru * grow)
            verts.append(p[:])
    count = sides if arc is None else sides + 1
    for i in range(n - 1):
        for k in range(sides):
            k2 = (k + 1) % count
            faces.append((i * count + k, i * count + k2, (i + 1) * count + k2, (i + 1) * count + k))
    if arc is None and cap:
        faces.append(tuple(range(count)))
        faces.append(tuple((n - 1) * count + k for k in reversed(range(count))))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if arc is not None:
        mid = sum((f.normal.z for f in bm.faces)) if bm.faces else 1
        if mid < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if mat is not None:
        me.materials.append(mat)
    shade(ob, 0 if flat_shade else 40)
    return ob


def facet(ob):
    return shade(ob, 0)


def lump(name, size, at, seed=0, mat=None, sub=2, amount=0.16):
    """A faceted soft ball: foliage, bushes, clouds."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=0.5)
    rng = np.random.default_rng(seed)
    for v in bm.verts:
        k = 1.0 + float(rng.uniform(-amount, amount))
        v.co = Vector((v.co.x * size[0] * k + at[0], v.co.y * size[1] * k + at[1], v.co.z * size[2] * k + at[2]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if mat is not None:
        me.materials.append(mat)
    return shade(ob, 0)


def gable(name, w, d, z0, rise, over=0.35, thick=0.16, mat=None, mat2=None):
    """A gabled roof, ridge along X: two thick slabs and a ridge beam."""
    half = d / 2 + over
    ang = math.degrees(math.atan2(rise, d / 2))
    length = math.hypot(half, half * rise / (d / 2))
    obs = []
    for s in (-1, 1):
        cy = s * half / 2
        cz = z0 + rise - (half * rise / (d / 2)) / 2 + thick * 0.4
        obs.append(box(name + str(s), (w + over * 2, length, thick), at=(0, cy, cz), rot=(-s * ang, 0, 0), bevel=0.03, mat=mat))
    obs.append(box(name + 'r', (w + over * 2 + 0.1, 0.24, 0.16), at=(0, 0, z0 + rise + thick * 0.75), bevel=0.04, mat=mat2 or mat))
    return join(name, obs)


def gable_wall(name, w, d, h, rise, mat=None):
    """House body with triangular gables on the X ends."""
    return extrude(name, [(-d / 2, 0), (d / 2, 0), (d / 2, h), (0, h + rise), (-d / 2, h)], w, rot=(0, 0, 90), bevel=0.04, mat=mat)
