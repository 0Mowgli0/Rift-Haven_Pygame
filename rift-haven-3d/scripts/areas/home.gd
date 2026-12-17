extends "res://scripts/areas/area.gd"
## Your house, where the game starts. Laid out after
## reference_art/backgrounds/home_base.png. Measured in metres (T = 1):
## the room is 13 m wide (x) and 7 m deep (z); the back wall is at z = 0
## and the low front wall with the door at z = 7. No ceiling, so the
## top-down camera can look in.

const W := 13.0
const D := 7.0
const WALL_H := 3.2

var floor_mat: ShaderMaterial
var paper_mat: ShaderMaterial
var panel_mat: ShaderMaterial


func build() -> void:
	T = 1.0
	area_name = "Home"
	interior = true
	cam_zoom = 0.72
	floor_mat = brick(Color(0.66, 0.44, 0.22), Color(0.58, 0.38, 0.19), Color(0.36, 0.22, 0.11), Vector2(1.7, 0.3), 0.025)
	paper_mat = brick(Color(0.86, 0.78, 0.60), Color(0.80, 0.72, 0.55), Color(0.74, 0.66, 0.50), Vector2(0.3, 50.0), 0.04)
	panel_mat = brick(Color(0.45, 0.29, 0.15), Color(0.40, 0.26, 0.13), Color(0.25, 0.15, 0.07), Vector2(0.6, 50.0), 0.06)

	_room()
	_back_wall_furniture()
	_bed_corner()
	_kitchen()
	_dining()
	_rug()

	add_spawn("bed", 10.6, 1.8, PI)
	add_spawn("door", 6.45, 6.0, 0.0)
	add_npc("elder", Vector3(5.9, 0, 2.3), PI * 0.9, {
		"robe": Color(0.42, 0.32, 0.52), "shirt": Color(0.50, 0.40, 0.60), "vest": Color(0.40, 0.30, 0.50),
		"hair": Color(0.82, 0.82, 0.84), "bun": Color(0.82, 0.82, 0.84), "skin": Color(0.86, 0.70, 0.60),
		"cape": Color(0.62, 0.45, 0.28), "headband_on": false, "shield_on": false, "sword_on": false})
	add_npc("chef", Vector3(10.2, 0, 5.0), PI * 1.4, {
		"apron": Color(0.95, 0.93, 0.88), "chef_hat": Color(0.97, 0.96, 0.93), "shirt": Color(0.90, 0.88, 0.82),
		"vest": Color(0.86, 0.83, 0.76), "pants": Color(0.35, 0.30, 0.28), "beard": Color(0.30, 0.18, 0.10),
		"hair": Color(0.30, 0.18, 0.10), "cape_on": false, "headband_on": false, "shield_on": false,
		"sword_on": false})


