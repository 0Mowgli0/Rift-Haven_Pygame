extends "res://scripts/areas/area.gd"
## Rift Haven Town, laid out after reference_art/backgrounds/mainTown.png
## (40 x 22 tiles, 1 tile = 1.5 m).

const TOWN := Rect2(0, 0, 40, 22)


func build() -> void:
	T = 1.5
	area_name = "Rift Haven Town"
	begin_ground()
	dirt_path([Vector2(20, -18), Vector2(20, 3), Vector2(19.5, 6.5), Vector2(17.5, 9.5), Vector2(14, 11.5),
			Vector2(11, 13.5), Vector2(7, 15.5), Vector2(2, 16.5), Vector2(-18, 17)], 1.7)
	dirt_path([Vector2(0, 16.8), Vector2(9, 16.2)], 2.4)
	dirt_path([Vector2(19.5, 7.5), Vector2(23, 9.2)], 1.5)
	dirt_path([Vector2(11, 13.5), Vector2(11.6, 18), Vector2(12, 40)], 1.6)
	dirt_path([Vector2(11, 7), Vector2(13, 9.5), Vector2(15.5, 10.8)], 1.0)
	dirt_path([Vector2(5, 13.6), Vector2(6, 15.8)], 1.0)
	dirt_path([Vector2(23.7, 20.4), Vector2(24.2, 40)], 1.0)
	cobble_rect(Rect2(22.6, 8.0, 15.0, 11.6))
	cobble_rect(Rect2(22.6, 4.8, 2.6, 4.0))
	cobble_rect(Rect2(36.0, 10.6, 22.0, 3.0))
	cobble_circle(Vector2(20.2, 17.4), 1.9)
	_paint_segment(_cobble, Vector2(10.4, 7.6), Vector2(11.8, 8.0), 0.9)
	finish_ground()
	bounds(TOWN)

	_potion_shop()
	_weapon_shop()
	_townhall()
	_plaza()
	_garden()
	_signs_and_fences()
	_trees()
	scatter_grass(Rect2(-12, -10, 64, 44), 5000)

	add_spawn("square", 31.0, 10.6)
	add_spawn("road_home", 11.9, 19.6)


