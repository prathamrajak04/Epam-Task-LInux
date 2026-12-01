class_name Player2D
extends CharacterBody2D
## 8-directional WASD player character.
## 2.5D animated sprite frames, dynamic contact shadow, footstep dust particles,
## BackAnchor worry stone stacking, and smooth deceleration/acceleration matching screen recording.

signal stone_count_changed(count: int)

const BASE_SPEED: float = 130.0
const RUN_MULT: float = 1.6

var attached_stones: Array[Sprite2D] = []
var is_input_locked: bool = false
var facing: Vector2 = Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var back_anchor: Marker2D = $BackAnchor
@onready var camera: Camera2D = $Camera

var _shadow: Sprite2D = null
var _dust_particles: GPUParticles2D = null
var _step_timer: float = 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2(1.25, 1.25)

	# 2.5D Drop shadow under feet
	_build_shadow()
	_build_dust_emitter()

	sprite.sprite_frames = SpriteFactory.create_player_frames()
	sprite.play("idle_side")

	if not has_node("BackAnchor"):
		back_anchor = Marker2D.new()
		back_anchor.name = "BackAnchor"
		back_anchor.position = Vector2(0, 10)
		add_child(back_anchor)

func _build_shadow() -> void:
	_shadow = Sprite2D.new()
	var stex := load("res://assets/sprites/props/shadow.png") as Texture2D
	if stex:
		_shadow.texture = stex
	_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow.position = Vector2(0, 46)
	_shadow.scale = Vector2(0.9, 0.65)
	_shadow.z_index = -1
	add_child(_shadow)

func _build_dust_emitter() -> void:
	_dust_particles = GPUParticles2D.new()
	_dust_particles.emitting = false
	_dust_particles.amount = 8
	_dust_particles.lifetime = 0.4
	_dust_particles.explosiveness = 0.1
	_dust_particles.position = Vector2(0, 44)
	_dust_particles.z_index = -1

	var dust_tex := load("res://assets/sprites/props/dust_particle.png") as Texture2D
	if dust_tex:
		_dust_particles.texture = dust_tex

	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(0, -1, 0)
	mat.spread = 45.0
	mat.initial_velocity_min = 6.0
	mat.initial_velocity_max = 14.0
	mat.gravity = Vector3(0, 4, 0)
	mat.color = Color(0.85, 0.8, 0.68, 0.65)
	_dust_particles.process_material = mat
	add_child(_dust_particles)

func _physics_process(delta: float) -> void:
	if is_input_locked:
		move_and_slide()
		if _dust_particles:
			_dust_particles.emitting = false
		return

	var dir := _get_input_vector()
	var is_running := Input.is_key_pressed(KEY_SHIFT) and attached_stones.is_empty()

	if dir.length_squared() > 0.01:
		dir = dir.normalized()
		facing = dir

		# Each stone attached reduces movement speed by 20%
		var penalty := 1.0 - (float(attached_stones.size()) * 0.20)
		penalty = clampf(penalty, 0.2, 1.0)

		var target_speed := BASE_SPEED * penalty * (RUN_MULT if is_running else 1.0)
		velocity = velocity.move_toward(dir * target_speed, 850.0 * delta)

		sprite.speed_scale = penalty * (1.35 if is_running else 1.0)
		_play_walk_animation(dir, is_running)

		# Footstep dust & shadow micro-squash
		_step_timer += delta * (target_speed / BASE_SPEED)
		if _dust_particles:
			_dust_particles.emitting = true
		if _shadow:
			_shadow.scale.x = 0.9 + sin(_step_timer * 14.0) * 0.08
	else:
		velocity = velocity.move_toward(Vector2.ZERO, 750.0 * delta)
		sprite.speed_scale = 1.0
		_play_idle_animation()
		if _dust_particles:
			_dust_particles.emitting = false
		if _shadow:
			_shadow.scale = Vector2(0.9, 0.65)

	move_and_slide()

func _get_input_vector() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	return v