func _room() -> void:
	floor_collider()
	Kit.box(self, Vector3(W, 0.2, D), Vector3(W * 0.5, -0.1, D * 0.5), floor_mat)
	# Back and side walls: wallpaper above wooden panelling, with a top beam.
	var walls := [[Vector3(W * 0.5, 0, -0.15), Vector3(W + 0.6, 0, 0.3)],
			[Vector3(-0.15, 0, D * 0.5), Vector3(0.3, 0, D + 0.3)],
			[Vector3(W + 0.15, 0, D * 0.5), Vector3(0.3, 0, D + 0.3)]]
	for w: Array in walls:
		var c: Vector3 = w[0]
		var s: Vector3 = w[1]
		Kit.box(self, Vector3(s.x, WALL_H, s.z), c + Vector3(0, WALL_H * 0.5, 0), paper_mat)
		Kit.box(self, Vector3(s.x + 0.04, 1.1, s.z + 0.04), c + Vector3(0, 0.55, 0), panel_mat)
		Kit.box(self, Vector3(s.x + 0.08, 0.1, s.z + 0.08), c + Vector3(0, 1.12, 0), DARK_WOOD)
		Kit.box(self, Vector3(s.x + 0.12, 0.25, s.z + 0.12), c + Vector3(0, WALL_H, 0), DARK_WOOD.darkened(0.2))
		solid(c + Vector3(0, WALL_H * 0.5, 0), Vector3(s.x, WALL_H, s.z))
	# Low front wall (cut away so the camera can see in), with the doorway.
	var door_x := 6.45
	for seg: Vector2 in [Vector2(-0.3, door_x - 0.7), Vector2(door_x + 0.7, W + 0.3)]:
		var seg_len := seg.y - seg.x
		var c := Vector3((seg.x + seg.y) * 0.5, 0.25, D + 0.15)
		Kit.box(self, Vector3(seg_len, 0.5, 0.3), c, panel_mat)
		Kit.box(self, Vector3(seg_len + 0.04, 0.08, 0.34), c + Vector3(0, 0.27, 0), DARK_WOOD.darkened(0.2))
		solid(c + Vector3(0, 1.0, 0), Vector3(seg_len, 2.5, 0.3))
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.18, 0.9, 0.36), Vector3(door_x + s * 0.7, 0.45, D + 0.15), DARK_WOOD)
	Kit.box(self, Vector3(1.3, 0.04, 0.5), Vector3(door_x, 0.02, D - 0.35), Color(0.62, 0.22, 0.18))
	solid(Vector3(door_x, 1.0, D + 0.6), Vector3(1.6, 2.0, 0.4))
	add_interact(Vector3(door_x, 0, D - 0.5), "Go outside", "door", "", "", {"to": "outside", "spawn": "house_door"})
	# Soft warm fill light so the room never goes too dark.
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.82, 0.62)
	fill.light_energy = 0.7
	fill.omni_range = 11.0
	fill.position = Vector3(W * 0.5, 4.5, D * 0.6)
	add_child(fill)