# ---------------------------------------------------------------- buildings
func _potion_shop() -> void:
	# "Potion and Item Shop": red-brown planks, vines, striped awning.
	var n := house(7.5, 0.4, 15.8, 6.3, 5.0, plank_mat, shingle_red_mat, 3.4)
	var fz := (6.3 - 0.4) * T * 0.5
	var door_x := lx(n, 11.0)
	door(n, door_x, fz, Color(0.25, 0.38, 0.30))
	var colors := [Color(0.62, 0.30, 0.85), Color(0.30, 0.82, 0.45), Color(0.95, 0.45, 0.25),
			Color(0.35, 0.75, 0.95), Color(0.95, 0.30, 0.55)]
	for wx: float in [lx(n, 8.9), lx(n, 13.9)]:
		window(n, wx, 2.1, fz, Vector2(2.6, 1.7), DARK_WOOD)
		for row in 2:
			Kit.box(n, Vector3(2.5, 0.05, 0.22), Vector3(wx, 1.55 + row * 0.75, fz + 0.2), WOOD)
			for i in 5:
				Kit.sphere(n, 0.11, Vector3(wx - 1.0 + i * 0.5, 1.7 + row * 0.75, fz + 0.2),
						Kit.mat(colors[(i + row * 2) % colors.size()], 1.0), Vector3(1, 1.2, 1), 8)
	var stripes := [Color(0.55, 0.35, 0.75), Color(0.95, 0.85, 0.35), Color(0.35, 0.65, 0.60)]
	for i in 8:
		Kit.box(n, Vector3(0.34, 0.06, 1.3), Vector3(door_x - 1.2 + i * 0.34, 3.05, fz + 0.55),
				stripes[i % stripes.size()], Vector3(0.38, 0, 0))
	sign_board(n, Vector3(door_x, 4.15, fz + 0.12), Vector2(5.0, 1.0), Color(0.93, 0.60, 0.25),
			"Potion and Item Shop", Color(0.18, 0.10, 0.06), 56)
	Kit.box(n, Vector3(0.9, 1.8, 0.9), Vector3(lx(n, 9.0), 7.8, -0.8), plinth_mat)
	for i in 34:
		var vx := _rng.randf_range(-6.0, 6.0)
		var vy := _rng.randf_range(3.4, 5.1)
		if i % 3 == 0:
			vx = (-6.0 if i % 2 == 0 else 6.0) + _rng.randf_range(-0.2, 0.2)
			vy = _rng.randf_range(0.6, 5.0)
		Kit.sphere(n, _rng.randf_range(0.18, 0.34), Vector3(vx, vy, fz + 0.18), LEAF[i % LEAF.size()],
				Vector3(1, 0.8, 0.6), 7)
	var base := wp(12.3, 7.4)
	for i in 6:
		potion_bottle(base + Vector3(i * 0.55 + _rng.randf_range(-0.1, 0.1), 0, _rng.randf_range(-0.25, 0.35)),
				colors[i % colors.size()], 1.0 + (i % 3) * 0.35)
	solid(base + Vector3(1.4, 0.4, 0.1), Vector3(3.6, 0.8, 1.0))
	Kit.box(self, Vector3(0.9, 0.7, 0.9), wp(8.6, 6.9, 0.35), WOOD)
	solid(wp(8.6, 6.9, 0.35), Vector3(0.9, 0.7, 0.9))
	potted_plant(wp(15.0, 7.2))
	add_interact(n.position + Vector3(door_x, 0, fz + 1.0), "Enter Fennwick's Brews", "door", "Fennwick's Brews",
			"Bottles clink on the other side of the door. The shop interior is coming soon.")


func _weapon_shop() -> void:
	# Timber-framed arms shop with weapons in the windows.
	var n := house(1.0, 7.4, 9.2, 13.3, 4.4, plaster_mat, shingle_dark_mat, 3.0)
	var fz := (13.3 - 7.4) * T * 0.5
	var w := (9.2 - 1.0) * T
	var door_x := lx(n, 5.0)
	for bx: float in [-w * 0.5 + 0.12, -2.0, 2.0, w * 0.5 - 0.12]:
		Kit.box(n, Vector3(0.22, 4.4, 0.1), Vector3(bx, 2.2, fz + 0.02), DARK_WOOD)
	for by: float in [0.5, 2.9, 4.3]:
		Kit.box(n, Vector3(w, 0.2, 0.1), Vector3(0, by, fz + 0.02), DARK_WOOD)
	for s: float in [-1.0, 1.0]:
		Kit.box(n, Vector3(0.16, 1.9, 0.1), Vector3(s * (w * 0.5 - 1.3), 3.6, fz + 0.03), DARK_WOOD, Vector3(0, 0, s * 0.9))
	door(n, door_x, fz, Color(0.38, 0.22, 0.13))
	Kit.box(n, Vector3(1.2, 0.03, 0.6), Vector3(door_x, 0.47, fz + 0.5), Color(0.75, 0.2, 0.2))
	for wx: float in [-w * 0.5 + 1.95, w * 0.5 - 1.95]:
		window(n, wx, 1.75, fz, Vector2(2.4, 1.6), DARK_WOOD)
		for i in 4:
			var sx := wx - 0.9 + i * 0.6
			Kit.box(n, Vector3(0.07, 1.1, 0.03), Vector3(sx, 1.85, fz + 0.14), Color(0.82, 0.84, 0.86))
			Kit.box(n, Vector3(0.28, 0.05, 0.04), Vector3(sx, 1.35, fz + 0.15), DARK_WOOD)
			if i % 2 == 1:
				Kit.box(n, Vector3(0.3, 0.25, 0.03), Vector3(sx + 0.12, 2.2, fz + 0.15), Color(0.7, 0.72, 0.75))
	sign_board(n, Vector3(door_x, 3.5, fz + 0.15), Vector2(2.8, 0.7), Color(0.72, 0.52, 0.30),
			"ARMS & ARMOUR", Color(0.15, 0.08, 0.04), 44)
	barrel(wp(9.8, 12.6))
	for i in 3:
		Kit.box(self, Vector3(0.05, 1.6, 0.05), wp(9.8, 12.6, 1.2) + Vector3(-0.15 + i * 0.15, 0, 0),
				WOOD, Vector3(0, 0, -0.2 + i * 0.2))
	add_interact(n.position + Vector3(door_x, 0, fz + 1.0), "Enter Steelwright's Arms", "door", "Steelwright's Arms",
			"You can hear a hammer ringing inside. The shop interior is coming soon.")


