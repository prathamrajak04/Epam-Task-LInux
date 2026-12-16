extends Control
## Gameplay HUD with Lumi chat, pause, interaction button, and virtual joystick.

signal lumi_chat_pressed()
signal pause_pressed()
signal interact_pressed()

@onready var lumi_chat_button: TextureButton = %LumiChatButton
@onready var pause_button: TextureButton = %PauseButton
@onready var interact_button: TextureButton = %InteractButton
@onready var joystick: Control = %VirtualJoystick


func _ready() -> void:
	_bind_button(lumi_chat_button, &"lumi_chat", lumi_chat_pressed)
	_bind_button(pause_button, &"pause", pause_pressed)
	_bind_button(interact_button, &"interact", interact_pressed)


func _bind_button(btn: TextureButton, id: StringName, sig: Signal) -> void:
	btn.pressed.connect(func() -> void:
		sig.emit()
		var hud_mgr: Node = get_node_or_null("/root/HudManager")
		if hud_mgr != null and hud_mgr.has_method(&"notify_button_pressed"):
			hud_mgr.call(&"notify_button_pressed", id)
	)
