extends "res://scripts/areas/area.gd"
## The hub outside your house, laid out after
## reference_art/backgrounds/outside_hub.png (40 x 22 tiles, 1 tile = 1.5 m):
## a log cabin in the middle, four rift portals around a clearing, and a
## path out to the town at the top left.

const HUB := Rect2(0, 0, 40, 22)

# Portal look per area id in data/areas.json: frame, swirl colours, stars.
const PORTALS := {
	"green_cave": {"pos": Vector2(20.5, 9.6), "frame": Color(0.22, 0.19, 0.19),
			"a": Color(0.85, 0.22, 0.05), "b": Color(1.0, 0.62, 0.15), "stars": false},
	"frost_hollow": {"pos": Vector2(20.4, 4.4), "frame": Color(0.82, 0.90, 0.97),
			"a": Color(0.55, 0.62, 0.72), "b": Color(0.95, 0.97, 1.0), "stars": false},
	"mossy_ruins": {"pos": Vector2(32.6, 7.6), "frame": Color(0.52, 0.56, 0.48),
			"a": Color(0.15, 0.45, 0.30), "b": Color(0.45, 0.90, 0.60), "stars": false},
	"void_rift": {"pos": Vector2(6.2, 11.4), "frame": Color(0.12, 0.10, 0.20),
			"a": Color(0.08, 0.05, 0.22), "b": Color(0.45, 0.30, 0.95), "stars": true},
}

var areas_data := {}   # set by main.gd before make(): data/areas.json
var bosses_data := {}  # data/bosses.json


func build() -> void:
	T = 1.5
	area_name = "Haven Outside"
	cam_zoom = 1.05
	begin_ground()
	# Path from the town (top left) down to the clearing.
	dirt_path([Vector2(8.4, -18), Vector2(8.4, 1.5), Vector2(8.2, 4), Vector2(9.2, 7), Vector2(12, 9), Vector2(15, 10)], 1.4)
	# Clearing round the magma portal, and spurs to the other portals.
	dirt_path([Vector2(13, 10.5), Vector2(28, 10.5)], 2.6)
	dirt_path([Vector2(20.2, 10), Vector2(20.3, 5.8)], 1.5)
	dirt_path([Vector2(26, 10.5), Vector2(29.5, 10), Vector2(32.6, 10.0)], 1.5)
	dirt_path([Vector2(14, 11), Vector2(9.5, 13), Vector2(6.2, 13.8)], 2.2)
	dirt_path([Vector2(3.5, 13.8), Vector2(9.5, 14.5)], 1.8)
	# Loop round the house and out to the smithy corner.
	dirt_path([Vector2(6, 15), Vector2(9, 17.5), Vector2(13, 19.5), Vector2(16, 20.6)], 1.5)
	dirt_path([Vector2(26, 12), Vector2(28.5, 14), Vector2(29, 17), Vector2(27, 19.8), Vector2(24, 20.6)], 1.5)
	dirt_path([Vector2(15.5, 20.6), Vector2(19.8, 20.4), Vector2(24.5, 20.6)], 1.6)
	dirt_path([Vector2(29, 17), Vector2(33, 18.4), Vector2(37, 18.8)], 1.4)
	cobble_rect(Rect2(13.5, 8.8, 13.5, 3.4))
	cobble_rect(Rect2(30.2, 9.0, 5.0, 2.6))
	cobble_circle(Vector2(19.8, 20.6), 1.3)
	cobble_circle(Vector2(35.8, 18.6), 1.6)
	finish_ground()
	bounds(HUB)

	_cabin()
	_portals()
	_props()
	_cliffs()
	_trees()
	scatter_grass(Rect2(-12, -10, 64, 44), 5500)

	add_spawn("house_door", 19.8, 20.3, PI)
	add_spawn("town_path", 8.5, 3.2, PI)
	add_npc("scout", wp(7.6, 14.6), PI * 0.85, {
		"robe": Color(0.30, 0.52, 0.42), "hat": Color(0.30, 0.30, 0.55), "shirt": Color(0.36, 0.56, 0.46),
		"vest": Color(0.33, 0.45, 0.62), "hair": Color(0.85, 0.72, 0.45), "cape_on": false,
		"headband_on": false, "shield_on": false, "sword_on": false})
	add_npc("blacksmith", wp(34.4, 18.0), PI * 0.9, {
		"apron": Color(0.25, 0.18, 0.13), "beard": Color(0.45, 0.25, 0.14), "hair": Color(0.45, 0.25, 0.14),
		"shirt": Color(0.62, 0.36, 0.26), "vest": Color(0.42, 0.30, 0.22), "pants": Color(0.30, 0.26, 0.24),
		"skin": Color(0.80, 0.60, 0.46), "cape_on": false, "headband_on": false, "shield_on": false,
		"sword_on": false})
	add_interact(wp(8.4, 1.2), "Walk to town", "gate", "", "", {"to": "town", "spawn": "road_home"})