func _townhall() -> void:
	# Stone town hall with a front gable over an arched door.
	var n := house(25.4, 0.4, 36.6, 8.0, 5.2, stone_mat, slate_mat, 4.2)
	var fz := (8.0 - 0.4) * T * 0.5
	var door_x := lx(n, 31.0)
	var gable_len := fz + 0.6
	roof(n, Vector3(door_x, 5.2, fz - gable_len * 0.5 + 0.6), gable_len, 5.4, 3.2, 0.5, slate_mat, stone_mat, PI * 0.5)
	Kit.box(n, Vector3(5.4, 5.2, 0.6), Vector3(door_x, 2.6, fz + 0.3), stone_mat)
	solid(n.position + Vector3(door_x, 2.6, fz + 0.3), Vector3(5.4, 5.2, 0.6))
	var fz2 := fz + 0.6
	door(n, door_x, fz2, Color(0.40, 0.24, 0.14), 1.5, 2.5)
	Kit.cyl(n, 0.85, 0.85, 0.12, Vector3(door_x, 3.15, fz2 + 0.02), plinth_mat, 16, Vector3(PI * 0.5, 0, 0))
	sign_board(n, Vector3(door_x, 6.4, fz2 + 0.08), Vector2(2.6, 0.9), Color(0.62, 0.40, 0.22),
			"TOWN HALL", Color(0.98, 0.88, 0.62), 52)
	for wx: float in [lx(n, 27.9), lx(n, 34.3)]:
		window(n, wx, 2.6, fz, Vector2(2.2, 1.8), Color(0.32, 0.30, 0.30))
	for i in 2:
		var gx := lx(n, 27.9) - 0.5 + i * 1.0
		Kit.sphere(n, 0.3, Vector3(gx, 2.4, fz + 0.15), Color(0.45, 0.47, 0.52), Vector3(1, 1.2, 0.6), 8)
		Kit.box(n, Vector3(0.6, 0.25, 0.1), Vector3(gx, 2.85, fz + 0.15), Color(0.45, 0.47, 0.52))
	for z: float in [2.6, 6.2]:
		var p := wp(38.0, z)
		Kit.box(self, Vector3(1.2, 0.8, 1.2), p + Vector3(0, 0.4, 0), plinth_mat)
		Kit.cyl(self, 0.32, 0.42, 1.4, p + Vector3(0, 1.5, 0), LIGHT_STONE, 10)
		Kit.sphere(self, 0.28, p + Vector3(0, 2.45, 0), LIGHT_STONE, Vector3.ONE, 10)
		for s: float in [-1.0, 1.0]:
			Kit.box(self, Vector3(0.08, 0.9, 0.6), p + Vector3(s * 0.42, 1.8, 0.1), LIGHT_STONE, Vector3(0, 0, s * 0.35))
		solid(p + Vector3(0, 1.2, 0), Vector3(1.2, 2.4, 1.2))
	for b: Vector2 in [Vector2(25.0, 8.8), Vector2(26.2, 9.0), Vector2(27.4, 8.8), Vector2(26.0, 8.4)]:
		var s := _rng.randf_range(0.6, 1.0)
		var bp := wp(b.x, b.y, s * 0.3)
		Kit.box(self, Vector3(s, s * 0.6, s * 0.8), bp, LIGHT_STONE.darkened(_rng.randf() * 0.15),
				Vector3(0, _rng.randf() * PI, 0))
		solid(bp, Vector3(s, s * 0.6, s * 0.8))
	var anvil := wp(33.8, 9.0)
	Kit.box(self, Vector3(0.5, 0.5, 0.4), anvil + Vector3(0, 0.25, 0), IRON)
	Kit.box(self, Vector3(1.0, 0.25, 0.45), anvil + Vector3(0, 0.62, 0), IRON)
	Kit.cyl(self, 0.0, 0.2, 0.5, anvil + Vector3(0.7, 0.62, 0), IRON, 8, Vector3(0, 0, PI * 0.5))
	solid(anvil + Vector3(0.1, 0.4, 0), Vector3(1.4, 0.8, 0.6))
	add_interact(n.position + Vector3(door_x, 0, fz2 + 1.0), "Enter the Town Hall", "door", "Town Hall",
			"Rubble the Stonemason keeps his workshop in here. The interior is coming soon.")


