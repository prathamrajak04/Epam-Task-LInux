extends CharacterBody2D
class_name Player

@export_group("Movement Parameters")
@export var movement_speed: float = 220.0
@export var jump_velocity: float = -420.0
@export var gravity: float = 980.0
@export var acceleration: float = 1200.0
@export var friction: float = 1400.0
@export var air_acceleration: float = 800.0
@export var air_friction: float = 400.0

@export_group("Feel & Forgiveness")
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@export_group("Ladder Climbing")
@export var climb_speed: float = 160.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D
@onready var jump_audio: AudioStreamPlayer2D = get_node_or_null("JumpAudio")
@onready var land_audio: AudioStreamPlayer2D = get_node_or_null("LandAudio")

var gm: Node:
	get:
		return get_node_or_null("/root/GameManager")

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var was_on_floor: bool = false
var is_landing: bool = false
var landing_timer: float = 0.0
const LAND_DURATION: float = 0.12

# Ladder state
var is_on_ladder: bool = false
var is_climbing: bool = false
var ladder_count: int = 0
var current_ladder: Area2D = null
var is_victory: bool = false

func _ready() -> void:
	was_on_floor = is_on_floor()

func set_on_ladder(on_ladder: bool, ladder: Area2D = null) -> void:
	if on_ladder:
		ladder_count += 1
		is_on_ladder = true
		current_ladder = ladder
	else:
		ladder_count = max(0, ladder_count - 1)
		if ladder_count == 0:
			is_on_ladder = false
			is_climbing = false
			current_ladder = null

func _physics_process(delta: float) -> void:
	if is_victory:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Read climb inputs
	var climb_input: float = 0.0
	if InputMap.has_action("climb_up") and InputMap.has_action("climb_down"):
		climb_input = Input.get_axis("climb_up", "climb_down")

	# Check ladder engagement
	if is_on_ladder and not is_climbing:
		if abs(climb_input) > 0.1:
			is_climbing = true
			velocity.x = 0.0

	# ----------------- CLIMBING LOGIC -----------------
	if is_climbing:
		# Jump off ladder
		if Input.is_action_just_pressed("jump"):
			is_climbing = false
			velocity.y = jump_velocity * 0.9
			var h_dir: float = Input.get_axis("move_left", "move_right")
			if h_dir != 0.0:
				velocity.x = h_dir * movement_speed
		else:
			# Vertical climbing (zero gravity while climbing)
			velocity.y = climb_input * climb_speed

			# Forgiving horizontal repositioning on ladder
			var h_dir: float = Input.get_axis("move_left", "move_right")
			velocity.x = h_dir * (movement_speed * 0.4)

			# Exit climbing if reaching floor while climbing down or stationary
			if is_on_floor() and climb_input >= 0.0:
				is_climbing = false

		move_and_slide()
		_update_visuals(Input.get_axis("move_left", "move_right"))
		return

	# ----------------- NORMAL PLATFORM PHYSICS -----------------
	# Update timers
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = max(0.0, coyote_timer - delta)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

	# Apply Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle Jump (with Coyote time & Jump buffering)
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		is_landing = false
		if jump_audio and jump_audio.stream and (not gm or gm.sound_enabled):
			jump_audio.play()

	# Horizontal Movement input
	var direction: float = Input.get_axis("move_left", "move_right")

	if direction != 0.0:
		var accel: float = acceleration if is_on_floor() else air_acceleration
		velocity.x = move_toward(velocity.x, direction * movement_speed, accel * delta)
	else:
		var frict: float = friction if is_on_floor() else air_friction
		velocity.x = move_toward(velocity.x, 0.0, frict * delta)

	# Ground detection & Landing transition
	var just_landed: bool = not was_on_floor and is_on_floor()
	if just_landed:
		is_landing = true
		landing_timer = LAND_DURATION
		if land_audio and land_audio.stream and (not gm or gm.sound_enabled):
			land_audio.play()

	if is_landing:
		landing_timer -= delta
		if landing_timer <= 0.0 or abs(direction) > 0.1:
			is_landing = false

	was_on_floor = is_on_floor()

	move_and_slide()
	_update_visuals(direction)

func _update_visuals(direction: float) -> void:
	if not animated_sprite:
		return

	# Face direction of movement (pure visual flipping, leaves collision untouched)
	if direction < -0.05:
		animated_sprite.flip_h = true
	elif direction > 0.05:
		animated_sprite.flip_h = false

	# Visual animations
	if is_climbing:
		animated_sprite.play("climb")
		var climb_input: float = 0.0
		if InputMap.has_action("climb_up") and InputMap.has_action("climb_down"):
			climb_input = Input.get_axis("climb_up", "climb_down")
		if abs(climb_input) < 0.1 and abs(velocity.x) < 5.0:
			animated_sprite.pause()
		else:
			animated_sprite.play()
	elif not is_on_floor():
		if velocity.y <= 0.0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
	elif is_landing:
		animated_sprite.play("land")
	else:
		if abs(velocity.x) > 15.0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	if camera:
		camera.limit_left = left
		camera.limit_top = top
		camera.limit_right = right
		camera.limit_bottom = bottom

func play_victory() -> void:
	is_victory = true
	is_climbing = false
	is_on_ladder = false
	velocity = Vector2.ZERO
	if animated_sprite:
		animated_sprite.play("idle")
		var tw = create_tween()
		tw.tween_property(animated_sprite, "position:y", -18.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(animated_sprite, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
