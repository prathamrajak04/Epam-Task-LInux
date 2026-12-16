extends Node
## Controls scene transitions, fade overlays, spawn positioning, and navigation history.

const HUB_SCENE_ID: StringName = &"overworld"
const DEFAULT_FADE_DURATION: float = 0.35
const MAX_HISTORY_SIZE: int = 20

signal scene_changing(target_path: String)
signal scene_changed(scene_path: String)
signal scene_change_failed(target_path: String, reason: String)

var _scenes: Dictionary = {
	&"overworld": "res://scenes/overworld.tscn",
}
var _is_transitioning: bool = false
var _current_scene_path: String = ""
var _scene_history: Array[String] = []

var _fade_rect: ColorRect
var _fade_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	var layer := CanvasLayer.new()
	layer.name = "SceneTransitionLayer"
	layer.layer = 100
	add_child(layer)

	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeRect"
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.visible = false
	layer.add_child(_fade_rect)

	var current: Node = get_tree().current_scene
	if current != null:
		_current_scene_path = current.scene_file_path


func register_scene(scene_id: StringName, scene_path: String) -> void:
	if not scene_id.is_empty() and not scene_path.is_empty():
		_scenes[scene_id] = scene_path


func resolve_scene_path(scene_id_or_path: String) -> String:
	if scene_id_or_path.is_empty():
		return ""
	return String(_scenes.get(StringName(scene_id_or_path), scene_id_or_path))


func get_current_scene_path() -> String:
	if _current_scene_path.is_empty() and get_tree().current_scene != null:
		_current_scene_path = get_tree().current_scene.scene_file_path
	return _current_scene_path


func is_transitioning() -> bool:
	return _is_transitioning


func change_scene(
	scene_id_or_path: String,
	spawn_tag: StringName = &"",
	transition_duration: float = DEFAULT_FADE_DURATION,
	record_history: bool = true
) -> bool:
	if _is_transitioning:
		return false

	var target_path: String = resolve_scene_path(scene_id_or_path)
	if target_path.is_empty() or not ResourceLoader.exists(target_path):
		scene_change_failed.emit(target_path, "Invalid or missing scene path.")
		return false

	_is_transitioning = true
	scene_changing.emit(target_path)
	await fade_out(transition_duration)

	var packed_scene: PackedScene = ResourceLoader.load(target_path, "PackedScene") as PackedScene
	var prev_path: String = get_current_scene_path()
	var err: Error = get_tree().change_scene_to_packed(packed_scene) if packed_scene != null else ERR_CANT_OPEN
	if err != OK:
		await fade_in(transition_duration)
		_is_transitioning = false
		scene_change_failed.emit(target_path, "Failed to change scene (error %d)." % err)
		return false

	await get_tree().process_frame

	if record_history and not prev_path.is_empty() and prev_path != target_path:
		_scene_history.append(prev_path)
		if _scene_history.size() > MAX_HISTORY_SIZE:
			_scene_history.pop_front()
	_current_scene_path = target_path

	if not spawn_tag.is_empty() and get_tree().current_scene != null:
		_place_player_at_spawn(get_tree().current_scene, spawn_tag)

	await fade_in(transition_duration)
	_is_transitioning = false
	scene_changed.emit(target_path)
	return true


func reload_current_scene(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool:
	var current_path: String = get_current_scene_path()
	if current_path.is_empty():
		return false
	return await change_scene(current_path, spawn_tag, transition_duration, false)


func return_to_hub(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool:
	return await change_scene(String(HUB_SCENE_ID), spawn_tag, transition_duration)


func go_back(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool:
	if _scene_history.is_empty():
		return false
	return await change_scene(_scene_history.pop_back(), spawn_tag, transition_duration, false)


func fade_out(duration: float = DEFAULT_FADE_DURATION) -> void:
	await _fade_to(1.0, duration)


func fade_in(duration: float = DEFAULT_FADE_DURATION) -> void:
	await _fade_to(0.0, duration)


func _fade_to(target_alpha: float, duration: float) -> void:
	if _fade_rect == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

	var fading_out: bool = target_alpha > 0.0
	_fade_rect.visible = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP if fading_out else Control.MOUSE_FILTER_IGNORE

	if duration <= 0.0:
		_fade_rect.color.a = target_alpha
	else:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_fade_rect, "color:a", target_alpha, duration)
		await _fade_tween.finished

	if not fading_out:
		_fade_rect.visible = false


func _place_player_at_spawn(scene_root: Node, spawn_tag: StringName) -> void:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		player = scene_root.find_child("player", true, false) as Node2D
	if player == null:
		return

	var spawn: Node2D = null
	for candidate: Node in get_tree().get_nodes_in_group(&"spawn_points"):
		if candidate is Node2D and (candidate.name == String(spawn_tag) or candidate.get_meta(&"spawn_tag", &"") == spawn_tag):
			spawn = candidate as Node2D
			break
	if spawn == null:
		spawn = scene_root.find_child(String(spawn_tag), true, false) as Node2D
	if spawn != null:
		player.global_position = spawn.global_position
