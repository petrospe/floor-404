extends Node
## Keep display shortcuts available on the title screen and in paused scenes.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var enter: bool = event.keycode in [KEY_ENTER, KEY_KP_ENTER]
	if event.keycode != KEY_F11 and not (enter and event.alt_pressed):
		return
	var window := get_window()
	window.set_input_as_handled()
	if window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		window.mode = Window.MODE_WINDOWED
	else:
		window.mode = Window.MODE_FULLSCREEN