func _back_wall_furniture() -> void:
	# Storage chests stacked in the corner (your stash).
	var chest_cols := [Color(0.42, 0.28, 0.17), Color(0.30, 0.45, 0.30), Color(0.30, 0.40, 0.55),
			Color(0.52, 0.30, 0.20), Color(0.30, 0.45, 0.30)]
	var chest_pos := [Vector3(0.55, 0, 0.45), Vector3(1.35, 0, 0.45), Vector3(2.15, 0, 0.45),
			Vector3(0.65, 0, 1.3), Vector3(1.6, 0, 1.3)]
	for i in chest_pos.size():
		_chest(chest_pos[i], chest_cols[i])
	solid(Vector3(1.35, 0.4, 0.85), Vector3(2.4, 0.8, 1.7))
	add_interact(Vector3(1.4, 0, 2.2), "Open your stash", "prop", "Your stash",
			"Spare boots, rope, a cracked lantern and a few coins. Nothing for the road yet.")

	# Wardrobe.
	var wd := Vector3(3.15, 0, 0.35)
	Kit.box(self, Vector3(1.4, 2.3, 0.6), wd + Vector3(0, 1.15, 0), Color(0.36, 0.22, 0.12))
	Kit.box(self, Vector3(1.5, 0.12, 0.7), wd + Vector3(0, 2.33, 0), DARK_WOOD)
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.6, 1.3, 0.04), wd + Vector3(s * 0.33, 1.45, 0.31), Color(0.42, 0.26, 0.14))
		Kit.sphere(self, 0.035, wd + Vector3(s * 0.08, 1.45, 0.34), GOLD, Vector3.ONE, 6)
	for y: float in [0.3, 0.6]:
		Kit.box(self, Vector3(1.25, 0.24, 0.04), wd + Vector3(0, y, 0.31), Color(0.42, 0.26, 0.14))
	solid(wd + Vector3(0, 1.15, 0), Vector3(1.4, 2.3, 0.6))
	add_interact(wd + Vector3(0, 0, 1.2), "Open the wardrobe", "prop", "",
			"Warm cloaks and old maps of the rift scars. Nothing you need right now.")

	# Trophy cabinet: cups, busts and gems behind glass.
	var tc := Vector3(5.25, 0, 0.35)
	Kit.box(self, Vector3(2.6, 2.5, 0.6), tc + Vector3(0, 1.25, 0), Color(0.33, 0.20, 0.11))
	Kit.box(self, Vector3(2.3, 2.1, 0.05), tc + Vector3(0, 1.3, 0.28), Color(0.55, 0.72, 0.78))
	Kit.box(self, Vector3(1.0, 0.25, 0.08), tc + Vector3(0, 2.68, 0.1), Kit.mat(GOLD, 0.3))
	for row in 3:
		var y := 0.55 + row * 0.68
		Kit.box(self, Vector3(2.3, 0.05, 0.4), tc + Vector3(0, y - 0.05, 0.05), Color(0.33, 0.20, 0.11))
		for i in 4:
			var p := tc + Vector3(-0.85 + i * 0.57, y, 0.12)
			match row:
				2:
					Kit.cyl(self, 0.13, 0.04, 0.22, p + Vector3(0, 0.2, 0), Kit.mat(GOLD, 0.5), 10)
					Kit.cyl(self, 0.08, 0.1, 0.06, p + Vector3(0, 0.03, 0), Kit.mat(GOLD, 0.5), 8)
				1:
					Kit.cyl(self, 0.09, 0.12, 0.12, p + Vector3(0, 0.06, 0), Color(0.5, 0.35, 0.25), 8)
					Kit.sphere(self, 0.1, p + Vector3(0, 0.2, 0), Color(0.55, 0.40, 0.30), Vector3(0.9, 1.1, 0.9), 8)
				0:
					var gems := [Color(0.95, 0.80, 0.30), Color(0.6, 0.6, 0.65), Color(0.90, 0.45, 0.85), Color(0.40, 0.90, 0.60)]
					Kit.sphere(self, 0.09, p + Vector3(0, 0.09, 0), Kit.mat(gems[i], 1.2), Vector3(1, 1.3, 1), 6)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.75, 0.9, 1.0, 0.18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05
	glass.metallic = 0.4
	Kit.box(self, Vector3(2.35, 2.15, 0.03), tc + Vector3(0, 1.3, 0.31), glass)
	solid(tc + Vector3(0, 1.25, 0), Vector3(2.6, 2.5, 0.6))
	add_interact(tc + Vector3(0, 0, 1.2), "Look at the trophy cabinet", "prop", "Trophy cabinet",
			"Old prizes from your family's hunting days. The empty hooks are waiting for trophies from the rift bosses.")

	# Fireplace with a crackling fire.
	var fp := Vector3(7.55, 0, 0.35)
	Kit.box(self, Vector3(1.6, WALL_H, 0.7), fp + Vector3(0, WALL_H * 0.5, 0), stone_mat)
	Kit.box(self, Vector3(0.95, 0.85, 0.2), fp + Vector3(0, 0.55, 0.28), Color(0.08, 0.06, 0.05))
	Kit.box(self, Vector3(1.8, 0.12, 0.85), fp + Vector3(0, 1.22, 0.05), DARK_WOOD)
	Kit.box(self, Vector3(1.9, 0.12, 0.5), fp + Vector3(0, 0.06, 0.55), plinth_mat)
	Kit.box(self, Vector3(0.8, 0.22, 0.06), fp + Vector3(0, 2.75, 0.37), Kit.mat(GOLD, 0.3))
	for i in 2:
		Kit.cyl(self, 0.07, 0.07, 0.7, fp + Vector3(0, 0.2 + i * 0.1, 0.25 + i * 0.05), Color(0.30, 0.18, 0.10), 6,
				Vector3(0, i * 0.5, PI * 0.5))
	var flame_cols := [Color(1.0, 0.45, 0.08), Color(1.0, 0.65, 0.15), Color(1.0, 0.85, 0.35)]
	for i in 5:
		var h := 0.25 + (i % 3) * 0.1
		Kit.cyl(self, 0.0, 0.1, h, fp + Vector3(-0.25 + i * 0.12, 0.3 + h * 0.5, 0.3),
				Kit.mat(flame_cols[i % 3], 4.0), 6)
	var embers := CPUParticles3D.new()
	var ember := SphereMesh.new()
	ember.radius = 0.02
	ember.height = 0.04
	ember.radial_segments = 4
	ember.rings = 2
	ember.material = Kit.mat(Color(1.0, 0.6, 0.2), 4.0)
	embers.mesh = ember
	embers.amount = 16
	embers.lifetime = 1.2
	embers.direction = Vector3.UP
	embers.spread = 25.0
	embers.initial_velocity_min = 0.3
	embers.initial_velocity_max = 0.8
	embers.gravity = Vector3(0, 0.2, 0)
	embers.position = fp + Vector3(0, 0.4, 0.35)
	add_child(embers)
	flicker_light(fp + Vector3(0, 0.8, 1.1), Color(1.0, 0.55, 0.22), 2.6, 7.5, true)
	solid(fp + Vector3(0, 1.0, 0.1), Vector3(1.9, 2.0, 0.9))
	add_interact(fp + Vector3(0, 0, 1.3), "Warm up by the fire", "prop", "",
			"The fire crackles softly. It feels safe here.")

	# Window with curtains and sunlight streaming in.
	var wn := Vector3(9.3, 1.85, 0.02)
	Kit.box(self, Vector3(1.7, 1.3, 0.12), wn, DARK_WOOD)
	Kit.box(self, Vector3(1.45, 1.05, 0.1), wn + Vector3(0, 0, 0.03), Kit.mat(Color(0.48, 0.70, 0.90), 0.45))
	Kit.box(self, Vector3(0.06, 1.05, 0.06), wn + Vector3(0, 0, 0.1), DARK_WOOD)
	Kit.box(self, Vector3(1.45, 0.06, 0.06), wn + Vector3(0, 0, 0.1), DARK_WOOD)
	Kit.box(self, Vector3(1.9, 0.1, 0.3), wn + Vector3(0, -0.7, 0.12), DARK_WOOD)
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.3, 1.6, 0.08), wn + Vector3(s * 0.95, -0.1, 0.12), Color(0.62, 0.16, 0.14))
	Kit.box(self, Vector3(2.3, 0.08, 0.1), wn + Vector3(0, 0.82, 0.1), DARK_WOOD)
	var sunbeam := SpotLight3D.new()
	sunbeam.light_color = Color(1.0, 0.93, 0.78)
	sunbeam.light_energy = 3.0
	sunbeam.spot_range = 9.0
	sunbeam.spot_angle = 32.0
	sunbeam.shadow_enabled = true
	sunbeam.position = wn + Vector3(0, 0.3, 0.2)
	sunbeam.rotation = Vector3(-0.75, 0, 0)
	add_child(sunbeam)

	# Small display case of rift gems under the window.
	var dc := Vector3(9.3, 0, 0.45)
	Kit.box(self, Vector3(1.3, 0.85, 0.6), dc + Vector3(0, 0.42, 0), Color(0.36, 0.22, 0.12))
	Kit.box(self, Vector3(1.2, 0.3, 0.5), dc + Vector3(0, 1.0, 0), glass)
	for i in 3:
		var gem_cols := [Color(0.95, 0.5, 0.8), Color(0.4, 0.95, 0.7), Color(0.85, 0.55, 0.95)]
		Kit.sphere(self, 0.07, dc + Vector3(-0.35 + i * 0.35, 0.93, 0), Kit.mat(gem_cols[i], 2.0), Vector3(1, 1.3, 1), 6)
	solid(dc + Vector3(0, 0.5, 0), Vector3(1.3, 1.0, 0.6))
	add_interact(dc + Vector3(0, 0, 1.0), "Look at the display case", "prop", "",
			"Gems recovered from cleared rifts. They still shimmer.")

	# Wall rack with hooks.
	var rk := Vector3(11.3, 2.2, 0.05)
	Kit.box(self, Vector3(2.0, 0.3, 0.08), rk, DARK_WOOD)
	for i in 4:
		Kit.box(self, Vector3(0.05, 0.2, 0.12), rk + Vector3(-0.7 + i * 0.47, -0.2, 0.08), IRON)
	Kit.box(self, Vector3(0.35, 0.6, 0.05), rk + Vector3(-0.23, -0.55, 0.12), Color(0.21, 0.42, 0.33))


