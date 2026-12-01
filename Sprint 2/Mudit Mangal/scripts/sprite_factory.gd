class_name SpriteFactory
extends RefCounted
## Factory that loads extracted PNG sprites from res://assets/sprites/
## and builds crisp, 2.5D animated SpriteFrames for Player and Lumi matching the reference.

static func create_player_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	# Idle frames (breathing sway)
	var t_id0 := load("res://assets/sprites/player/idle_down_0.png") as Texture2D
	var t_id1 := load("res://assets/sprites/player/idle_down_1.png") as Texture2D
	var t_is0 := load("res://assets/sprites/player/idle_side_0.png") as Texture2D
	var t_is1 := load("res://assets/sprites/player/idle_side_1.png") as Texture2D
	var t_iu0 := load("res://assets/sprites/player/idle_up_0.png") as Texture2D
	var t_iu1 := load("res://assets/sprites/player/idle_up_1.png") as Texture2D

	# 6-frame fluid 2.5D walk cycle matching the screen recording dynamics
	var walk_side_frames: Array[Texture2D] = []
	var walk_down_frames: Array[Texture2D] = []
	var walk_up_frames: Array[Texture2D] = []

	for i in range(6):
		var ws := load("res://assets/sprites/player/walk_side_%d.png" % i) as Texture2D
		if not ws:
			ws = load("res://assets/sprites/player/walk_%d.png" % (i % 4)) as Texture2D
		walk_side_frames.append(ws)

		var wd := load("res://assets/sprites/player/walk_down_%d.png" % i) as Texture2D
		if not wd:
			wd = ws
		walk_down_frames.append(wd)

		var wu := load("res://assets/sprites/player/walk_up_%d.png" % i) as Texture2D
		if not wu:
			wu = ws
		walk_up_frames.append(wu)

	var t_run0 := load("res://assets/sprites/player/run_0.png") as Texture2D
	var t_run1 := load("res://assets/sprites/player/run_1.png") as Texture2D
	var t_sit := load("res://assets/sprites/player/sit.png") as Texture2D

	_add(sf, "idle", [t_is0, t_is1], 2.5, true)
	_add(sf, "idle_down", [t_id0, t_id1], 2.5, true)
	_add(sf, "idle_side", [t_is0, t_is1], 2.5, true)
	_add(sf, "idle_up", [t_iu0, t_iu1], 2.5, true)

	_add(sf, "walk_down", walk_down_frames, 8.5, true)
	_add(sf, "walk_side", walk_side_frames, 8.5, true)
	_add(sf, "walk_up", walk_up_frames, 8.5, true)
	_add(sf, "run", [t_run0, t_run1], 10.0, true)
	_add(sf, "sit", [t_sit], 1.0, false)

	return sf

static func create_lumi_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	var t_i0 := load("res://assets/sprites/lumi/idle_0.png") as Texture2D
	var t_i1 := load("res://assets/sprites/lumi/idle_1.png") as Texture2D
	var t_w0 := load("res://assets/sprites/lumi/walk_0.png") as Texture2D
	var t_w1 := load("res://assets/sprites/lumi/walk_1.png") as Texture2D
	var t_sit := load("res://assets/sprites/lumi/sit.png") as Texture2D

	_add(sf, "idle", [t_i0, t_i1], 3.0, true)
	_add(sf, "walk_side", [t_w0, t_w1], 6.0, true)
	_add(sf, "walk_down", [t_w0, t_w1], 6.0, true)
	_add(sf, "walk_up", [t_w0, t_w1], 6.0, true)
	_add(sf, "sit", [t_sit], 1.0, false)

	return sf

static func _add(sf: SpriteFrames, name: String, textures: Array, fps: float, loop: bool) -> void:
	sf.add_animation(name)
	sf.set_animation_speed(name, fps)
	sf.set_animation_loop(name, loop)
	for t in textures:
		if t is Texture2D:
			sf.add_frame(name, t)
