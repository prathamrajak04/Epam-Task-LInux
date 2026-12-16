extends Node

# Player and first question area
@onready var question_area = $"../Map/QuestionArea"
@onready var player = $"../Map/Player"

# Question UI
@onready var question_panel = $CanvasLayer/CenterContainer/PanelContainer
@onready var question_label = $CanvasLayer/CenterContainer/PanelContainer/VBoxContainer/QuestionLabel
@onready var answer1 = $CanvasLayer/CenterContainer/PanelContainer/VBoxContainer/Answer1
@onready var answer2 = $CanvasLayer/CenterContainer/PanelContainer/VBoxContainer/Answer2
@onready var answer3 = $CanvasLayer/CenterContainer/PanelContainer/VBoxContainer/Answer3

# Bridge barriers
@onready var barrier_left = $"../Map/BarrierLeft/CollisionShape2D"
@onready var barrier_center = $"../Map/BarrierCenter/CollisionShape2D"
@onready var barrier_right = $"../Map/BarrierRight/CollisionShape2D"

# Bridge checkpoint areas
@onready var left_area = $"../Map/LeftQuestionArea"
@onready var center_area = $"../Map/CenterQuestionArea"
@onready var right_area = $"../Map/RightQuestionArea"

# Fog sprites
@onready var fog_left = $"../Map/FogLeft"
@onready var fog_center = $"../Map/FogCenter"
@onready var fog_right = $"../Map/FogRight"

var question_answered = false
var second_question_answered = false

var selected_bridge = ""
var question_stage = 1


func _ready():

	question_panel.hide()

	# Initially block all bridges
	barrier_left.disabled = true
	barrier_center.disabled = true
	barrier_right.disabled = true

	# Connect areas
	question_area.body_entered.connect(_on_question_area_entered)

	left_area.body_entered.connect(_on_left_area_entered)
	center_area.body_entered.connect(_on_center_area_entered)
	right_area.body_entered.connect(_on_right_area_entered)

	# Connect buttons
	answer1.pressed.connect(_on_answer1_pressed)
	answer2.pressed.connect(_on_answer2_pressed)
	answer3.pressed.connect(_on_answer3_pressed)

	print("Question Manager Ready!")


# FIRST QUESTION

func _on_question_area_entered(body):

	if body == player and not question_answered:

		player.set_physics_process(false)

		question_stage = 1

		question_panel.show()

		question_label.text = "When something doesn't go according to your expectations, what do you usually do?"

		answer1.text = "I blame myself and think I did something wrong."
		answer2.text = "I get frustrated but try to solve the problem."
		answer3.text = "I accept it and try to move forward."


# ANSWER BUTTONS

func _on_answer1_pressed():

	if question_stage == 1:
		_select_bridge("Left")

	elif question_stage == 2:
		_finish_second_question(answer1.text)


func _on_answer2_pressed():

	if question_stage == 1:
		_select_bridge("Center")

	elif question_stage == 2:
		_finish_second_question(answer2.text)


func _on_answer3_pressed():

	if question_stage == 1:
		_select_bridge("Right")

	elif question_stage == 2:
		_finish_second_question(answer3.text)


# SELECT BRIDGE

func _select_bridge(bridge):

	if question_answered:
		return

	question_answered = true
	selected_bridge = bridge

	question_panel.hide()

	# Reveal only the selected bridge
	reveal_bridge_fog(bridge)

	# Open selected bridge and block the others
	barrier_left.set_deferred("disabled", false)
	barrier_center.set_deferred("disabled", false)
	barrier_right.set_deferred("disabled", false)

	if bridge == "Left":
		barrier_left.set_deferred("disabled", true)

	elif bridge == "Center":
		barrier_center.set_deferred("disabled", true)

	elif bridge == "Right":
		barrier_right.set_deferred("disabled", true)

	player.set_physics_process(true)

	print("Selected bridge: ", selected_bridge)


# FOG REMOVAL ANIMATION

func reveal_bridge_fog(bridge: String):

	var selected_fog: Sprite2D

	if bridge == "Left":
		selected_fog = fog_left

	elif bridge == "Center":
		selected_fog = fog_center

	elif bridge == "Right":
		selected_fog = fog_right

	var tween = create_tween()

	tween.tween_property(
		selected_fog,
		"modulate:a",
		0.0,
		1.5
	)

	await tween.finished

	selected_fog.hide()

	print(bridge, " bridge revealed!")


# CHECKPOINT AREAS

func _on_left_area_entered(body):

	if body == player and selected_bridge == "Left":
		_show_second_question()


func _on_center_area_entered(body):

	if body == player and selected_bridge == "Center":
		_show_second_question()


func _on_right_area_entered(body):

	if body == player and selected_bridge == "Right":
		_show_second_question()


# SECOND QUESTION

func _show_second_question():

	if second_question_answered:
		return

	second_question_answered = true

	player.set_physics_process(false)

	question_stage = 2

	question_panel.show()

	if selected_bridge == "Left":

		question_label.text = "What would you say to yourself after making a mistake?"

		answer1.text = "Everyone makes mistakes. I can learn from this."
		answer2.text = "I should have done everything perfectly."
		answer3.text = "One mistake means I'm not good enough."

	elif selected_bridge == "Center":

		question_label.text = "When a problem feels difficult, what helps you handle it?"

		answer1.text = "Pause and think of possible solutions."
		answer2.text = "Keep getting frustrated."
		answer3.text = "Give up if it doesn't work immediately."

	elif selected_bridge == "Right":

		question_label.text = "When something goes wrong, what helps you move forward?"

		answer1.text = "Focus on what I can control."
		answer2.text = "Keep thinking about what went wrong."
		answer3.text = "Ignore my feelings completely."


# FINISH SECOND QUESTION

func _finish_second_question(answer):

	question_panel.hide()

	player.set_physics_process(true)

	print("First bridge: ", selected_bridge)
	print("Second answer: ", answer)
	print("Second question completed!")
