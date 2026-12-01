@tool
extends CharacterBody2D

signal interacted_with(target_name: String)
signal state_changed(new_state_name: String)

enum State { SITTING_LOG, SITTING_GROUND, IDLE, WALKING, TALKING }

@export var move_speed: float = 140.0
@export var sit_log_position: Vector2 = Vector2(378, 411)

var current_state: State = State.SITTING_LOG
var facing_dir: Vector2 = Vector2.RIGHT

var nearby_interactable_id: String = ""
var nearby_interactable_prompt: String = ""

# Walk animation timer
var anim_timer: float = 0.0
var walk_frame_index: int = 0
var step_sound_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt_label: Label = $PromptLabel
@onready var audio_step: AudioStreamPlayer2D = $AudioStep

# Preloaded textures
var tex_sit_log = preload("res://assets/player/player_0_0.png")
var tex_idle_front = preload("res://assets/player/player_0_1.png")
var tex_walk_1 = preload("res://assets/player/player_0_2.png")
var tex_walk_2 = preload("res://assets/player/player_0_3.png")
var tex_idle_hips = preload("res://assets/player/player_1_0.png")
var tex_sit_ground = preload("res://assets/player/player_1_1.png")
var tex_idle_back = preload("res://assets/player/player_1_2.png")
var tex_talk = preload("res://assets/player/player_1_3.png")

func _ready() -> void:
	# Initial state: sitting on log
	var camp_log = get_node_or_null("../CampLog")
	if not camp_log:
		camp_log = get_node_or_null("../../Props/CampLog")
	if camp_log:
		sit_log_position = Vector2(camp_log.position.x + 8.0, camp_log.position.y - 4.0)
	position = sit_log_position
	facing_dir = Vector2.RIGHT
	set_state(State.SITTING_LOG)
	update_prompt_display()

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match current_state:
		State.SITTING_LOG:
			handle_sitting_input(true)
		State.SITTING_GROUND:
			handle_sitting_input(false)
		State.IDLE, State.WALKING:
			handle_movement(delta)
			handle_interaction_input()
		State.TALKING:
			velocity = Vector2.ZERO
			move_and_slide()

func is_act_pressed(action_name: String, fallback_ui: String = "", key_fallback: Key = KEY_NONE) -> bool:
	if InputMap.has_action(action_name) and Input.is_action_pressed(action_name):
		return true
	if fallback_ui != "" and InputMap.has_action(fallback_ui) and Input.is_action_pressed(fallback_ui):
		return true
	if key_fallback != KEY_NONE and Input.is_physical_key_pressed(key_fallback):
		return true
	return false

func is_act_just_pressed(action_name: String, fallback_ui: String = "", key_fallback: Key = KEY_NONE) -> bool:
	if InputMap.has_action(action_name) and Input.is_action_just_pressed(action_name):
		return true
	if fallback_ui != "" and InputMap.has_action(fallback_ui) and Input.is_action_just_pressed(fallback_ui):
		return true
	if key_fallback != KEY_NONE and Input.is_key_pressed(key_fallback):
		return true
	return false

func handle_sitting_input(_on_log: bool) -> void:
	velocity = Vector2.ZERO
	# If dialogue is currently active, stay seated and don't exit sitting on dialogue button clicks
	var ui_node = get_node_or_null("../UI")
	if not ui_node:
		ui_node = get_node_or_null("../../UI")
	if ui_node and ui_node.get("is_dialogue_open"):
		return

	# Any move input or interaction key will stand the player up
	var input_vec = get_movement_input()
	if input_vec.length_squared() > 0.01 or is_act_just_pressed("interact", "ui_accept", KEY_E) or is_act_just_pressed("sit_toggle", "", KEY_C) or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_ENTER):
		stand_up()

func handle_movement(delta: float) -> void:
	var input_vec = get_movement_input()
	
	if input_vec.length_squared() > 0.01:
		input_vec = input_vec.normalized()
		var target_vel = input_vec * move_speed
		velocity = velocity.move_toward(target_vel, 850.0 * delta)
		facing_dir = input_vec
		set_state(State.WALKING)
		
		# Animate walking
		anim_timer += delta * 6.0
		walk_frame_index = int(anim_timer) % 2
		
		# Footstep sound
		step_sound_timer += delta
		if step_sound_timer >= 0.32:
			step_sound_timer = 0.0
			if audio_step:
				audio_step.pitch_scale = randf_range(0.95, 1.08)
				audio_step.play()
				
		update_walk_visuals(input_vec)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
		if velocity.length_squared() < 10.0:
			velocity = Vector2.ZERO
			set_state(State.IDLE)
		anim_timer = 0.0
		update_idle_visuals()
		
	move_and_slide()
	clamp_meadow_boundaries()

func clamp_meadow_boundaries() -> void:
	position.x = clampf(position.x, 70.0, 960.0)
	position.y = clampf(position.y, 270.0, 525.0)
	# Meadow clearing boundary: east of portal path (x > 260), grass cliff edge starts at y >= 370 to prevent floating in sky
	if position.x > 260.0 and position.y < 370.0:
		position.y = 370.0

func handle_interaction_input() -> void:
	var ui_node = get_node_or_null("../UI")
	if not ui_node:
		ui_node = get_node_or_null("../../UI")
	if ui_node and ui_node.get("is_dialogue_open"):
		return

	# Sit on log with 'C' only when near the wooden log
	if is_act_just_pressed("sit_toggle", "", KEY_C):
		if is_near_log():
			sit_on_log()
		return
		
	# Interact with nearby object with 'E' or Space
	if is_act_just_pressed("interact", "ui_accept", KEY_E) or is_act_just_pressed("ui_select", "", KEY_SPACE):
		if nearby_interactable_id != "":
			if nearby_interactable_id == "log":
				sit_on_log()
			else:
				interacted_with.emit(nearby_interactable_id)

