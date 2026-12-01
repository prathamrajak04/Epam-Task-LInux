@tool
extends CharacterBody2D

signal talk_requested

enum AIState { PERCHED, FOLLOWING, HOVER_IDLE, SITTING_BESIDE, WAVING, CHEERING, SPARKLING, SURPRISED }

@export var follow_speed: float = 145.0

var current_state: AIState = AIState.PERCHED
var player_ref: Node2D = null

# Floating hover variables
var float_time: float = 0.0
var base_y_offset: float = 0.0
var target_pos: Vector2 = Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = $PointLight2D
@onready var particles: CPUParticles2D = $SparkleParticles
@onready var interact_area: Area2D = $InteractArea

# Textures
var tex_idle = preload("res://assets/lumi/lumi_0_0.png")
var tex_wave = preload("res://assets/lumi/lumi_0_1.png")
var tex_cheer = preload("res://assets/lumi/lumi_0_2.png")
var tex_float_side = preload("res://assets/lumi/lumi_0_3.png")
var tex_sit = preload("res://assets/lumi/lumi_1_0.png")
var tex_back = preload("res://assets/lumi/lumi_1_1.png")
var tex_sparkle = preload("res://assets/lumi/lumi_1_2.png")
var tex_surprise = preload("res://assets/lumi/lumi_1_3.png")

func _ready() -> void:
	z_index = 1
	set_state(AIState.PERCHED)
	if sprite:
		sprite.position.y = -66.0
		sprite.texture = tex_sit
		sprite.flip_h = true
	if interact_area:
		interact_area.body_entered.connect(_on_interact_area_entered)
		interact_area.body_exited.connect(_on_interact_area_exited)

func get_log_seat_position() -> Vector2:
	var camp_log = get_node_or_null("../CampLog")
	if not camp_log:
		camp_log = get_node_or_null("../../Props/CampLog")
	if camp_log:
		return Vector2(camp_log.position.x - 65.0, camp_log.position.y)
	if player_ref:
		return player_ref.position + Vector2(-68.0, 0.0)
	return position

func sit_on_log_beside_player() -> void:
	target_pos = get_log_seat_position()
	position = target_pos
	velocity = Vector2.ZERO
	z_index = 1
	set_state(AIState.SITTING_BESIDE)
	if sprite:
		sprite.texture = tex_sit
		sprite.flip_h = true
		sprite.position.y = -66.0

func set_player_reference(p: Node2D) -> void:
	if player_ref and is_instance_valid(player_ref) and player_ref.has_signal("state_changed"):
		if player_ref.state_changed.is_connected(_on_player_state_changed):
			player_ref.state_changed.disconnect(_on_player_state_changed)
			
	player_ref = p
	if player_ref:
		if player_ref.has_signal("state_changed"):
			player_ref.state_changed.connect(_on_player_state_changed)
		var p_state = player_ref.get("current_state") if player_ref.has_method("get") else null
		if p_state == 0 or p_state == 1:
			sit_on_log_beside_player()
		else:
			target_pos = position

func _on_player_state_changed(new_state_name: String) -> void:
	if new_state_name == "sitting_log" or new_state_name == "sitting_ground":
		sit_on_log_beside_player()
	elif new_state_name == "idle" or new_state_name == "walking":
		if current_state == AIState.SITTING_BESIDE or current_state == AIState.PERCHED:
			stand_up()

func stand_up() -> void:
	if current_state == AIState.SITTING_BESIDE or current_state == AIState.PERCHED:
		z_index = 0
		if sprite:
			sprite.position.y = 0.0
			sprite.texture = tex_idle
		set_state(AIState.HOVER_IDLE)
		if player_ref:
			var camp_log = get_node_or_null("../CampLog")
			if not camp_log:
				camp_log = get_node_or_null("../../Props/CampLog")
			var stand_y = (camp_log.position.y + 24.0) if camp_log else (player_ref.position.y)
			position.y = stand_y
			target_pos = player_ref.position + Vector2(-48.0, 0.0)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	update_companion_movement(delta)

