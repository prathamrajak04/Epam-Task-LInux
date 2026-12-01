extends Node2D
## Dense Wide Grass Jungle Level (1800 x 540) with multilayered foliage canopy,
## giant ancient trees, hanging vines, ferns, glowing flora, entrance gate cutscene,
## 4 checkpoint questions, and ancient exit portal.

@onready var game_world: Node2D = $GameWorld
@onready var player: Player2D = $GameWorld/Player
@onready var lumi: LumiCompanion2D = $GameWorld/Lumi

var _checkpoints_completed: int = 0
const TOTAL_CHECKPOINTS: int = 4
var _level_finished: bool = false

# World boundaries: 1800 wide, 480 high
const WORLD_WIDTH: float = 1800.0
const WORLD_HEIGHT: float = 480.0

func _ready() -> void:
	if not player:
		player = get_node_or_null("GameWorld/Player") as Player2D
	if not lumi:
		lumi = get_node_or_null("GameWorld/Lumi") as LumiCompanion2D

	if player:
		player.add_to_group("player")
	if lumi:
		lumi.add_to_group("lumi")

	_build_sunlight_lighting()
	_build_deep_jungle_ground()
	_build_entrance_gate()
	_build_dense_jungle_foliage()
	_build_checkpoints()
	_build_end_goal()
	_play_intro_cutscene()

# ── 1. LIGHTING & PARALLAX SUNBEAMS ──────────────────────────────────────────

func _build_sunlight_lighting() -> void:
	var ambient := CanvasModulate.new()
	ambient.name = "SunlightModulate"
	ambient.color = Color(0.92, 0.94, 0.86, 1.0)
	add_child(ambient)

	# Warm sunlight rays
	var sun := DirectionalLight2D.new()
	sun.name = "SunLight"
	sun.color = Color(1.0, 0.94, 0.76)
	sun.energy = 0.4
	add_child(sun)

# ── 2. DENSE JUNGLE GROUND ───────────────────────────────────────────────────

func _build_deep_jungle_ground() -> void:
	# Full-screen wide dense jungle terrain (1800 x 480)
	var ground := Sprite2D.new()
	ground.texture = TextureGen.ground_texture(int(WORLD_WIDTH), int(WORLD_HEIGHT))
	ground.centered = false
	ground.position = Vector2(0, 0)
	ground.z_index = -20
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	game_world.add_child(ground)

# ── 3. ENTRANCE GATE ─────────────────────────────────────────────────────────

func _build_entrance_gate() -> void:
	var gate := Sprite2D.new()
	var tex := load("res://assets/sprites/props/entrance_gate.png") as Texture2D
	gate.texture = tex
	gate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gate.position = Vector2(80, 240)
	gate.scale = Vector2(2.6, 2.6)
	gate.z_index = 2
	game_world.add_child(gate)

	# Torch lights on gate
	var torch_left := PointLight2D.new()
	torch_left.color = Color(1.0, 0.72, 0.28)
	torch_left.energy = 0.9
	torch_left.texture = TextureGen.light_texture(80)
	torch_left.position = Vector2(55, 230)
	game_world.add_child(torch_left)

	var torch_right := PointLight2D.new()
	torch_right.color = Color(1.0, 0.72, 0.28)
	torch_right.energy = 0.9
	torch_right.texture = TextureGen.light_texture(80)
	torch_right.position = Vector2(105, 230)
	game_world.add_child(torch_right)

# ── 4. DENSE JUNGLE FOLIAGE (TREES, PALMS, FERNS, SHADOWS) ───────────────────

func _build_dense_jungle_foliage() -> void:
	var giant_tree_tex := load("res://assets/sprites/props/giant_tree.png") as Texture2D
	var jungle_tree_tex := load("res://assets/sprites/props/jungle_tree.png") as Texture2D
	var palm_tex := load("res://assets/sprites/props/jungle_palm.png") as Texture2D
	var fern_tex := load("res://assets/sprites/props/fern_cluster.png") as Texture2D
	var bush_tex := load("res://assets/sprites/props/jungle_bush.png") as Texture2D
	var ruins_tex := load("res://assets/sprites/props/jungle_ruins.png") as Texture2D
	var mushroom_tex := load("res://assets/sprites/props/glowing_mushroom.png") as Texture2D

	var rng := RandomNumberGenerator.new()
	rng.seed = 999

	# TOP DENSE CANOPY (Y: 20 to 140)
	for x in range(30, int(WORLD_WIDTH) - 40, 50):
		# Giant ancient tree in background
		if rng.randf() > 0.35:
			var gt := Sprite2D.new()
			gt.texture = giant_tree_tex
			gt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			gt.position = Vector2(x + rng.randf_range(-12, 12), rng.randf_range(50, 110))
			gt.scale = Vector2(2.4, 2.4)
			game_world.add_child(gt)

		# Jungle palm or tree
		var pt := Sprite2D.new()
		pt.texture = palm_tex if rng.randf() > 0.5 else jungle_tree_tex
		pt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pt.position = Vector2(x + 25, rng.randf_range(80, 140))
		pt.scale = Vector2(2.2, 2.2)
		game_world.add_child(pt)

		# Fern clusters under trees
		var fn := Sprite2D.new()
		fn.texture = fern_tex
		fn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fn.position = Vector2(x + 15, rng.randf_range(130, 165))
		fn.scale = Vector2(1.8, 1.8)
		game_world.add_child(fn)

	# BOTTOM DENSE FOREST BORDER (Y: 340 to 460)
	for x in range(40, int(WORLD_WIDTH) - 40, 55):
		var gt := Sprite2D.new()
		gt.texture = giant_tree_tex if rng.randf() > 0.4 else jungle_tree_tex
		gt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gt.position = Vector2(x + rng.randf_range(-15, 15), rng.randf_range(380, 440))
		gt.scale = Vector2(2.5, 2.5)
		game_world.add_child(gt)

		var fn := Sprite2D.new()
		fn.texture = fern_tex
		fn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fn.position = Vector2(x + 20, rng.randf_range(330, 370))
		fn.scale = Vector2(2.0, 2.0)
		game_world.add_child(fn)

		var bsh := Sprite2D.new()
		bsh.texture = bush_tex
		bsh.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bsh.position = Vector2(x + 35, rng.randf_range(350, 385))
		bsh.scale = Vector2(1.9, 1.9)
		game_world.add_child(bsh)

	# SCATTERED ANCIENT RUINS & GLOWING MUSHROOMS ALONG THE TRAIL
	var ruin_x = [360, 720, 1140, 1480]
	for rx in ruin_x:
		var rn := Sprite2D.new()
		rn.texture = ruins_tex
		rn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rn.position = Vector2(rx, rng.randf_range(175, 310))
		rn.scale = Vector2(2.0, 2.0)
		game_world.add_child(rn)

	# Glowing cyan mushrooms with PointLight2D
	for i in 12:
		var mx := rng.randf_range(180, WORLD_WIDTH - 200)
		var my := rng.randf_range(170, 320)
		# keep clear of direct center trail
		if absf(my - 240) < 25:
			my += 40 if my > 240 else -40

		var msh := Sprite2D.new()
		msh.texture = mushroom_tex
		msh.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		msh.position = Vector2(mx, my)
		msh.scale = Vector2(1.6, 1.6)
		game_world.add_child(msh)

		var mlight := PointLight2D.new()
		mlight.color = Color(0.3, 0.9, 1.0)
		mlight.energy = 0.6
		mlight.texture = TextureGen.light_texture(40)
		mlight.position = Vector2(mx, my)
		game_world.add_child(mlight)

