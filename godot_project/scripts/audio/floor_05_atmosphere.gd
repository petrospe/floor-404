extends Node
## Floor 5. Corporate rooms stay quiet. Service rooms carry the mechanical beds.
## The drone is a development stand-in, not the final score.

const BEDS := preload("res://scripts/audio/audio_beds.gd")

const FADE := 8.0

var _host: Node
var _hvac: AudioStreamPlayer
var _electric: AudioStreamPlayer
var _hvac_db := -36.0
var _electric_db := -48.0
var _music_target := -80.0
var _profiles: Array[Dictionary] = []


func _ready() -> void:
	name = "FloorAtmosphere"
	_host = get_node_or_null(^"/root/Atmosphere")
	if _host != null and _host.has_method(&"claim"):
		_host.call(&"claim", "F05")
	_hvac = _bed("Hvac", BEDS.hvac(), _hvac_db)
	_electric = _bed("Electric", BEDS.electric(), _electric_db)
	_place_sources()
	_apply_zone(0.0)


func _exit_tree() -> void:
	if _host != null and is_instance_valid(_host) and _host.has_method(&"release"):
		_host.call(&"release", "F05")


func _process(delta: float) -> void:
	_apply_zone(delta)


func _apply_zone(delta: float) -> void:
	var where := _player_flat()
	var hvac := -36.0
	var electric := -48.0
	var music := -80.0
	if where.x < 10000.0 and _profiles.size() >= 2:
		var blend := _blend(where)
		hvac = blend.x
		electric = blend.y
		music = blend.z
	if delta <= 0.0:
		_hvac_db = hvac
		_electric_db = electric
		_music_target = music
	else:
		_hvac_db = move_toward(_hvac_db, hvac, delta * FADE)
		_electric_db = move_toward(_electric_db, electric, delta * FADE)
		_music_target = move_toward(_music_target, music, delta * FADE)
	_hvac.volume_db = _hvac_db
	_electric.volume_db = _electric_db
	if _host != null and is_instance_valid(_host) and _host.has_method(&"set_music_db"):
		_host.call(&"set_music_db", _music_target)


func _player_flat() -> Vector2:
	var player := get_tree().get_first_node_in_group(&"player") as Node3D
	if player == null:
		return Vector2(100000.0, 0.0)
	return Vector2(player.global_position.x, player.global_position.z)


func _blend(where: Vector2) -> Vector3:
	var best := 0
	var second := 1
	var best_d := 100000.0
	var second_d := 100000.0
	for i in _profiles.size():
		var at: Vector2 = _profiles[i]["at"]
		var dist := where.distance_to(at)
		if dist < best_d:
			second = best
			second_d = best_d
			best = i
			best_d = dist
		elif dist < second_d:
			second = i
			second_d = dist
	var wa := 1.0 / (best_d * best_d + 24.0)
	var wb := 1.0 / (second_d * second_d + 24.0)
	var sum := wa + wb
	var a: Dictionary = _profiles[best]
	var b: Dictionary = _profiles[second]
	return Vector3(
		(float(a["hvac"]) * wa + float(b["hvac"]) * wb) / sum,
		(float(a["electric"]) * wa + float(b["electric"]) * wb) / sum,
		(float(a["music"]) * wa + float(b["music"]) * wb) / sum
	)


func _place_sources() -> void:
	_anchor(Vector2(22.0, 8.0), -38.0, -50.0, -80.0)
	_anchor(Vector2(22.0, 28.0), -36.0, -50.0, -80.0)
	_anchor(Vector2(22.0, 50.0), -38.0, -50.0, -80.0)
	_anchor(Vector2(6.0, 28.0), -30.0, -34.0, -80.0)
	_anchor(Vector2(2.0, 58.0), -44.0, -54.0, -80.0)
	_source("DownPanelHum", Vector3(18.0, 1.5, 10.5), BEDS.electric(), -24.0, 2.0, 7.0)
	_anchor(Vector2(18.0, 10.5), -34.0, -28.0, -80.0)
	_source("ServiceHum", Vector3(2.2, 1.6, 14.0), BEDS.electric(), -22.0, 2.2, 8.0)
	_anchor(Vector2(2.2, 14.0), -32.0, -26.0, -78.0)
	_source("MechBay", Vector3(2.2, 1.5, 18.2), BEDS.machine(), -20.0, 2.4, 9.0)
	_anchor(Vector2(2.2, 18.2), -28.0, -24.0, -74.0)
	_source("StairHush", Vector3(2.0, 3.2, 57.0), BEDS.fan(), -32.0, 2.0, 6.0)


func _anchor(at: Vector2, hvac: float, electric: float, music: float) -> void:
	_profiles.append({"at": at, "hvac": hvac, "electric": electric, "music": music})


func _source(label: String, at: Vector3, stream: AudioStream, db: float, unit: float, reach: float) -> void:
	var player := AudioStreamPlayer3D.new()
	player.name = label
	player.position = at
	player.bus = &"Electrical" if stream == BEDS.electric() else _ambience_bus()
	player.stream = stream
	player.volume_db = db
	player.unit_size = unit
	player.max_distance = reach
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.panning_strength = 0.5
	add_child(player)
	player.play()


func _bed(label: String, stream: AudioStream, db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = label
	player.bus = &"Electrical" if stream == BEDS.electric() else _ambience_bus()
	player.stream = stream
	player.volume_db = db
	add_child(player)
	player.play()
	return player


func _ambience_bus() -> StringName:
	if AudioServer.get_bus_index("Ambience") >= 0:
		return &"Ambience"
	return &"Master"
