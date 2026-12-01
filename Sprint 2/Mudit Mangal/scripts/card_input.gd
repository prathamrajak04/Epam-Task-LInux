extends Node
## Helper node that captures 1 and 2 keys for question cards.

var on_key_1: Callable
var on_key_2: Callable

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_1 or event.keycode == KEY_1:
			if on_key_1.is_valid():
				on_key_1.call()
				get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_2 or event.keycode == KEY_2:
			if on_key_2.is_valid():
				on_key_2.call()
				get_viewport().set_input_as_handled()
