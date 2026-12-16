extends CharacterBody2D

signal stats_changed(stone_count: int, speed_percent: int)

@export var base_speed: float = 250.0
const WORRY_STONE_TEX := preload("res://assets/sprites/worry_stone.png")

var can_move: bool = true
var facing_dir: Vector2 = Vector2.RIGHT
var max_x: float = 10000.0
var worry_stones: Array[Sprite2D] = []

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var back_anchor: Marker2D = $BackAnchor

func _ready() -> void:
	add_to_group("player")
	sprite.play("walk_right")
	sprite.pause()
	_emit_stats()

func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		sprite.pause()
		return

	var input_dir := _get_move_input()
	velocity = input_dir * _current_speed()
	move_and_slide()
	# Keep player on the dirt trail while allowing expandable horizontal distance.
	global_position = global_position.clamp(Vector2(40, 485), Vector2(max_x, 570))
	_update_visuals(input_dir)

func _get_move_input() -> Vector2:
	var x := Input.get_axis("ui_left", "ui_right") + float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var y := Input.get_axis("ui_up", "ui_down") + float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return Vector2(clampf(x, -1.0, 1.0), clampf(y, -1.0, 1.0)).normalized()

func _current_speed() -> float:
	# Reduce speed by 25% per Worry Stone (clamped at 25% minimum to prevent soft-lock).
	return base_speed * maxf(0.25, 1.0 - 0.25 * worry_stones.size())

func _update_visuals(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		sprite.pause()
		return
	facing_dir = dir
	if absf(dir.x) >= absf(dir.y):
		sprite.play("walk_right" if dir.x > 0 else "walk_left")
		back_anchor.position = Vector2(-18 if dir.x > 0 else 18, -32)
		back_anchor.z_index = 0
	else:
		sprite.play("walk_down" if dir.y > 0 else "walk_up")
		back_anchor.position = Vector2(0, -34) if dir.y < 0 else Vector2(-12, -38)
		back_anchor.z_index = 1 if dir.y < 0 else -1

func add_worry_stone() -> void:
	var stone := Sprite2D.new()
	stone.texture = WORRY_STONE_TEX
	stone.position = Vector2(-worry_stones.size() * 3, -worry_stones.size() * 11)
	stone.scale = Vector2.ZERO
	back_anchor.add_child(stone)
	worry_stones.append(stone)
	var tween := create_tween()
	tween.tween_property(stone, "scale", Vector2(0.42, 0.42), 0.25).set_trans(Tween.TRANS_BACK)
	_emit_stats()

func dissolve_worry_stone() -> void:
	if worry_stones.is_empty():
		return
	var stone: Sprite2D = worry_stones.pop_back()
	var tween := create_tween().set_parallel(true)
	tween.tween_property(stone, "scale", Vector2.ZERO, 0.3)
	tween.tween_property(stone, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(stone.queue_free)
	_emit_stats()

func _emit_stats() -> void:
	var pct := int(round((_current_speed() / base_speed) * 100.0))
	stats_changed.emit(worry_stones.size(), pct)
