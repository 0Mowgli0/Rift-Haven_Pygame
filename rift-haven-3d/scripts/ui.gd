extends CanvasLayer
## On-screen text: area name, controls, interaction prompt and dialogue box.

const GOLD := Color(0.93, 0.76, 0.40)
const CREAM := Color(0.97, 0.93, 0.84)

var area_label: Label
var prompt_label: Label
var dialog: PanelContainer
var speaker_label: Label
var text_label: Label
var fade: ColorRect


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	area_label = _label(root, 28, GOLD)
	area_label.position = Vector2(24, 16)

	var hint := _label(root, 16, CREAM)
	hint.text = "WASD move   Shift run   E interact   Wheel zoom   Esc quit"
	hint.anchor_left = 1.0
	hint.anchor_right = 1.0
	hint.offset_left = -560
	hint.offset_right = -20
	hint.offset_top = 22
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	prompt_label = _label(root, 22, CREAM)
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_top = 1.0
	prompt_label.anchor_bottom = 1.0
	prompt_label.offset_left = -400
	prompt_label.offset_right = 400
	prompt_label.offset_top = -90
	prompt_label.offset_bottom = -56
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	dialog = PanelContainer.new()
	dialog.anchor_left = 0.14
	dialog.anchor_right = 0.86
	dialog.anchor_top = 1.0
	dialog.anchor_bottom = 1.0
	dialog.offset_top = -190
	dialog.offset_bottom = -28
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.09, 0.06, 0.93)
	style.border_color = GOLD
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	dialog.add_theme_stylebox_override("panel", style)
	root.add_child(dialog)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	dialog.add_child(box)
	speaker_label = _label(box, 22, GOLD)
	text_label = _label(box, 20, CREAM)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cont := _label(box, 15, GOLD.darkened(0.2))
	cont.text = "[E] continue"
	cont.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dialog.visible = false

	fade = ColorRect.new()
	fade.color = Color(0.02, 0.015, 0.01, 0.0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)


func _label(parent: Control, size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func set_area(name_: String) -> void:
	area_label.text = name_


func show_prompt(text: String) -> void:
	prompt_label.text = text


func show_dialogue(speaker: String, text: String) -> void:
	speaker_label.text = speaker
	speaker_label.visible = speaker != ""
	text_label.text = text
	dialog.visible = true


func hide_dialogue() -> void:
	dialog.visible = false


func set_fade(alpha: float) -> void:
	fade.color.a = alpha


## Fades the screen to `alpha` (1 = black) over `time` seconds.
func fade_to(alpha: float, time: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", alpha, time)
	await tw.finished
