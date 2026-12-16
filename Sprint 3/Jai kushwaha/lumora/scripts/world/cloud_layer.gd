extends Node2D
## Drifts grouped cloud nodes from left to right behind the overworld map and wraps them seamlessly.

@export var wind_speed: float = 18.0
@export var wrap_left_x: float = -750.0
@export var wrap_right_x: float = 2700.0


func _process(delta: float) -> void:
	for child: Node in get_children():
		if not (child is Node2D):
			continue
		var cloud_group: Node2D = child as Node2D
		var speed_scale: float = float(cloud_group.get_meta(&"speed_scale", 1.0))
		cloud_group.position.x += wind_speed * speed_scale * delta
		if cloud_group.position.x > wrap_right_x:
			cloud_group.position.x = wrap_left_x
