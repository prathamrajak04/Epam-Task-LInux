# AudioManager Documentation

`AudioManager` is a global Autoload (`res://managers/audio_manager.gd`) registered in `project.godot`. It centralizes BGM playback with crossfading, pooled one-shot SFX playback, voice playback with automatic BGM ducking, audio bus volume/mute controls, and per-scene BGM mapping.

It runs with `PROCESS_MODE_ALWAYS`, so UI sounds and music continue to play while paused. If `BGM`, `SFX`, or `Voice` buses are not configured in `AudioServer`, it falls back safely to `&"Master"`.

---

## Constants

| Constant | Type | Value | Description |
| :--- | :--- | :--- | :--- |
| `SFX_POOL_SIZE` | `int` | `8` | Number of pooled `AudioStreamPlayer` nodes for overlapping SFX. |
| `DEFAULT_DUCK_DB` | `float` | `-8.0` | Volume reduction (in dB) applied to BGM while voice plays. |

---

## Signals

| Signal | Parameters | When It Emits |
| :--- | :--- | :--- |
| `bgm_changed` | `stream: AudioStream` | When BGM starts/crossfades to a new stream, or stops (`null`). |
| `voice_finished` | *(none)* | When the voice stream finishes playing or `stop_voice()` is called. |

---

## Functions

### `register_scene_bgm(scene_id_or_path: String, stream: AudioStream) -> void`
Maps a scene ID or `res://` path to a BGM `AudioStream`. When `SceneManager.scene_changed` emits for that path, `AudioManager` automatically plays the registered BGM.
- **Parameters:**
  - `scene_id_or_path: String` — Scene ID (resolved via `SceneManager.resolve_scene_path()`) or `res://` path.
  - `stream: AudioStream` — Music stream to play for that scene.
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.register_scene_bgm("overworld", preload("res://assets/audio/overworld_theme.ogg"))
```

### `play_bgm(stream: AudioStream, fade_sec: float = 0.5, target_db: float = 0.0) -> void`
Plays a BGM stream, crossfading if another track is already playing. Does nothing if `stream` is `null` or already playing.
- **Parameters:**
  - `stream: AudioStream` — Music stream to play.
  - `fade_sec: float` *(default `0.5`)* — Fade/crossfade duration in seconds (`<= 0.0` switches immediately).
  - `target_db: float` *(default `0.0`)* — Target volume in decibels.
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.play_bgm(bgm_stream, 0.8)
```

### `stop_bgm(fade_sec: float = 0.5) -> void`
Fades out and stops the active BGM stream.
- **Parameters:**
  - `fade_sec: float` *(default `0.5`)* — Fade-out duration in seconds (`<= 0.0` stops immediately).
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.stop_bgm(0.4)
```

### `play_sfx(stream: AudioStream, pitch_jitter: float = 0.0, volume_db: float = 0.0) -> void`
Plays a one-shot sound effect using a round-robin pool of 8 `AudioStreamPlayer`s.
- **Parameters:**
  - `stream: AudioStream` — Sound effect stream.
  - `pitch_jitter: float` *(default `0.0`)* — Random pitch variation (`1.0 ± pitch_jitter`) to avoid repetitive SFX.
  - `volume_db: float` *(default `0.0`)* — Playback volume in decibels.
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.play_sfx(click_sfx, 0.05, -2.0)
```

### `play_voice(stream: AudioStream) -> void`
Plays a voice/TTS stream on the `Voice` bus and smoothly ducks BGM by `DEFAULT_DUCK_DB` (`-8.0` dB) until the voice finishes.
- **Parameters:**
  - `stream: AudioStream` — Voice audio stream.
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.play_voice(lumi_line)
```

### `stop_voice() -> void`
Immediately stops active voice playback (for barge-in/interruption) and restores BGM volume.
- **Parameters:** None
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.stop_voice()
```

### `set_bus_volume(bus_name: StringName, linear: float) -> void`
Sets an audio bus volume using a normalized linear slider value (`0.0` to `1.0`).
- **Parameters:**
  - `bus_name: StringName` — Bus name (`&"Master"`, `&"BGM"`, `&"SFX"`, `&"Voice"`).
  - `linear: float` — Linear volume clamped to `0.0..1.0` (`<= 0.0001` sets `-80.0` dB).
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.set_bus_volume(&"BGM", 0.75)
```

### `get_bus_volume(bus_name: StringName) -> float`
Returns the current linear volume (`0.0..1.0`) of an audio bus, or `1.0` if the bus does not exist.
- **Parameters:**
  - `bus_name: StringName` — Bus name.
- **Output:** `float`
- **Usage:**
```gdscript
var bgm_vol: float = AudioManager.get_bus_volume(&"BGM")
```

### `set_bus_muted(bus_name: StringName, muted: bool) -> void`
Mutes or unmutes an audio bus.
- **Parameters:**
  - `bus_name: StringName` — Bus name.
  - `muted: bool` — `true` to mute, `false` to unmute.
- **Output:** `void`
- **Usage:**
```gdscript
AudioManager.set_bus_muted(&"SFX", true)
```
