extends AudioStreamPlayer3D
## One line for the desk. A completed call stays quiet until the player steps away.
const RING := preload("res://audio/reception_ring.wav")
const ANSWER := preload("res://audio/reception_answer.wav")
const RANGE := 1.0
var phones: Array[Node3D] = []
var active: Node3D
var prompt := Label.new()
var answered := false
signal lobby_reached
var closing_call := false
var waiting_for_lobby := false


func ring_middle() -> void:
	stop()
	active = phones[1]
	answered = false
	closing_call = true
	waiting_for_lobby = true
	prompt.hide()
	global_position = active.global_position + Vector3.UP*0.08
	stream = RING
	attenuation_model = ATTENUATION_DISABLED
	max_distance = 110.0
	volume_db = -8.0
	play()


func _restore_range() -> void:
	closing_call = false
	attenuation_model = ATTENUATION_INVERSE_DISTANCE
	max_distance = 6.0


func _ready() -> void:
	bus = &"SFX"
	unit_size = 1.4
	max_distance = 6.0
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(prompt)
	prompt.text = "E  —  Answer phone"
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.position.y -= 90
	prompt.add_theme_constant_override("outline_size", 6)
	prompt.hide()
	finished.connect(_on_finished)


func _near(player: Node3D, phone: Node3D) -> bool:
	var offset := player.global_position - phone.global_position
	return Vector2(offset.x, offset.z).length_squared() < RANGE * RANGE


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player:
		return
	if closing_call:
		if waiting_for_lobby and player.global_position.distance_to(global_position) < 10.0:
			waiting_for_lobby = false
			lobby_reached.emit()
		prompt.visible = _near(player, active) and not player.is_input_suspended()
		return
	if answered and playing:
		return
	if active and not _near(player, active):
		stop()
		active = null
		answered = false
	if not active:
		for phone in phones:
			if _near(player, phone):
				active = phone
				global_position = phone.global_position + Vector3.UP * 0.08
				stream = RING
				volume_db = -4.0
				play()
				break
	prompt.visible = active != null and not answered and not player.is_input_suspended()


func _input(event: InputEvent) -> void:
	if not active or answered or not prompt.visible:
		return
	var use := InputMap.has_action(&"interact") and event.is_action_pressed(&"interact")
	if not use and not (event is InputEventKey and event.keycode == KEY_E and event.pressed and not event.echo):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player or player.is_input_suspended() or not _near(player, active):
		return
	get_viewport().set_input_as_handled()
	if closing_call:
		if not GameState.set_flag("f07_line02"):
			prompt.text = "Save failed. Press E to retry."
			return
		GameState.elevator_activated.emit("F07_UP")
	answered = true
	prompt.hide()
	stop()
	if closing_call:
		_restore_range()
	_play_answer()


func _play_answer() -> void:
	_play_clip(preload("res://audio/out_of_service_europe_105771.mp3"))


func _play_clip(clip: AudioStream) -> void:
	stream = clip
	volume_db = -11.0
	play()


func _on_finished() -> void:
	if active and not answered:
		play()


func _exit_tree() -> void:
	stop()
