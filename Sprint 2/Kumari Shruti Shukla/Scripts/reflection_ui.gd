@tool
extends CanvasLayer

signal option_selected(option_id: String)
signal dpad_direction(dir: Vector2)
signal dialogue_finished

# Dialogue trees
var dialogue_nodes = {
	"start": {
		"text": "That was quite a moment. What stayed with you?",
		"options": [
			{"id": "noticed", "label": "Something I noticed"},
			{"id": "feeling", "label": "How it made me feel"},
			{"id": "sit_here", "label": "Let's just sit here"},
			{"id": "other", "label": "Other..."}
		]
	},
	"noticed": {
		"text": "Paying attention to small details grounds us. Did the whispering trees or the crackling fire bring you comfort?",
		"options": [
			{"id": "noticed_fire", "label": "The warmth of the fire"},
			{"id": "noticed_stars", "label": "The quiet starlight above"},
			{"id": "back_to_camp", "label": "Thank you, Lumi"}
		]
	},
	"noticed_fire": {
		"text": "The fire burns steady and warm. Whenever things feel heavy, remember warmth is always here for you.",
		"options": [
			{"id": "complete_reflection", "label": "I feel much calmer now"}
		],
		"harmony_reward": 15.0,
		"lumi_reaction": "cheer"
	},
	"noticed_stars": {
		"text": "The sky has watched over endless journeys. You are right where you need to be in this moment.",
		"options": [
			{"id": "complete_reflection", "label": "Thank you, that helps"}
		],
		"harmony_reward": 15.0,
		"lumi_reaction": "sparkle"
	},
	"feeling": {
		"text": "All feelings are welcome here. Would you say your thoughts felt hurried, tired, or seeking clarity?",
		"options": [
			{"id": "feeling_hurried", "label": "A bit overwhelmed"},
			{"id": "feeling_peaceful", "label": "Seeking peace of mind"},
			{"id": "complete_reflection", "label": "Just glad to be here"}
		]
	},
	"feeling_hurried": {
		"text": "Take a deep breath with me. Breathe in the cool pine air... and let it gently out. You don't have to carry it all right now.",
		"options": [
			{"id": "complete_reflection", "label": "Deep breath taken. Thank you."}
		],
		"harmony_reward": 20.0,
		"lumi_reaction": "cheer"
	},
	"feeling_peaceful": {
		"text": "Peace is a quiet seed inside you. Sitting by this campfire helps it bloom. Cherish this serene stillness.",
		"options": [
			{"id": "complete_reflection", "label": "I'll hold onto this feeling"}
		],
		"harmony_reward": 20.0,
		"lumi_reaction": "sparkle"
	},
	"sit_here": {
		"text": "Sometimes no words are needed. Let's just listen to the fire crackle together under the evening sky...",
		"options": [
			{"id": "complete_reflection", "label": "(Enjoy the peaceful silence)"}
		],
		"harmony_reward": 10.0,
		"lumi_reaction": "wave"
	},
	"other": {
		"text": "Your own inner wisdom is your greatest guide. Whenever you're ready, record your thoughts at the study table.",
		"options": [
			{"id": "complete_reflection", "label": "I'll do that"}
		],
		"harmony_reward": 10.0,
		"lumi_reaction": "wave"
	}
}

var current_dialogue_key: String = "start"
var is_dialogue_open: bool = false
var typewriter_target: String = ""
var typewriter_index: int = 0
var typewriter_timer: float = 0.0

# UI References
@onready var hud: Control = $HUD
@onready var harmony_bar: ProgressBar = $HUD/MindHarmony/ProgressBar
@onready var harmony_val_label: Label = $HUD/MindHarmony/ValueLabel

