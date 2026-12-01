extends Node2D
class_name Level

@export var level_width: int = 1920
@export var level_height: int = 720
@export var death_y_limit: float = 760.0

@onready var player: CharacterBody2D = $Player
@onready var spawn_point: Marker2D = $SpawnPoint

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

func _ready() -> void:
	if spawn_point and gm:
		gm.set_start_position(spawn_point.global_position)
	
	if player:
		if player.has_method("set_camera_limits"):
			player.set_camera_limits(0, 0, level_width, level_height)
		
		if gm:
			player.global_position = gm.get_respawn_position()
		elif spawn_point:
			player.global_position = spawn_point.global_position

func _physics_process(_delta: float) -> void:
	if player and player.global_position.y > death_y_limit:
		_respawn_player()

func _respawn_player() -> void:
	if not player:
		return
	
	player.velocity = Vector2.ZERO
	if "is_climbing" in player:
		player.is_climbing = false
	if "is_on_ladder" in player:
		player.is_on_ladder = false
	
	var target_pos: Vector2
	if gm:
		target_pos = gm.trigger_respawn()
	elif spawn_point:
		target_pos = spawn_point.global_position
	else:
		target_pos = Vector2(130, 491)
	
	player.global_position = target_pos
