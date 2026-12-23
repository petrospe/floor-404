extends SceneTree
## Run with a real display and isolated APPDATA. Never start a game session.

func _initialize() -> void:
	run.call_deferred()


func tap(code: Key, alt := false, repeat := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.alt_pressed = alt
	event.pressed = true
	event.echo = repeat
	root.push_input(event)
	event.pressed = false
	event.echo = false
	root.push_input(event)
	for i in 5:
		await process_frame


func run() -> void:
	if DisplayServer.get_name() == "headless" or not OS.get_user_data_dir().replace("\\", "/").begins_with(OS.get_environment("F404_TEST").replace("\\", "/") + "/Godot/"):
		quit(2)
		return
	change_scene_to_file("res://scenes/title.tscn")
	for i in 10:
		await process_frame
	var modes := [root.mode]
	print("Startup ", root.size, " screen ", DisplayServer.screen_get_size(root.current_screen))
	await tap(KEY_F11)
	modes.append(root.mode)
	await tap(KEY_F11, false, true)
	modes.append(root.mode)
	paused = true
	await tap(KEY_ENTER, true)
	modes.append(root.mode)
	paused = false
	await tap(KEY_ENTER)
	modes.append(root.mode)
	await tap(KEY_ENTER, true)
	modes.append(root.mode)
	await tap(KEY_F11)
	modes.append(root.mode)
	print("Window modes ", modes)
	quit(0 if modes == [3, 0, 0, 3, 3, 0, 3] else 1)