func _play_walk_animation(dir: Vector2, running: bool) -> void:
	if running and sprite.sprite_frames.has_animation("run"):
		_set_anim("run")
		sprite.flip_h = dir.x < 0.0
		return

	if absf(dir.x) > absf(dir.y):
		_set_anim("walk_side")
		sprite.flip_h = dir.x < 0.0
		if back_anchor:
			back_anchor.scale.x = -1.0 if dir.x < 0.0 else 1.0
	elif dir.y < 0.0:
		_set_anim("walk_up")
		sprite.flip_h = false
		if back_anchor:
			back_anchor.scale.x = 1.0
	else:
		_set_anim("walk_down")
		sprite.flip_h = false
		if back_anchor:
			back_anchor.scale.x = 1.0

func _play_idle_animation() -> void:
	if absf(facing.x) > absf(facing.y):
		_set_anim("idle_side")
		sprite.flip_h = facing.x < 0.0
		if back_anchor:
			back_anchor.scale.x = -1.0 if facing.x < 0.0 else 1.0
	elif facing.y < 0.0:
		_set_anim("idle_up")
		sprite.flip_h = false
		if back_anchor:
			back_anchor.scale.x = 1.0
	else:
		_set_anim("idle_down")
		sprite.flip_h = false
		if back_anchor:
			back_anchor.scale.x = 1.0

func _set_anim(anim: String) -> void:
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)

# ── STONE ATTACHMENT & REMOVAL ───────────────────────────────────────────────

func add_worry_stone() -> void:
	var stone_tex := load("res://assets/sprites/props/worry_stone.png") as Texture2D
	if not stone_tex:
		stone_tex = TextureGen.worry_stone_texture()

	var stone := Sprite2D.new()
	stone.texture = stone_tex
	stone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var idx := attached_stones.size()
	# Upward and lateral visible stack on the character's back
	var stagger_x := -6.0 if (idx % 2 == 0) else -14.0
	var stagger_y := -(idx * 10.0)
	var target_offset := Vector2(stagger_x, stagger_y)
	
	# Start above and animate down onto the back with physical bounce
	stone.position = target_offset + Vector2(0, -30)
	stone.scale = Vector2(0.85, 0.85)
	stone.z_index = 1 # In front of body or on top of previous stone
	back_anchor.add_child(stone)

	var tw := stone.create_tween()
	tw.tween_property(stone, "position", target_offset, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)

	attached_stones.append(stone)
	stone_count_changed.emit(attached_stones.size())
	_apply_camera_shake(5.5)

func remove_worry_stone() -> void:
	if attached_stones.is_empty():
		return

	var stone: Sprite2D = attached_stones.pop_back()
	stone_count_changed.emit(attached_stones.size())

	if is_instance_valid(stone):
		var tw := stone.create_tween()
		tw.set_parallel(true)
		tw.tween_property(stone, "position", stone.position + Vector2(0, -32), 0.45).set_ease(Tween.EASE_OUT)
		tw.tween_property(stone, "modulate", Color(1.0, 0.92, 0.4, 0.0), 0.45)
		tw.chain().tween_callback(stone.queue_free)
		_spawn_golden_sparks(stone.global_position)

func _spawn_golden_sparks(pos: Vector2) -> void:
	var parts := GPUParticles2D.new()
	parts.amount = 16
	parts.lifetime = 0.8
	parts.one_shot = true
	parts.explosiveness = 0.9
	parts.texture = TextureGen.particle_dot(3)

	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(0, -1, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 20.0
	mat.initial_velocity_max = 50.0
	mat.gravity = Vector3(0, 15, 0)
	mat.color = Color(1.0, 0.9, 0.4, 1.0)
	parts.process_material = mat
	get_parent().add_child(parts)
	parts.global_position = pos
	parts.emitting = true
	get_tree().create_timer(1.2).timeout.connect(parts.queue_free)

func _apply_camera_shake(intensity: float) -> void:
	if not camera:
		return
	var tw := create_tween()
	tw.tween_property(camera, "offset", Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), 0.04)
	tw.tween_property(camera, "offset", Vector2(randf_range(-intensity * 0.5, intensity * 0.5), randf_range(-intensity * 0.5, intensity * 0.5)), 0.06)
	tw.tween_property(camera, "offset", Vector2.ZERO, 0.08)
