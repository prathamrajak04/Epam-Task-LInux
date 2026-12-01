@tool
extends Area2D

signal campfire_warmed

@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = $PointLight2D
@onready var particles: CPUParticles2D = $FireEmbers
@onready var audio_fire: AudioStreamPlayer2D = $AudioFire

var anim_timer: float = 0.0
var base_energy: float = 1.7

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if audio_fire and not audio_fire.playing:
		audio_fire.play()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	anim_timer += delta * 8.0
	if sprite:
		sprite.frame = int(anim_timer) % 4
		
	if light:
		var flicker = sin(anim_timer * 2.2) * 0.15 + (randf() - 0.5) * 0.12
		light.energy = base_energy + flicker

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable("campfire", "[E] Warm Hands by Campfire")

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable("", "")

func trigger_interaction() -> void:
	# Warm hands effect
	base_energy = 2.4
	if has_node("/root/ReflectionState"):
		get_node("/root/ReflectionState").complete_quest("warm_hands")
		get_node("/root/ReflectionState").add_harmony(10.0)
	campfire_warmed.emit()
	
	# Ease energy back to normal
	get_tree().create_timer(1.2).timeout.connect(func():
		base_energy = 1.7
	)
