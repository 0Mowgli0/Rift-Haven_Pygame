extends Node3D
## Rift Haven 3D: entry point. Loads one area (place) at a time, spawns the
## hero, NPCs and camera, and runs interactions, dialogue and travel.
## Dialogue comes from data/npcs.json (same format as the pygame version).

const Player = preload("res://scripts/player.gd")
const CameraRig = preload("res://scripts/camera_rig.gd")
const NPC = preload("res://scripts/npc.gd")
const GameUI = preload("res://scripts/ui.gd")
const Area = preload("res://scripts/areas/area.gd")

## Every place in the game. Doors and roads name these ids in "to".
const AREAS := {
	"home": preload("res://scripts/areas/home.gd"),
	"outside": preload("res://scripts/areas/outside_island.gd"),
	"town": preload("res://scripts/areas/town.gd"),
}
const START_AREA := "home"
const START_SPAWN := "bed"
const INTERACT_RADIUS := 2.4

var area: Area
var player: Player
var cam_rig: CameraRig
var ui: GameUI
var env: Environment
var sun: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var _spawn_name := ""
var dialogue := {}
var npc_defs := {}
var data := {}            # other data/*.json files by name
var interactables: Array = []
var _line = null          # the open dialogue line (Dictionary) or null
var _busy := false        # true while fading between areas


func _ready() -> void:
	_setup_input()
	_setup_environment()
	_load_data()
	player = Player.new()
	player.name = "Player"
	add_child(player)
	cam_rig = CameraRig.new()
	add_child(cam_rig)
	cam_rig.target = player
	ui = GameUI.new()
	add_child(ui)

	if "--screenshot" in OS.get_cmdline_user_args():
		_take_screenshots()
		return

	# Wake up at home.
	_busy = true
	ui.set_fade(1.0)
	_load_area(START_AREA, START_SPAWN)
	await ui.fade_to(0.0, 1.8)
	_busy = false
	_show("", "You wake to the smell of stew and woodsmoke. Home, for now. The rifts can wait until after breakfast... can't they?")


# ------------------------------------------------------------------ setup
func _setup_input() -> void:
	_bind("move_up", [KEY_W, KEY_UP])
	_bind("move_down", [KEY_S, KEY_DOWN])
	_bind("move_left", [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("run", [KEY_SHIFT])
	_bind("interact", [KEY_E, KEY_ENTER, KEY_SPACE])
	_bind("zoom_in", [KEY_EQUAL, KEY_KP_ADD])
	_bind("zoom_out", [KEY_MINUS, KEY_KP_SUBTRACT])
	_bind("quit", [KEY_ESCAPE])


func _bind(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _setup_environment() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.32, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.78, 0.86, 0.92)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.05
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.2
	env.adjustment_contrast = 1.05
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)


## Outdoors: blue sky and full sun. Indoors: dark backdrop, warm dim light.
func _apply_lighting(indoor: bool, floating := false) -> void:
	if indoor:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.04, 0.03, 0.025)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.62, 0.48, 0.36)
		env.ambient_light_energy = 0.55
		sun.light_energy = 0.35
	else:
		env.background_mode = Environment.BG_SKY
		# A floating island has open sky below it; elsewhere the "ground"
		# beyond the map is earthy green.
		sky_mat.ground_horizon_color = Color(0.70, 0.80, 0.90) if floating else Color(0.55, 0.62, 0.50)
		sky_mat.ground_bottom_color = Color(0.42, 0.58, 0.80) if floating else Color(0.25, 0.32, 0.22)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = 0.9
		sun.light_energy = 1.25


func _load_data() -> void:
	var npcs = _read_json("npcs")
	if npcs is Dictionary:
		dialogue = npcs.get("dialogue", {})
		for n in npcs.get("npcs", []):
			npc_defs[n.id] = n
	for name_ in ["areas", "bosses", "characters", "enemies", "items", "shops", "weapons"]:
		data[name_] = _read_json(name_)


func _read_json(name_: String):
	var raw := FileAccess.get_file_as_string("res://data/%s.json" % name_)
	return JSON.parse_string(raw) if raw != "" else {}


