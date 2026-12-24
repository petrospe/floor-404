extends Node
## Keep display shortcuts available on the title screen and in paused scenes.

const GRAPHICS_FILE := "user://graphics.cfg"
const PRESETS := ["High", "Medium", "Low"]
const SCALES := [1.0, 0.8, 0.65]
var quality := 0
var _atlas_size: int
var _closing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	_atlas_size = get_window().positional_shadow_atlas_size
	var config := ConfigFile.new()
	if config.load(GRAPHICS_FILE) == OK:
		quality = maxi(0, PRESETS.find(config.get_value("graphics", "quality", "High")))
	_apply_quality()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit()


func request_quit() -> void:
	if _closing:
		return
	_closing = true
	# Finish close notifications (including GameState's save) before unloading.
	_finish_quit.call_deferred()


func _finish_quit() -> void:
	var tree := get_tree()
	tree.unload_current_scene()
	# Drain queued frees and buffered rendering work even when minimized.
	for frame in 5:
		await tree.process_frame
	tree.quit()


func select_quality(index: int) -> void:
	if index < 0 or index >= PRESETS.size():
		return
	quality = index
	_apply_quality()
	var config := ConfigFile.new()
	config.set_value("graphics", "quality", PRESETS[index])
	if config.save(GRAPHICS_FILE) != OK:
		push_warning("Could not save graphics settings")


func _apply_quality() -> void:
	var window := get_window()
	window.scaling_3d_scale = SCALES[quality]
	window.positional_shadow_atlas_size = _atlas_size >> quality
	var filter := int(ProjectSettings.get_setting("rendering/lights_and_shadows/positional_shadow/soft_shadow_filter_quality", 2))
	if quality > 0:
		filter = 2 - quality
	RenderingServer.positional_soft_shadow_filter_set_quality(filter)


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
