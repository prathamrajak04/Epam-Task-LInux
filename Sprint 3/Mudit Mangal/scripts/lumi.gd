extends Node2D

const FOLLOW_DISTANCE := 55.0
const FOLLOW_SPEED := 5.5

var following: bool = true
var _time: float = 0.0
var _happy_timer: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _process(delta: float) -> void:
	_time += delta
	sprite.position.y = sin(_time * 3.5) * 4.0  # Gentle floating bob

	var player := get_tree().get_first_node_in_group("player")
	if not following or player == null:
		return

	# Stay 55px behind the player's current facing direction.
	var goal: Vector2 = player.global_position - player.facing_dir.normalized() * FOLLOW_DISTANCE + Vector2(0, -12)
	var move_vec := global_position.lerp(goal, clampf(FOLLOW_SPEED * delta, 0.0, 1.0)) - global_position
	global_position += move_vec

	if _happy_timer > 0.0:
		_happy_timer -= delta
		return

	if move_vec.length() > 0.5:
		if absf(move_vec.x) >= absf(move_vec.y):
			sprite.flip_h = move_vec.x < 0.0
			sprite.play("walk_right")
		else:
			sprite.flip_h = false
			sprite.play("walk_up" if move_vec.y < 0.0 else "idle")
	else:
		sprite.flip_h = false
		sprite.play("idle")

func play_happy(duration: float = 1.4) -> void:
	_happy_timer = duration
	sprite.flip_h = false
	sprite.play("happy")
