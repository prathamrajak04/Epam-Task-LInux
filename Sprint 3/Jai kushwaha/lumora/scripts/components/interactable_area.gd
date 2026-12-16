class_name InteractableArea
extends Area2D
## Reusable interaction zone for campfires, teleporters, and universe portals.

signal interacted(actor: Node2D)

@export var interaction_type: StringName = &""
@export var prompt_text: String = "Interact"
@export var target_scene: String = ""
@export var spawn_tag: StringName = &""


func interact(actor: Node2D) -> void:
	interacted.emit(actor)
	if target_scene.is_empty():
		return
	var scene_mgr: Node = get_node_or_null("/root/SceneManager")
	if scene_mgr != null:
		scene_mgr.call(&"change_scene", target_scene, spawn_tag)