# ----------------------------------------------------------------- the square
func _plaza() -> void:
	var c := wp(31.0, 15.0)
	Kit.cyl(self, 2.1, 2.25, 0.7, c + Vector3(0, 0.35, 0), plinth_mat, 24)
	Kit.cyl(self, 1.85, 1.85, 0.04, c + Vector3(0, 0.72, 0), water_mat, 24)
	Kit.cyl(self, 0.32, 0.5, 1.4, c + Vector3(0, 1.0, 0), plinth_mat, 12)
	Kit.cyl(self, 0.95, 0.5, 0.35, c + Vector3(0, 1.8, 0), plinth_mat, 16)
	Kit.cyl(self, 0.85, 0.85, 0.03, c + Vector3(0, 1.98, 0), water_mat, 16)
	Kit.cyl(self, 0.12, 0.2, 0.6, c + Vector3(0, 2.2, 0), plinth_mat, 8)
	var spray := CPUParticles3D.new()
	var drop := SphereMesh.new()
	drop.radius = 0.05
	drop.height = 0.1
	drop.radial_segments = 6
	drop.rings = 3
	drop.material = water_mat
	spray.mesh = drop
	spray.amount = 70
	spray.lifetime = 1.0
	spray.direction = Vector3.UP
	spray.spread = 22.0
	spray.initial_velocity_min = 2.2
	spray.initial_velocity_max = 2.9
	spray.gravity = Vector3(0, -9.8, 0)
	spray.scale_amount_min = 0.6
	spray.scale_amount_max = 1.3
	spray.position = c + Vector3(0, 2.5, 0)
	add_child(spray)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.6, 0.85, 1.0)
	glow.light_energy = 0.6
	glow.omni_range = 4.0
	glow.position = c + Vector3(0, 1.2, 0)
	add_child(glow)
	solid_cyl(c + Vector3(0, 0.6, 0), 2.25, 1.2)
	add_interact(wp(31.0, 13.1), "Look at the fountain", "prop", "",
			"Clear water whispers over old stone. You feel steadier somehow.")

	var nb := wp(27.7, 15.2)
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.14, 1.9, 0.14), nb + Vector3(s * 0.85, 0.95, 0), DARK_WOOD)
	Kit.box(self, Vector3(1.9, 1.2, 0.12), nb + Vector3(0, 1.4, 0), WOOD)
	var notes := [Color(0.95, 0.92, 0.82), Color(0.9, 0.85, 0.7), Color(0.95, 0.9, 0.75)]
	for i in 4:
		Kit.box(self, Vector3(0.4, 0.45, 0.02), nb + Vector3(-0.6 + i * 0.4, 1.4 + (i % 2) * 0.15, 0.07),
				notes[i % notes.size()], Vector3(0, 0, _rng.randf_range(-0.1, 0.1)))
	solid(nb + Vector3(0, 1.0, 0), Vector3(2.0, 2.0, 0.4))
	add_interact(nb + Vector3(0, 0, 1.2), "Read the notice board", "prop", "Notice board",
			"\"Rift hunters wanted - ask Scout Lira.\"   \"Lost: one chicken, answers to Duchess.\"   \"Town hall open for stonework orders.\"")

	for i in 12:
		var fp := wp(31.4 + i * 0.5, 20.9)
		Kit.box(self, Vector3(0.07, 0.8, 0.07), fp + Vector3(0, 0.4, 0), IRON)
		Kit.sphere(self, 0.07, fp + Vector3(0, 0.82, 0), IRON, Vector3.ONE, 6)
	Kit.box(self, Vector3(5.5 * T, 0.05, 0.05), wp(34.15, 20.9, 0.65), IRON)
	solid(wp(34.15, 20.9, 0.5), Vector3(8.5, 1.0, 0.3))
	for i in 40:
		var fp := wp(_rng.randf_range(31.5, 37.0), _rng.randf_range(19.4, 20.6))
		Kit.sphere(self, 0.12, fp + Vector3(0, 0.35, 0), Kit.mat(FLOWERS[i % FLOWERS.size()], 0.1), Vector3.ONE, 6)
		Kit.box(self, Vector3(0.03, 0.35, 0.03), fp + Vector3(0, 0.17, 0), LEAF[1])