func _chest(p: Vector3, c: Color) -> void:
	Kit.box(self, Vector3(0.75, 0.5, 0.55), p + Vector3(0, 0.25, 0), c)
	Kit.box(self, Vector3(0.78, 0.16, 0.58), p + Vector3(0, 0.56, 0), c.darkened(0.15))
	Kit.box(self, Vector3(0.8, 0.05, 0.6), p + Vector3(0, 0.47, 0), IRON)
	Kit.box(self, Vector3(0.1, 0.12, 0.04), p + Vector3(0, 0.45, 0.29), GOLD)


func _bed_corner() -> void:
	# Bed with a patchwork quilt against the back-right wall.
	var b := Vector3(12.05, 0, 1.3)
	Kit.box(self, Vector3(1.5, 1.2, 0.12), b + Vector3(0, 0.6, -1.25), Color(0.40, 0.24, 0.13))
	Kit.box(self, Vector3(1.5, 0.35, 2.5), b + Vector3(0, 0.25, 0), Color(0.40, 0.24, 0.13))
	Kit.box(self, Vector3(1.4, 0.18, 2.4), b + Vector3(0, 0.5, 0), Color(0.95, 0.93, 0.86))
	for s: float in [-1.0, 1.0]:
		Kit.box(self, Vector3(0.6, 0.14, 0.4), b + Vector3(s * 0.35, 0.65, -0.92), Color(0.97, 0.96, 0.92))
	var quilt := [Color(0.85, 0.72, 0.50), Color(0.72, 0.52, 0.36), Color(0.90, 0.80, 0.62), Color(0.78, 0.48, 0.42)]
	for qx in 4:
		for qz in 5:
			Kit.box(self, Vector3(0.36, 0.06, 0.34), b + Vector3(-0.54 + qx * 0.36, 0.62, -0.5 + qz * 0.34),
					quilt[(qx + qz * 3) % quilt.size()])
	Kit.box(self, Vector3(1.5, 0.7, 0.1), b + Vector3(0, 0.35, 1.25), Color(0.40, 0.24, 0.13))
	solid(b + Vector3(0, 0.5, 0), Vector3(1.5, 1.0, 2.6))
	add_interact(b + Vector3(-1.2, 0, 0.2), "Sleep", "bed", "", "Rest until morning?")


