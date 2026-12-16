extends Area2D

signal triggered(hindrance)

@export_multiline var question: String = "This boulder feels heavier the longer I stare at it."
@export var choice_1: String = "Break it down into one small, manageable step."
@export var choice_2: String = "It's hopeless; I'm stuck here forever."
@export_range(1, 2) var correct_choice: int = 1

var is_cleared: bool = false
var _on_cooldown: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if is_cleared or _on_cooldown:
		return
	if body.is_in_group("player"):
		triggered.emit(self)

func start_cooldown() -> void:
	_on_cooldown = true
	set_deferred("monitoring", false)
	await get_tree().create_timer(0.55).timeout
	_on_cooldown = false
	if not is_cleared:
		set_deferred("monitoring", true)

func clear_hindrance() -> void:
	is_cleared = true
	set_deferred("monitoring", false)
	if has_node("Blocker/CollisionShape2D"):
		$Blocker/CollisionShape2D.set_deferred("disabled", true)
	# Fade and shrink away smoothly when cleared.
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_property(self, "scale", Vector2(0.7, 0.7), 0.35)
	tween.chain().tween_callback(hide)