@onready var dialogue_container: Control = $DialogueContainer
@onready var dialogue_box: Panel = $DialogueContainer/DialogueBox
@onready var dialogue_text: Label = $DialogueContainer/DialogueBox/TextLabel
@onready var lumi_portrait: TextureRect = $DialogueContainer/DialogueBox/Portrait
@onready var options_container: HBoxContainer = $DialogueContainer/OptionsContainer
@onready var btn_opt1: Button = $DialogueContainer/OptionsContainer/Opt1
@onready var btn_opt2: Button = $DialogueContainer/OptionsContainer/Opt2
@onready var btn_opt3: Button = $DialogueContainer/OptionsContainer/Opt3
@onready var btn_opt4: Button = $DialogueContainer/OptionsContainer/Opt4

@onready var quest_modal: Control = $QuestModal
@onready var quest_list_label: Label = $QuestModal/Panel/VBox/QuestList
@onready var journal_modal: Control = $JournalModal
@onready var journal_text_label: Label = $JournalModal/Panel/VBox/Scroll/Text
@onready var pause_modal: Control = $PauseModal
@onready var settings_modal: Control = $SettingsModal
@onready var rest_fade: ColorRect = $RestFade

@onready var audio_ui: AudioStreamPlayer = $AudioUI
@onready var audio_chime: AudioStreamPlayer = $AudioChime

var option_buttons: Array[Button] = []

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	option_buttons = [btn_opt1, btn_opt2, btn_opt3, btn_opt4]
	for idx in range(option_buttons.size()):
		var b = option_buttons[idx]
		b.pressed.connect(_on_option_btn_pressed.bind(idx))
		
	# Connect HUD buttons
	var btn_pause = $HUD/BtnPause
	if btn_pause:
		btn_pause.pressed.connect(toggle_pause_menu)
	var btn_quest = $HUD/BtnQuest
	if btn_quest:
		btn_quest.pressed.connect(toggle_quest_menu)
		
	# Connect modal close buttons
	var q_close = $QuestModal/Panel/VBox/BtnClose
	if q_close:
		q_close.pressed.connect(func(): quest_modal.visible = false)
	var j_close = $JournalModal/Panel/VBox/BtnClose
	if j_close:
		j_close.pressed.connect(func(): journal_modal.visible = false)
	var p_resume = $PauseModal/Panel/VBox/BtnResume
	if p_resume:
		p_resume.pressed.connect(resume_game)
	var p_settings = $PauseModal/Panel/VBox/BtnSettings
	if p_settings:
		p_settings.pressed.connect(open_settings)
	var p_main_menu = $PauseModal/Panel/VBox/BtnMainMenu
	if p_main_menu:
		p_main_menu.pressed.connect(return_to_main_menu)
	var s_back = $SettingsModal/Panel/VBox/BtnBack
	if s_back:
		s_back.pressed.connect(close_settings)
	var s_master = $SettingsModal/Panel/VBox/MasterSlider
	if s_master:
		s_master.value_changed.connect(_on_master_volume_changed)
	var s_ambience = $SettingsModal/Panel/VBox/AmbienceSlider
	if s_ambience:
		s_ambience.value_changed.connect(_on_ambience_volume_changed)

	# Virtual D-pad connections
	setup_dpad()

	# Connect state singleton signals
	if has_node("/root/ReflectionState"):
		var state = get_node("/root/ReflectionState")
		state.harmony_changed.connect(_on_harmony_changed)
		update_harmony_bar(state.harmony, state.max_harmony)
		
	dialogue_container.visible = false
	quest_modal.visible = false
	journal_modal.visible = false
	pause_modal.visible = false
	rest_fade.visible = false

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	# Typewriter effect
	if is_dialogue_open and typewriter_index < typewriter_target.length():
		typewriter_timer += delta
		if typewriter_timer >= 0.022:
			typewriter_timer = 0.0
			typewriter_index += 1
			dialogue_text.text = typewriter_target.substr(0, typewriter_index)
			if typewriter_index >= typewriter_target.length():
				options_container.visible = true

