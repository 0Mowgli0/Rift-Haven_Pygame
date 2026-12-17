extends RefCounted
## Small helpers to build low-poly props from primitive meshes.
## `look` is either a Color (a cached matte material is made for it) or a Material.

static var _cache := {}


static func mat(c: Color, emission := 0.0) -> StandardMaterial3D:
	var key := "%s|%s" % [c.to_html(), emission]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	_cache[key] = m
	return m


static func look_mat(look) -> Material:
	if look is Color:
		return mat(look)
	return look


static func add_mesh(parent: Node, mesh: Mesh, pos: Vector3, look, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = look_mat(look)
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func box(parent: Node, size: Vector3, pos: Vector3, look, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return add_mesh(parent, bm, pos, look, rot)


static func sphere(parent: Node, r: float, pos: Vector3, look, scl := Vector3.ONE, segs := 10) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = segs
	sm.rings = maxi(3, int(segs / 2.0))
	var mi := add_mesh(parent, sm, pos, look)
	mi.scale = scl
	return mi


static func cyl(parent: Node, top_r: float, bot_r: float, h: float, pos: Vector3, look, segs := 12, rot := Vector3.ZERO) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	return add_mesh(parent, cm, pos, look, rot)


static func torus(parent: Node, inner: float, outer: float, pos: Vector3, look, rot := Vector3.ZERO) -> MeshInstance3D:
	var tm := TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = outer
	tm.rings = 24
	tm.ring_segments = 6
	return add_mesh(parent, tm, pos, look, rot)


static func pivot(parent: Node, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n