# ----------------------------------------------------------------- garden
func _garden() -> void:
	fence(Vector2(14.5, 12.0), Vector2(26.0, 12.0))
	fence(Vector2(14.5, 12.0), Vector2(14.5, 20.6))
	fence(Vector2(26.0, 12.0), Vector2(26.0, 20.6))
	fence(Vector2(14.5, 20.6), Vector2(22.9, 20.6))
	fence(Vector2(24.6, 20.6), Vector2(26.0, 20.6))
	var b := wp(20.2, 13.4)
	Kit.box(self, Vector3(2.6, 0.12, 0.7), b + Vector3(0, 0.55, 0), WOOD)
	Kit.box(self, Vector3(2.6, 0.6, 0.1), b + Vector3(0, 0.95, -0.32), WOOD)
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.12, 0.55, 0.6), b + Vector3(s * 1.15, 0.27, 0), DARK_WOOD)
	solid(b + Vector3(0, 0.5, 0), Vector3(2.7, 1.0, 0.8))
	potted_plant(wp(17.6, 13.6), true)
	potted_plant(wp(22.8, 13.6), true)
	for x: float in [17.2, 23.4]:
		var p := wp(x, 16.6)
		Kit.box(self, Vector3(1.0, 1.0, 1.6), p + Vector3(0, 0.5, 0), WOOD)
		Kit.box(self, Vector3(0.9, 0.1, 1.5), p + Vector3(0, 1.0, 0), Color(0.3, 0.2, 0.12))
		bush(p + Vector3(0, 0.6, 0), 0.7)
		solid(p + Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 1.6))
	var bb := wp(18.9, 17.8)
	Kit.cyl(self, 0.15, 0.3, 0.9, bb + Vector3(0, 0.45, 0), LIGHT_STONE, 10)
	Kit.cyl(self, 0.55, 0.25, 0.25, bb + Vector3(0, 1.0, 0), LIGHT_STONE, 14)
	Kit.cyl(self, 0.48, 0.48, 0.03, bb + Vector3(0, 1.12, 0), water_mat, 14)
	solid_cyl(bb + Vector3(0, 0.6, 0), 0.5, 1.2)
	barrel(wp(16.6, 19.4))
	barrel(wp(17.4, 19.8))
	bush(wp(15.6, 14.8), 1.3, Color(0, 0, 0, 0), true)
	bush(wp(15.7, 18.2), 1.1, Color(0, 0, 0, 0), true)
	bush(wp(25.0, 15.6), 1.2, Color(0.55, 0.15, 0.45), true)
	bush(wp(24.9, 13.0), 0.9)
	_blocked.append(Rect2(14.5, 12.0, 11.5, 8.6))
	add_interact(wp(23.75, 21.3), "Enter The Magical Gardens", "gate", "The Magical Gardens",
			"Bloom-lined paths glow beyond the gate. This area is coming soon.")
	add_interact(wp(20.2, 14.4), "Sit on the bench", "prop", "",
			"You rest a moment. Somewhere a bee hums a tune the town bell used to play.")


