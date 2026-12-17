extends Node3D
## Base for every place in the game (house, outside hub, town...).
## A subclass overrides build() and uses the helpers below. main.gd calls
## make(), then reads spawns, interactables and npc_spots.
##
## Positions are written in "tiles" of the old 2D art (40 x 22 per picture);
## wp() turns them into metres using T (metres per tile).

const Kit = preload("res://scripts/kit.gd")
const GROUND_SHADER = preload("res://shaders/ground.gdshader")
const BRICK_SHADER = preload("res://shaders/brick.gdshader")
const PORTAL_SHADER = preload("res://shaders/portal.gdshader")
const MASK_RES := 8   # ground-paint pixels per tile

const WOOD := Color(0.50, 0.31, 0.17)
const DARK_WOOD := Color(0.30, 0.18, 0.10)
const TRUNK := Color(0.42, 0.27, 0.16)
const LIGHT_STONE := Color(0.80, 0.76, 0.68)
const IRON := Color(0.16, 0.15, 0.16)
const GLASS := Color(0.55, 0.70, 0.78)
const GOLD := Color(0.90, 0.70, 0.25)
const LEAF := [Color(0.13, 0.40, 0.33), Color(0.18, 0.48, 0.37), Color(0.11, 0.33, 0.28), Color(0.22, 0.52, 0.32)]
const PINE := [Color(0.08, 0.32, 0.27), Color(0.11, 0.38, 0.30), Color(0.06, 0.27, 0.24)]
const FLOWERS := [Color(0.97, 0.95, 0.88), Color(0.98, 0.84, 0.25), Color(0.93, 0.45, 0.62),
		Color(0.66, 0.42, 0.86), Color(0.90, 0.28, 0.25)]

# Set by subclasses.
var T := 1.5
var area_name := ""
var interior := false     # indoor lighting, dark background
var floating := false     # sky below the ground (floating island)
var cam_zoom := 1.0
var mask_origin := Vector2(-16, -16)   # tiles: ground-paint area
var mask_size := Vector2(72, 54)

# Read by main.gd.
var spawns := {}          # name -> {pos: Vector3, yaw: float}
var interactables: Array = []
var npc_spots: Array = [] # {id, pos, yaw, palette}

var _rng := RandomNumberGenerator.new()
var _dirt := PackedFloat32Array()
var _cobble := PackedFloat32Array()
var _mw := 0
var _mh := 0
var _blocked: Array[Rect2] = []   # footprints (tiles): no grass there
var _trunks: Array = []           # [Transform3D, Color]
var _leaves: Array = []           # [Transform3D, Color]
var _cones: Array = []            # [Transform3D, Color]
var _flicker: Array = []          # [Light3D, base energy]
var _t := 0.0

var stone_mat: ShaderMaterial
var plinth_mat: ShaderMaterial
var slate_mat: ShaderMaterial
var shingle_red_mat: ShaderMaterial
var shingle_dark_mat: ShaderMaterial
var plank_mat: ShaderMaterial
var plaster_mat: ShaderMaterial
var log_mat: ShaderMaterial
var earth_mat: ShaderMaterial
var water_mat: StandardMaterial3D


func make() -> void:
	_rng.seed = hash(get_script().resource_path)
	_make_materials()
	build()
	_flush_plants()


## Override in each area.
func build() -> void:
	pass


func _process(delta: float) -> void:
	_t += delta
	for i in _flicker.size():
		var l: Light3D = _flicker[i][0]
		var base: float = _flicker[i][1]
		l.light_energy = base * (0.85 + 0.1 * sin(_t * 11.0 + i * 1.7) + 0.06 * sin(_t * 23.0 + i))


func wp(tx: float, tz: float, y := 0.0) -> Vector3:
	return Vector3(tx * T, y, tz * T)


func add_spawn(spawn_name: String, tx: float, tz: float, yaw := PI) -> void:
	spawns[spawn_name] = {"pos": wp(tx, tz), "yaw": yaw}


