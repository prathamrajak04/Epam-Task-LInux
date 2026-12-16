extends Node
## Holds runtime session state, preferences, progress flags, and local JSON save/load.

const LOCAL_SAVE_PATH: String = "user://save_data.json"

signal state_updated(key: StringName, value: Variant)
signal activity_completed(activity_id: StringName)

var current_world: StringName = &"overworld"
var completed_activities: Array[StringName] = []
var player_preferences: Dictionary = {}
var session_flags: Dictionary = {}


func set_flag(key: StringName, value: Variant) -> void:
	session_flags[key] = value
	state_updated.emit(key, value)


func get_flag(key: StringName, default_value: Variant = null) -> Variant:
	return session_flags.get(key, default_value)


func mark_activity_completed(activity_id: StringName) -> void:
	if activity_id.is_empty() or activity_id in completed_activities:
		return
	completed_activities.append(activity_id)
	activity_completed.emit(activity_id)
	state_updated.emit(&"completed_activities", completed_activities)


func is_activity_completed(activity_id: StringName) -> bool:
	return activity_id in completed_activities


func set_preference(key: StringName, value: Variant) -> void:
	player_preferences[key] = value
	state_updated.emit(key, value)


func get_preference(key: StringName, default_value: Variant = null) -> Variant:
	return player_preferences.get(key, default_value)


func export_state() -> Dictionary:
	return {
		"current_world": String(current_world),
		"completed_activities": completed_activities.map(func(id: StringName) -> String: return String(id)),
		"player_preferences": player_preferences.duplicate(true),
		"session_flags": session_flags.duplicate(true),
		"updated_at": Time.get_unix_time_from_system(),
	}


func apply_state(data: Dictionary) -> void:
	if data.has("current_world"):
		current_world = StringName(String(data["current_world"]))
	completed_activities.clear()
	if data.get("completed_activities") is Array:
		for item: Variant in data["completed_activities"]:
			completed_activities.append(StringName(String(item)))
	if data.get("player_preferences") is Dictionary:
		player_preferences = (data["player_preferences"] as Dictionary).duplicate(true)
	if data.get("session_flags") is Dictionary:
		session_flags = (data["session_flags"] as Dictionary).duplicate(true)


func save_local() -> bool:
	var file := FileAccess.open(LOCAL_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(export_state(), "\t"))
	return true


func load_local() -> bool:
	if not FileAccess.file_exists(LOCAL_SAVE_PATH):
		return false
	var file := FileAccess.open(LOCAL_SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return false
	apply_state(parsed as Dictionary)
	return true


func has_local_save() -> bool:
	return FileAccess.file_exists(LOCAL_SAVE_PATH)


func reset_state() -> void:
	current_world = &"overworld"
	completed_activities.clear()
	player_preferences.clear()
	session_flags.clear()
