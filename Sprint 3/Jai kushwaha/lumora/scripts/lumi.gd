extends Node2D

@export var target: Node2D
@export var follow_distance: float = 40.0
@export var follow_speed: float = 8.0

const DIRECTIONS: Array[StringName] = [
	&"right", &"down_right", &"down", &"down_left",
	&"left", &"up_left", &"up", &"up_right",
]

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var _bob_time: float = 0.0
var _dir_index: int = 2 # Start facing down


func _ready() -> void:
	if target == null:
		target = get_tree().get_first_node_in_group(&"player") as Node2D
	if target == null and get_parent() != null:
		target = get_parent().find_child("player", true, false) as Node2D


func _physics_process(delta: float) -> void:
	_bob_time += delta
	sprite.position.y = sin(_bob_time * 3.0) * 3.0

	if target == null:
		return

	var to_player: Vector2 = target.global_position - global_position
	var dist: float = to_player.length()
	if dist > follow_distance:
		var goal: Vector2 = target.global_position - to_player.normalized() * follow_distance
		global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))

	if not to_player.is_zero_approx():
		var sector_angle: float = TAU / 8.0
		var current_dir_angle: float = _dir_index * sector_angle
		# Small hysteresis prevents rapid animation flickering near 45-degree boundaries.
		if absf(angle_difference(current_dir_angle, to_player.angle())) > sector_angle * 0.6:
			_dir_index = wrapi(roundi(to_player.angle() / sector_angle), 0, DIRECTIONS.size())
		var next_anim: StringName = DIRECTIONS[_dir_index]
		if sprite.animation != next_anim:
			sprite.play(next_anim)
