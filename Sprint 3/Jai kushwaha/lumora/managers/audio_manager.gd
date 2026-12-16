extends Node
## Centralizes BGM, SFX pool, and voice playback with fade/ducking.

const SFX_POOL_SIZE: int = 8
const DEFAULT_DUCK_DB: float = -8.0

signal bgm_changed(stream: AudioStream)
signal voice_finished()

var _bgm_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _bgm_tween: Tween
var _bgm_target_db: float = 0.0
var _scene_bgm_map: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = &"BGM" if AudioServer.get_bus_index(&"BGM") != -1 else &"Master"
	add_child(_bgm_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.bus = &"Voice" if AudioServer.get_bus_index(&"Voice") != -1 else &"Master"
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)

	var sfx_bus: StringName = &"SFX" if AudioServer.get_bus_index(&"SFX") != -1 else &"Master"
	for i: int in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		player.bus = sfx_bus
		add_child(player)
		_sfx_pool.append(player)

	var scene_mgr: Node = get_node_or_null("/root/SceneManager")
	if scene_mgr != null and scene_mgr.has_signal(&"scene_changed"):
		scene_mgr.scene_changed.connect(_on_scene_changed)


func register_scene_bgm(scene_id_or_path: String, stream: AudioStream) -> void:
	if scene_id_or_path.is_empty() or stream == null:
		return
	var scene_mgr: Node = get_node_or_null("/root/SceneManager")
	var resolved: String = scene_mgr.call(&"resolve_scene_path", scene_id_or_path) if scene_mgr != null else scene_id_or_path
	_scene_bgm_map[resolved] = stream


func play_bgm(stream: AudioStream, fade_sec: float = 0.5, target_db: float = 0.0) -> void:
	if stream == null or _bgm_player.stream == stream:
		return
	_bgm_target_db = target_db

	if fade_sec <= 0.0 or not _bgm_player.playing:
		_bgm_player.stream = stream
		_bgm_player.volume_db = target_db if fade_sec <= 0.0 else -40.0
		_bgm_player.play()
		if fade_sec > 0.0:
			_tween_bgm_db(target_db, fade_sec)
		bgm_changed.emit(stream)
		return

	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", -40.0, fade_sec * 0.5)
	_bgm_tween.tween_callback(func() -> void:
		_bgm_player.stream = stream
		_bgm_player.play()
		bgm_changed.emit(stream)
	)
	_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, fade_sec * 0.5)


func stop_bgm(fade_sec: float = 0.5) -> void:
	if not _bgm_player.playing:
		return
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if fade_sec <= 0.0:
		_bgm_player.stop()
		_bgm_player.stream = null
		bgm_changed.emit(null)
		return
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", -40.0, fade_sec)
	_bgm_tween.tween_callback(func() -> void:
		_bgm_player.stop()
		_bgm_player.stream = null
		bgm_changed.emit(null)
	)


func play_sfx(stream: AudioStream, pitch_jitter: float = 0.0, volume_db: float = 0.0) -> void:
	if stream == null or _sfx_pool.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.play()


func play_voice(stream: AudioStream) -> void:
	if stream == null:
		return
	_voice_player.stream = stream
	_voice_player.play()
	_tween_bgm_db(_bgm_target_db + DEFAULT_DUCK_DB, 0.15)


func stop_voice() -> void:
	if _voice_player.playing:
		_voice_player.stop()
		_on_voice_finished()


func set_bus_volume(bus_name: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped: float = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(clamped) if clamped > 0.0001 else -80.0)


func get_bus_volume(bus_name: StringName) -> float:
	var idx: int = AudioServer.get_bus_index(bus_name)
	return db_to_linear(AudioServer.get_bus_volume_db(idx)) if idx != -1 else 1.0


func set_bus_muted(bus_name: StringName, muted: bool) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_mute(idx, muted)


func _on_scene_changed(scene_path: String) -> void:
	if _scene_bgm_map.has(scene_path):
		play_bgm(_scene_bgm_map[scene_path] as AudioStream)


func _on_voice_finished() -> void:
	_tween_bgm_db(_bgm_target_db, 0.25)
	voice_finished.emit()


func _tween_bgm_db(target_db: float, duration: float) -> void:
	if not _bgm_player.playing:
		return
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, duration)
