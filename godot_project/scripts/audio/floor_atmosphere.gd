extends Node

const BEDS := preload("res://scripts/audio/audio_beds.gd")
## Floor 4 zones. One HVAC bed, one electrical bed, and a few grouped
## spatial sources. Freed with the floor, so nothing follows the player
## onto Floor 3 or Floor 5.

const FADE := 14.0

var _host: Node
var _hvac: AudioStreamPlayer
var _electric: AudioStreamPlayer
var _hvac_db := -30.0
var _electric_db := -42.0
var _hvac_target := -30.0
var _electric_target := -42.0
var _music_target := -80.0


func _ready() -> void:
	name = "FloorAtmosphere"
	_host = get_node_or_null(^"/root/Atmosphere")
	if _host != null and _host.has_method(&"claim"):
		_host.call(&"claim", "F04")
	_hvac = _bed("Hvac", BEDS.hvac(), _hvac_db)
	_electric = _bed("Electric", BEDS.electric(), _electric_db)
	_place_sources()
	_apply_zone(0.0)


func _exit_tree() -> void:
	if _host != null and is_instance_valid(_host) and _host.has_method(&"release"):
		_host.call(&"release", "F04")


func _process(delta: float) -> void:
	_apply_zone(delta)


func _apply_zone(delta: float) -> void:
	var where := _player_flat()
	var hvac := -30.0
	var electric := -42.0
	var music := -80.0
	if where.x < 10000.0:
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
	for i in _profiles().size():
		var profile: Dictionary = _profiles()[i]
		var at: Vector2 = profile["at"]
		var dist := where.distance_to(at)
		if dist < best_d:
			second = best
			second_d = best_d
			best = i
			best_d = dist
		elif dist < second_d:
			second = i
			second_d = dist
	var wa := 1.0 / (best_d * best_d + 16.0)
	var wb := 1.0 / (second_d * second_d + 16.0)
	var sum := wa + wb
	var a: Dictionary = _profiles()[best]
	var b: Dictionary = _profiles()[second]
	return Vector3(
		(float(a["hvac"]) * wa + float(b["hvac"]) * wb) / sum,
		(float(a["electric"]) * wa + float(b["electric"]) * wb) / sum,
		(float(a["music"]) * wa + float(b["music"]) * wb) / sum
	)


func _profiles() -> Array[Dictionary]:
	return [
		{"id": "office", "at": Vector2(8.0, 4.0), "hvac": -30.0, "electric": -44.0, "music": -80.0},
		{"id": "south_corridor", "at": Vector2(2.0, 8.0), "hvac": -24.0, "electric": -36.0, "music": -34.0},
		{"id": "cubicles", "at": Vector2(14.0, 47.0), "hvac": -26.0, "electric": -30.0, "music": -32.0},
		{"id": "meeting", "at": Vector2(12.0, 134.0), "hvac": -34.0, "electric": -48.0, "music": -42.0},
		{"id": "server", "at": Vector2(-21.0, 101.0), "hvac": -22.0, "electric": -16.0, "music": -46.0},
		{"id": "electrical", "at": Vector2(-2.0, 22.0), "hvac": -28.0, "electric": -18.0, "music": -40.0},
		{"id": "electrical_north", "at": Vector2(26.0, 90.0), "hvac": -28.0, "electric": -18.0, "music": -40.0},
		{"id": "elevator_south", "at": Vector2(24.0, 10.0), "hvac": -24.0, "electric": -26.0, "music": -34.0},
		{"id": "elevator_north", "at": Vector2(-20.0, 202.0), "hvac": -24.0, "electric": -26.0, "music": -34.0},
		{"id": "remote", "at": Vector2(2.0, 170.0), "hvac": -28.0, "electric": -38.0, "music": -28.0},
		{"id": "cubicles_north", "at": Vector2(24.0, 184.0), "hvac": -26.0, "electric": -30.0, "music": -32.0},
	]


func _place_sources() -> void:
	_source("CubicleBay", Vector3(14.0, 1.2, 47.0), BEDS.fan(), -24.0, 5.0, 16.0)
	_source("CubicleNorth", Vector3(24.0, 1.2, 184.0), BEDS.fan(), -24.0, 5.0, 16.0)
	_source("ServerRacks", Vector3(-21.2, 1.4, 101.0), BEDS.machine(), -16.0, 3.0, 11.0)
	_source("PanelCloset", Vector3(-1.6, 1.3, 21.8), BEDS.electric(), -18.0, 2.2, 8.0)
	_source("PanelNorth", Vector3(26.2, 1.3, 89.6), BEDS.electric(), -18.0, 2.2, 8.0)
	_source("ElevatorSouth", Vector3(24.2, 1.6, 10.0), BEDS.machine(), -20.0, 2.8, 10.0)
	_source("ElevatorNorth", Vector3(-20.4, 1.6, 202.0), BEDS.machine(), -20.0, 2.8, 10.0)
	_source("RemoteHall", Vector3(2.0, 1.6, 214.0), BEDS.machine(), -26.0, 4.0, 18.0)


func _bed(label: String, stream: AudioStream, db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = label
	player.bus = &"Electrical" if stream == BEDS.electric() else _ambience_bus()
	player.stream = stream
	player.volume_db = db
	add_child(player)
	player.play()
	return player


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
	player.panning_strength = 0.65
	add_child(player)
	player.play()


func _ambience_bus() -> StringName:
	if AudioServer.get_bus_index("Ambience") >= 0:
		return &"Ambience"
	return &"Master"
