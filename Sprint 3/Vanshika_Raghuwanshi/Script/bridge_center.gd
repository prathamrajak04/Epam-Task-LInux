extends Node2D

@export_enum("Left", "Center", "Right")
var bridge_name: String = "Left"

@onready var area = $Area2D

func _ready():
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player":
		print("Player entered ", bridge_name, " bridge!")
