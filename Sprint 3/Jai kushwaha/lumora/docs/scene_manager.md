# SceneManager Documentation

`SceneManager` is a global Autoload (`res://managers/scene_manager.gd`) registered in `project.godot`. It manages scene transitions, fade overlays, spawn-point positioning, and navigation history.

It runs with `PROCESS_MODE_ALWAYS`, so transitions and fade tweens continue to work even when `get_tree().paused` is `true`.

---

## Constants

| Constant | Type | Value | Description |
| :--- | :--- | :--- | :--- |
| `HUB_SCENE_ID` | `StringName` | `&"overworld"` | Default hub scene ID used by `return_to_hub()`. |
| `DEFAULT_FADE_DURATION` | `float` | `0.35` | Default fade-out / fade-in duration in seconds. |
| `MAX_HISTORY_SIZE` | `int` | `20` | Maximum number of previous scene paths stored in history. |

---

## Signals

| Signal | Parameters | When It Emits |
| :--- | :--- | :--- |
| `scene_changing` | `target_path: String` | Immediately when a transition begins (before fade-out). |
| `scene_changed` | `scene_path: String` | After the new scene is active, spawn positioning runs, and fade-in completes. |
| `scene_change_failed` | `target_path: String, reason: String` | When a scene path is invalid/missing or `change_scene_to_packed` fails. |

---

## Functions

### `register_scene(scene_id: StringName, scene_path: String) -> void`
Registers or updates a scene ID mapping at runtime.
- **Parameters:**
  - `scene_id: StringName` — Short identifier (e.g., `&"puzzle_1"`). Ignored if empty.
  - `scene_path: String` — Resource path (e.g., `"res://scenes/puzzle_1.tscn"`). Ignored if empty.
- **Output:** `void`
- **Usage:**
```gdscript
SceneManager.register_scene(&"puzzle_1", "res://scenes/puzzle_1.tscn")
```

### `resolve_scene_path(scene_id_or_path: String) -> String`
Resolves a registered scene ID to its `res://` path, or returns the input unchanged if it is already a path.
- **Parameters:**
  - `scene_id_or_path: String` — Registered scene ID or `res://` path.
- **Output:** `String` — Resolved path, or `""` if input is empty.
- **Usage:**
```gdscript
var path: String = SceneManager.resolve_scene_path("overworld")
```

### `get_current_scene_path() -> String`
Returns the `res://` file path of the currently active scene.
- **Parameters:** None
- **Output:** `String`
- **Usage:**
```gdscript
var current: String = SceneManager.get_current_scene_path()
```

### `is_transitioning() -> bool`
Returns `true` while a scene transition is in progress.
- **Parameters:** None
- **Output:** `bool`
- **Usage:**
```gdscript
if SceneManager.is_transitioning():
	return
```

### `change_scene(scene_id_or_path: String, spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION, record_history: bool = true) -> bool`
Fades out, loads and switches to the target scene, positions the player at `spawn_tag` (if provided), and fades back in. Can be called directly or with `await`.
- **Parameters:**
  - `scene_id_or_path: String` — Registered scene ID or `res://` path.
  - `spawn_tag: StringName` *(default `&""`)* — Optional spawn point name or `spawn_tag` metadata in the target scene.
  - `transition_duration: float` *(default `0.35`)* — Fade-out and fade-in duration in seconds (`<= 0.0` for instant cut).
  - `record_history: bool` *(default `true`)* — Whether to push the previous scene onto `_scene_history` for `go_back()`.
- **Output:** `bool` — `true` on success, `false` if already transitioning or failed.
- **Usage:**
```gdscript
SceneManager.change_scene("overworld")
var ok: bool = await SceneManager.change_scene("res://scenes/puzzle_1.tscn", &"entrance")
```

### `reload_current_scene(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool`
Reloads the currently active scene without adding a duplicate entry to history.
- **Parameters:**
  - `spawn_tag: StringName` *(default `&""`)* — Optional spawn point after reload.
  - `transition_duration: float` *(default `0.35`)* — Fade duration in seconds.
- **Output:** `bool`
- **Usage:**
```gdscript
SceneManager.reload_current_scene(&"checkpoint_1")
```

### `return_to_hub(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool`
Transitions back to `HUB_SCENE_ID` (`&"overworld"`).
- **Parameters:**
  - `spawn_tag: StringName` *(default `&""`)* — Optional spawn point in the hub.
  - `transition_duration: float` *(default `0.35`)* — Fade duration in seconds.
- **Output:** `bool`
- **Usage:**
```gdscript
SceneManager.return_to_hub(&"campfire_spawn")
```

### `go_back(spawn_tag: StringName = &"", transition_duration: float = DEFAULT_FADE_DURATION) -> bool`
Pops the previous scene from `_scene_history` and transitions back to it without re-recording history.
- **Parameters:**
  - `spawn_tag: StringName` *(default `&""`)* — Optional spawn point in the previous scene.
  - `transition_duration: float` *(default `0.35`)* — Fade duration in seconds.
- **Output:** `bool` — `false` if history is empty.
- **Usage:**
```gdscript
SceneManager.go_back(&"portal_return")
```

### `fade_out(duration: float = DEFAULT_FADE_DURATION) -> void`
Fades the transition overlay (`FadeRect` on `CanvasLayer` `100`) to opaque black and blocks mouse input.
- **Parameters:**
  - `duration: float` *(default `0.35`)* — Fade duration in seconds.
- **Output:** `void`
- **Usage:**
```gdscript
await SceneManager.fade_out(0.5)
```

### `fade_in(duration: float = DEFAULT_FADE_DURATION) -> void`
Fades the transition overlay back to transparent, hides it, and restores mouse input.
- **Parameters:**
  - `duration: float` *(default `0.35`)* — Fade duration in seconds.
- **Output:** `void`
- **Usage:**
```gdscript
await SceneManager.fade_in(0.5)
```

---

## Spawn Point Convention

When a non-empty `spawn_tag` is passed to any transition function:
1. Looks for a `Node2D` in group `"player"`, or a child named `"player"` in the new scene.
2. Looks for a `Node2D` in group `"spawn_points"` matching `node.name == String(spawn_tag)` or `node.get_meta(&"spawn_tag") == spawn_tag`, falling back to `find_child(String(spawn_tag))`.
3. Sets `player.global_position = spawn.global_position`.
