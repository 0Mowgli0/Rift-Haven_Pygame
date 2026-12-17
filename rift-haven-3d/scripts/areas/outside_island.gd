extends "res://scripts/areas/outside.gd"
## The outside hub as a floating island, using the 3D model made with
## TRELLIS (models/hub_island.glb). If the model file is missing, the
## hand-built hub from outside.gd is used instead.
##
## The model is one single mesh, so collision is made from the mesh itself:
## the hero walks on its paths and bumps into the house, trees and portals.
## Positions below were measured on a top-down render of the model at
## MEASURED_SCALE (0, 0 = island centre, -Z = north/up on screen); wp()
## rescales them, so changing MODEL_SCALE keeps everything lined up.

const MODEL_PATH := "res://models/hub_island.glb"
const MODEL_SCALE := 32.0          # island size: model is 1 unit wide -> 32 m
const MEASURED_SCALE := 50.0       # scale the positions below were measured at
const GROUND_HEIGHT := 5.3         # path surface height (at MEASURED_SCALE)
const MODEL_YAW := -PI * 0.5       # turn it so it matches the concept art
# Walkable edge of the island: radius (m) every 15 degrees, from +X toward +Z.
const EDGE := [22.0, 21.6, 22.2, 23.8, 25.0, 23.6, 22.8, 24.8, 23.2, 23.0, 23.2, 23.8,
		23.6, 22.0, 22.8, 25.0, 26.0, 25.8, 24.4, 22.2, 21.6, 24.0, 24.2, 23.2]


func build() -> void:
	var model := _load_model()
	if model == null:
		super.build()   # no model: use the hand-built hub
		return
	T = MODEL_SCALE / MEASURED_SCALE   # wp() turns measured metres into real ones
	area_name = "Haven Outside"
	cam_zoom = 1.15
	floating = true
	model.scale = Vector3.ONE * MODEL_SCALE
	model.rotation.y = MODEL_YAW
	model.position.y = -GROUND_HEIGHT * T
	_make_collision(model)
	_edge_walls()
	_portal_effects()

	add_spawn("house_door", 3.5, 15.0, PI)
	add_spawn("town_path", -17.0, -9.0, -PI * 0.5)
	add_interact(wp(3.5, 12.8), "Go inside", "door", "", "", {"to": "home", "spawn": "door"})
	add_interact(wp(-20.0, -10.0), "Walk to town", "gate", "", "", {"to": "town", "spawn": "road_home"})
	_portal_interact("green_cave", wp(0.5, -2.5))
	_portal_interact("frost_hollow", wp(-5.0, -13.5))
	_portal_interact("mossy_ruins", wp(9.0, -2.0))
	_portal_interact("void_rift", wp(-12.0, 11.5))
	add_interact(wp(17.0, -1.0), "Look at the egg", "prop", "",
			"A prismatic egg hums with rift energy. Best leave it be... for now.")
	add_interact(wp(-11.0, -8.5), "Look at the egg", "prop", "",
			"This egg is cool to the touch and sloshes faintly.")
	add_interact(wp(13.5, 11.0), "Use the upgrade station", "station", "Upgrade station",
			"Heart, arm, shield, boots. Torvald can make any of them better. Upgrades are coming soon.")

	add_npc("scout", wp(-8.0, 13.5), PI * 0.8, {
		"robe": Color(0.30, 0.52, 0.42), "hat": Color(0.30, 0.30, 0.55), "shirt": Color(0.36, 0.56, 0.46),
		"vest": Color(0.33, 0.45, 0.62), "hair": Color(0.85, 0.72, 0.45), "cape_on": false,
		"headband_on": false, "shield_on": false, "sword_on": false})
	add_npc("blacksmith", wp(12.0, 9.0), PI * 1.2, {
		"apron": Color(0.25, 0.18, 0.13), "beard": Color(0.45, 0.25, 0.14), "hair": Color(0.45, 0.25, 0.14),
		"shirt": Color(0.62, 0.36, 0.26), "vest": Color(0.42, 0.30, 0.22), "pants": Color(0.30, 0.26, 0.24),
		"skin": Color(0.80, 0.60, 0.46), "cape_on": false, "headband_on": false, "shield_on": false,
		"sword_on": false})