func add_interact(pos: Vector3, prompt: String, kind: String, title: String, text: String, extra := {}) -> void:
	var it := {"pos": pos, "prompt": prompt, "kind": kind, "title": title, "text": text}
	it.merge(extra, true)
	interactables.append(it)


func add_npc(id: String, pos: Vector3, yaw: float, palette: Dictionary) -> void:
	npc_spots.append({"id": id, "pos": pos, "yaw": yaw, "palette": palette})


# --------------------------------------------------------------- materials
func brick(a: Color, b: Color, mortar: Color, size: Vector2, gap := 0.05) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = BRICK_SHADER
	m.set_shader_parameter("color_a", a)
	m.set_shader_parameter("color_b", b)
	m.set_shader_parameter("mortar", mortar)
	m.set_shader_parameter("brick", size)
	m.set_shader_parameter("gap", gap)
	return m


func _make_materials() -> void:
	stone_mat = brick(Color(0.62, 0.58, 0.52), Color(0.48, 0.45, 0.41), Color(0.30, 0.28, 0.26), Vector2(0.9, 0.45))
	plinth_mat = brick(Color(0.50, 0.47, 0.43), Color(0.40, 0.38, 0.35), Color(0.24, 0.22, 0.21), Vector2(0.7, 0.35))
	slate_mat = brick(Color(0.36, 0.37, 0.41), Color(0.28, 0.29, 0.33), Color(0.17, 0.17, 0.20), Vector2(0.6, 0.32), 0.04)
	shingle_red_mat = brick(Color(0.42, 0.22, 0.20), Color(0.33, 0.17, 0.16), Color(0.18, 0.09, 0.08), Vector2(0.55, 0.3), 0.04)
	shingle_dark_mat = brick(Color(0.27, 0.25, 0.27), Color(0.20, 0.19, 0.21), Color(0.11, 0.10, 0.11), Vector2(0.55, 0.3), 0.04)
	plank_mat = brick(Color(0.46, 0.22, 0.17), Color(0.38, 0.18, 0.14), Color(0.20, 0.10, 0.08), Vector2(3.0, 0.32), 0.03)
	plaster_mat = brick(Color(0.58, 0.42, 0.29), Color(0.54, 0.39, 0.27), Color(0.50, 0.36, 0.25), Vector2(2.0, 1.0), 0.01)
	log_mat = brick(Color(0.40, 0.27, 0.17), Color(0.33, 0.22, 0.14), Color(0.16, 0.10, 0.06), Vector2(5.0, 0.38), 0.05)
	earth_mat = brick(Color(0.52, 0.38, 0.22), Color(0.44, 0.31, 0.18), Color(0.30, 0.21, 0.12), Vector2(1.2, 0.6), 0.08)
	water_mat = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.32, 0.62, 0.86, 0.85)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.roughness = 0.05
	water_mat.metallic = 0.3
	water_mat.emission_enabled = true
	water_mat.emission = Color(0.15, 0.35, 0.55)
	water_mat.emission_energy_multiplier = 0.4


# ------------------------------------------------------------- ground paint
func begin_ground() -> void:
	_mw = int(mask_size.x) * MASK_RES
	_mh = int(mask_size.y) * MASK_RES
	_dirt.resize(_mw * _mh)
	_dirt.fill(0.0)
	_cobble.resize(_mw * _mh)
	_cobble.fill(0.0)


func dirt_path(pts: Array, r: float) -> void:
	for i in pts.size() - 1:
		_paint_segment(_dirt, pts[i], pts[i + 1], r)


func dirt_circle(c: Vector2, r: float) -> void:
	_paint_segment(_dirt, c, c, r)


func cobble_rect(r: Rect2) -> void:
	_paint_rect(_cobble, r)


func cobble_circle(c: Vector2, r: float) -> void:
	_paint_segment(_cobble, c, c, r)


