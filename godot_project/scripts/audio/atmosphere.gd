extends Node

const BEDS := preload("res://scripts/audio/audio_beds.gd")
## Shared buses and the single music bed.
## Spatial loops belong to the floor scene, so a floor change removes them.

var active_floor := ""
var _music: AudioStreamPlayer
var _music_db := -80.0
var _music_target := -80.0


func _ready() -> void:
	_ensure_buses()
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
	_music_target = -80.0


func set_music_db(db: float) -> void:
	_music_target = db if active_floor != "" else -80.0


func _process(delta: float) -> void:
	var goal := _music_target if active_floor != "" else -80.0
	_music_db = move_toward(_music_db, goal, delta * 9.0)
	_music.volume_db = _music_db
	if active_floor == "" and _music_db <= -79.0 and _music.playing:
		_music.stop()


func _ensure_buses() -> void:
	for bus_name in ["Music", "Ambience", "SFX"]:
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