func _cabin() -> void:
	# Log cabin with a front gable, as in the hub picture.
	var n := house(16.8, 12.6, 24.8, 18.6, 3.8, log_mat, shingle_dark_mat, 3.6, true)
	var fz := (18.6 - 12.6) * T * 0.5
	var door_x := lx(n, 19.8)
	door(n, door_x, fz, Color(0.36, 0.22, 0.13))
	for wx: float in [lx(n, 17.9), lx(n, 23.3)]:
		window(n, wx, 2.1, fz, Vector2(1.3, 1.1), DARK_WOOD, 0.8)
	window(n, door_x, 4.9, fz, Vector2(0.9, 0.8), DARK_WOOD, 0.8)
	# Corner posts and a little porch roof.
	var w := 8.0 * T
	for s: float in [-1.0, 1.0]:
		Kit.box(n, Vector3(0.3, 3.8, 0.3), Vector3(s * w * 0.5, 1.9, fz), DARK_WOOD)
	Kit.box(n, Vector3(2.6, 0.12, 1.3), Vector3(door_x, 3.0, fz + 0.6), shingle_dark_mat, Vector3(0.3, 0, 0))
	Kit.box(n, Vector3(1.1, 2.6, 1.1), Vector3(lx(n, 23.4), 7.0, -1.5), plinth_mat)
	var smoke := CPUParticles3D.new()
	var puff := SphereMesh.new()
	puff.radius = 0.25
	puff.height = 0.5
	puff.radial_segments = 6
	puff.rings = 3
	var smoke_mat := StandardMaterial3D.new()
	smoke_mat.albedo_color = Color(0.85, 0.85, 0.85, 0.35)
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = smoke_mat
	smoke.mesh = puff
	smoke.amount = 14
	smoke.lifetime = 3.5
	smoke.direction = Vector3(0.3, 1, 0)
	smoke.spread = 12.0
	smoke.initial_velocity_min = 0.6
	smoke.initial_velocity_max = 1.0
	smoke.gravity = Vector3(0.15, 0.1, 0)
	smoke.scale_amount_min = 0.6
	smoke.scale_amount_max = 1.6
	smoke.position = n.position + Vector3(lx(n, 23.4), 8.5, -1.5)
	add_child(smoke)
	# Warm light from the windows.
	flicker_light(n.position + Vector3(door_x, 2.0, fz + 1.2), Color(1.0, 0.75, 0.45), 0.8, 4.0)
	# Flower bushes round the cabin, a log pile and a lantern.
	bush(wp(16.0, 13.6), 1.2, Color(0.85, 0.35, 0.60), true)
	bush(wp(25.6, 13.6), 1.2, Color(0.70, 0.30, 0.75), true)
	bush(wp(16.1, 17.6), 1.0, Color(0.85, 0.35, 0.60), true)
	bush(wp(25.7, 17.4), 1.1, Color(0, 0, 0, 0), true)
	for i in 5:
		Kit.cyl(self, 0.18, 0.18, 1.4, wp(15.6, 18.9, 0.2 + (i % 3) * 0.32) + Vector3(0, 0, -0.3 + (i % 2) * 0.36 + (i / 3) * 0.18),
				WOOD, 8, Vector3(PI * 0.5, 0, 0))
	solid(wp(15.6, 18.9, 0.5), Vector3(0.9, 1.0, 1.5))
	add_interact(n.position + Vector3(door_x, 0, fz + 1.0), "Go inside", "door", "", "",
			{"to": "home", "spawn": "door"})


