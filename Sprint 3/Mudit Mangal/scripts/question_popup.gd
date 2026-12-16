extends CanvasLayer

signal answered(is_correct: bool)

var _correct_choice: int = 1

@onready var card: PanelContainer = $CenterContainer/Card
@onready var question_label: Label = $CenterContainer/Card/Margin/VBox/QuestionLabel
@onready var choice1_btn: Button = $CenterContainer/Card/Margin/VBox/Choice1Button
@onready var choice2_btn: Button = $CenterContainer/Card/Margin/VBox/Choice2Button

func _ready() -> void:
	hide()
	choice1_btn.pressed.connect(func() -> void: _pick(1))
	choice2_btn.pressed.connect(func() -> void: _pick(2))

func show_question(q_text: String, c1_text: String, c2_text: String, correct_idx: int) -> void:
	_correct_choice = correct_idx
	question_label.text = q_text
	choice1_btn.text = "[1]  " + c1_text
	choice2_btn.text = "[2]  " + c2_text
	show()

	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.9, 0.9)
	card.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	tween.tween_property(card, "modulate:a", 1.0, 0.18)
	choice1_btn.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			_pick(1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			_pick(2)
			get_viewport().set_input_as_handled()

func _pick(choice_idx: int) -> void:
	if not visible:
		return
	hide()
	answered.emit(choice_idx == _correct_choice)