func _kitchen() -> void:
	# Stove, counter and sink in the bottom-right corner.
	var st := Vector3(11.3, 0, 4.0)
	Kit.box(self, Vector3(0.9, 0.95, 0.75), st + Vector3(0, 0.47, 0), Color(0.30, 0.30, 0.32))
	Kit.box(self, Vector3(0.7, 0.45, 0.04), st + Vector3(0, 0.4, 0.38), Kit.mat(Color(0.9, 0.45, 0.2), 0.6))
	for o: Vector2 in [Vector2(-0.2, -0.15), Vector2(0.2, -0.15), Vector2(-0.2, 0.18), Vector2(0.2, 0.18)]:
		Kit.cyl(self, 0.13, 0.13, 0.03, st + Vector3(o.x, 0.96, o.y), IRON, 10)
	Kit.cyl(self, 0.18, 0.16, 0.25, st + Vector3(-0.2, 1.08, -0.15), Color(0.25, 0.25, 0.28), 12)
	var steam := CPUParticles3D.new()
	var puff := SphereMesh.new()
	puff.radius = 0.06
	puff.height = 0.12
	puff.radial_segments = 6
	puff.rings = 3
	var steam_mat := StandardMaterial3D.new()
	steam_mat.albedo_color = Color(1, 1, 1, 0.3)
	steam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	steam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = steam_mat
	steam.mesh = puff
	steam.amount = 10
	steam.lifetime = 1.6
	steam.direction = Vector3.UP
	steam.spread = 15.0
	steam.initial_velocity_min = 0.3
	steam.initial_velocity_max = 0.5
	steam.gravity = Vector3(0, 0.1, 0)
	steam.scale_amount_min = 0.8
	steam.scale_amount_max = 2.0
	steam.position = st + Vector3(-0.2, 1.25, -0.15)
	add_child(steam)
	solid(st + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.75))
	add_interact(st + Vector3(-0.9, 0, 0.3), "Look at the stove", "prop", "",
			"A pot of stew simmers on the stove. Bruno's secret: more garlic.")
	# Counter along the right wall with a sink.
	var ct := Vector3(12.45, 0, 5.2)
	Kit.box(self, Vector3(1.0, 0.9, 3.2), ct + Vector3(0, 0.45, 0), Color(0.42, 0.27, 0.15))
	Kit.box(self, Vector3(1.1, 0.08, 3.3), ct + Vector3(0, 0.94, 0), Color(0.62, 0.48, 0.32))
	Kit.box(self, Vector3(0.6, 0.06, 0.7), ct + Vector3(0, 0.97, 0.4), Color(0.6, 0.62, 0.66))
	for i in 3:
		Kit.box(self, Vector3(0.04, 0.6, 0.8), ct + Vector3(-0.51, 0.45, -1.0 + i * 1.0), Color(0.36, 0.23, 0.12))
	Kit.cyl(self, 0.09, 0.07, 0.2, ct + Vector3(0.1, 1.08, -1.1), Color(0.85, 0.85, 0.82), 8)
	solid(ct + Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 3.2))


