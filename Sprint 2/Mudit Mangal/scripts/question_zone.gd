class_name QuestionZone
extends Area2D
## Checkpoint question trigger along the grass jungle path.
## Pauses player movement and presents a clean, minimal question card
## with 2 answer choices (selectable via mouse click or keys [1] and [2]).

signal question_answered(correct: bool)
signal answered(checkpoint_index: int, correct: bool)

@export var checkpoint_index: int = 1
@export var question_text: String = "Which is greater: 1 or 2?"
@export var option_a: String = "1"
@export var option_b: String = "2"
@export var option_a_text: String:
	get: return option_a
	set(v): option_a = v
@export var option_b_text: String:
	get: return option_b
	set(v): option_b = v
@export var correct_option: String = "B" # "A" or "B"

var _triggered: bool = false
var _card_ui: Control = null

@onready var totem_sprite: Sprite2D = $TotemSprite

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 # Player layer
	body_entered.connect(_on_body_entered)
	_build_totem()

func _build_totem() -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 80)
	cs.shape = rect
	add_child(cs)

	totem_sprite = Sprite2D.new()
	totem_sprite.name = "TotemSprite"
	var tex := load("res://assets/sprites/props/checkpoint_totem.png") as Texture2D
	if tex:
		totem_sprite.texture = tex
	totem_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	totem_sprite.scale = Vector2(2.0, 2.0)
	totem_sprite.position = Vector2(0, -14)
	add_child(totem_sprite)

func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body is Player2D:
		_triggered = true
		_show_question_card(body)

func _show_question_card(player: Player2D) -> void:
	# Lock player movement while answering
	player.is_input_locked = true
	player.velocity = Vector2.ZERO

	# Create CanvasLayer for clean pixel-sharp UI
	var canvas := CanvasLayer.new()
	canvas.name = "QuestionCanvas"
	get_tree().root.add_child(canvas)

	# Root container filling viewport
	var center_container := CenterContainer.new()
	center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center_container)
	_card_ui = center_container

	# Decent sized question board (340 x 150) centered in any resolution
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 150)

	# Clean stylized slate board with glowing border
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.13, 0.18, 0.96)
	style.border_color = Color(0.38, 0.58, 0.75, 1.0)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", style)
	center_container.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Checkpoint badge
	var badge_lbl := Label.new()
	badge_lbl.text = "✦ CHECKPOINT %d ✦" % checkpoint_index
	badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_lbl.add_theme_font_size_override("font_size", 11)
	badge_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	vbox.add_child(badge_lbl)

	# Question Prompt
	var q_lbl := Label.new()
	q_lbl.text = question_text
	q_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_lbl.add_theme_font_size_override("font_size", 13)
	q_lbl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.90))
	vbox.add_child(q_lbl)

	# Options Container
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	var btn_a := Button.new()
	btn_a.text = "[1]  " + option_a
	btn_a.custom_minimum_size = Vector2(125, 34)
	btn_a.pressed.connect(func(): _answer("A", player, canvas))
	hbox.add_child(btn_a)

	var btn_b := Button.new()
	btn_b.text = "[2]  " + option_b
	btn_b.custom_minimum_size = Vector2(125, 34)
	btn_b.pressed.connect(func(): _answer("B", player, canvas))
	hbox.add_child(btn_b)

	# Listen to 1 and 2 keys
	var input_handler = Node.new()
	input_handler.set_script(preload("res://scripts/card_input.gd"))
	input_handler.set("on_key_1", func(): _answer("A", player, canvas))
	input_handler.set("on_key_2", func(): _answer("B", player, canvas))
	canvas.add_child(input_handler)

func _answer(choice: String, player: Player2D, canvas: CanvasLayer) -> void:
	if not is_instance_valid(canvas):
		return

	var is_correct := (choice == correct_option)

	if is_correct:
		# Correct -> remove one stone if any
		player.remove_worry_stone()
		if is_instance_valid(totem_sprite):
			totem_sprite.modulate = Color(0.5, 1.2, 0.6)
	else:
		# Wrong -> attach heavy stone
		player.add_worry_stone()
		if is_instance_valid(totem_sprite):
			totem_sprite.modulate = Color(1.2, 0.4, 0.4)

	# Close card and unlock player
	canvas.queue_free()
	player.is_input_locked = false
	question_answered.emit(is_correct)
	answered.emit(checkpoint_index, is_correct)
