extends CharacterBody3D
## The playable hero: WASD / arrow keys to walk, Shift to run.
## Movement is relative to the fixed top-down camera (up = north = -Z).

const HeroModel = preload("res://scripts/hero_model.gd")

@export var walk_speed := 4.5
@export var run_speed := 8.0
@export var accel := 30.0
@export var gravity := 20.0

var model: HeroModel
var input_locked := false


func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	model = HeroModel.new()
	add_child(model)
	model.setup()
	model.rotation.y = PI  # face the camera at the start


func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	var running := false
	if not input_locked:
		var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		dir = Vector3(v.x, 0.0, v.y)
		running = Input.is_action_pressed("run")
	var target := dir * (run_speed if running else walk_speed)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target, accel * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= gravity * delta
	move_and_slide()

	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if dir.length() > 0.1:
		var yaw := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-14.0 * delta))
	model.animate(delta, flat.length() / run_speed * 1.3)
