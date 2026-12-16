# HudManager Documentation

`HudManager` is a global Autoload (`res://managers/hud_manager.gd`) registered in `project.godot`. It manages HUD button events, overlay screen stacks, interaction prompts, subtitles, toast notifications, and UI pause state.

It runs with `PROCESS_MODE_ALWAYS` and automatically hides prompts, clears subtitles, and closes open screens when `SceneManager.scene_changing` emits.

---

## Signals

| Signal | Parameters | When It Emits |
| :--- | :--- | :--- |
| `screen_opened` | `screen_id: StringName, instance: Control` | When an overlay screen is opened or brought to front. |
| `screen_closed` | `screen_id: StringName` | When an overlay screen is closed or hidden. |
| `prompt_shown` | `text: String, action_hint: String` | When an interaction prompt is displayed. |
| `prompt_hidden` | *(none)* | When an active interaction prompt is hidden. |
| `subtitle_shown` | `speaker: String, text: String` | When a subtitle is displayed. |
| `subtitle_cleared` | *(none)* | When an active subtitle is cleared or expires. |
| `button_pressed` | `button_id: StringName` | When `notify_button_pressed()` is called (e.g., from `hud.gd`). |
| `ui_pause_toggled` | `is_paused: bool` | When `set_ui_paused()` changes `get_tree().paused`. |

---

## HUD Events

### `notify_button_pressed(button_id: StringName) -> void`
Emits `button_pressed(button_id)` so gameplay nodes (such as `Player`) can react to HUD buttons without direct UI node references.
- **Parameters:**
  - `button_id: StringName` — Identifier such as `&"interact"`, `&"pause"`, or `&"lumi_chat"`.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.notify_button_pressed(&"interact")
```

---

## Overlay Screens

### `register_screen(screen_id: StringName, scene_path: String) -> void`
Registers or updates a screen ID to `PackedScene` path mapping.
- **Parameters:**
  - `screen_id: StringName` — Identifier (e.g., `&"pause_menu"`). Ignored if empty.
  - `scene_path: String` — Scene path (e.g., `"res://scenes/ui/pause_menu.tscn"`). Ignored if empty.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.register_screen(&"pause_menu", "res://scenes/ui/pause_menu.tscn")
```

### `open_screen(screen_id: StringName, data: Dictionary = {}, push_to_stack: bool = true) -> Control`
Instantiates (or re-activates if already cached) a registered screen on `HudScreenLayer` (`layer = 20`). If `data` is non-empty, calls `set_screen_data(data)` or `setup(data)` on the screen root if present.
- **Parameters:**
  - `screen_id: StringName` — Registered screen ID.
  - `data: Dictionary` *(default `{}`)* — Optional payload passed to the screen.
  - `push_to_stack: bool` *(default `true`)* — Whether to push `screen_id` onto `_screen_stack`.
- **Output:** `Control` — Opened `Control` instance, or `null` on failure.
- **Usage:**
```gdscript
var menu: Control = HudManager.open_screen(&"pause_menu")
```

### `close_screen(screen_id: StringName, free_instance: bool = true) -> void`
Closes an active screen, removes it from `_screen_stack`, and either frees it (`queue_free()`) or hides it for reuse.
- **Parameters:**
  - `screen_id: StringName` — Screen ID to close.
  - `free_instance: bool` *(default `true`)* — `true` to free, `false` to hide and keep cached.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.close_screen(&"pause_menu")
```

### `close_top_screen(free_instance: bool = true) -> bool`
Closes the screen at the top of `_screen_stack`.
- **Parameters:**
  - `free_instance: bool` *(default `true`)* — Whether to free or hide the screen.
- **Output:** `bool` — `true` if a screen was closed, `false` if stack was empty.
- **Usage:**
```gdscript
HudManager.close_top_screen()
```

### `close_all_screens(free_instance: bool = true) -> void`
Closes all currently active screens.
- **Parameters:**
  - `free_instance: bool` *(default `true`)* — Whether to free or hide screens.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.close_all_screens()
```

### `toggle_screen(screen_id: StringName, data: Dictionary = {}, free_on_close: bool = true) -> Control`
Opens `screen_id` if closed, or closes it if already open.
- **Parameters:**
  - `screen_id: StringName` — Screen ID to toggle.
  - `data: Dictionary` *(default `{}`)* — Optional payload if opening.
  - `free_on_close: bool` *(default `true`)* — Passed to `close_screen()` if closing.
- **Output:** `Control` — Opened instance if opened, or `null` if closed.
- **Usage:**
```gdscript
HudManager.toggle_screen(&"pause_menu")
```

### `is_screen_open(screen_id: StringName) -> bool`
Returns `true` if `screen_id` is currently active and visible.
- **Parameters:**
  - `screen_id: StringName` — Screen ID to check.
- **Output:** `bool`
- **Usage:**
```gdscript
if HudManager.is_screen_open(&"pause_menu"):
	return
```

### `has_open_screens() -> bool`
Returns `true` if at least one screen is on `_screen_stack`.
- **Parameters:** None
- **Output:** `bool`
- **Usage:**
```gdscript
if HudManager.has_open_screens():
	return
```

---

## Prompts, Subtitles & Toasts

### `show_prompt(text: String, action_hint: String = "") -> void`
Displays a bottom-center interaction prompt on `HudLayer` (`layer = 10`).
- **Parameters:**
  - `text: String` — Prompt text (e.g., `"Rest at Campfire"`).
  - `action_hint: String` *(default `""`)* — Optional key hint formatted as `"[E] Rest at Campfire"`.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.show_prompt("Enter Puzzle", "E")
```

### `hide_prompt() -> void`
Hides the active interaction prompt and emits `prompt_hidden`.
- **Parameters:** None
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.hide_prompt()
```

### `show_subtitle(speaker: String, text: String, duration: float = 0.0) -> void`
Displays a subtitle banner, optionally auto-clearing after `duration` seconds.
- **Parameters:**
  - `speaker: String` — Speaker name (omits prefix if empty).
  - `text: String` — Subtitle text.
  - `duration: float` *(default `0.0`)* — Auto-clear delay in seconds (`<= 0.0` stays visible until `clear_subtitle()`).
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.show_subtitle("Lumi", "The portal is ahead!", 3.5)
```

### `clear_subtitle() -> void`
Hides and clears the active subtitle and emits `subtitle_cleared`.
- **Parameters:** None
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.clear_subtitle()
```

### `show_toast(message: String, duration: float = 2.5) -> void`
Displays a temporary top-center notification banner.
- **Parameters:**
  - `message: String` — Notification text. Ignored if empty.
  - `duration: float` *(default `2.5`)* — Auto-hide delay in seconds.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.show_toast("Progress saved!")
```

### `clear_toast() -> void`
Immediately hides and clears the toast banner.
- **Parameters:** None
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.clear_toast()
```

---

## HUD Visibility & Pause

### `set_hud_visible(visible: bool) -> void`
Shows or hides `HudLayer` (prompts, subtitles, and toasts).
- **Parameters:**
  - `visible: bool` — Target visibility.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.set_hud_visible(false)
```

### `set_ui_paused(paused: bool) -> void`
Sets `get_tree().paused` and emits `ui_pause_toggled(paused)` when changed.
- **Parameters:**
  - `paused: bool` — `true` to pause gameplay, `false` to resume.
- **Output:** `void`
- **Usage:**
```gdscript
HudManager.set_ui_paused(true)
```