func is_near_log() -> bool:
	if nearby_interactable_id == "log":
		return true
	var camp_log = get_node_or_null("../CampLog")
	if not camp_log:
		camp_log = get_node_or_null("../../Props/CampLog")
	if camp_log and position.distance_to(camp_log.position) < 85.0:
		return true
	return false

func get_movement_input() -> Vector2:
	var v = Vector2.ZERO
	if is_act_pressed("move_left", "ui_left", KEY_A):
		v.x -= 1.0
	if is_act_pressed("move_right", "ui_right", KEY_D):
		v.x += 1.0
	if is_act_pressed("move_up", "ui_up", KEY_W):
		v.y -= 1.0
	if is_act_pressed("move_down", "ui_down", KEY_S):
		v.y += 1.0
	return v

func update_walk_visuals(dir: Vector2) -> void:
	if not sprite:
		return
		
	if absf(dir.x) >= absf(dir.y):
		# Side walk: player_0_2 (tex_walk_1) is the side-walk frame facing right
		sprite.texture = tex_walk_1 if walk_frame_index == 0 else tex_idle_front
		sprite.flip_h = (dir.x < 0.0)
	elif dir.y < 0.0:
		# Walking away (up): tex_walk_2 (player_0_3, back walk) and tex_idle_back (player_1_2)
		sprite.texture = tex_walk_2 if walk_frame_index == 0 else tex_idle_back
		sprite.flip_h = false
	else:
		# Walking towards camera (down): tex_idle_front (player_0_1) and tex_idle_hips (player_1_0)
		sprite.texture = tex_idle_front if walk_frame_index == 0 else tex_idle_hips
		sprite.flip_h = false

func update_idle_visuals() -> void:
	if not sprite:
		return
	if facing_dir.y < -0.6:
		# Facing up (away)
		sprite.texture = tex_idle_back
		sprite.flip_h = false
	elif facing_dir.y > 0.6:
		# Facing down (towards camera)
		sprite.texture = tex_idle_front
		sprite.flip_h = false
	elif absf(facing_dir.x) > 0.2:
		# Facing side
		sprite.texture = tex_idle_front
		sprite.flip_h = (facing_dir.x < 0.0)
	else:
		sprite.texture = tex_idle_front
		sprite.flip_h = false

func set_state(new_state: State) -> void:
	current_state = new_state
	match current_state:
		State.SITTING_LOG:
			z_index = 1
			if sprite:
				sprite.texture = tex_sit_log
				sprite.flip_h = false
				sprite.position.y = 0.0
			state_changed.emit("sitting_log")
		State.SITTING_GROUND:
			z_index = 0
			if sprite:
				sprite.texture = tex_sit_log
				sprite.flip_h = false
				sprite.position.y = 0.0
			state_changed.emit("sitting_ground")
		State.IDLE:
			z_index = 0
			if sprite:
				sprite.position.y = 0.0
			state_changed.emit("idle")
		State.WALKING:
			z_index = 0
			if sprite:
				sprite.position.y = 0.0
			state_changed.emit("walking")
		State.TALKING:
			if sprite:
				sprite.texture = tex_talk
				sprite.flip_h = (facing_dir.x < 0.0)
			state_changed.emit("talking")
	update_prompt_display()

func stand_up() -> void:
	if current_state == State.SITTING_LOG or current_state == State.SITTING_GROUND:
		var camp_log = get_node_or_null("../CampLog")
		if not camp_log:
			camp_log = get_node_or_null("../../Props/CampLog")
		var target_stand_y = (camp_log.position.y + 24.0) if camp_log else (position.y + 24.0)
		position = Vector2(position.x, target_stand_y)
		z_index = 0
		if sprite:
			sprite.position.y = 0.0
	set_state(State.IDLE)

func sit_on_log() -> void:
	var camp_log = get_node_or_null("../CampLog")
	if not camp_log:
		camp_log = get_node_or_null("../../Props/CampLog")
	if camp_log:
		sit_log_position = Vector2(camp_log.position.x + 8.0, camp_log.position.y - 4.0)
	position = sit_log_position
	facing_dir = Vector2.RIGHT
	velocity = Vector2.ZERO
	set_state(State.SITTING_LOG)
	# Check off quest
	if has_node("/root/ReflectionState"):
		get_node("/root/ReflectionState").complete_quest("sit_fire")

func sit_on_ground() -> void:
	set_state(State.SITTING_GROUND)

func play_talk_gesture() -> void:
	set_state(State.TALKING)

func stop_talking() -> void:
	set_state(State.IDLE)

func set_nearby_interactable(id: String, prompt: String) -> void:
	nearby_interactable_id = id
	nearby_interactable_prompt = prompt
	update_prompt_display()

func update_prompt_display() -> void:
	if not prompt_label:
		return
	var ui_node = get_node_or_null("../UI")
	if not ui_node:
		ui_node = get_node_or_null("../../UI")
	if ui_node and ui_node.get("is_dialogue_open"):
		prompt_label.text = ""
		prompt_label.visible = false
		return

	if current_state == State.SITTING_LOG or current_state == State.SITTING_GROUND:
		prompt_label.text = "[WASD / E] Stand Up"
		prompt_label.visible = true
	elif nearby_interactable_id == "log" or is_near_log():
		prompt_label.text = "[E / C] Sit on Log"
		prompt_label.visible = true
	elif nearby_interactable_prompt != "":
		prompt_label.text = nearby_interactable_prompt
		prompt_label.visible = true
	else:
		prompt_label.text = ""
		prompt_label.visible = false