func update_companion_movement(delta: float) -> void:
	float_time += delta
	
	# Dynamic light pulse
	if light:
		light.energy = 1.1 + sin(float_time * 3.0) * 0.12
		
	if not player_ref:
		if Engine.is_editor_hint():
			position += velocity * delta
		else:
			move_and_slide()
		return
		
	var is_player_sitting = false
	if player_ref.has_method("get"):
		var p_state = player_ref.get("current_state")
		# 0: SITTING_LOG, 1: SITTING_GROUND
		is_player_sitting = (p_state == 0 or p_state == 1)
		
	if is_player_sitting:
		target_pos = get_log_seat_position()
		if current_state != AIState.SITTING_BESIDE:
			var dist_to_seat = position.distance_to(target_pos)
			if dist_to_seat > 3.0:
				var dir = (target_pos - position).normalized()
				velocity = velocity.move_toward(dir * (follow_speed * 0.95), 520.0 * delta)
				update_lumi_visuals(dir, true)
				if sprite and sprite.position.y != -66.0:
					sprite.position.y = move_toward(sprite.position.y, -66.0, 45.0 * delta)
			else:
				sit_on_log_beside_player()
		else:
			position = target_pos
			velocity = Vector2.ZERO
			z_index = 1
			if sprite:
				if not (current_state in [AIState.WAVING, AIState.CHEERING, AIState.SPARKLING, AIState.SURPRISED]):
					sprite.texture = tex_sit
					sprite.flip_h = true
				sprite.position.y = -66.0
		return
	else:
		# Player is standing / walking - Lumi synchronizes by standing and staying alongside player
		z_index = 0
		if current_state == AIState.SITTING_BESIDE or current_state == AIState.PERCHED:
			stand_up()
		elif sprite and sprite.position.y != 0.0:
			sprite.position.y = move_toward(sprite.position.y, 0.0, 60.0 * delta)
			
		var player_vel = player_ref.velocity
		var is_player_moving = (player_vel.length_squared() > 10.0)
		
		# Companion offset: beside and slightly behind/above player based on movement / facing direction
		var p_dir = Vector2.RIGHT
		if player_ref.has_method("get"):
			var get_p_dir = player_ref.get("facing_dir")
			if get_p_dir is Vector2 and get_p_dir.length_squared() > 0.01:
				p_dir = get_p_dir.normalized()
				
		var offset = Vector2(-48.0, -10.0)
		if absf(p_dir.x) >= absf(p_dir.y):
			# Moving horizontally: follow alongside on opposite side (behind) at ground level
			offset = Vector2(-48.0, -10.0) if p_dir.x > 0.0 else Vector2(48.0, -10.0)
		elif p_dir.y < 0.0:
			# Moving up (away): follow alongside to the side and slightly behind
			offset = Vector2(36.0, 32.0)
		else:
			# Moving down (towards camera): follow alongside to the side and slightly behind
			offset = Vector2(36.0, -32.0)
			
		target_pos = player_ref.position + offset
		
		# Meadow boundary clamping for Lumi so Lumi never walks into sky
		if target_pos.x > 260.0 and target_pos.y < 372.0:
			target_pos.y = 372.0
		elif target_pos.y < 275.0:
			target_pos.y = 275.0
		
		# Campfire avoidance: campfire is at (512, 400). If target or path cuts through campfire, steer around
		var campfire_pos = Vector2(512.0, 400.0)
		var to_fire = position - campfire_pos
		var dist_to_fire = to_fire.length()
		if dist_to_fire < 65.0:
			var avoid_dir = to_fire.normalized() if dist_to_fire > 0.5 else Vector2(0.0, 1.0)
			target_pos += avoid_dir * (65.0 - dist_to_fire)
		
		# Prevent overlapping player (maintain natural distance of 46-52px)
		var to_player = position - player_ref.position
		var current_dist = to_player.length()
		if current_dist < 46.0:
			var push_dir = to_player.normalized() if current_dist > 0.5 else Vector2(-1.0, 0.0)
			target_pos = player_ref.position + push_dir * 48.0
			
		var dist_to_target = position.distance_to(target_pos)
		
		if is_player_moving or dist_to_target > 18.0:
			var to_target = target_pos - position
			var dir = to_target.normalized()
			
			# Dynamic speed matching: seamlessly match player velocity and smooth catch-up
			var desired_vel: Vector2
			if is_player_moving:
				var catchup = to_target * 5.0
				desired_vel = player_vel + catchup
				var max_spd = maxf(player_vel.length() * 1.35, follow_speed * 1.15)
				if desired_vel.length() > max_spd:
					desired_vel = desired_vel.normalized() * max_spd
			else:
				var spd = follow_speed
				if dist_to_target > 45.0:
					spd *= clampf(dist_to_target / 40.0, 1.0, 1.5)
				desired_vel = dir * spd
				
			velocity = velocity.move_toward(desired_vel, 720.0 * delta)
			set_state(AIState.FOLLOWING)
			
			var move_dir = player_vel.normalized() if (is_player_moving and player_vel.length_squared() > 10.0) else dir
			update_lumi_visuals(move_dir, true)
		else:
			# Player stopped and Lumi reached target: decelerate to zero alongside player
			velocity = velocity.move_toward(Vector2.ZERO, 500.0 * delta)
			if velocity.length_squared() < 16.0:
				velocity = Vector2.ZERO
				set_state(AIState.HOVER_IDLE)
				update_lumi_visuals(Vector2.ZERO, false)
					
	if Engine.is_editor_hint():
		position += velocity * delta
	else:
		move_and_slide()

