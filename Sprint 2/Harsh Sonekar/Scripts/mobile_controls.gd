extends CanvasLayer
class_name MobileControls

@export var always_show_for_testing: bool = true

@onready var controls_root: Control = $Root

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Determine if running on mobile device or if testing mode is enabled
	if not always_show_for_testing:
		var is_mobile = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
		if not is_mobile and not DisplayServer.is_touchscreen_available():
			visible = false