func _portals() -> void:
	for id in PORTALS:
		var p: Dictionary = PORTALS[id]
		var pos: Vector2 = p.pos
		var c := wp(pos.x, pos.y)
		portal(c, p.frame, p.a, p.b, p.stars)
		var conf: Dictionary = areas_data.get(id, {})
		var area_title: String = conf.get("name", id)
		var req: String = conf.get("requires", "")
		var text := "The rift to %s swirls before you. The way through is coming soon." % area_title
		if req != "":
			var boss: String = bosses_data.get(req, {}).get("name", req)
			text = "The rift to %s is sealed. It will open once the %s has fallen." % [area_title, boss]
		add_interact(c + Vector3(0, 0, 1.6), "Inspect the rift: %s" % area_title, "portal", area_title, text)

	# Magma portal: lava pool and coal rocks.
	var m: Vector2 = PORTALS.green_cave.pos
	var lava := wp(15.6, 11.9)
	Kit.cyl(self, 1.3, 1.4, 0.08, lava + Vector3(0, 0.04, 0), Kit.mat(Color(1.0, 0.42, 0.08), 2.5), 18)
	for i in 9:
		var a := i * TAU / 9.0
		rock(lava + Vector3(cos(a) * 1.55, 0, sin(a) * 1.4), 0.35, Color(0.18, 0.16, 0.16))
	solid_cyl(lava + Vector3(0, 0.5, 0), 1.6, 1.0)
	flicker_light(lava + Vector3(0, 0.8, 0), Color(1.0, 0.5, 0.2), 1.6, 5.0)
	for o: Vector2 in [Vector2(2.6, 1.3), Vector2(3.4, 0.6), Vector2(-2.4, 1.6)]:
		rock(wp(m.x + o.x, m.y + o.y), 0.45, Color(0.16, 0.14, 0.14), true)
		Kit.sphere(self, 0.12, wp(m.x + o.x, m.y + o.y, 0.35), Kit.mat(Color(1.0, 0.4, 0.1), 2.0), Vector3.ONE, 6)

	# Frost portal: ice crystals and a twisted root over the frame.
	var f: Vector2 = PORTALS.frost_hollow.pos
	var ice := Color(0.70, 0.88, 0.98)
	crystal(wp(f.x + 3.0, f.y + 0.3), 1.6, ice)
	crystal(wp(f.x + 3.5, f.y - 0.1), 1.1, ice, Vector3(0, 0, -0.3))
	crystal(wp(f.x + 2.6, f.y + 0.6), 0.9, ice, Vector3(0.2, 0, 0.35))
	solid_cyl(wp(f.x + 3.1, f.y + 0.3, 1.0), 1.0, 2.0)
	for i in 5:
		var a := PI * (0.15 + i * 0.17)
		Kit.cyl(self, 0.12, 0.16, 1.1, wp(f.x, f.y) + Vector3(cos(a) * 1.75, 1.95 + sin(a) * 2.1, 0.15),
				TRUNK, 6, Vector3(0, 0, a))

	# Mossy ruins: broken columns with ivy round the green portal.
	var r: Vector2 = PORTALS.mossy_ruins.pos
	for o: Vector3 in [Vector3(-2.3, -0.4, 3.4), Vector3(2.3, -0.4, 2.6), Vector3(-2.6, 3.2, 1.6), Vector3(3.6, 3.4, 2.2)]:
		var cp := wp(r.x + o.x, r.y + o.y)
		Kit.cyl(self, 0.38, 0.42, o.z, cp + Vector3(0, o.z * 0.5, 0), stone_mat, 10)
		Kit.box(self, Vector3(1.0, 0.25, 1.0), cp + Vector3(0, o.z + 0.1, 0), stone_mat)
		Kit.sphere(self, 0.4, cp + Vector3(0.1, o.z * 0.7, 0.25), LEAF[0], Vector3(1, 1.6, 0.7), 7)
		solid_cyl(cp + Vector3(0, 1, 0), 0.5, 2.0)
	Kit.box(self, Vector3(3.2, 0.5, 1.0), wp(r.x + 0.4, r.y + 3.6, 0.25), stone_mat, Vector3(0, 0.2, 0.1))
	solid(wp(r.x + 0.4, r.y + 3.6, 0.25), Vector3(3.2, 0.5, 1.0))

	# Void portal: two shrine stones with glowing orbs.
	var v: Vector2 = PORTALS.void_rift.pos
	for o: Vector2 in [Vector2(-3.2, 1.6), Vector2(3.0, 1.2)]:
		var sp := wp(v.x + o.x, v.y + o.y)
		Kit.box(self, Vector3(0.7, 1.2, 0.5), sp + Vector3(0, 0.6, 0), Color(0.42, 0.46, 0.40))
		Kit.box(self, Vector3(0.9, 0.15, 0.7), sp + Vector3(0, 1.25, 0), Color(0.38, 0.42, 0.36))
		Kit.sphere(self, 0.22, sp + Vector3(0, 1.55, 0), Kit.mat(Color(0.45, 0.95, 0.65), 2.0), Vector3.ONE, 10)
		solid(sp + Vector3(0, 0.7, 0), Vector3(0.9, 1.4, 0.7))
	# Faint star pattern on the ground in front of the void portal.
	for i in 7:
		Kit.sphere(self, 0.06, wp(v.x - 1.0 + i * 0.4, v.y + 2.2 + sin(i * 1.7) * 0.6, 0.03),
				Kit.mat(Color(0.75, 0.70, 1.0), 2.5), Vector3.ONE, 6)


