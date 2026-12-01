@tool
extends Area2D

signal prop_interacted(prop_id: String)

@export var prop_id: String = "log"
@export var prompt_message: String = "[E] Interact"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable(prop_id, prompt_message)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("set_nearby_interactable"):
		body.set_nearby_interactable("", "")

func trigger_interaction() -> void:
	prop_interacted.emit(prop_id)
