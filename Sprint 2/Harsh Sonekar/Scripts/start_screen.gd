extends Control
class_name StartScreen

@onready var start_button: TextureButton = $MainContainer/ButtonContainer/StartButton
@onready var character_texture: TextureRect = $Decorations/LumiCharacter
@onready var title_label: Label = $MainContainer/TitleLabel

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	# Ensure game is running unpaused
	get_tree().paused = false
	
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)
		_animate_button()
	
	if character_texture:
		_animate_character()
	
	if title_label:
		_animate_title()

func _animate_button() -> void:
	if not start_button:
		return
	start_button.pivot_offset = start_button.size / 2.0
	var tw = create_tween().set_loops()
	tw.tween_property(start_button, "scale", Vector2(1.08, 1.08), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(start_button, "scale", Vector2(1.0, 1.0), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _animate_character() -> void:
	if not character_texture:
		return
	character_texture.pivot_offset = Vector2(character_texture.size.x / 2.0, character_texture.size.y)
	var tw = create_tween().set_loops()
	tw.tween_property(character_texture, "scale", Vector2(1.05, 0.95), 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(character_texture, "scale", Vector2(0.96, 1.04), 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _animate_title() -> void:
	if not title_label:
		return
	var init_y = title_label.position.y
	var tw = create_tween().set_loops()
	tw.tween_property(title_label, "position:y", init_y - 6.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(title_label, "position:y", init_y, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_start_button_pressed() -> void:
	if start_button:
		start_button.disabled = true
	
	# Reset game session for a completely fresh playthrough
	if gm:
		gm.reset_session()
	
	var tw = create_tween()
	if start_button:
		tw.tween_property(start_button, "scale", Vector2(1.2, 1.2), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(start_button, "scale", Vector2(0.95, 0.95), 0.1)
	tw.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/level_01.tscn"))
