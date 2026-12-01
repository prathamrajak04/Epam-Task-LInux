extends Node

# Lumi's Little Adventure - Game Manager Singleton
# Manages session state, persistence across respawns, coins, checkpoints, and HUD signals.

signal coin_collected(current_count: int, total_count: int)
signal checkpoint_activated(checkpoint_id: String, spawn_pos: Vector2)
signal player_respawned(respawn_pos: Vector2)
signal show_notification(message: String, duration: float)
signal level_completed()
signal sound_toggled(is_enabled: bool)

# Coin Tracking
var coins_collected: int = 0
var collected_coin_ids: Dictionary = {}
var registered_coin_ids: Dictionary = {}
var total_level_coins: int = 0

# Checkpoint & Respawn Tracking
var start_position: Vector2 = Vector2.ZERO
var respawn_position: Vector2 = Vector2.ZERO
var last_checkpoint_id: String = ""
var activated_checkpoints: Dictionary = {}

# Game State
var current_level_state: String = "playing" # "playing", "respawning", "completed"
var sound_enabled: bool = true
var is_level_completed: bool = false
var bgm_player: AudioStreamPlayer = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_bgm()

func _setup_bgm() -> void:
	if ResourceLoader.exists("res://assets/sounds/bgm_adventure.wav"):
		var stream = load("res://assets/sounds/bgm_adventure.wav")
		if stream:
			bgm_player = AudioStreamPlayer.new()
			bgm_player.name = "BGMPlayer"
			bgm_player.stream = stream
			bgm_player.volume_db = -12.0
			bgm_player.bus = &"Master"
			add_child(bgm_player)
			bgm_player.finished.connect(func():
				if bgm_player and sound_enabled:
					bgm_player.play()
			)
			if sound_enabled:
				bgm_player.play()

## ---------------- COIN SYSTEM ----------------
func register_coin(coin_id: String) -> void:
	if not registered_coin_ids.has(coin_id):
		registered_coin_ids[coin_id] = true
		total_level_coins = registered_coin_ids.size()
		coin_collected.emit(coins_collected, total_level_coins)

func is_coin_collected(coin_id: String) -> bool:
	return collected_coin_ids.has(coin_id)

func collect_coin(coin_id: String) -> bool:
	if is_coin_collected(coin_id):
		return false
	
	collected_coin_ids[coin_id] = true
	coins_collected += 1
	coin_collected.emit(coins_collected, total_level_coins)
	return true

## ---------------- CHECKPOINT & RESPAWN SYSTEM ----------------
func set_start_position(pos: Vector2) -> void:
	start_position = pos
	if respawn_position == Vector2.ZERO:
		respawn_position = pos

func activate_checkpoint(checkpoint_id: String, safe_pos: Vector2) -> bool:
	var was_already_active = activated_checkpoints.has(checkpoint_id)
	activated_checkpoints[checkpoint_id] = true
	last_checkpoint_id = checkpoint_id
	respawn_position = safe_pos
	
	checkpoint_activated.emit(checkpoint_id, safe_pos)
	if not was_already_active:
		show_notification.emit("Checkpoint Reached!", 2.2)
	return true

func is_checkpoint_activated(checkpoint_id: String) -> bool:
	return activated_checkpoints.has(checkpoint_id)

func get_respawn_position() -> Vector2:
	if respawn_position != Vector2.ZERO:
		return respawn_position
	return start_position

func trigger_respawn() -> Vector2:
	var target_pos = get_respawn_position()
	player_respawned.emit(target_pos)
	show_notification.emit("Keep Going!", 1.8)
	return target_pos

## ---------------- AUDIO & LEVEL SETTINGS ----------------
func toggle_sound() -> bool:
	sound_enabled = not sound_enabled
	AudioServer.set_bus_mute(0, not sound_enabled)
	if bgm_player:
		if sound_enabled and not bgm_player.playing:
			bgm_player.play()
		elif not sound_enabled and bgm_player.playing:
			bgm_player.stop()
	sound_toggled.emit(sound_enabled)
	return sound_enabled

func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	AudioServer.set_bus_mute(0, not sound_enabled)
	if bgm_player:
		if sound_enabled and not bgm_player.playing:
			bgm_player.play()
		elif not sound_enabled and bgm_player.playing:
			bgm_player.stop()
	sound_toggled.emit(sound_enabled)

func complete_level() -> void:
	if is_level_completed:
		return
	is_level_completed = true
	current_level_state = "completed"
	level_completed.emit()
	show_notification.emit("Level Complete!", 3.0)

## ---------------- RESET SESSION (When restarting whole game) ----------------
func reset_session() -> void:
	coins_collected = 0
	collected_coin_ids.clear()
	registered_coin_ids.clear()
	total_level_coins = 0
	start_position = Vector2.ZERO
	respawn_position = Vector2.ZERO
	last_checkpoint_id = ""
	activated_checkpoints.clear()
	current_level_state = "playing"
	is_level_completed = false