# ------------------------------------------------------------------ areas
func _load_area(id: String, spawn_name: String) -> void:
	if area:
		remove_child(area)
		area.queue_free()
	area = AREAS[id].new()
	area.name = id
	if "areas_data" in area:
		area.set("areas_data", data.get("areas", {}))
		area.set("bosses_data", data.get("bosses", {}))
	add_child(area)
	area.make()
	interactables = area.interactables.duplicate()
	for spot in area.npc_spots:
		_spawn_npc(spot)
	var sp: Dictionary = area.spawns.get(spawn_name, area.spawns.values()[0])
	player.position = sp.pos + Vector3(0, 0.5, 0)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = sp.yaw
	cam_rig.snap()
	cam_rig.set_zoom(area.cam_zoom)
	ui.set_area(area.area_name)
	_apply_lighting(area.interior, area.floating)
	_spawn_name = spawn_name


func travel(id: String, spawn_name: String) -> void:
	if _busy:
		return
	_busy = true
	player.input_locked = true
	await ui.fade_to(1.0, 0.35)
	_load_area(id, spawn_name)
	await get_tree().process_frame
	await ui.fade_to(0.0, 0.45)
	player.input_locked = false
	_busy = false


func _spawn_npc(spot: Dictionary) -> void:
	var def: Dictionary = npc_defs.get(spot.id, {"name": spot.id, "lines": []})
	var lines: Array = def.get("lines", [])
	var npc := NPC.new()
	npc.setup(spot.id, def.get("name", spot.id), lines[0] if lines.size() > 0 else "",
			spot.palette, spot.yaw)
	area.add_child(npc)
	npc.position = spot.pos
	npc.player = player
	interactables.append({"pos": spot.pos, "kind": "npc", "prompt": "Talk to %s" % npc.display_name,
			"line": npc.first_line, "title": npc.display_name, "text": "..."})


# ------------------------------------------------------------ interaction
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
		return
	if _busy:
		ui.show_prompt("")
		return
	if player.position.y < -12.0:
		travel(area.name, _spawn_name)   # fell off the world: back to the entrance
		return
	if _line != null:
		ui.show_prompt("")
		if Input.is_action_just_pressed("interact"):
			_advance()
		return
	var near = _nearest()
	ui.show_prompt("[E]  %s" % near.prompt if near != null else "")
	if near != null and Input.is_action_just_pressed("interact"):
		_activate(near)


func _nearest():
	var best = null
	var best_d := INTERACT_RADIUS
	var p := player.global_position
	for it in interactables:
		var ip: Vector3 = it.pos
		var d := Vector2(ip.x - p.x, ip.z - p.z).length()
		if d < best_d:
			best = it
			best_d = d
	return best


func _activate(it: Dictionary) -> void:
	if it.has("to") and AREAS.has(it.to):
		travel(it.to, it.get("spawn", ""))
	elif it.kind == "npc" and dialogue.has(it.get("line", "")):
		_open_line(it.line)
	elif it.kind == "bed":
		_sleep()
	else:
		_show(it.get("title", ""), it.get("text", "..."))


func _sleep() -> void:
	_busy = true
	player.input_locked = true
	await ui.fade_to(1.0, 0.8)
	await get_tree().create_timer(0.8).timeout
	await ui.fade_to(0.0, 1.0)
	_busy = false
	_show("", "You sleep soundly and wake feeling rested.")


func _open_line(id: String) -> void:
	var l: Dictionary = dialogue[id]
	_show(l.get("speaker", ""), l.get("text", ""), l.get("next", ""))


func _show(speaker: String, text: String, next := "") -> void:
	_line = {"speaker": speaker, "text": text, "next": next}
	ui.show_dialogue(speaker, text)
	player.input_locked = true


func _advance() -> void:
	var nxt: String = _line.get("next", "")
	if nxt != "" and dialogue.has(nxt):
		_open_line(nxt)
		return
	_line = null
	ui.hide_dialogue()
	player.input_locked = false


# ------------------------------------------------------- screenshot mode
## `godot --path . -- --screenshot` saves views of every area to
## screenshots/ and quits.
func _take_screenshots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
	var shots := [
		["home_bed", "home", "bed", 0.0],
		["home_door", "home", "door", 0.0],
		["outside_house", "outside", "house_door", 0.0],
		["outside_portals", "outside", "house_door", 1.55],
		["outside_town_path", "outside", "town_path", 0.0],
		["town_square", "town", "square", 0.0],
		["town_road", "town", "road_home", 0.0],
		["hero_close", "outside", "house_door", 0.5],
	]
	for s in shots:
		_load_area(s[1], s[2])
		if s[3] > 0.0:
			cam_rig.set_zoom(s[3])
		if s[0] == "outside_portals":
			player.position = Vector3(-2.0, 0.5, 3.0)
			cam_rig.snap()
		for i in 40:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("res://screenshots/%s.png" % s[0])
	get_tree().quit()