# ── 5. CHECKPOINTS (4 EQUALLY SPACED ALONG THE TRAIL) ─────────────────────────

func _build_checkpoints() -> void:
	var data = [
		{
			"x": 380,
			"q": "Which is greater: 1 or 2?",
			"a": "1",
			"b": "2",
			"correct": "B"
		},
		{
			"x": 750,
			"q": "Which is greater: 5 or 3?",
			"a": "5",
			"b": "3",
			"correct": "A"
		},
		{
			"x": 1120,
			"q": "Which is greater: 4 or 9?",
			"a": "4",
			"b": "9",
			"correct": "B"
		},
		{
			"x": 1460,
			"q": "Which is greater: 8 or 6?",
			"a": "8",
			"b": "6",
			"correct": "A"
		}
	]

	for i in range(data.size()):
		var info = data[i]
		var cp := Area2D.new()
		cp.set_script(preload("res://scripts/question_zone.gd"))
		cp.position = Vector2(info["x"], 240)
		cp.question_text = info["q"]
		cp.option_a_text = info["a"]
		cp.option_b_text = info["b"]
		cp.correct_option = info["correct"]
		cp.name = "Checkpoint_%d" % (i + 1)
		cp.question_answered.connect(_on_checkpoint_answered)
		game_world.add_child(cp)

func _on_checkpoint_answered(_correct: bool) -> void:
	_checkpoints_completed += 1

# ── 6. END GOAL / COMPLETION PORTAL ──────────────────────────────────────────

func _build_end_goal() -> void:
	var goal := Area2D.new()
	goal.position = Vector2(1720, 240)
	goal.name = "EndGoal"

	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 160)
	cs.shape = rect
	goal.add_child(cs)

	var arch := Sprite2D.new()
	var ptex := load("res://assets/sprites/props/portal.png") as Texture2D
	arch.texture = ptex
	arch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arch.scale = Vector2(2.5, 2.5)
	goal.add_child(arch)

	var plight := PointLight2D.new()
	plight.color = Color(0.35, 0.95, 1.0)
	plight.energy = 1.4
	plight.texture = TextureGen.light_texture(140)
	goal.add_child(plight)

	goal.body_entered.connect(_on_end_goal_reached)
	game_world.add_child(goal)

func _on_end_goal_reached(body: Node2D) -> void:
	if _level_finished:
		return
	if body == player:
		_level_finished = true
		_trigger_completion()

func _trigger_completion() -> void:
	player.is_input_locked = true
	player.velocity = Vector2.ZERO

	var canvas := CanvasLayer.new()
	canvas.name = "CompletionCanvas"
	add_child(canvas)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 150)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(150, 105)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.16, 0.12, 0.95)
	style.border_color = Color(0.4, 0.8, 0.5)
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "✦ JUNGLE JOURNEY COMPLETED ✦"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4))
	vbox.add_child(title)

	var sub := Label.new()
	var stones_left := player.attached_stones.size()
	if stones_left == 0:
		sub.text = "Unburdened mastery! You crossed the jungle with 0 stones."
	else:
		sub.text = "You reached the ancient portal carrying %d stone(s)." % stones_left
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color(0.85, 0.92, 0.85))
	vbox.add_child(sub)

# ── 7. INTRO CUTSCENE ────────────────────────────────────────────────────────

func _play_intro_cutscene() -> void:
	player.is_input_locked = true
	player.global_position = Vector2(60, 240)
	lumi.global_position = Vector2(30, 240)
	player.sprite.play("walk_side")
	player.sprite.flip_h = false

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(player, "global_position", Vector2(160, 240), 0.85) \
		.set_ease(Tween.EASE_OUT)
	tw.tween_property(lumi, "global_position", Vector2(115, 240), 0.85) \
		.set_ease(Tween.EASE_OUT)

	tw.chain().tween_callback(func():
		player.is_input_locked = false
		player.sprite.play("idle_side")
	)