func _dining() -> void:
	# Round dinner table with four chairs, and a potted plant.
	var t := Vector3(1.6, 0, 4.1)
	Kit.cyl(self, 0.7, 0.7, 0.08, t + Vector3(0, 0.78, 0), Color(0.55, 0.34, 0.18), 18)
	Kit.cyl(self, 0.1, 0.25, 0.75, t + Vector3(0, 0.38, 0), DARK_WOOD, 8)
	Kit.cyl(self, 0.16, 0.13, 0.03, t + Vector3(0.25, 0.83, 0.1), Color(0.95, 0.95, 0.92), 12)
	Kit.cyl(self, 0.06, 0.05, 0.12, t + Vector3(-0.2, 0.88, -0.15), Color(0.85, 0.85, 0.80), 8)
	for i in 4:
		var a := i * PI * 0.5
		var cp := t + Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)
		var chair := Kit.pivot(self, cp)
		chair.rotation.y = -a + PI * 0.5
		Kit.box(chair, Vector3(0.45, 0.06, 0.45), Vector3(0, 0.45, 0), Color(0.45, 0.28, 0.15))
		Kit.box(chair, Vector3(0.45, 0.55, 0.06), Vector3(0, 0.75, 0.22), Color(0.45, 0.28, 0.15))
		Kit.box(chair, Vector3(0.35, 0.42, 0.35), Vector3(0, 0.21, 0), DARK_WOOD)
	solid_cyl(t + Vector3(0, 0.5, 0), 1.25, 1.0)
	add_interact(t + Vector3(0.9, 0, 1.2), "Eat at the table", "prop", "",
			"You eat a bowl of Bruno's stew. Warm, filling, and only a little burnt.")
	potted_plant(Vector3(0.7, 0, 6.2), true)


func _rug() -> void:
	# Teal rug with gold diamonds and fringes.
	var r := Vector3(6.4, 0.012, 3.85)
	Kit.box(self, Vector3(6.0, 0.02, 3.4), r, Color(0.16, 0.44, 0.47))
	Kit.box(self, Vector3(5.6, 0.022, 3.0), r, Color(0.85, 0.68, 0.32))
	Kit.box(self, Vector3(5.5, 0.024, 2.9), r, Color(0.16, 0.44, 0.47))
	for i in 6:
		Kit.box(self, Vector3(0.5, 0.026, 0.5), r + Vector3(-2.2 + i * 0.88, 0, 0), Color(0.90, 0.72, 0.30),
				Vector3(0, PI * 0.25, 0))
	for i in 24:
		for s: float in [-1.0, 1.0]:
			Kit.box(self, Vector3(0.04, 0.01, 0.16), r + Vector3(-2.9 + i * 0.25, 0, s * 1.78), Color(0.90, 0.85, 0.70))
