extends Node

signal harmony_changed(new_val: float, max_val: float)
signal quest_updated(quest_id: String, completed: bool)
signal reflection_added(entry: Dictionary)

var harmony: float = 45.0
var max_harmony: float = 100.0

var quests: Array[Dictionary] = [
	{
		"id": "sit_fire",
		"title": "Sit by the Campfire",
		"desc": "Take a seat on the camp log and relax.",
		"completed": false
	},
	{
		"id": "talk_lumi",
		"title": "Reflect with Lumi",
		"desc": "Talk with Lumi about how you are feeling.",
		"completed": false
	},
	{
		"id": "warm_hands",
		"title": "Warm Your Hands",
		"desc": "Feel the soothing heat of the campfire flames.",
		"completed": false
	},
	{
		"id": "check_journal",
		"title": "Open Reflection Journal",
		"desc": "Inspect the study table and read past reflections.",
		"completed": false
	},
	{
		"id": "rest_tent",
		"title": "Rest in the Tent",
		"desc": "Recharge your energy in the camp tent.",
		"completed": false
	}
]

var journal_entries: Array[Dictionary] = [
	{
		"time": "Evening Dusk",
		"title": "Arrival at Reflection Camp",
		"content": "The whispering trees and dancing flames welcome me. The distant portal glows with quiet mystery.",
		"harmony_gain": 10
	}
]

func _ready() -> void:
	pass

func add_harmony(amount: float) -> void:
	var prev = harmony
	harmony = clampf(harmony + amount, 0.0, max_harmony)
	if prev != harmony:
		harmony_changed.emit(harmony, max_harmony)

func complete_quest(quest_id: String) -> void:
	for q in quests:
		if q["id"] == quest_id and not q["completed"]:
			q["completed"] = true
			add_harmony(15.0)
			quest_updated.emit(quest_id, true)
			break

func add_journal_entry(title: String, content: String, gain: float = 10.0) -> void:
	var entry = {
		"time": "Night Sky",
		"title": title,
		"content": content,
		"harmony_gain": int(gain)
	}
	journal_entries.append(entry)
	add_harmony(gain)
	reflection_added.emit(entry)