# ---------------------------------------------------------- signs & fences
func _signs_and_fences() -> void:
	var sp := wp(22.3, 2.8)
	Kit.box(self, Vector3(0.22, 4.0, 0.22), sp + Vector3(0, 2.0, 0), DARK_WOOD)
	sign_board(self, sp + Vector3(0, 3.4, 0.15), Vector2(2.4, 0.8), Color(0.62, 0.40, 0.22),
			"RIFTS &", Color(0.98, 0.90, 0.70), 60, Vector3(0, -0.15, 0))
	sign_board(self, sp + Vector3(0, 2.5, 0.15), Vector2(2.4, 0.8), Color(0.62, 0.40, 0.22),
			"BEYOND", Color(0.98, 0.90, 0.70), 60, Vector3(0, 0.1, 0))
	solid(sp + Vector3(0, 1, 0), Vector3(0.4, 2, 0.4))
	add_interact(wp(20.2, 2.0), "Follow the road to Rifts & Beyond", "gate", "Rifts & Beyond",
			"The road climbs toward the rift scars. This area is coming soon.")
	for i in 4:
		var p := wp(22.2, 4.6 + i * 1.0)
		Kit.box(self, Vector3(0.18, 1.2, 0.18), p + Vector3(0, 0.6, 0), DARK_WOOD)
	solid(wp(22.2, 6.1, 0.6), Vector3(0.3, 1.2, 3.0 * T + 0.3))
	var gp := wp(25.0, 21.4)
	Kit.box(self, Vector3(0.18, 2.4, 0.18), gp + Vector3(0, 1.2, 0), DARK_WOOD)
	sign_board(self, gp + Vector3(0, 1.9, 0.12), Vector2(2.6, 0.9), Color(0.62, 0.40, 0.22),
			"THE MAGICAL\nGARDENS", Color(0.98, 0.90, 0.70), 40)
	fence(Vector2(13.8, 21.6), Vector2(19.0, 21.6))
	fence(Vector2(26.6, 21.6), Vector2(30.8, 21.6))
	add_interact(wp(11.9, 21.2), "Take the road home", "gate", "", "",
			{"to": "outside", "spawn": "town_path"})


# ------------------------------------------------------------------- trees
func _trees() -> void:
	var town_trees := [[1.8, 1.8, 1.1], [4.4, 1.4, 1.0], [17.0, 0.9, 1.0], [24.2, 0.8, 0.9],
			[39.0, 1.2, 1.1], [39.2, 5.6, 1.0], [38.9, 8.9, 0.9], [0.9, 10.4, 1.0], [0.8, 13.0, 0.9],
			[6.5, 19.3, 1.1], [1.6, 20.5, 1.2], [27.6, 21.0, 0.8], [39.0, 19.6, 1.1], [39.2, 16.0, 0.9],
			[16.6, 3.2, 0.7]]
	for t in town_trees:
		tree(t[0], t[1], t[2])
	bush(wp(9.6, 19.4), 1.2, Color(0, 0, 0, 0), true)
	bush(wp(17.3, 5.6), 1.0, Color(0.85, 0.35, 0.55), true)
	bush(wp(4.2, 5.6), 1.1, Color(0, 0, 0, 0), true)
	bush(wp(38.6, 14.6), 1.0, Color(0, 0, 0, 0), true)
	forest(Rect2(-14, -14, 68, 51), Rect2(-0.6, -0.6, 41.2, 23.2))
