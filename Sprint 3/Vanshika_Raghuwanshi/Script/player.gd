extends CharacterBody2D

@export var speed: float = 180.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var lumi_sprite = $Lumi/AnimatedSprite2D

var current_animation = ""


func _physics_process(_delta):

	var direction = Vector2.ZERO

	if Input.is_action_pressed("ui_right"):
		direction.x += 1

	if Input.is_action_pressed("ui_left"):
		direction.x -= 1

	if Input.is_action_pressed("ui_down"):
		direction.y += 1

	if Input.is_action_pressed("ui_up"):
		direction.y -= 1

	direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()

	# Stop both animations when player is standing
	if direction == Vector2.ZERO:
		animated_sprite.stop()
		lumi_sprite.stop()

		animated_sprite.frame = 0
		lumi_sprite.frame = 0
		return

	var new_animation = ""

	if abs(direction.x) > abs(direction.y):

		if direction.x > 0:
			new_animation = "walk_right"
		else:
			new_animation = "walk_left"

	else:

		if direction.y > 0:
			new_animation = "walk_down"
		else:
			new_animation = "walk_up"

	# Play animation for both Player and Lumi
	if current_animation != new_animation:
		current_animation = new_animation

		animated_sprite.play(current_animation)
		lumi_sprite.play(current_animation)

	elif not animated_sprite.is_playing():
		animated_sprite.play(current_animation)
		lumi_sprite.play(current_animation)
