class_name Bake
extends RefCounted
## Joins the surfaces of a body part into one, with the flat colours kept in its vertices, so it draws in one call.
## Vertex alpha says what a vertex is: 1 the coat pattern, 0.5 glossy, 0 a plain colour.

static var _kept := {}
static var _cloth: StandardMaterial3D


static func cloth() -> StandardMaterial3D:
	if _cloth == null:
		_cloth = HorseVisual._paint(Color.WHITE, 0.85)
		_cloth.vertex_color_use_as_albedo = true
		_cloth.vertex_color_is_srgb = true
	return _cloth


## `colors` maps material names to colours; "Coat" keeps its pattern. Returns null when a surface has a texture.
static func join(mesh: Mesh, colors: Dictionary) -> ArrayMesh:
	var key := [mesh.get_rid()]
	var tones: Array[Color] = []
	for i in mesh.get_surface_count():
		var mat := mesh.surface_get_material(i) as StandardMaterial3D
		if mat == null or mat.albedo_texture != null:
			return null
		var c: Color = colors.get(mat.resource_name, mat.albedo_color)
		c.a = 1.0 if mat.resource_name == "Coat" else (0.5 if mat.resource_name in ["Eye", "Glint"] else 0.0)
		tones.append(c)
		key.append(c.to_rgba32() if c.a < 1.0 else -1)
	if _kept.has(key):
		return _kept[key]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	for i in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(i)
		var base := v.size()
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		v.append_array(vs)
		n.append_array(a[Mesh.ARRAY_NORMAL])
		var part := PackedColorArray()
		part.resize(vs.size())
		part.fill(tones[i])
		col.append_array(part)
		var ids: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
		for k in ids.size():
			ids[k] += base
		idx.append_array(ids)
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v
	out[Mesh.ARRAY_NORMAL] = n
	out[Mesh.ARRAY_COLOR] = col
	out[Mesh.ARRAY_INDEX] = idx
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	_kept[key] = made
	return made


## Puts the joined mesh on `m`; false when it has to stay as it is.
static func wear(m: MeshInstance3D, colors: Dictionary, mat: Material) -> bool:
	if not m.has_meta("raw"):
		m.set_meta("raw", m.mesh)
	var made := join(m.get_meta("raw"), colors)
	if made == null:
		return false
	m.mesh = made
	m.set_surface_override_material(0, mat)
	return true


## Seconds to let pass before a body moves again: far or unseen ones move seldom.
static func pause_for(n: Node3D) -> float:
	var cam := n.get_viewport().get_camera_3d()
	if cam == null:
		return 0.0
	var at := n.global_position
	var d := cam.global_position.distance_to(at)
	if d > 9.0 and not cam.is_position_in_frustum(at + Vector3(0, 0.8, 0)):
		return 0.2
	return 0.0 if d < 24.0 else (0.05 if d < 45.0 else 0.12)
