extends Node2D

var level: int = 1
var current_level_root: Node = null

@onready var level_root: Node2D = $LevelRoot


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	var exit = current_level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	print(body.name)