func open_dialogue(node_key: String = "start") -> void:
	if is_dialogue_open and current_dialogue_key == node_key:
		return
	is_dialogue_open = true
	dialogue_container.visible = true
	current_dialogue_key = node_key
	show_dialogue_node(node_key)
	play_ui_sound()

func close_dialogue() -> void:
	if not is_dialogue_open:
		return
	is_dialogue_open = false
	dialogue_container.visible = false
	options_container.visible = false
	dialogue_finished.emit()

func complete_typewriter() -> void:
	if is_dialogue_open and typewriter_index < typewriter_target.length():
		typewriter_index = typewriter_target.length()
		dialogue_text.text = typewriter_target
		options_container.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event.keycode == KEY_ESCAPE or event.keycode == KEY_P)):
		toggle_pause_menu()
		get_viewport().set_input_as_handled()
		return

	if not is_dialogue_open:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if typewriter_index < typewriter_target.length():
			complete_typewriter()
			get_viewport().set_input_as_handled()

func show_dialogue_node(key: String) -> void:
	if not dialogue_nodes.has(key):
		close_dialogue()
		return
		
	current_dialogue_key = key
	var data = dialogue_nodes[key]
	typewriter_target = data["text"]
	typewriter_index = 0
	typewriter_timer = 0.0
	dialogue_text.text = ""
	options_container.visible = false
	
	# Handle rewards/reactions
	if data.has("harmony_reward") and has_node("/root/ReflectionState"):
		get_node("/root/ReflectionState").add_harmony(data["harmony_reward"])
		get_node("/root/ReflectionState").complete_quest("talk_lumi")
		play_chime_sound()
		
	# Populate options
	var opts = data.get("options", [])
	for idx in range(option_buttons.size()):
		var btn = option_buttons[idx]
		if idx < opts.size():
			btn.text = opts[idx]["label"]
			btn.set_meta("action_id", opts[idx]["id"])
			btn.visible = true
		else:
			btn.visible = false

func _on_option_btn_pressed(idx: int) -> void:
	if not is_dialogue_open:
		return
	var btn = option_buttons[idx]
	var action_id = btn.get_meta("action_id", "")
	play_ui_sound()
	
	# Debounce options
	options_container.visible = false
	
	if action_id == "complete_reflection" or action_id == "back_to_camp":
		close_dialogue()
		if has_node("/root/ReflectionState"):
			get_node("/root/ReflectionState").complete_quest("talk_lumi")
	elif dialogue_nodes.has(action_id):
		show_dialogue_node(action_id)
	else:
		close_dialogue()
		
	option_selected.emit(action_id)

func _on_harmony_changed(new_val: float, max_val: float) -> void:
	update_harmony_bar(new_val, max_val)

func update_harmony_bar(val: float, max_val: float) -> void:
	if harmony_bar:
		var pct = (val / max_val) * 100.0
		harmony_bar.value = pct
	if harmony_val_label:
		harmony_val_label.text = "%d / %d" % [int(val), int(max_val)]

func toggle_pause_menu() -> void:
	play_ui_sound()
	if get_tree().paused or (pause_modal and pause_modal.visible) or (settings_modal and settings_modal.visible):
		resume_game()
	else:
		pause_game()

func pause_game() -> void:
	get_tree().paused = true
	if pause_modal:
		pause_modal.visible = true
	if settings_modal:
		settings_modal.visible = false

func resume_game() -> void:
	get_tree().paused = false
	if pause_modal:
		pause_modal.visible = false
	if settings_modal:
		settings_modal.visible = false

func open_settings() -> void:
	play_ui_sound()
	if pause_modal:
		pause_modal.visible = false
	if settings_modal:
		settings_modal.visible = true

func close_settings() -> void:
	play_ui_sound()
	if settings_modal:
		settings_modal.visible = false
	if pause_modal:
		pause_modal.visible = true

