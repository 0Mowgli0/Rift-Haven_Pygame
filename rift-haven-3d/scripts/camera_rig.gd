extends Node3D
## Angled top-down follow camera. Mouse wheel (or +/-) zooms.

@export var offset := Vector3(0.0, 11.0, 8.5)
@export var follow_speed := 6.0
@export var min_zoom := 0.55
@export var max_zoom := 1.6

var target: Node3D
var zoom := 1.0
var cam: Camera3D


func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 42.0
	cam.far = 250.0
	add_child(cam)
	_apply_zoom()


func snap() -> void:
	if target:
		global_position = target.global_position


func _process(delta: float) -> void:
	if target:
		var aim := target.global_position + Vector3(0, 0.8, 0)
		global_position = global_position.lerp(aim, 1.0 - exp(-follow_speed * delta))
	if Input.is_action_just_pressed("zoom_in"):
		set_zoom(zoom - 0.1)
	if Input.is_action_just_pressed("zoom_out"):
		set_zoom(zoom + 0.1)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(zoom - 0.08)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom + 0.08)


func set_zoom(z: float) -> void:
	zoom = clampf(z, min_zoom, max_zoom)
	_apply_zoom()


func _apply_zoom() -> void:
	cam.position = offset * zoom
	cam.rotation = Vector3(-atan2(offset.y, offset.z), 0.0, 0.0)