func _props() -> void:
	# Glowing mushroom ring by the frost path.
	var ring := wp(13.6, 5.6)
	var caps := [Color(0.40, 0.70, 0.95), Color(0.62, 0.50, 0.92), Color(0.50, 0.85, 0.90)]
	for i in 9:
		var a := i * TAU / 9.0
		mushroom(ring + Vector3(cos(a) * 1.6, 0, sin(a) * 1.2), _rng.randf_range(0.8, 1.8), caps[i % caps.size()])
	mushroom(ring + Vector3(0.2, 0, -0.3), 2.6, caps[0], 1.2)
	solid_cyl(ring + Vector3(0, 0.6, 0), 1.0, 1.2)
	add_interact(ring + Vector3(0, 0, 2.0), "Look at the glowshrooms", "prop", "",
			"Glowshrooms. Hunters say they sprout where rifts will open.")

	# Rift eggs.
	for e: Array in [[Vector2(14.4, 19.3), Color(0.70, 0.45, 0.95), "prism_egg",
			"A prismatic egg hums with rift energy. Best leave it be... for now."],
			[Vector2(36.1, 12.1), Color(1.0, 0.80, 0.35), "sunstone_egg",
			"An egg of living light. It is warm, like a small sun."],
			[Vector2(35.8, 9.4), Color(0.45, 0.85, 0.95), "tide_egg",
			"This egg is cool to the touch and sloshes faintly."]]:
		var ep: Vector2 = e[0]
		var p := wp(ep.x, ep.y)
		Kit.sphere(self, 0.42, p + Vector3(0, 0.5, 0), Kit.mat(e[1], 0.9), Vector3(1, 1.3, 1), 12)
		Kit.sphere(self, 0.2, p + Vector3(0.15, 0.7, 0.3), Kit.mat(Color(1, 1, 1), 1.0), Vector3(0.6, 1, 0.3), 6)
		solid_cyl(p + Vector3(0, 0.5, 0), 0.45, 1.0)
		add_interact(p + Vector3(0, 0, 1.0), "Look at the egg", "prop", "", e[3])

	# Traveller's cairn (bottom left).
	var cairn := wp(4.6, 19.4)
	for i in 5:
		var s := 0.55 - i * 0.09
		Kit.sphere(self, s, cairn + Vector3(_rng.randf_range(-0.05, 0.05), 0.2 + i * 0.32, 0),
				Color(0.62, 0.58, 0.52), Vector3(1.2, 0.6, 1.1), 8)
	solid_cyl(cairn + Vector3(0, 0.8, 0), 0.6, 1.6)
	add_interact(cairn + Vector3(0, 0, 1.1), "Look at the cairn", "prop", "",
			"A traveller's cairn. Someone made it home safely once.")

	# Smithy corner: Torvald's upgrade station.
	var st := wp(36.4, 18.4)
	Kit.box(self, Vector3(2.2, 0.15, 1.1), st + Vector3(0, 0.95, 0), WOOD)
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.15, 0.9, 0.9), st + Vector3(s * 0.95, 0.45, 0), DARK_WOOD)
	Kit.box(self, Vector3(0.5, 0.45, 0.35), st + Vector3(-1.9, 0.22, 0.4), IRON)
	Kit.box(self, Vector3(0.95, 0.22, 0.4), st + Vector3(-1.9, 0.56, 0.4), IRON)
	Kit.box(self, Vector3(1.0, 1.2, 1.0), st + Vector3(1.9, 0.6, -0.3), plinth_mat)
	Kit.box(self, Vector3(0.7, 0.1, 0.7), st + Vector3(1.9, 1.22, -0.3), Kit.mat(Color(1.0, 0.45, 0.1), 2.0))
	flicker_light(st + Vector3(1.9, 1.8, -0.3), Color(1.0, 0.55, 0.25), 1.4, 5.0)
	for i in 3:
		Kit.box(self, Vector3(0.08, 0.5, 0.03), st + Vector3(-0.6 + i * 0.5, 1.28, -0.3), Color(0.8, 0.82, 0.85))
	solid(st + Vector3(0, 0.6, -0.1), Vector3(5.0, 1.2, 1.4))
	add_interact(st + Vector3(0, 0, 1.4), "Use the upgrade station", "station", "Upgrade station",
			"Heart, arm, shield, boots. Torvald can make any of them better. Upgrades are coming soon.")


