extends Area2D
class_name Finish

# Lumi's Little Adventure - Finish Destination & Trigger
# Detects player arrival, triggers victory celebration, plays audio, and presents Victory Screen.

signal player_reached_finish()

@export var victory_delay: float = 0.6

@onready var castle_sprite: Sprite2D = $CastleSprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var audio_player: AudioStreamPlayer2D = $AudioPlayer
@onready var celebration_particles: CPUParticles2D = $CelebrationParticles

var is_finished: bool = false

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_setup_door_glow()

func _setup_door_glow() -> void:
	# Subtle magical pulsing on the castle entrance
	if castle_sprite:
		var tw = create_tween().set_loops()
		tw.tween_property(castle_sprite, "modulate", Color(1.08, 1.08, 1.04), 1.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(castle_sprite, "modulate", Color(1.0, 1.0, 1.0), 1.2).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if is_finished:
		return
	
	if not (body.is_in_group("player") or body is CharacterBody2D or body.name == "Player"):
		return
	
	is_finished = true
	player_reached_finish.emit()
	
	# 1. Play celebration audio
	if audio_player and audio_player.stream:
		audio_player.play()
	
	# 2. Burst celebratory confetti/sparkles
	if celebration_particles:
		celebration_particles.emitting = true
	
	# 3. Disable player movement and trigger victory celebration hop
	if body.has_method("play_victory"):
		body.play_victory()
	else:
		body.set_physics_process(false)
		if "velocity" in body:
			body.velocity = Vector2.ZERO
	
	# 4. Notify GameManager
	if gm and gm.has_method("complete_level"):
		gm.complete_level()
