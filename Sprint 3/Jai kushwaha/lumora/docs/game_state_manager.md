# GameStateManager Documentation

`GameStateManager` is a global Autoload (`res://managers/game_state_manager.gd`) registered in `project.godot`. It holds runtime session state, player preferences, completed activities, and handles local JSON save/load at `user://save_data.json`.

---

## Constants

| Constant | Type | Value | Description |
| :--- | :--- | :--- | :--- |
| `LOCAL_SAVE_PATH` | `String` | `"user://save_data.json"` | File path used for local JSON persistence. |

---

## Signals

| Signal | Parameters | When It Emits |
| :--- | :--- | :--- |
| `state_updated` | `key: StringName, value: Variant` | When a session flag, preference, or completed activity is updated. |
| `activity_completed` | `activity_id: StringName` | When a new activity ID is marked complete for the first time. |

---

## Properties

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `current_world` | `StringName` | `&"overworld"` | Active world/hub identifier. |
| `completed_activities` | `Array[StringName]` | `[]` | List of completed puzzle/mini-game/story IDs. |
| `player_preferences` | `Dictionary` | `{}` | Player settings (audio, subtitles, etc.). |
| `session_flags` | `Dictionary` | `{}` | Runtime progression/story flags. |

---

## Functions

### `set_flag(key: StringName, value: Variant) -> void`
Sets a session flag and emits `state_updated(key, value)`.
- **Parameters:**
  - `key: StringName` — Flag name.
  - `value: Variant` — Flag value.
- **Output:** `void`
- **Usage:**
```gdscript
GameStateManager.set_flag(&"met_lumi", true)
```

### `get_flag(key: StringName, default_value: Variant = null) -> Variant`
Reads a session flag, returning `default_value` if not set.
- **Parameters:**
  - `key: StringName` — Flag name.
  - `default_value: Variant` *(default `null`)* — Fallback value if missing.
- **Output:** `Variant`
- **Usage:**
```gdscript
var met: bool = bool(GameStateManager.get_flag(&"met_lumi", false))
```

### `mark_activity_completed(activity_id: StringName) -> void`
Marks an activity as completed (idempotent; ignores empty IDs or duplicates) and emits `activity_completed` and `state_updated`.
- **Parameters:**
  - `activity_id: StringName` — Unique activity identifier.
- **Output:** `void`
- **Usage:**
```gdscript
GameStateManager.mark_activity_completed(&"puzzle_01")
```

### `is_activity_completed(activity_id: StringName) -> bool`
Returns `true` if `activity_id` is in `completed_activities`.
- **Parameters:**
  - `activity_id: StringName` — Activity identifier.
- **Output:** `bool`
- **Usage:**
```gdscript
if GameStateManager.is_activity_completed(&"puzzle_01"):
	print("Already cleared!")
```

### `set_preference(key: StringName, value: Variant) -> void`
Stores a player preference and emits `state_updated(key, value)`.
- **Parameters:**
  - `key: StringName` — Preference key.
  - `value: Variant` — Preference value.
- **Output:** `void`
- **Usage:**
```gdscript
GameStateManager.set_preference(&"subtitles_enabled", true)
```

### `get_preference(key: StringName, default_value: Variant = null) -> Variant`
Reads a player preference, returning `default_value` if not set.
- **Parameters:**
  - `key: StringName` — Preference key.
  - `default_value: Variant` *(default `null`)* — Fallback value.
- **Output:** `Variant`
- **Usage:**
```gdscript
var subs: bool = bool(GameStateManager.get_preference(&"subtitles_enabled", true))
```

### `export_state() -> Dictionary`
Serializes current state (`current_world`, `completed_activities`, `player_preferences`, `session_flags`, and `updated_at` Unix timestamp) into a JSON-ready `Dictionary`.
- **Parameters:** None
- **Output:** `Dictionary`
- **Usage:**
```gdscript
var payload: Dictionary = GameStateManager.export_state()
```

### `apply_state(data: Dictionary) -> void`
Hydrates runtime state from a parsed save `Dictionary`.
- **Parameters:**
  - `data: Dictionary` — Deserialized save payload.
- **Output:** `void`
- **Usage:**
```gdscript
GameStateManager.apply_state(saved_dict)
```

### `save_local() -> bool`
Writes `export_state()` as formatted JSON to `user://save_data.json`.
- **Parameters:** None
- **Output:** `bool` — `true` if written successfully, `false` on file open failure.
- **Usage:**
```gdscript
if GameStateManager.save_local():
	print("Saved!")
```

### `load_local() -> bool`
Reads and parses `user://save_data.json` and applies it via `apply_state()`.
- **Parameters:** None
- **Output:** `bool` — `true` if loaded and valid, `false` if missing or invalid JSON.
- **Usage:**
```gdscript
GameStateManager.load_local()
```

### `has_local_save() -> bool`
Checks whether `user://save_data.json` exists.
- **Parameters:** None
- **Output:** `bool`
- **Usage:**
```gdscript
if GameStateManager.has_local_save():
	GameStateManager.load_local()
```

### `reset_state() -> void`
Resets `current_world` to `&"overworld"` and clears `completed_activities`, `player_preferences`, and `session_flags`.
- **Parameters:** None
- **Output:** `void`
- **Usage:**
```gdscript
GameStateManager.reset_state()
```