func update_lumi_visuals(move_dir: Vector2, is_moving: bool) -> void:
	if not sprite:
		return
	if is_moving:
		if absf(move_dir.x) >= absf(move_dir.y) * 0.65:
			# Side walking: tex_float_side naturally faces left
			sprite.texture = tex_float_side
			sprite.flip_h = (move_dir.x > 0.0)
		elif move_dir.y < -0.2:
			# Walking up (away from camera): use back view
			sprite.texture = tex_back
			sprite.flip_h = false
		else:
			# Walking down (towards camera): use front view
			sprite.texture = tex_idle
			sprite.flip_h = (move_dir.x > 0.0)
	else:
		if current_state == AIState.SITTING_BESIDE or current_state == AIState.PERCHED:
			sprite.texture = tex_sit
			sprite.flip_h = true
		else:
			# Idle: look towards player
			if player_ref:
				var to_p = player_ref.position - position
				if to_p.y < -30.0 and absf(to_p.x) < 20.0:
					sprite.texture = tex_back
					sprite.flip_h = false
				else:
					sprite.texture = tex_idle
					sprite.flip_h = (to_p.x > 0.0)

func set_state(new_state: AIState) -> void:
	current_state = new_state
	if not sprite:
		return
	match current_state:
		AIState.PERCHED, AIState.SITTING_BESIDE:
			sprite.texture = tex_sit
		AIState.WAVING:
			sprite.texture = tex_wave
		AIState.CHEERING:
			sprite.texture = tex_cheer
		AIState.SPARKLING:
			sprite.texture = tex_sparkle
		AIState.SURPRISED:
			sprite.texture = tex_surprise
		AIState.SPARKLING:
			sprite.texture = tex_sparkle
		AIState.SURPRISED:
			sprite.texture = tex_surprise

func play_reaction(reaction_name: String, duration: float = 2.5) -> void:
	match reaction_name:
		"wave":
			set_state(AIState.WAVING)
		"cheer":
			set_state(AIState.CHEERING)
		"sparkle":
			set_state(AIState.SPARKLING)
		"surprise":
			set_state(AIState.SURPRISED)
	var is_sitting = false
	if player_ref and is_instance_valid(player_ref) and player_ref.has_method("get"):
		var p_st = player_ref.get("current_state")
		is_sitting = (p_st == 0 or p_st == 1)
	if is_sitting and sprite:
		z_index = 1
		sprite.position.y = -66.0
		sprite.flip_h = true
		
	get_tree().create_timer(duration).timeout.connect(func():
		if current_state in [AIState.WAVING, AIState.CHEERING, AIState.SPARKLING, AIState.SURPRISED]:
			var still_sitting = false
			if player_ref and is_instance_valid(player_ref) and player_ref.has_method("get"):
				var p_st = player_ref.get("current_state")
				still_sitting = (p_st == 0 or p_st == 1)
			if still_sitting:
				sit_on_log_beside_player()
			else:
				set_state(AIState.HOVER_IDLE)
	)

func _on_interact_area_entered(body: Node2D) -> void:
	var ui_node = get_node_or_null("../UI")
	if not ui_node:
		ui_node = get_node_or_null("../../UI")
	if ui_node and ui_node.get("is_dialogue_open"):
		return
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable("lumi", "[E] Talk with Lumi")

func _on_interact_area_exited(body: Node2D) -> void:
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable("", "")

func trigger_interaction() -> void:
	var ui_node = get_node_or_null("../UI")
	if not ui_node:
		ui_node = get_node_or_null("../../UI")
	if ui_node and ui_node.get("is_dialogue_open"):
		return
	play_reaction("wave", 1.8)
	talk_requested.emit()