func return_to_main_menu() -> void:
	play_ui_sound()
	get_tree().paused = false
	if pause_modal:
		pause_modal.visible = false
	if settings_modal:
		settings_modal.visible = false
	get_tree().reload_current_scene()

func _on_master_volume_changed(val: float) -> void:
	var bus_idx = AudioServer.get_bus_index("Master")
	if bus_idx != -1:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(val, 0.001)))

func _on_ambience_volume_changed(val: float) -> void:
	var camp = get_parent()
	if camp and camp.has_node("AudioNight"):
		var night_audio = camp.get_node("AudioNight") as AudioStreamPlayer
		if night_audio:
			night_audio.volume_db = linear_to_db(maxf(val, 0.001)) - 8.0

func toggle_quest_menu() -> void:
	play_ui_sound()
	if not quest_modal.visible:
		refresh_quest_list()
	quest_modal.visible = not quest_modal.visible

func refresh_quest_list() -> void:
	if not quest_list_label or not has_node("/root/ReflectionState"):
		return
	var quests = get_node("/root/ReflectionState").quests
	var txt = ""
	for q in quests:
		var status = "[x] " if q["completed"] else "[ ] "
		txt += "%s%s\n   %s\n\n" % [status, q["title"], q["desc"]]
	quest_list_label.text = txt

func open_journal() -> void:
	play_ui_sound()
	if not journal_text_label or not has_node("/root/ReflectionState"):
		return
	var entries = get_node("/root/ReflectionState").journal_entries
	var txt = ""
	for e in entries:
		txt += "--- %s: %s ---\n%s\n(Harmony +%d)\n\n" % [e["time"], e["title"], e["content"], e["harmony_gain"]]
	journal_text_label.text = txt
	journal_modal.visible = true
	get_node("/root/ReflectionState").complete_quest("check_journal")

func trigger_rest() -> void:
	rest_fade.visible = true
	rest_fade.color = Color(0, 0, 0, 0)
	var tw = create_tween()
	tw.tween_property(rest_fade, "color", Color(0.04, 0.04, 0.08, 0.95), 1.0)
	tw.tween_interval(0.8)
	tw.tween_callback(func():
		if has_node("/root/ReflectionState"):
			get_node("/root/ReflectionState").complete_quest("rest_tent")
			get_node("/root/ReflectionState").add_harmony(100.0)
			play_chime_sound()
	)
	tw.tween_property(rest_fade, "color", Color(0, 0, 0, 0), 1.0)
	tw.tween_callback(func():
		rest_fade.visible = false
	)

func setup_dpad() -> void:
	var dpad_root = $HUD/VirtualDPad
	if not dpad_root:
		return
	var btn_up = dpad_root.get_node_or_null("BtnUp")
	var btn_down = dpad_root.get_node_or_null("BtnDown")
	var btn_left = dpad_root.get_node_or_null("BtnLeft")
	var btn_right = dpad_root.get_node_or_null("BtnRight")
	
	if btn_up:
		btn_up.button_down.connect(func(): dpad_direction.emit(Vector2.UP))
		btn_up.button_up.connect(func(): dpad_direction.emit(Vector2.ZERO))
	if btn_down:
		btn_down.button_down.connect(func(): dpad_direction.emit(Vector2.DOWN))
		btn_down.button_up.connect(func(): dpad_direction.emit(Vector2.ZERO))
	if btn_left:
		btn_left.button_down.connect(func(): dpad_direction.emit(Vector2.LEFT))
		btn_left.button_up.connect(func(): dpad_direction.emit(Vector2.ZERO))
	if btn_right:
		btn_right.button_down.connect(func(): dpad_direction.emit(Vector2.RIGHT))
		btn_right.button_up.connect(func(): dpad_direction.emit(Vector2.ZERO))

func play_ui_sound() -> void:
	if audio_ui:
		audio_ui.pitch_scale = randf_range(0.95, 1.05)
		audio_ui.play()

func play_chime_sound() -> void:
	if audio_chime:
		audio_chime.play()
