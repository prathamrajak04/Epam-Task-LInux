extends Control
## Start screen UI controller using start_screen_bg and start_screen_components.

signal settings_requested()
signal about_requested()

@onready var start_button: TextureButton = %StartJourneyButton
@onready var settings_button: TextureButton = %SettingsButton
@onready var top_settings_button: TextureButton = %TopSettingsButton
@onready var about_button: TextureButton = %AboutButton
@onready var quit_button: TextureButton = %QuitButton


func _ready() -> void:
	start_button.pressed.connect(func() -> void:
		var scene_mgr: Node = get_node_or_null("/root/SceneManager")
		if scene_mgr != null:
			scene_mgr.call(&"change_scene", "overworld")
	)
	settings_button.pressed.connect(settings_requested.emit)
	top_settings_button.pressed.connect(settings_requested.emit)
	about_button.pressed.connect(about_requested.emit)
	quit_button.pressed.connect(get_tree().quit)

	for btn: TextureButton in [start_button, settings_button, top_settings_button, about_button, quit_button]:
		btn.mouse_entered.connect(func() -> void: btn.modulate = Color(1.08, 1.08, 1.08, 1.0))
		btn.mouse_exited.connect(func() -> void: btn.modulate = Color.WHITE)