func _wobble(tx: float, ty: float) -> float:
	return 0.25 * sin(tx * 1.3 + ty * 0.7) + 0.18 * sin(ty * 2.1 - tx * 0.4)


func _paint_segment(arr: PackedFloat32Array, a: Vector2, b: Vector2, r: float) -> void:
	var pad := r + 1.0
	var px0 := maxi(0, int((minf(a.x, b.x) - pad - mask_origin.x) * MASK_RES))
	var px1 := mini(_mw - 1, int((maxf(a.x, b.x) + pad - mask_origin.x) * MASK_RES))
	var py0 := maxi(0, int((minf(a.y, b.y) - pad - mask_origin.y) * MASK_RES))
	var py1 := mini(_mh - 1, int((maxf(a.y, b.y) + pad - mask_origin.y) * MASK_RES))
	var ab := b - a
	var len2 := maxf(ab.length_squared(), 0.0001)
	for py in range(py0, py1 + 1):
		var ty := mask_origin.y + (py + 0.5) / MASK_RES
		for px in range(px0, px1 + 1):
			var tx := mask_origin.x + (px + 0.5) / MASK_RES
			var p := Vector2(tx, ty)
			var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			var v := clampf((r + _wobble(tx, ty) - d) / 0.7, 0.0, 1.0)
			var i := py * _mw + px
			if v > arr[i]:
				arr[i] = v


func _paint_rect(arr: PackedFloat32Array, r: Rect2) -> void:
	var px0 := maxi(0, int((r.position.x - 1 - mask_origin.x) * MASK_RES))
	var px1 := mini(_mw - 1, int((r.end.x + 1 - mask_origin.x) * MASK_RES))
	var py0 := maxi(0, int((r.position.y - 1 - mask_origin.y) * MASK_RES))
	var py1 := mini(_mh - 1, int((r.end.y + 1 - mask_origin.y) * MASK_RES))
	for py in range(py0, py1 + 1):
		var ty := mask_origin.y + (py + 0.5) / MASK_RES
		for px in range(px0, px1 + 1):
			var tx := mask_origin.x + (px + 0.5) / MASK_RES
			var inside := minf(minf(tx - r.position.x, r.end.x - tx), minf(ty - r.position.y, r.end.y - ty))
			var v := clampf((inside + 0.3 * _wobble(tx * 2.0, ty * 2.0)) / 0.4 + 0.5, 0.0, 1.0)
			var i := py * _mw + px
			if v > arr[i]:
				arr[i] = v


func mask_at(tx: float, tz: float) -> Vector2:
	var px := int((tx - mask_origin.x) * MASK_RES)
	var py := int((tz - mask_origin.y) * MASK_RES)
	if px < 0 or py < 0 or px >= _mw or py >= _mh:
		return Vector2.ZERO
	var i := py * _mw + px
	return Vector2(_dirt[i], _cobble[i])


## Creates the painted ground plane and the floor collider.
func finish_ground() -> void:
	var bytes := PackedByteArray()
	bytes.resize(_mw * _mh * 3)
	for i in _mw * _mh:
		bytes[i * 3] = int(_dirt[i] * 255.0)
		bytes[i * 3 + 1] = int(_cobble[i] * 255.0)
		bytes[i * 3 + 2] = 0
	var img := Image.create_from_data(_mw, _mh, false, Image.FORMAT_RGB8, bytes)
	var mat := ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("mask", ImageTexture.create_from_image(img))
	mat.set_shader_parameter("origin", mask_origin * T)
	mat.set_shader_parameter("size", mask_size * T)
	var plane := PlaneMesh.new()
	plane.size = mask_size * T
	var ground := Kit.add_mesh(self, plane, Vector3((mask_origin.x + mask_size.x * 0.5) * T, 0,
			(mask_origin.y + mask_size.y * 0.5) * T), mat)
	ground.name = "Ground"
	floor_collider()


