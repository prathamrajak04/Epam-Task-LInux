extends Control
## Virtual analog joystick supporting touch and mouse drag, driving directional Input actions.

signal direction_changed(direction: Vector2)

@export var max_radius: float = 64.0
@export var deadzone: float = 0.15
@export var drive_input_actions: bool = true

@onready var _knob: TextureRect = $Knob

var _touch_index: int = -1
var _direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	_reset_knob()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_touch_index = touch.index
			_update_stick(touch.position)
			accept_event()
		elif not touch.pressed and touch.index == _touch_index:
			_release_stick()
			accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_stick(drag.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _touch_index == -1:
				_touch_index = 0
				_update_stick(mb.position)
				accept_event()
			elif not mb.pressed and _touch_index == 0:
				_release_stick()
				accept_event()
	elif event is InputEventMouseMotion and _touch_index == 0:
		_update_stick((event as InputEventMouseMotion).position)
		accept_event()


func get_direction() -> Vector2:
	return _direction


func _update_stick(local_pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var offset: Vector2 = local_pos - center
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius

	_knob.position = center + offset - (_knob.size * 0.5)

	var raw: Vector2 = offset / max_radius
	var next_dir: Vector2 = Vector2.ZERO if raw.length() < deadzone else raw
	_set_direction(next_dir)


func _release_stick() -> void:
	_touch_index = -1
	_reset_knob()
	_set_direction(Vector2.ZERO)


func _reset_knob() -> void:
	if _knob != null:
		_knob.position = (size - _knob.size) * 0.5


func _set_direction(next_dir: Vector2) -> void:
	if _direction == next_dir:
		return
	_direction = next_dir
	direction_changed.emit(_direction)
	if drive_input_actions:
		_sync_input_actions(_direction)


func _sync_input_actions(dir: Vector2) -> void:
	_apply_axis_action(&"left", &"right", dir.x)
	_apply_axis_action(&"up", &"down", dir.y)


func _apply_axis_action(neg_action: StringName, pos_action: StringName, value: float) -> void:
	if value < -deadzone:
		Input.action_press(neg_action, -value)
		Input.action_release(pos_action)
	elif value > deadzone:
		Input.action_press(pos_action, value)
		Input.action_release(neg_action)
	else:
		Input.action_release(neg_action)
		Input.action_release(pos_action)