func _cliffs() -> void:
	# Grassy ledges behind the frost portal and round the mossy ruins.
	for c: Array in [[Rect2(14.5, 0.6, 11.5, 2.2), 2.4], [Rect2(27.5, 2.6, 11.5, 1.8), 2.8],
			[Rect2(37.2, 4.4, 1.8, 9.0), 2.8]]:
		var r: Rect2 = c[0]
		var h: float = c[1]
		var a := wp(r.position.x, r.position.y)
		var size := Vector3(r.size.x * T, h, r.size.y * T)
		var center := a + size * 0.5
		center.y = h * 0.5
		Kit.box(self, size, center, earth_mat)
		Kit.box(self, size + Vector3(0.3, -h + 0.25, 0.3), center + Vector3(0, h * 0.5 + 0.05, 0), Color(0.30, 0.52, 0.18))
		solid(center, size)
		_blocked.append(r)
		for i in int(r.size.x / 2.0):
			rock(a + Vector3(_rng.randf() * size.x, 0, size.z + 0.2), _rng.randf_range(0.3, 0.6), Color(0.45, 0.36, 0.25))


func _trees() -> void:
	for p: Vector3 in [Vector3(4.5, 2.5, 1.2), Vector3(1.8, 6.5, 1.1), Vector3(12.6, 1.8, 1.0),
			Vector3(1.6, 10.0, 1.0), Vector3(2.0, 17.6, 1.2), Vector3(1.4, 21.0, 1.1),
			Vector3(10.8, 21.2, 1.0), Vector3(31.0, 21.1, 1.0), Vector3(36.6, 21.0, 1.1),
			Vector3(38.8, 15.6, 1.1), Vector3(38.8, 2.0, 1.2), Vector3(27.0, 1.2, 1.0),
			Vector3(12.0, 15.2, 0.8), Vector3(25.6, 6.2, 0.9)]:
		if clear_of_roads(p.x, p.y, 0.8):
			pine(p.x, p.y, p.z)
	bush(wp(3.2, 4.6), 1.1, Color(0.80, 0.30, 0.55), true)
	bush(wp(29.0, 20.4), 1.2, Color(0.80, 0.30, 0.55), true)
	bush(wp(11.4, 4.0), 0.9, Color(0, 0, 0, 0), true)
	forest(Rect2(-14, -14, 68, 51), Rect2(-0.6, -0.6, 41.2, 23.2), 2.3, 0.75)