func floor_collider() -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = WorldBoundaryShape3D.new()
	body.add_child(col)
	add_child(body)


## Invisible walls round a rectangle (tiles).
func bounds(r: Rect2) -> void:
	var a := wp(r.position.x, r.position.y)
	var b := wp(r.end.x, r.end.y)
	var w := b.x - a.x
	var d := b.z - a.z
	solid(Vector3(a.x + w * 0.5, 2, a.z - 0.5), Vector3(w + 2, 4, 1))
	solid(Vector3(a.x + w * 0.5, 2, b.z + 0.5), Vector3(w + 2, 4, 1))
	solid(Vector3(a.x - 0.5, 2, a.z + d * 0.5), Vector3(1, 4, d + 2))
	solid(Vector3(b.x + 0.5, 2, a.z + d * 0.5), Vector3(1, 4, d + 2))


# ------------------------------------------------------------------ helpers
func solid(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	body.position = center
	add_child(body)
	return body


func solid_cyl(center: Vector3, r: float, h: float) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = r
	shape.height = h
	col.shape = shape
	body.add_child(col)
	body.position = center
	add_child(body)


func flicker_light(pos: Vector3, color: Color, energy: float, light_range: float, shadows := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = light_range
	l.shadow_enabled = shadows
	l.position = pos
	add_child(l)
	_flicker.append([l, energy])
	return l


## A house body: stone plinth, walls and a gable roof. Front wall faces +Z
## (toward the camera) at local z = depth / 2; use lx() for local x.
## ridge_z puts the ridge front-to-back so a gable triangle faces the camera.
func house(x0: float, z0: float, x1: float, z1: float, wall_h: float,
		wall_look, roof_mat: Material, rise: float, ridge_z := false) -> Node3D:
	var a := wp(x0, z0)
	var b := wp(x1, z1)
	var w := b.x - a.x
	var d := b.z - a.z
	var n := Node3D.new()
	n.position = Vector3((a.x + b.x) * 0.5, 0, (a.z + b.z) * 0.5)
	add_child(n)
	Kit.box(n, Vector3(w + 0.3, 0.45, d + 0.3), Vector3(0, 0.225, 0), plinth_mat)
	Kit.box(n, Vector3(w, wall_h, d), Vector3(0, wall_h * 0.5, 0), wall_look)
	if ridge_z:
		roof(n, Vector3(0, wall_h, 0), d, w, rise, 0.6, roof_mat, wall_look, PI * 0.5)
	else:
		roof(n, Vector3(0, wall_h, 0), w, d, rise, 0.6, roof_mat, wall_look, 0.0)
	solid(n.position + Vector3(0, wall_h * 0.5, 0), Vector3(w + 0.3, wall_h, d + 0.3))
	_blocked.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	return n


func lx(n: Node3D, tx: float) -> float:
	return tx * T - n.position.x


## Gable roof from two slabs, so the gable triangles show the wall material.
## Ridge runs along local X (`length`), `span` across.
func roof(parent: Node3D, pos: Vector3, length: float, span: float, rise: float,
		overhang: float, roof_mat: Material, gable_look, yaw: float) -> void:
	var p := Kit.pivot(parent, pos)
	p.rotation.y = yaw
	var half := span * 0.5
	var ang := atan2(rise, half)
	var base_len := sqrt(half * half + rise * rise)
	var ext := base_len * overhang / half
	for side: float in [1.0, -1.0]:
		var dz := side * half / base_len
		var dy := -rise / base_len
		var c := Vector3(0, rise * 0.5 + dy * ext * 0.5, side * half * 0.5 + dz * ext * 0.5)
		Kit.box(p, Vector3(length + overhang * 2.0, 0.18, base_len + ext), c, roof_mat, Vector3(ang * side, 0, 0))
	var pm := PrismMesh.new()
	pm.size = Vector3(span, rise, length)
	Kit.add_mesh(p, pm, Vector3(0, rise * 0.5, 0), gable_look, Vector3(0, PI * 0.5, 0))
	Kit.box(p, Vector3(length + overhang * 2.0, 0.22, 0.4), Vector3(0, rise + 0.05, 0), DARK_WOOD.darkened(0.3))


func door(n: Node3D, x: float, fz: float, color: Color, w := 1.2, h := 2.2) -> void:
	Kit.box(n, Vector3(w + 0.3, h + 0.2, 0.1), Vector3(x, 0.45 + (h + 0.2) * 0.5, fz + 0.03), DARK_WOOD)
	Kit.box(n, Vector3(w, h, 0.1), Vector3(x, 0.45 + h * 0.5, fz + 0.07), color)
	for i in 3:
		Kit.box(n, Vector3(0.03, h - 0.2, 0.02), Vector3(x - w * 0.3 + i * w * 0.3, 0.45 + h * 0.5, fz + 0.13), color.darkened(0.25))
	Kit.sphere(n, 0.05, Vector3(x + w * 0.32, 0.45 + h * 0.48, fz + 0.15), Kit.mat(Color(0.85, 0.7, 0.3)), Vector3.ONE, 6)
	Kit.box(n, Vector3(w + 0.8, 0.22, 0.7), Vector3(x, 0.11, fz + 0.5), plinth_mat)


func window(n: Node3D, x: float, y: float, fz: float, size: Vector2, frame: Color, lit := 0.15) -> void:
	Kit.box(n, Vector3(size.x + 0.22, size.y + 0.22, 0.1), Vector3(x, y, fz + 0.03), frame)
	Kit.box(n, Vector3(size.x, size.y, 0.08), Vector3(x, y, fz + 0.06), Kit.mat(GLASS, lit))
	Kit.box(n, Vector3(0.05, size.y, 0.04), Vector3(x, y, fz + 0.11), frame)
	Kit.box(n, Vector3(size.x, 0.05, 0.04), Vector3(x, y, fz + 0.11), frame)
	Kit.box(n, Vector3(size.x + 0.3, 0.1, 0.25), Vector3(x, y - size.y * 0.5 - 0.1, fz + 0.12), frame)


func sign_board(parent: Node3D, pos: Vector3, size: Vector2, board: Color, text: String,
		text_color: Color, font := 64, rot := Vector3.ZERO) -> Node3D:
	var s := Kit.pivot(parent, pos)
	s.rotation = rot
	Kit.box(s, Vector3(size.x + 0.12, size.y + 0.12, 0.1), Vector3(0, 0, -0.02), DARK_WOOD)
	Kit.box(s, Vector3(size.x, size.y, 0.1), Vector3.ZERO, board)
	var l := Label3D.new()
	l.text = text
	l.font_size = font
	l.pixel_size = 0.006
	l.modulate = text_color
	l.outline_size = 0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector3(0, 0, 0.06)
	s.add_child(l)
	return s


func bush(pos: Vector3, s := 1.0, berries := Color(0, 0, 0, 0), collide := false) -> void:
	var c: Color = LEAF[_rng.randi() % LEAF.size()]
	for i in 4:
		var off := Vector3(_rng.randf_range(-0.45, 0.45), 0.45 + _rng.randf() * 0.3, _rng.randf_range(-0.45, 0.45)) * s
		_leaves.append([Transform3D(Basis().scaled(Vector3.ONE * (0.55 + _rng.randf() * 0.25) * s), pos + off), c])
	if berries.a > 0.0:
		for i in 10:
			var a := _rng.randf() * TAU
			var bp := pos + Vector3(cos(a) * 0.7 * s, 0.5 + _rng.randf() * 0.6, sin(a) * 0.7 * s)
			Kit.sphere(self, 0.07, bp, Kit.mat(berries, 0.2), Vector3.ONE, 6)
	if collide:
		solid_cyl(pos + Vector3(0, 0.6, 0), 0.7 * s, 1.2)


func barrel(pos: Vector3) -> void:
	Kit.cyl(self, 0.38, 0.38, 0.9, pos + Vector3(0, 0.45, 0), WOOD, 10)
	for y: float in [0.15, 0.75]:
		Kit.cyl(self, 0.4, 0.4, 0.06, pos + Vector3(0, y, 0), IRON, 10)
	solid_cyl(pos + Vector3(0, 0.45, 0), 0.4, 0.9)


func potted_plant(pos: Vector3, big := false) -> void:
	var s := 1.4 if big else 1.0
	Kit.cyl(self, 0.32 * s, 0.24 * s, 0.5 * s, pos + Vector3(0, 0.25 * s, 0), Color(0.62, 0.36, 0.22), 10)
	for i in 5:
		var a := i * TAU / 5.0
		Kit.sphere(self, 0.22 * s, pos + Vector3(cos(a) * 0.15 * s, 0.6 * s + (i % 2) * 0.12, sin(a) * 0.15 * s),
				LEAF[i % LEAF.size()], Vector3(1, 1.3, 1), 7)
	solid_cyl(pos + Vector3(0, 0.4, 0), 0.32 * s, 0.8)


func potion_bottle(pos: Vector3, color: Color, s := 1.0) -> void:
	Kit.sphere(self, 0.16 * s, pos + Vector3(0, 0.16 * s, 0), Kit.mat(color, 1.2), Vector3.ONE, 10)
	Kit.cyl(self, 0.05 * s, 0.06 * s, 0.16 * s, pos + Vector3(0, 0.36 * s, 0), Kit.mat(color.lightened(0.3), 0.6), 8)
	Kit.cyl(self, 0.055 * s, 0.055 * s, 0.05 * s, pos + Vector3(0, 0.46 * s, 0), DARK_WOOD, 8)


func fence(a: Vector2, b: Vector2, color := WOOD, post_h := 1.1) -> void:
	var pa := wp(a.x, a.y)
	var pb := wp(b.x, b.y)
	var seg := pb - pa
	var length := seg.length()
	var count := maxi(1, int(ceil(length / 1.1)))
	for i in count + 1:
		var p := pa + seg * (float(i) / count)
		Kit.box(self, Vector3(0.16, post_h, 0.16), p + Vector3(0, post_h * 0.5, 0), color.darkened(0.1))
		Kit.cyl(self, 0.0, 0.12, 0.18, p + Vector3(0, post_h + 0.09, 0), color.darkened(0.1), 4)
	var yaw := atan2(seg.x, seg.z)
	for h: float in [0.45, 0.85]:
		Kit.box(self, Vector3(0.07, 0.11, length), (pa + pb) * 0.5 + Vector3(0, h, 0), color, Vector3(0, yaw, 0))
	var body := solid((pa + pb) * 0.5 + Vector3(0, 0.6, 0), Vector3(0.3, 1.2, length + 0.2))
	body.rotation.y = yaw


func rock(pos: Vector3, s: float, color := Color(0.45, 0.43, 0.40), collide := false) -> void:
	Kit.sphere(self, s, pos + Vector3(0, s * 0.35, 0), color.darkened(_rng.randf() * 0.15),
			Vector3(1.0 + _rng.randf() * 0.4, 0.65, 1.0 + _rng.randf() * 0.3), 7)
	if collide:
		solid_cyl(pos + Vector3(0, s * 0.4, 0), s, s * 0.8)


func mushroom(pos: Vector3, s: float, cap: Color, glow := 0.8) -> void:
	Kit.cyl(self, 0.06 * s, 0.09 * s, 0.5 * s, pos + Vector3(0, 0.25 * s, 0), Kit.mat(Color(0.92, 0.90, 0.84), 0.2), 8)
	Kit.sphere(self, 0.28 * s, pos + Vector3(0, 0.55 * s, 0), Kit.mat(cap, glow), Vector3(1, 0.55, 1), 10)


func crystal(pos: Vector3, h: float, color: Color, tilt := Vector3.ZERO) -> void:
	var p := Kit.pivot(self, pos)
	p.rotation = tilt
	Kit.cyl(p, 0.0, h * 0.22, h * 0.35, Vector3(0, h * 0.82, 0), Kit.mat(color, 0.6), 6)
	Kit.cyl(p, h * 0.22, h * 0.18, h * 0.65, Vector3(0, h * 0.325, 0), Kit.mat(color, 0.6), 6)


## A rift portal: an oval frame with a swirling energy surface, facing +Z.
func portal(center: Vector3, frame: Color, a: Color, b: Color, stars := false) -> Node3D:
	var p := Kit.pivot(self, center)
	var ring := Kit.torus(p, 1.2, 1.75, Vector3(0, 1.95, 0), frame, Vector3(PI * 0.5, 0, 0))
	ring.scale = Vector3(1, 1, 1.25)
	var q := QuadMesh.new()
	q.size = Vector2(2.5, 2.5 * 1.25)
	var m := ShaderMaterial.new()
	m.shader = PORTAL_SHADER
	m.set_shader_parameter("color_a", a)
	m.set_shader_parameter("color_b", b)
	m.set_shader_parameter("stars", 1.0 if stars else 0.0)
	Kit.add_mesh(p, q, Vector3(0, 1.95, 0), m)
	Kit.box(p, Vector3(3.8, 0.3, 1.3), Vector3(0, 0.15, 0), frame.darkened(0.2))
	flicker_light(center + Vector3(0, 1.8, 1.4), b, 2.2, 7.0)
	solid(center + Vector3(0, 2, 0), Vector3(3.6, 4, 0.9))
	_blocked.append(Rect2(center.x / T - 1.4, center.z / T - 0.6, 2.8, 1.2))
	return p


# ------------------------------------------------------------------- plants
func tree(tx: float, tz: float, s := 1.0, collide := true) -> void:
	var p := wp(tx, tz)
	var rot := Basis(Vector3.UP, _rng.randf() * TAU)
	_trunks.append([Transform3D(rot.scaled(Vector3(s, s, s)), p + Vector3(0, 1.1 * s, 0)), TRUNK])
	var blobs := [[Vector3(0, 2.9, 0), 1.5], [Vector3(0.65, 3.5, 0.3), 1.1],
			[Vector3(-0.55, 3.45, -0.35), 1.05], [Vector3(0.1, 4.2, -0.1), 0.85], [Vector3(-0.3, 2.7, 0.6), 0.95]]
	var shade := _rng.randi() % LEAF.size()
	for i in blobs.size():
		var off: Vector3 = rot * blobs[i][0] * s
		var r: float = blobs[i][1] * s
		_leaves.append([Transform3D(Basis().scaled(Vector3(r, r * 0.9, r)), p + off), LEAF[(shade + i) % LEAF.size()]])
	if collide:
		solid_cyl(p + Vector3(0, 1.0, 0), 0.45 * s, 2.0)


func pine(tx: float, tz: float, s := 1.0, collide := true) -> void:
	var p := wp(tx, tz)
	_trunks.append([Transform3D(Basis().scaled(Vector3(0.8, 0.7, 0.8) * s), p + Vector3(0, 0.77 * s, 0)), TRUNK])
	var c: Color = PINE[_rng.randi() % PINE.size()]
	var layers := [[1.5, 1.55, 2.0], [2.6, 1.2, 1.7], [3.6, 0.85, 1.5], [4.4, 0.5, 1.1]]
	for i in layers.size():
		var l: Array = layers[i]
		var bs := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(l[1], l[2], l[1]) * s)
		_cones.append([Transform3D(bs, p + Vector3(0, l[0] * s, 0)), c.lightened(i * 0.04)])
	if collide:
		solid_cyl(p + Vector3(0, 1.0, 0), 0.45 * s, 2.0)


func clear_of_roads(x: float, z: float, r := 1.6) -> bool:
	for o in [Vector2.ZERO, Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]:
		var m := mask_at(x + o.x, z + o.y)
		if m.x > 0.05 or m.y > 0.05:
			return false
	return true


## Fill `region` (tiles) with trees, outside `keep_out` and off the roads.
func forest(region: Rect2, keep_out: Rect2, step := 2.4, pine_chance := 0.0) -> void:
	var tz := region.position.y
	while tz < region.end.y:
		var tx := region.position.x
		while tx < region.end.x:
			var x := tx + _rng.randf_range(-0.9, 0.9)
			var z := tz + _rng.randf_range(-0.9, 0.9)
			if not keep_out.has_point(Vector2(x, z)) and clear_of_roads(x, z):
				if _rng.randf() < pine_chance:
					pine(x, z, _rng.randf_range(0.9, 1.4), false)
				else:
					tree(x, z, _rng.randf_range(0.9, 1.35), false)
			tx += step
		tz += step


func scatter_grass(region: Rect2, count: int) -> void:
	var tufts: Array = []
	var flowers: Array = []
	var cols := [Color(0.30, 0.56, 0.16), Color(0.42, 0.66, 0.20), Color(0.24, 0.48, 0.15), Color(0.50, 0.72, 0.24)]
	var tries := 0
	while tufts.size() < count and tries < count * 4:
		tries += 1
		var x := _rng.randf_range(region.position.x, region.end.x)
		var z := _rng.randf_range(region.position.y, region.end.y)
		if not _is_grass(x, z):
			continue
		var b := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.7, 1.4))
		tufts.append([Transform3D(b, wp(x, z, 0.12)), cols[_rng.randi() % cols.size()]])
		if _rng.randf() < 0.16:
			var fx := x + _rng.randf_range(-0.3, 0.3)
			var fz := z + _rng.randf_range(-0.3, 0.3)
			flowers.append([Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.8, 1.3)), wp(fx, fz, 0.12)),
					FLOWERS[_rng.randi() % FLOWERS.size()]])
	var tuft := PrismMesh.new()
	tuft.size = Vector3(0.22, 0.26, 0.16)
	tuft.material = vertex_color_mat()
	multimesh(tuft, tufts, false)
	var bloom := SphereMesh.new()
	bloom.radius = 0.07
	bloom.height = 0.14
	bloom.radial_segments = 6
	bloom.rings = 3
	bloom.material = vertex_color_mat()
	multimesh(bloom, flowers, false)


