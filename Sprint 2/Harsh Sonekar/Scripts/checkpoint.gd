extends Area2D
class_name Checkpoint

@export var checkpoint_id: String = ""
@export var is_activated: bool = false

@onready var flag_sprite: Sprite2D = $FlagSprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D

const TEX_INACTIVE = preload("res://assets/checkpoints/checkpoint_flag_inactive.png")
const TEX_ACTIVE = preload("res://assets/checkpoints/checkpoint_flag_active.png")

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	if checkpoint_id.is_empty():
		checkpoint_id = "checkpoint_%d" % int(round(global_position.x))
	
	if gm and gm.is_checkpoint_activated(checkpoint_id):
		is_activated = true
		_set_active_visuals(false)
	else:
		_set_inactive_visuals()
	
	body_entered.connect(_on_body_entered)

func _set_inactive_visuals() -> void:
	if flag_sprite:
		flag_sprite.texture = TEX_INACTIVE
		flag_sprite.modulate = Color(0.85, 0.85, 0.85, 0.95)

func _set_active_visuals(animate: bool) -> void:
	if flag_sprite:
		flag_sprite.texture = TEX_ACTIVE
		flag_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if animate:
			var tw = create_tween()
			tw.tween_property(flag_sprite, "scale", Vector2(1.25, 1.25), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(flag_sprite, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _on_body_entered(body: Node2D) -> void:
	if is_activated:
		return
	if body is CharacterBody2D or body.name == "Player":
		_activate()

func _activate() -> void:
	is_activated = true
	var safe_pos: Vector2 = spawn_point.global_position if spawn_point else global_position
	
	if gm:
		gm.activate_checkpoint(checkpoint_id, safe_pos)
	
	_set_active_visuals(true)
	
	if audio_player and audio_player.stream:
		if not gm or gm.sound_enabled:
			audio_player.play()
