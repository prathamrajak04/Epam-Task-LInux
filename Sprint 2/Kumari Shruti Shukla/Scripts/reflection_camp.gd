@tool
extends Node2D

@onready var player = get_node_or_null("Player") if has_node("Player") else get_node_or_null("Characters/Player")
@onready var lumi = get_node_or_null("Lumi") if has_node("Lumi") else get_node_or_null("Characters/Lumi")
@onready var campfire = get_node_or_null("Campfire") if has_node("Campfire") else get_node_or_null("Props/Campfire")
@onready var camp_log = get_node_or_null("CampLog") if has_node("CampLog") else get_node_or_null("Props/CampLog")
@onready var camp_table = get_node_or_null("CampTable") if has_node("CampTable") else get_node_or_null("Props/CampTable")
@onready var tent = get_node_or_null("Tent") if has_node("Tent") else get_node_or_null("Props/Tent")
@onready var portal = get_node_or_null("Portal") if has_node("Portal") else get_node_or_null("Props/Portal")
@onready var ui = $UI
@onready var audio_night = $AudioNight

func _ready() -> void:
	# Give Lumi player reference for intelligent companion AI
	if lumi and player:
		lumi.set_player_reference(player)
		
	# Connect player interaction signal
	if player:
		player.interacted_with.connect(_on_player_interacted)
		
	# Connect props signals
	if campfire:
		campfire.campfire_warmed.connect(_on_campfire_warmed)
	if camp_log:
		camp_log.prop_interacted.connect(_on_prop_interacted)
	if camp_table:
		camp_table.prop_interacted.connect(_on_prop_interacted)
	if tent:
		tent.prop_interacted.connect(_on_prop_interacted)
	if portal:
		portal.prop_interacted.connect(_on_prop_interacted)
	if lumi:
		lumi.talk_requested.connect(_on_lumi_talk_requested)
		
	# Connect UI signals
	if ui:
		ui.option_selected.connect(_on_dialogue_option_selected)
		ui.dialogue_finished.connect(_on_dialogue_finished)
		ui.dpad_direction.connect(_on_dpad_direction)
		
	# Start night ambient audio
	if audio_night and not audio_night.playing:
		audio_night.play()

func _on_player_interacted(target_id: String) -> void:
	match target_id:
		"lumi":
			_on_lumi_talk_requested()
		"campfire":
			if campfire:
				campfire.trigger_interaction()
		"log":
			if player:
				player.sit_on_log()
		"table":
			if ui:
				ui.open_journal()
		"tent":
			if ui:
				ui.trigger_rest()
		"portal":
			if lumi:
				lumi.play_reaction("sparkle", 3.0)
			if has_node("/root/ReflectionState"):
				get_node("/root/ReflectionState").add_harmony(15.0)
			if ui:
				ui.play_chime_sound()

func _on_prop_interacted(prop_id: String) -> void:
	_on_player_interacted(prop_id)

func _on_lumi_talk_requested() -> void:
	if ui:
		if ui.is_dialogue_open:
			return
		ui.open_dialogue("start")
	if lumi:
		lumi.play_reaction("wave", 2.0)
	if player:
		if player.current_state != player.State.SITTING_LOG and player.current_state != player.State.SITTING_GROUND:
			player.play_talk_gesture()

func _on_campfire_warmed() -> void:
	if lumi:
		lumi.play_reaction("wave", 1.5)
	if ui:
		ui.play_chime_sound()

func _on_dialogue_option_selected(option_id: String) -> void:
	if not lumi:
		return
	if option_id in ["noticed_fire", "feeling_hurried"]:
		lumi.play_reaction("cheer", 2.5)
	elif option_id in ["noticed_stars", "feeling_peaceful"]:
		lumi.play_reaction("sparkle", 2.5)
	elif option_id in ["sit_here", "other"]:
		lumi.play_reaction("wave", 2.0)

func _on_dialogue_finished() -> void:
	if player:
		if player.current_state == player.State.TALKING:
			player.stop_talking()
		player.update_prompt_display()

func _on_dpad_direction(_dir: Vector2) -> void:
	pass