## Loads the .glb: through Godot's importer if the editor has imported it,
## otherwise straight from the file at runtime.
func _load_model() -> Node3D:
	var scene: Node3D = null
	if ResourceLoader.exists(MODEL_PATH):
		scene = load(MODEL_PATH).instantiate()
	elif FileAccess.file_exists(MODEL_PATH):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(MODEL_PATH), state) == OK:
			scene = doc.generate_scene(state)
	if scene:
		add_child(scene)
	return scene


## Walkable collision made from the model's own triangles.
func _make_collision(model: Node3D) -> void:
	var faces := PackedVector3Array()
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var xf: Transform3D = global_transform.affine_inverse() * mi.global_transform
		for v in (mi as MeshInstance3D).mesh.get_faces():
			faces.append(xf * v)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)


## Invisible walls just inside the island's edge so you can't walk off.
func _edge_walls() -> void:
	var n := EDGE.size()
	for i in n:
		var a0 := i * TAU / n
		var a1 := (i + 1) * TAU / n
		var r0: float = EDGE[i] * T - 1.0
		var r1: float = EDGE[(i + 1) % n] * T - 1.0
		var p0 := Vector3(cos(a0), 0, sin(a0)) * r0
		var p1 := Vector3(cos(a1), 0, sin(a1)) * r1
		var seg := p1 - p0
		var body := solid((p0 + p1) * 0.5 + Vector3(0, 2, 0), Vector3(0.5, 6, seg.length() + 0.6))
		body.rotation.y = atan2(seg.x, seg.z)


## Coloured glow and drifting sparks at each portal of the model.
func _portal_effects() -> void:
	var glows := [[Vector3(1.0, 2.5, -6.0), Color(1.0, 0.5, 0.15)],
			[Vector3(-7.0, 3.5, -19.0), Color(0.75, 0.88, 1.0)],
			[Vector3(13.0, 3.0, -11.0), Color(0.45, 0.95, 0.6)],
			[Vector3(-14.0, 3.0, 7.0), Color(0.6, 0.4, 1.0)],
			[Vector3(-7.0, 0.8, -3.0), Color(1.0, 0.45, 0.1)]]
	for g in glows:
		var pos: Vector3 = g[0] * T
		var c: Color = g[1]
		flicker_light(pos, c, 2.4, 9.0)
		var sparks := CPUParticles3D.new()
		var dot := SphereMesh.new()
		dot.radius = 0.06
		dot.height = 0.12
		dot.radial_segments = 4
		dot.rings = 2
		dot.material = Kit.mat(c, 4.0)
		sparks.mesh = dot
		sparks.amount = 24
		sparks.lifetime = 2.5
		sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		sparks.emission_sphere_radius = 1.6
		sparks.direction = Vector3.UP
		sparks.spread = 30.0
		sparks.initial_velocity_min = 0.2
		sparks.initial_velocity_max = 0.6
		sparks.gravity = Vector3.ZERO
		sparks.position = pos
		add_child(sparks)


func _portal_interact(id: String, pos: Vector3) -> void:
	var conf: Dictionary = areas_data.get(id, {})
	var area_title: String = conf.get("name", id)
	var req: String = conf.get("requires", "")
	var text := "The rift to %s swirls before you. The way through is coming soon." % area_title
	if req != "":
		var boss: String = bosses_data.get(req, {}).get("name", req)
		text = "The rift to %s is sealed. It will open once the %s has fallen." % [area_title, boss]
	add_interact(pos, "Inspect the rift: %s" % area_title, "portal", area_title, text)
