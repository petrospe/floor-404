extends Node

const BEDS := preload("res://scripts/audio/audio_beds.gd")
## Floor 3. Quieter than Floor 4: the music bed stays silent in ordinary
## rooms, and electrical hum is a few closets rather than a constant wash.
## The drone is still a development stand-in, not the final score.

const FADE := 10.0

var _host: Node
var _hvac: AudioStreamPlayer
var _electric: AudioStreamPlayer
var _hvac_db := -38.0
var _electric_db := -52.0
var _music_target := -80.0
var _profiles: Array[Dictionary] = []


func _ready() -> void:
	name = "FloorAtmosphere"
	_host = get_node_or_null(^"/root/Atmosphere")
	if _host != null and _host.has_method(&"claim"):
		_host.call(&"claim", "F03")
	_hvac = _bed("Hvac", BEDS.hvac(), _hvac_db)
	_electric = _bed("Electric", BEDS.electric(), _electric_db)
	_place_sources()
	_apply_zone(0.0)


func _exit_tree() -> void:
	if _host != null and is_instance_valid(_host) and _host.has_method(&"release"):
		_host.call(&"release", "F03")


func _process(delta: float) -> void:
	_apply_zone(delta)


func _apply_zone(delta: float) -> void:
	var where := _player_flat()
	var hvac := -38.0
	var electric := -52.0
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
	var level := get_parent()
	if level == null:
		return
	_quiet_anchor("Continue", Vector2(66.0, 34.0))
	_quiet_anchor("FromF04", Vector2(82.0, 78.0))
	_quiet_anchor("FromF02", Vector2(34.0, 6.0))
	var panels := _group(level, &"electrical_panel")
	for i in panels.size():
		var at := panels[i].global_position
		_source("PanelHum%d" % i, at + Vector3(0.0, 1.2, 0.0), BEDS.electric(), -22.0, 2.0, 7.0)
		_profiles.append({
			"at": Vector2(at.x, at.z),
			"hvac": -36.0,
			"electric": -26.0,
			"music": -80.0,
		})
	var utility := _mid_screen(level)
	if utility != null:
		var at := utility.global_position
		_source("UtilityHum", at + Vector3(0.0, 1.3, 0.0), BEDS.machine(), -28.0, 2.6, 8.0)
		_profiles.append({
			"at": Vector2(at.x, at.z),
			"hvac": -36.0,
			"electric": -42.0,
			"music": -80.0,
		})
	var racks := _assets(level, "server_rack.glb")
	if not racks.is_empty():
		var sum := Vector3.ZERO
		for rack in racks:
			sum += rack.global_position
		var center := sum / float(racks.size())
		_source("ServerBay", center + Vector3(0.0, 1.3, 0.0), BEDS.machine(), -24.0, 2.6, 9.0)
		_profiles.append({
			"at": Vector2(center.x, center.z),
			"hvac": -32.0,
			"electric": -30.0,
			"music": -72.0,
		})
	var vent := _farthest(level, "DeskScreen")
	if vent != null:
		_source("DistantVent", vent.global_position + Vector3(0.0, 1.6, 0.0), BEDS.fan(), -28.0, 4.0, 14.0)
		_profiles.append({
			"at": Vector2(vent.global_position.x, vent.global_position.z),
			"hvac": -30.0,
			"electric": -46.0,
			"music": -58.0,
		})
	var mid := _nearest_dist(level, "BreakTable", 22.0)
	if mid != null:
		_source("BreakVent", mid.global_position + Vector3(0.0, 1.5, 0.0), BEDS.fan(), -30.0, 3.5, 11.0)
		_profiles.append({
			"at": Vector2(mid.global_position.x, mid.global_position.z),
			"hvac": -40.0,
			"electric": -50.0,
			"music": -80.0,
		})


func _quiet_anchor(label: String, at: Vector2) -> void:
	_profiles.append({"id": label, "at": at, "hvac": -40.0, "electric": -52.0, "music": -80.0})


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
	player.panning_strength = 0.55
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


func _group(root: Node, group_name: StringName) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for node in root.find_children("*", "", true, false):
		if node is Node3D and node.is_in_group(group_name):
			found.append(node as Node3D)
	return found


func _assets(root: Node, file_name: String) -> Array[Node3D]:
	var found: Array[Node3D] = []
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and (node as Node3D).has_meta("asset") and str((node as Node3D).get_meta("asset")) == file_name:
			found.append(node as Node3D)
		for child in node.get_children():
			pending.append(child)
	return found


func _mid_screen(root: Node) -> Node3D:
	var best: Node3D = null
	var best_score := 9999.0
	for node in _named(root, "DeskScreen"):
		var dist := _arrival(node)
		if dist < 24.0 or dist > 46.0:
			continue
		var score := absf(dist - 34.0)
		if score < best_score:
			best_score = score
			best = node
	return best


func _farthest(root: Node, prefix: String) -> Node3D:
	var best: Node3D = null
	var best_d := -1.0
	for node in _named(root, prefix):
		var dist := _arrival(node)
		if dist > best_d:
			best_d = dist
			best = node
	return best


func _nearest_dist(root: Node, prefix: String, want: float) -> Node3D:
	var best: Node3D = null
	var best_d := 9999.0
	for node in _named(root, prefix):
		var dist := absf(_arrival(node) - want)
		if dist < best_d:
			best_d = dist
			best = node
	return best


func _named(root: Node, prefix: String) -> Array[Node3D]:
	var found: Array[Node3D] = []
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and String(node.name).begins_with(prefix):
			found.append(node as Node3D)
		for child in node.get_children():
			pending.append(child)
	return found


func _arrival(node: Node3D) -> float:
	var flat := Vector2(node.global_position.x, node.global_position.z)
	var best := 9999.0
	for mark in [Vector2(66.0, 34.0), Vector2(82.0, 78.0), Vector2(34.0, 6.0)]:
		best = minf(best, flat.distance_to(mark))
	return best
