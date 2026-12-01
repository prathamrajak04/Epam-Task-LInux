extends Control
class_name PauseMenu

@onready var panel_container: PanelContainer = $CenterContainer/PanelContainer
@onready var resume_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResumeButton
@onready var restart_btn: TextureButton = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/RestartButton
@onready var home_btn: TextureButton = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/HomeButton
@onready var sound_btn: TextureButton = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/SoundButton

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	if resume_btn:
		resume_btn.pressed.connect(resume_game)
		resume_btn.button_down.connect(func(): resume_btn.scale = Vector2(0.96, 0.96))
		resume_btn.button_up.connect(func(): resume_btn.scale = Vector2(1.0, 1.0))
	if restart_btn:
		restart_btn.pivot_offset = restart_btn.size / 2.0
		restart_btn.pressed.connect(restart_level)
		restart_btn.button_down.connect(func(): restart_btn.scale = Vector2(0.9, 0.9))
		restart_btn.button_up.connect(func(): restart_btn.scale = Vector2(1.0, 1.0))
	if home_btn:
		home_btn.pivot_offset = home_btn.size / 2.0
		home_btn.pressed.connect(go_home)
		home_btn.button_down.connect(func(): home_btn.scale = Vector2(0.9, 0.9))
		home_btn.button_up.connect(func(): home_btn.scale = Vector2(1.0, 1.0))
	if sound_btn:
		sound_btn.pivot_offset = sound_btn.size / 2.0
		sound_btn.pressed.connect(toggle_sound)
		sound_btn.button_down.connect(func(): sound_btn.scale = Vector2(0.9, 0.9))
		sound_btn.button_up.connect(func(): sound_btn.scale = Vector2(1.0, 1.0))
		_update_sound_visuals()
	
	if gm and gm.has_signal("sound_toggled"):
		gm.sound_toggled.connect(func(_enabled): _update_sound_visuals())

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			resume_game()
		else:
			open_pause()
		get_viewport().set_input_as_handled()

func open_pause() -> void:
	visible = true
	get_tree().paused = true
	_update_sound_visuals()
	
	if panel_container:
		panel_container.pivot_offset = panel_container.size / 2.0
		panel_container.scale = Vector2(0.75, 0.75)
		panel_container.modulate.a = 0.0
		var tw = create_tween().set_parallel(true)
		tw.tween_property(panel_container, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(panel_container, "modulate:a", 1.0, 0.18)

func resume_game() -> void:
	if panel_container:
		var tw = create_tween().set_parallel(true)
		tw.tween_property(panel_container, "scale", Vector2(0.8, 0.8), 0.15)
		tw.tween_property(panel_container, "modulate:a", 0.0, 0.15)
		tw.chain().tween_callback(func():
			visible = false
			get_tree().paused = false
		)
	else:
		visible = false
		get_tree().paused = false

func restart_level() -> void:
	visible = false
	get_tree().paused = false
	if gm:
		gm.reset_session()
	get_tree().reload_current_scene()

func go_home() -> void:
	visible = false
	get_tree().paused = false
	if gm:
		gm.reset_session()
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")

func toggle_sound() -> void:
	if gm:
		gm.toggle_sound()
	_update_sound_visuals()

func _update_sound_visuals() -> void:
	if not sound_btn:
		return
	var is_sound_on = gm.sound_enabled if gm else true
	if is_sound_on:
		sound_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		sound_btn.modulate = Color(0.5, 0.5, 0.5, 0.75)
