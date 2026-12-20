extends Node

const BEDS := preload("res://scripts/audio/audio_beds.gd")
## Shared buses and the single music bed.
## Spatial loops belong to the floor scene, so a floor change removes them.

var active_floor := ""
var _rain := AudioStreamPlayer3D.new()
var _music: AudioStreamPlayer
var _music_db := -80.0
var _music_target := -80.0


func _ready() -> void:
	_ensure_buses()
	_rain.name = "WindowRain"
	_rain.stream = preload("res://audio/window_rain.wav")
	_rain.bus = _bus("Ambience")
	_rain.volume_db = -10.0
	_rain.max_distance = 5.0
	_rain.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	add_child(_rain)
	_music = AudioStreamPlayer.new()
	_music.name = "MusicBed"
	_music.bus = _bus("Music")
	_music.stream = BEDS.drone()
	_music.volume_db = -80.0
	add_child(_music)


func claim(floor_id: String) -> void:
	active_floor = floor_id
	if not _music.playing:
		_music.play()


func release(floor_id: String) -> void:
	if active_floor != floor_id:
		return
	active_floor = ""
	_rain.stop()
	_music_target = -80.0


func set_music_db(db: float) -> void:
	_music_target = db if active_floor != "" else -80.0


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and active_floor in ["F03", "F04", "F05", "F06"]:
		_update_rain(camera.global_position)
	elif _rain.playing:
		_rain.stop()
	var goal := _music_target if active_floor != "" else -80.0
	_music_db = move_toward(_music_db, goal, delta * 9.0)
	_music.volume_db = _music_db
	if active_floor == "" and _music_db <= -79.0 and _music.playing:
		_music.stop()


func _update_rain(listener: Vector3) -> void:
	# One voice for the entire facade. WindowWall spans local X from 0 to 4 m.
	var nearest := _rain.max_distance * _rain.max_distance
	var point := Vector3.ZERO
	for window: Node3D in get_tree().get_nodes_in_group("rain_windows"):
		var x := clampf(window.to_local(listener).x, 0.0, 4.0)
		var at := window.to_global(Vector3(x, 1.6, 0.0))
		var distance := listener.distance_squared_to(at)
		if distance < nearest:
			nearest = distance
			point = at
	if nearest >= _rain.max_distance * _rain.max_distance:
		if _rain.playing:
			_rain.stop()
		return
	_rain.global_position = point
	if not _rain.playing:
		# Keep the storm's phase when returning to the glass.
		_rain.play(fposmod(Time.get_ticks_msec() * 0.001, _rain.stream.get_length()))


func _ensure_buses() -> void:
	for bus_name in ["Music", "Ambience", "SFX", "Electrical"]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, &"Master")


func _bus(bus_name: String) -> StringName:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return StringName(bus_name)
	return &"Master"
