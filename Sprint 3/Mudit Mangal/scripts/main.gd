extends Node2D

var _active_hindrance: Area2D = null
var _won: bool = false

@onready var player: CharacterBody2D = $World/Player
@onready var lumi: Node2D = $World/Lumi
@onready var feedback: Label = $HUD/FeedbackLabel

func _ready() -> void:
	$HUD/WinPanel.hide()
	player.stats_changed.connect(func(s: int, p: int) -> void: $HUD/TopBar/StatusLabel.text = "  Worry Stones: %d   |   Speed: %d%%  " % [s, p])
	$QuestionPopup.answered.connect(_on_question_answered)
	$World/ExitPortal.body_entered.connect(_on_exit_portal_entered)
	$HUD/WinPanel/Margin/VBox/ReplayButton.pressed.connect(func() -> void: get_tree().reload_current_scene())
	for h in $World/Hindrances.get_children():
		h.triggered.connect(_on_hindrance_triggered)
	# Expand horizontal player & camera bounds to match ExitPortal distance.
	var end_x: float = $World/ExitPortal.position.x
	player.max_x = end_x + 80.0
	$Camera2D.limit_right = int(end_x + 260.0)
	_spawn_from_portal()

func _process(_delta: float) -> void:
	$Camera2D.global_position = player.global_position + Vector2(0, -40)

func _spawn_from_portal() -> void:
	var origin: Vector2 = $World/SpawnPortal.global_position
	_set_actors_active(false)
	for a in [player, lumi]:
		a.global_position = origin + Vector2(0, 12)
		a.scale = Vector2.ZERO
		a.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	for pair in [[player, Vector2(95, 26)], [lumi, Vector2(40, 14)]]:
		tw.tween_property(pair[0], "global_position", origin + pair[1], 0.6)
		tw.tween_property(pair[0], "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK)
		tw.tween_property(pair[0], "modulate:a", 1.0, 0.4)
	tw.chain().tween_callback(_set_actors_active.bind(true))

func _on_hindrance_triggered(hindrance: Area2D) -> void:
	if _won or _active_hindrance != null:
		return
	_active_hindrance = hindrance
	player.can_move = false
	$QuestionPopup.show_question(hindrance.question, hindrance.choice_1, hindrance.choice_2, hindrance.correct_choice)

func _on_question_answered(is_correct: bool) -> void:
	if _active_hindrance == null:
		return
	if is_correct:
		_active_hindrance.clear_hindrance()
		player.dissolve_worry_stone()
		lumi.play_happy()
		_show_msg("Helpful thought! Hindrance cleared.", Color(0.75, 1.0, 0.78))
	else:
		player.add_worry_stone()
		_active_hindrance.start_cooldown()
		create_tween().tween_property(player, "global_position:x", player.global_position.x - 48.0, 0.2)
		_show_msg("A Worry Stone weighs you down (-25% speed).", Color(1.0, 0.72, 0.72))
	_active_hindrance = null
	player.can_move = true

func _on_exit_portal_entered(body: Node2D) -> void:
	if _won or not body.is_in_group("player"):
		return
	_won = true
	_set_actors_active(false)
	lumi.play_happy(3.0)
	var tw := create_tween().set_parallel(true)
	for a in [player, lumi]:
		tw.tween_property(a, "global_position", $World/ExitPortal.global_position + Vector2(0, 12), 0.55)
		tw.tween_property(a, "scale", Vector2.ZERO, 0.55)
		tw.tween_property(a, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback($HUD/WinPanel.show)

func _set_actors_active(active: bool) -> void:
	player.can_move = active
	lumi.following = active

func _show_msg(msg: String, color: Color) -> void:
	feedback.text = msg
	feedback.modulate = color