func _is_grass(x: float, z: float) -> bool:
	var m := mask_at(x, z)
	if m.x > 0.2 or m.y > 0.2:
		return false
	for r in _blocked:
		if r.grow(0.3).has_point(Vector2(x, z)):
			return false
	return true


func vertex_color_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.95
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return m


func multimesh(mesh: Mesh, items: Array, shadows := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_transform(i, items[i][0])
		mm.set_instance_color(i, items[i][1])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


## Draws every tree, bush and pine added so far as a few multimeshes.
func _flush_plants() -> void:
	if not _trunks.is_empty():
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.2
		trunk.bottom_radius = 0.3
		trunk.height = 2.2
		trunk.radial_segments = 7
		trunk.rings = 1
		trunk.material = vertex_color_mat()
		multimesh(trunk, _trunks)
	if not _leaves.is_empty():
		var leaf := SphereMesh.new()
		leaf.radius = 1.0
		leaf.height = 2.0
		leaf.radial_segments = 9
		leaf.rings = 5
		leaf.material = vertex_color_mat()
		multimesh(leaf, _leaves)
	if not _cones.is_empty():
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.0
		cone.height = 1.0
		cone.radial_segments = 8
		cone.rings = 1
		cone.material = vertex_color_mat()
		multimesh(cone, _cones)
