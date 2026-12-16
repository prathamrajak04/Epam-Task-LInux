extends Node
## Manages HUD buttons, interaction prompts, subtitles, toasts, and overlay screen stack.

signal screen_opened(screen_id: StringName, instance: Control)
signal screen_closed(screen_id: StringName)
signal prompt_shown(text: String, action_hint: String)
signal prompt_hidden()
signal subtitle_shown(speaker: String, text: String)
signal subtitle_cleared()
signal button_pressed(button_id: StringName)
signal ui_pause_toggled(is_paused: bool)

var _screens: Dictionary = {}
var _active_screens: Dictionary = {}
var _screen_stack: Array[StringName] = []

var _hud_layer: CanvasLayer
var _screen_layer: CanvasLayer
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _subtitle_panel: PanelContainer
var _subtitle_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label

var _subtitle_seq: int = 0
var _toast_seq: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "HudLayer"
	_hud_layer.layer = 10
	add_child(_hud_layer)

	_screen_layer = CanvasLayer.new()
	_screen_layer.name = "HudScreenLayer"
	_screen_layer.layer = 20
	add_child(_screen_layer)

	var prompt: Array = _make_banner("PromptPanel", Vector2(0.5, 1.0), Rect2(-180.0, -72.0, 360.0, 40.0))
	_prompt_panel = prompt[0] as PanelContainer
	_prompt_label = prompt[1] as Label

	var subtitle: Array = _make_banner("SubtitlePanel", Vector2(0.5, 1.0), Rect2(-320.0, -148.0, 640.0, 60.0), true)
	_subtitle_panel = subtitle[0] as PanelContainer
	_subtitle_label = subtitle[1] as Label

	var toast: Array = _make_banner("ToastPanel", Vector2(0.5, 0.0), Rect2(-220.0, 24.0, 440.0, 40.0))
	_toast_panel = toast[0] as PanelContainer
	_toast_label = toast[1] as Label

	var scene_mgr: Node = get_node_or_null("/root/SceneManager")
	if scene_mgr != null and scene_mgr.has_signal(&"scene_changing"):
		scene_mgr.scene_changing.connect(_on_scene_changing)


func _make_banner(banner_name: String, anchor: Vector2, rect: Rect2, wrap: bool = false) -> Array:
	var panel := PanelContainer.new()
	panel.name = banner_name
	panel.anchor_left = anchor.x
	panel.anchor_top = anchor.y
	panel.anchor_right = anchor.x
	panel.anchor_bottom = anchor.y
	panel.offset_left = rect.position.x
	panel.offset_top = rect.position.y
	panel.offset_right = rect.position.x + rect.size.x
	panel.offset_bottom = rect.position.y + rect.size.y
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.visible = false
	_hud_layer.add_child(panel)

	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(label)
	return [panel, label]


func notify_button_pressed(button_id: StringName) -> void:
	button_pressed.emit(button_id)


func register_screen(screen_id: StringName, scene_path: String) -> void:
	if not screen_id.is_empty() and not scene_path.is_empty():
		_screens[screen_id] = scene_path


func open_screen(screen_id: StringName, data: Dictionary = {}, push_to_stack: bool = true) -> Control:
	var control: Control = _active_screens.get(screen_id, null) as Control
	if control == null:
		if not _screens.has(screen_id):
			push_warning("HudManager: Screen ID '%s' is not registered." % screen_id)
			return null
		var packed: PackedScene = ResourceLoader.load(String(_screens[screen_id]), "PackedScene") as PackedScene
		var instance: Node = packed.instantiate() if packed != null else null
		if not (instance is Control):
			if instance != null:
				instance.queue_free()
			push_warning("HudManager: Invalid screen scene for '%s'." % screen_id)
			return null
		control = instance as Control
		_screen_layer.add_child(control)
		_active_screens[screen_id] = control

	control.visible = true
	control.move_to_front()
	if not data.is_empty():
		if control.has_method(&"set_screen_data"):
			control.call(&"set_screen_data", data)
		elif control.has_method(&"setup"):
			control.call(&"setup", data)
	if push_to_stack:
		_screen_stack.erase(screen_id)
		_screen_stack.append(screen_id)
	screen_opened.emit(screen_id, control)
	return control


func close_screen(screen_id: StringName, free_instance: bool = true) -> void:
	if not _active_screens.has(screen_id):
		return
	var control: Control = _active_screens[screen_id] as Control
	_screen_stack.erase(screen_id)
	if free_instance:
		_active_screens.erase(screen_id)
		if is_instance_valid(control):
			control.queue_free()
	elif is_instance_valid(control):
		control.visible = false
	screen_closed.emit(screen_id)


func close_top_screen(free_instance: bool = true) -> bool:
	if _screen_stack.is_empty():
		return false
	close_screen(_screen_stack[-1], free_instance)
	return true


func close_all_screens(free_instance: bool = true) -> void:
	for screen_id: Variant in _active_screens.keys().duplicate():
		close_screen(StringName(screen_id), free_instance)


func toggle_screen(screen_id: StringName, data: Dictionary = {}, free_on_close: bool = true) -> Control:
	if is_screen_open(screen_id):
		close_screen(screen_id, free_on_close)
		return null
	return open_screen(screen_id, data)


func is_screen_open(screen_id: StringName) -> bool:
	var control: Control = _active_screens.get(screen_id, null) as Control
	return is_instance_valid(control) and control.visible


func has_open_screens() -> bool:
	return not _screen_stack.is_empty()


func show_prompt(text: String, action_hint: String = "") -> void:
	_prompt_label.text = text if action_hint.is_empty() else "[%s] %s" % [action_hint, text]
	_prompt_panel.visible = true
	prompt_shown.emit(text, action_hint)


func hide_prompt() -> void:
	if not _prompt_panel.visible:
		return
	_prompt_panel.visible = false
	prompt_hidden.emit()


func show_subtitle(speaker: String, text: String, duration: float = 0.0) -> void:
	_subtitle_seq += 1
	var seq: int = _subtitle_seq
	_subtitle_label.text = text if speaker.is_empty() else "%s: %s" % [speaker, text]
	_subtitle_panel.visible = true
	subtitle_shown.emit(speaker, text)
	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if seq == _subtitle_seq:
			clear_subtitle()


func clear_subtitle() -> void:
	_subtitle_seq += 1
	if not _subtitle_panel.visible:
		return
	_subtitle_panel.visible = false
	_subtitle_label.text = ""
	subtitle_cleared.emit()


func show_toast(message: String, duration: float = 2.5) -> void:
	if message.is_empty():
		return
	_toast_seq += 1
	var seq: int = _toast_seq
	_toast_label.text = message
	_toast_panel.visible = true
	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if seq == _toast_seq:
			clear_toast()


func clear_toast() -> void:
	_toast_seq += 1
	if not _toast_panel.visible:
		return
	_toast_panel.visible = false
	_toast_label.text = ""


func set_hud_visible(visible: bool) -> void:
	_hud_layer.visible = visible


func set_ui_paused(paused: bool) -> void:
	if get_tree().paused == paused:
		return
	get_tree().paused = paused
	ui_pause_toggled.emit(paused)


func _on_scene_changing(_target_path: String) -> void:
	hide_prompt()
	clear_subtitle()
	close_all_screens()
