extends Area2D
class_name Ladder

@export var climb_speed_override: float = 0.0

func _ready() -> void:
	add_to_group("ladders")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and body.has_method("set_on_ladder"):
		body.set_on_ladder(true, self)

func _on_body_exited(body: Node2D) -> void:
	if body is Player and body.has_method("set_on_ladder"):
		body.set_on_ladder(false, self)
