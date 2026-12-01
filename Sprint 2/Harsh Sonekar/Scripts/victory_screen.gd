extends CanvasLayer
class_name VictoryScreen

# Lumi's Little Adventure - Victory Screen
# Celebrates level completion, displays coin statistics, and provides Replay and Home options.

@onready var dimmer: ColorRect = $Dimmer
@onready var card: PanelContainer = $Card
@onready var banner: TextureRect = $Card/Margin/VBox/BannerBox/Banner
@onready var subtitle_label: Label = $Card/Margin/VBox/SubtitleLabel
@onready var character_icon: TextureRect = $Card/Margin/VBox/CharBox/CharacterIcon
@onready var coin_stats_label: Label = $Card/Margin/VBox/StatsBox/HBox/CoinStatsLabel
@onready var btn_replay: Button = $Card/Margin/VBox/ButtonBox/BtnReplay
@onready var btn_home: Button = $Card/Margin/VBox/ButtonBox/BtnHome
@onready var confetti: CPUParticles2D = $Confetti

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	if btn_replay:
		btn_replay.pivot_offset = btn_replay.size / 2.0
		btn_replay.pressed.connect(_on_replay_pressed)
		btn_replay.button_down.connect(func(): btn_replay.scale = Vector2(0.95, 0.95))
		btn_replay.button_up.connect(func(): btn_replay.scale = Vector2(1.0, 1.0))
	if btn_home:
		btn_home.pivot_offset = btn_home.size / 2.0
		btn_home.pressed.connect(_on_home_pressed)
		btn_home.button_down.connect(func(): btn_home.scale = Vector2(0.95, 0.95))
		btn_home.button_up.connect(func(): btn_home.scale = Vector2(1.0, 1.0))
	
	if gm:
		gm.level_completed.connect(_on_level_completed)

func _on_level_completed() -> void:
	# Give the player hop and victory sound a moment to shine before presenting UI
	await get_tree().create_timer(0.6).timeout
	open_victory()

func open_victory() -> void:
	if visible:
		return
	
	var collected: int = 0
	var total: int = 25
	if gm:
		collected = gm.coins_collected
		total = gm.total_level_coins
	
	if coin_stats_label:
		coin_stats_label.text = "COINS COLLECTED: %d / %d" % [collected, total]
	
	visible = true
	
	if confetti:
		confetti.emitting = true
	
	# Animate card appearance with a cheerful cartoon bounce
	if card:
		card.pivot_offset = card.size / 2.0
		card.scale = Vector2(0.4, 0.4)
		card.modulate.a = 0.0
		var tw = create_tween().set_parallel(true)
		tw.tween_property(card, "scale", Vector2(1.0, 1.0), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(card, "modulate:a", 1.0, 0.3)

func _on_replay_pressed() -> void:
	get_tree().paused = false
	if gm and gm.has_method("reset_session"):
		gm.reset_session()
	get_tree().change_scene_to_file("res://scenes/level_01.tscn")

func _on_home_pressed() -> void:
	get_tree().paused = false
	if gm and gm.has_method("reset_session"):
		gm.reset_session()
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
