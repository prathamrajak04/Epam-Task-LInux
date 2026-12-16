extends Control

const CARD_BACK_PATH = "res://Assets/cards/card_back.png"

var pair_images = [
	"card_01_star.png",
	"card_03_heart.png",
	"card_05_clover.png",
	"card_07_gamepad.png",
	"card_09_sleepy_cat.png",
	"card_11_coffee.png",
	"card_13_book.png",
	"card_15_treasure_chest.png",
	"card_17_lantern.png",
	"card_19_crystal.png"
]

var cards = []
var buttons = []
var matched = []

var first_card = -1
var second_card = -1
var matched_pairs = 0
var locked = false

var back_texture: Texture2D
var matched_style: StyleBoxFlat

var info: Label
var score: Label


func _ready():
	randomize()
	create_game()


func create_game():

	back_texture = load(CARD_BACK_PATH) as Texture2D

	if back_texture == null:
		push_error("Card back image not found!")
		return

	# BACKGROUND
	var bg = ColorRect.new()
	bg.color = Color("#10152F")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# MAGICAL STARS
	for i in range(35):
		var star = Label.new()
		star.text = "✦"
		star.position = Vector2(randf_range(10, 1250), randf_range(10, 700))
		star.add_theme_font_size_override("font_size", 18)
		star.add_theme_color_override("font_color", Color("#7561B5"))
		add_child(star)

	# TITLE
	var title = Label.new()
	title.text = "✦ LUMORA - MIND MATCH ✦"
	title.position = Vector2(0, 15)
	title.size = Vector2(1280, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#FFE19A"))
	add_child(title)

	# INSTRUCTIONS
	info = Label.new()
	info.text = "Find all 10 magical matching pairs!"
	info.position = Vector2(0, 65)
	info.size = Vector2(1280, 30)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 19)
	info.add_theme_color_override("font_color", Color("#E4D9FF"))
	add_child(info)

	# SCORE
	score = Label.new()
	score.position = Vector2(0, 100)
	score.size = Vector2(1280, 25)
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score.add_theme_font_size_override("font_size", 18)
	score.add_theme_color_override("font_color", Color("#FFE19A"))
	add_child(score)

	# CREATE 10 PAIRS
	for i in range(10):
		for j in range(2):
			cards.append({
				"id": i,
				"path": "res://Assets/cards/" + pair_images[i]
			})

	cards.shuffle()

	# GRID
	var grid = GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(282, 145)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	add_child(grid)

	# CARD STYLES
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color("#30245D")
	normal_style.border_color = Color("#C49BFF")
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(16)
	normal_style.shadow_color = Color("#8060CC")
	normal_style.shadow_size = 5

	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color("#59418C")
	hover_style.border_color = Color("#FFE19A")
	hover_style.set_border_width_all(3)
	hover_style.set_corner_radius_all(16)

	var pressed_style = StyleBoxFlat.new()
	pressed_style.bg_color = Color("#7957A8")
	pressed_style.border_color = Color("#FFE19A")
	pressed_style.set_border_width_all(3)
	pressed_style.set_corner_radius_all(16)

	# MATCHED STYLE
	matched_style = get_matched_style()

	# CREATE 20 CARDS
	for i in range(20):

		matched.append(false)

		var card = Button.new()
		card.text = ""
		card.icon = back_texture
		card.expand_icon = true
		card.custom_minimum_size = Vector2(170, 95)

		card.add_theme_stylebox_override("normal", normal_style)
		card.add_theme_stylebox_override("hover", hover_style)
		card.add_theme_stylebox_override("pressed", pressed_style)

		grid.add_child(card)
		buttons.append(card)

		card.pressed.connect(_on_card_pressed.bind(i))

	update_score()


func _on_card_pressed(index):

	if locked or matched[index]:
		return

	if index == first_card:
		return

	var texture = load(cards[index]["path"]) as Texture2D

	if texture == null:
		info.text = "Card image not found!"
		return

	# FLIP CARD
	buttons[index].icon = texture

	if first_card == -1:
		first_card = index
		return

	second_card = index

	# CHECK MATCH
	if cards[first_card]["id"] == cards[second_card]["id"]:

		matched[first_card] = true
		matched[second_card] = true

		matched_pairs += 1

		for i in [first_card, second_card]:
			buttons[i].add_theme_stylebox_override("normal", matched_style)
			buttons[i].add_theme_stylebox_override("hover", matched_style)
			buttons[i].add_theme_stylebox_override("pressed", matched_style)

		info.text = "Amazing! Correct Match!"

		first_card = -1
		second_card = -1

		update_score()

		if matched_pairs == 10:
			info.text = "✦ Congratulations! Puzzle Completed! ✦"

	else:

		locked = true
		info.text = "Not a match! Try again."

		await get_tree().create_timer(1.0).timeout

		buttons[first_card].icon = back_texture
		buttons[second_card].icon = back_texture

		first_card = -1
		second_card = -1

		locked = false


func get_matched_style():

	var style = StyleBoxFlat.new()
	style.bg_color = Color("#244F53")
	style.border_color = Color("#8CFFD0")
	style.set_border_width_all(3)
	style.set_corner_radius_all(16)

	return style


func update_score():

	score.text = "Pairs Matched: %d / 10" % matched_pairs
