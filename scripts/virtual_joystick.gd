extends Control

signal direction_changed(dir: Vector2)

@export var outer_radius: float = 68.0
@export var knob_radius: float = 26.0
@export var deadzone: float = 0.16

var is_dragging: bool = false
var active_touch_index: int = -1
var knob_offset: Vector2 = Vector2.ZERO
var current_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if not visible:
		_reset_joystick()


func _process(_delta: float) -> void:
	if not is_dragging:
		return
	if active_touch_index == -1:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_reset_joystick()
		else:
			_update_from_local_pos(get_local_mouse_position())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_dragging = true
			active_touch_index = -1
			_update_from_local_pos(event.position)
			accept_event()
		elif is_dragging and active_touch_index == -1:
			_reset_joystick()
			accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and not is_dragging:
			is_dragging = true
			active_touch_index = event.index
			_update_from_local_pos(event.position)
			accept_event()


func _input(event: InputEvent) -> void:
	if not is_dragging:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if active_touch_index == -1:
			_reset_joystick()
	elif event is InputEventScreenTouch and not event.pressed and event.index == active_touch_index:
		_reset_joystick()
	elif event is InputEventScreenDrag and event.index == active_touch_index:
		var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_update_from_local_pos(local_pos)


func _update_from_local_pos(local_pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var delta: Vector2 = local_pos - center
	var max_dist: float = outer_radius - knob_radius * 0.45
	if delta.length() > max_dist:
		delta = delta.normalized() * max_dist
	knob_offset = delta

	var raw_dir: Vector2 = delta / max_dist
	if raw_dir.length() < deadzone:
		current_dir = Vector2.ZERO
	else:
		current_dir = raw_dir

	direction_changed.emit(current_dir)
	queue_redraw()


func _reset_joystick() -> void:
	is_dragging = false
	active_touch_index = -1
	knob_offset = Vector2.ZERO
	if current_dir != Vector2.ZERO:
		current_dir = Vector2.ZERO
		direction_changed.emit(Vector2.ZERO)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, outer_radius, Color(0.08, 0.1, 0.15, 0.52))
	draw_arc(center, outer_radius, 0.0, TAU, 48, Color(0.75, 0.85, 1.0, 0.6), 2.5, true)
	draw_arc(center, outer_radius * 0.45, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.16), 1.5, true)

	var knob_pos: Vector2 = center + knob_offset
	var knob_color := Color(0.95, 0.82, 0.35, 0.9) if is_dragging else Color(0.85, 0.9, 0.98, 0.78)
	draw_circle(knob_pos, knob_radius, knob_color)
	draw_arc(knob_pos, knob_radius, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.92), 2.0, true)
