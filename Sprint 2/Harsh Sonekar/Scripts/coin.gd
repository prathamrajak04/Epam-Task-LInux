extends Area2D
class_name Coin

@export var coin_id: String = ""
@export var float_amplitude: float = 4.0
@export var float_speed: float = 3.5

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D

var initial_y: float = 0.0
var float_offset: float = 0.0
var is_collected: bool = false

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	if coin_id.is_empty():
		coin_id = "coin_%d_%d" % [int(round(global_position.x)), int(round(global_position.y))]
	
	if gm:
		gm.register_coin(coin_id)
		if gm.is_coin_collected(coin_id):
			queue_free()
			return
	
	initial_y = position.y
	float_offset = fmod(global_position.x * 0.05, TAU)
	
	if animated_sprite:
		animated_sprite.play("spin")
	
	body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	if not is_collected:
		position.y = initial_y + sin(Time.get_ticks_msec() * 0.003 * float_speed + float_offset) * float_amplitude

func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return
	if body is CharacterBody2D or body.name == "Player":
		_collect()

func _collect() -> void:
	is_collected = true
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	if gm:
		gm.collect_coin(coin_id)
	
	if audio_player and audio_player.stream:
		if not gm or gm.sound_enabled:
			audio_player.play()
	
	var tw = create_tween().set_parallel(true)
	tw.tween_property(self, "scale", scale * 1.35, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", position.y - 28.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, 0.25)
	
	if audio_player and audio_player.stream and (not gm or gm.sound_enabled):
		tw.chain().tween_interval(0.1)
		tw.chain().tween_callback(queue_free)
	else:
		tw.chain().tween_callback(queue_free)
