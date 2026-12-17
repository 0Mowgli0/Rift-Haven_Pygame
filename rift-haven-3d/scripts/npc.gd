extends StaticBody3D
## A friendly townsperson that stays on its spot, like in the 2D game:
## it turns to face the player who comes close, and while alone it
## glances to the side now and then before settling back.

const HeroModel = preload("res://scripts/hero_model.gd")

const NOTICE_RADIUS := 4.5

var npc_id := ""
var display_name := ""
var first_line := ""
var player: Node3D
var model: HeroModel

var _home_yaw := 0.0
var _timer := 3.0
var _glance := 0.0
var _glance_dir := 1.0


func setup(id: String, name_: String, line: String, palette: Dictionary, yaw: float) -> void:
	npc_id = id
	display_name = name_
	first_line = line
	_home_yaw = yaw
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.4
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	add_child(col)
	model = HeroModel.new()
	add_child(model)
	model.setup(palette)
	model.rotation.y = yaw
	_timer = randf_range(2.0, 5.0)


func _process(delta: float) -> void:
	model.animate(delta, 0.0)
	var want := _home_yaw
	var to := Vector3.ZERO
	if player:
		to = player.global_position - global_position
		to.y = 0.0
	if player and to.length() < NOTICE_RADIUS:
		want = atan2(-to.x, -to.z)
		_glance = 0.0
		_timer = randf_range(1.0, 3.0)
	elif _glance > 0.0:
		_glance -= delta
		want = _home_yaw + _glance_dir * 0.9
	else:
		_timer -= delta
		if _timer <= 0.0:
			_glance = randf_range(0.8, 1.6)
			_glance_dir = -1.0 if randf() < 0.5 else 1.0
			_timer = randf_range(2.5, 5.5)
	model.rotation.y = lerp_angle(model.rotation.y, want, 1.0 - exp(-6.0 * delta))
