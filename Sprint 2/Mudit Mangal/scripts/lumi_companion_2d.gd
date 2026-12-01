class_name LumiCompanion2D
extends CharacterBody2D
## Warm golden companion spirit that continuously trails behind the player
## with matching directional walk/idle animations, smooth floating bob, and soft aura.

const TRAIL_DISTANCE: float = 38.0
const LERP_FACTOR: float = 5.2

var _bob_time: float = 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var aura: PointLight2D = $AuraLight
var player: Player2D = null
var _shadow: Sprite2D = null

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2(1.2, 1.2)

	_build_shadow()
	_find_player()

	sprite.sprite_frames = SpriteFactory.create_lumi_frames()
	sprite.play("idle")

	if aura and not aura.texture:
		aura.texture = TextureGen.light_texture(128)

func _build_shadow() -> void:
	_shadow = Sprite2D.new()
	var stex := load("res://assets/sprites/props/shadow.png") as Texture2D
	if stex:
		_shadow.texture = stex
	_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow.position = Vector2(0, 24)
	_shadow.scale = Vector2(0.55, 0.4)
	_shadow.z_index = -1
	_shadow.modulate = Color(1.0, 1.0, 1.0, 0.5)
	add_child(_shadow)

func _find_player() -> void:
	if has_node("../Player"):
		player = get_node("../Player") as Player2D
	elif get_parent() and get_parent().has_node("Player"):
		player = get_parent().get_node("Player") as Player2D
	else:
		player = get_tree().get_first_node_in_group("player") as Player2D

func _physics_process(delta: float) -> void:
	_bob_time += delta

	if not player or not is_instance_valid(player):
		_find_player()
		if not player:
			return

	# Target trailing point behind player facing direction
	var back_dir := -player.facing.normalized()
	if back_dir.length_squared() < 0.01:
		back_dir = Vector2(-1.0, 0.0)
	var target_pos := player.global_position + (back_dir * TRAIL_DISTANCE)

	var dist := global_position.distance_to(target_pos)
	if dist > 3.0:
		global_position = global_position.lerp(target_pos, LERP_FACTOR * delta)
		_play_walk(target_pos - global_position)
	else:
		_play_idle()

	# Gentle floating bob and companion tilt
	var bob_offset := sin(_bob_time * 3.8) * 2.5
	sprite.position.y = bob_offset
	sprite.rotation = sin(_bob_time * 2.5) * 0.06

	# Shadow scales inversely with float height for true 2.5D depth
	if _shadow:
		var s := 0.55 - (bob_offset * 0.02)
		_shadow.scale = Vector2(s, s * 0.72)

	# Warm ambient glow pulse
	if aura:
		aura.energy = 0.85 + sin(_bob_time * 2.2) * 0.15

func _play_walk(dir: Vector2) -> void:
	if absf(dir.x) > absf(dir.y):
		_set_anim("walk_side")
		sprite.flip_h = dir.x < 0.0
	elif dir.y < 0.0:
		_set_anim("walk_up")
		sprite.flip_h = false
	else:
		_set_anim("walk_down")
		sprite.flip_h = false

func _play_idle() -> void:
	_set_anim("idle")
	if player:
		sprite.flip_h = player.facing.x < 0.0

func _set_anim(anim: String) -> void:
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)
