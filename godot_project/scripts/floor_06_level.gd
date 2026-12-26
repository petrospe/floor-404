extends "res://scripts/standard_floor.gd"
## Technical Services. The plan owns the walkable cells and shared edges.
const PLAN := preload("res://scenes/floors/floor_06_plan.json")
const LIGHT := preload("res://scenes/modular/light_panel.tscn")
const FIRE := preload("res://scripts/sealed_fire_door.gd")


var office_lights: Array[OmniLight3D] = []
var hall_cutoff: Array[OmniLight3D] = []
var shaft_lamps: Array[OmniLight3D] = []
var record_doors: Array[Door] = []



var _calls := preload("res://scripts/office_calls.gd").new()

class SealedDoors extends ElevatorDoors:
	const BEDS := preload("res://scripts/audio/audio_beds.gd")

	func _sound(id: String, clip: AudioStream, db: float, reach: float) -> AudioStreamPlayer3D:
		var source := AudioStreamPlayer3D.new()
		source.name = id
		source.stream = clip
		source.position = Vector3(2,1.3,0.5)
		source.bus = &"Ambience"
		source.volume_db = db
		source.unit_size = 2.5
		source.max_distance = reach
		add_child(source)
		tree_exiting.connect(source.stop)
		return source

	func _knock(source: AudioStreamPlayer3D, interval: Timer) -> void:
		source.pitch_scale = randf_range(0.69,1.08)
		source.play()
		interval.start(randf_range(9.0,19.0))

	func open_first_time() -> void:
		reveal()
		var slide := _sound("DoorImpact", BEDS.shaft_metal(true), -5.0, 30.0)
		slide.bus = &"SFX"
		slide.unit_size = 8.0
		slide.play()
		get_parent()._flicker_shaft()

	func reveal() -> void:
		if _open:
			return
		get_node("ShaftLight").show()
		force_open()
		_close_timer.stop()
		_paint_readout(_hall, "88")
		_set_lamp(true)
		_sound("ShaftAir", BEDS.shaft_air(), -8.0, 8.0).play()
		var knock := _sound("CableKnock", BEDS.shaft_metal(false), -15.0, 9.0)
		var interval := Timer.new()
		interval.one_shot = true
		add_child(interval)
		interval.timeout.connect(_knock.bind(knock,interval))
		interval.start(4.5)

	func _ready() -> void:
		# Keep the landing impassable even after the leaves retract.
		_shape(Vector3(2, 1.2, 0.06), Vector3(1.7, 2.4, 0.12))
		var blink := create_tween().set_loops()
		blink.tween_interval(0.8)
		blink.tween_callback(_set_lamp.bind(false))
		blink.tween_interval(0.8)
		blink.tween_callback(_set_lamp.bind(true))

	func _set_lamp(lit: bool) -> void:
		var lamp := _indicator.material_override as StandardMaterial3D
		lamp.albedo_color = lamp.emission if lit else Color("390909")
		lamp.emission_energy_multiplier = 1.0 if lit else 0.0
		if _open:
			for digit in _hall:
				for segment in digit:
					segment.material_override = _seg_on if lit else _seg_off

	func call_here() -> void:
		# No cabin behind this landing.
		pass


func _ready() -> void:
	_environment(true)
	super._ready()
	preload("res://scripts/service_finish.gd").install(self)
	Atmosphere.claim(floor_id)
	Atmosphere.set_music_db(-28.0)


func _exit_tree() -> void:
	Atmosphere.release(floor_id)


func _spec(_id: String) -> Dictionary:
	var plan: Dictionary = PLAN.data
	var rooms := {}
	var carpet := []
	for room in plan.rooms:
		# Preserve unique partitions while passing service types to the shared installers.
		var use: String = room.id
		match room.name:
			"WC":
				use = "toilet"
			"Mops":
				use = "janitor"
			"Store", "Storage":
				use = "store_" + room.id
			"Testing", "Tools", "Repair", "Air", "Ducts", "Cooling", "Pumps", "Fans", "Motor", "Service":
				use = "mech_" + room.id
			"Backup", "Meters", "UPS", "Fuses", "Switches":
				use = "elec_" + room.id
			_:
				carpet.append(use)
		for point in room.cells:
			rooms["%d,%d" % point] = use
	for point in plan.zones.Hall:
		rooms["%d,%d" % point] = "hall"
	rooms["5,0"] = "up_car"
	var edges := {}
	for group in ["doors", "windows"]:
		for pair in plan[group]:
			var a := Vector2i(pair[0][0], pair[0][1])
			var b := Vector2i(pair[1][0], pair[1][1])
			if a == Vector2i(0, 12) and b == Vector2i(0, 13):
				continue
			var edge := "n" if b.y > a.y else "s"
			if a.x != b.x:
				edge = "e" if b.x > a.x else "w"
			edges[_canon_key(a, edge)] = "door" if group == "doors" else "window"
	edges[_canon_key(Vector2i(5,12), "n")] = "none" # SealedDoors supplies the wall and collision.
	var start := Vector3(2.96, 0.05, 50.6)
	edges[_canon_key(Vector2i(5,0), "n")] = "elevator"
	return {
		"rooms": rooms, "overrides": edges, "floor": CONCRETE, "carpet_rooms": carpet,
		"code":"06", "cars": [{"x":5,"z":0,"edge":"n","id":"F06_UP","lit":7}], "panels": [], "continue_at": start, "continue_yaw": 0.0,
		"arrivals": {
			"FromStair": {"at": start, "yaw": 0.0},
			"FromF07": {"at": Vector3(22, 0.05, 6), "yaw": PI}
		}
	}


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car"):
		return
	var panel := LIGHT.instantiate() as Node3D
	panel.position = Vector3(cell.x * CELL + 2, 2.9 + LIFT, cell.y * CELL + 2)
	var glow := panel.get_node("Glow") as OmniLight3D
	if room == "hall":
		panel.add_to_group(&"corridor_panel")
		if cell.y == 12 and absi(cell.x - 5) <= 1:
			shaft_lamps.append(glow)
	glow.position.y = 2.95 - panel.position.y
	glow.light_color = Color(0.75, 0.85, 0.97)
	glow.light_energy = 0.95 if room == "hall" else 0.68
	glow.omni_range = 6.2
	glow.shadow_enabled = false
	add_child(panel)
	if room.begins_with("R"):
		office_lights.append(glow)
	elif room == "hall" and _cutoff_segment(cell):
		hall_cutoff.append(glow)


# Continuous runs between lit landmarks, including two dark bends.
func _cutoff_segment(cell: Vector2i) -> bool:
	match cell.y:
		12: return cell.x in [3, 4, 5, 7, 8, 9]
		8: return cell.x in [0, 1, 2, 6, 7, 8]
		4: return cell.x in [3, 4, 5, 8, 9, 10]
		1: return cell.x in [0, 1, 2, 7, 8, 9]
		9, 10: return cell.x in [2, 8]
		5, 6: return cell.x == 8
		2, 3: return cell.x == 5
	return false


func _furnish() -> void:
	var steel := _flat(Color("44494d"), 0.45, 0.35)
	var trim := _flat(Color("222629"), 0.55)
	var silver := _flat(Color("999fa2"), 0.32, 0.5)
	var door := FIRE.new()
	door.name = "Floor5Door"
	door.return_to_five = true
	# Match the modular 1.20 x 2.36 opening and 1.44 x 2.50 casing.
	# The wall face is at 51.94 and its skirting projects to 51.90.
	door.position = Vector3(2.96, 1.18, 51.915)
	add_child(door)
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 2.36, 0.06)
	hit.shape = shape
	door.add_child(hit)
	_bit(door, Vector3.ZERO, shape.size, steel)
	_bit(door, Vector3(0, -0.14, -0.063), Vector3(0.94, 0.055, 0.07), silver)
	_bit(door, Vector3(0, 1.25, -0.01), Vector3(1.44, 0.14, 0.1), trim)
	for side in [-1, 1]:
		_bit(door, Vector3(0.66 * side, 0, -0.01), Vector3(0.12, 2.36, 0.1), trim)
	var sign := preload("res://scripts/exit_sign.gd").new()
	sign.name = "StairExitSign"
	sign.position = Vector3(door.position.x, 2.84, 51.94)
	sign.rotation.y = PI
	add_child(sign)
	var sealed := SealedDoors.new()
	sealed.name = "SealedLanding"
	sealed.build("05", -1.0)
	_place_node(sealed, Vector2i(5,12), "n")
	_build_empty_shaft(sealed)
	_equip()
	var aux := get_node("Auxiliary")
	if aux.completed or GameState.has_flag(aux.FLAGS[0]) or GameState.has_flag(aux.FLAGS[1]):
		sealed.reveal()
	else:
		aux.instruction_read.connect(sealed.open_first_time, CONNECT_ONE_SHOT)
	# Stair and lift approaches, cooling, transfer and server corridors.
	for spot in [Vector2(1.0, 51.60), Vector2(19.0, 51.60), Vector2(35.60, 46),
			Vector2(8.40, 31.3), Vector2(11.60, 23.45), Vector2(32.40, 26),
			Vector2(41, 35.60), Vector2(27.5, 16.40), Vector2(9, 4.40), Vector2(24.6, 4.40)]:
		var unit := _prop(EXTINGUISHER, Vector3(spot.x, 0, spot.y), 0.0, 0.7, 0.35)
		var bounds := _world_bounds(unit)
		unit.position += Vector3(spot.x, bounds.size.y * 0.5, spot.y) - bounds.get_center()
		unit.add_to_group(&"hall_extinguishers")
	var board := preload("res://scripts/transfer_board.gd").new()
	board.name = "TransferBoard"
	board.position = Vector3(26, 1.48, 12.22)
	board.transferred.connect(_transfer)
	add_child(board)
	if board.solved:
		_transfer()


func _build_empty_shaft(landing: Node3D) -> void:
	var concrete := _flat(Color("44474a"), 0.95)
	var steel := _flat(Color("818689"), 0.46, 0.55)
	var iron := _flat(Color("32363a"), 0.65, 0.35)
	var dark := _flat(Color("0b0c0e"), 1.0)
	_bit(landing, Vector3(2,0,3.55), Vector3(3.6,20,0.12), concrete)
	for side in [-1,1]:
		_bit(landing, Vector3(2+side*1.77,0,1.81), Vector3(0.1,20,3.56), concrete)
		_bit(landing, Vector3(2,side*10,1.8), Vector3(3.6,0.1,3.6), dark)
		_bit(landing, Vector3(2,side*5+1.2,0.14), Vector3(3.6,7.6,0.1), dark)
		var rail: float = 2+side*0.92
		_bit(landing, Vector3(rail,0,3.26), Vector3(0.16,20,0.04), iron)
		_bit(landing, Vector3(rail,0,3.19), Vector3(0.05,20,0.12), steel)
		for y in range(-9,10,2):
			_bit(landing, Vector3(rail,y,3.38), Vector3(0.36,0.12,0.24), iron)
	for x in [1.55,1.63,1.71,2.52,2.60]:
		var cable := MeshInstance3D.new()
		var wire := CylinderMesh.new()
		wire.top_radius = 0.021
		wire.bottom_radius = 0.021
		wire.radial_segments = 8
		wire.height = 20
		cable.mesh = wire
		cable.material_override = iron
		cable.position = Vector3(x,0,1.85)
		landing.add_child(cable)
	_bit(landing, Vector3(2,0.01,0.085), Vector3(1.68,0.04,0.22), steel)
	var glow := OmniLight3D.new()
	glow.name = "ShaftLight"
	glow.hide()
	glow.position = Vector3(2.4,2.1,1.38)
	glow.light_color = Color("accced")
	glow.light_energy = 0.75
	glow.omni_range = 3.6
	glow.shadow_enabled = true
	landing.add_child(glow)


func _flicker_shaft() -> void:
	for glow in shaft_lamps:
		var mesh := glow.get_parent().get_node("Mesh/LightPanel") as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(i) as StandardMaterial3D
			if not source or not source.emission_enabled:
				continue
			var dark := source.duplicate() as StandardMaterial3D
			dark.emission_enabled = false
			dark.albedo_color = Color("222326")
			var pulse := create_tween().set_parallel()
			for delay: float in [0.04, 0.46, 1.01]:
				pulse.tween_callback(_pulse_panel.bind(glow,mesh,i,dark)).set_delay(delay)
				var duration := 0.38 if delay > 1.0 else 0.21
				pulse.tween_callback(_pulse_panel.bind(glow,mesh,i,source)).set_delay(delay+duration)
			break


func _pulse_panel(glow: OmniLight3D, mesh: MeshInstance3D, index: int, face: StandardMaterial3D) -> void:
	if glow.light_energy > 0.0:
		glow.visible = face.emission_enabled
		mesh.set_surface_override_material(index, face)


func _transfer() -> void:
	_calls.cut_power()
	for glow: OmniLight3D in office_lights + hall_cutoff:
		glow.light_energy = 0.0
		# The diffuser is independent of Glow. Never edit the shared GLB material.
		for mesh: MeshInstance3D in glow.get_parent().find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i) as StandardMaterial3D
				if source and source.emission_enabled:
					var dark := source.duplicate() as StandardMaterial3D
					dark.emission_enabled = false
					dark.albedo_color = Color(0.12, 0.13, 0.14)
					mesh.set_surface_override_material(i, dark)


func _equip() -> void:
	# One slot per plan cell. Keep the centre lines free for circulation.
	var slots := {
		"R01":"wF nS", "R02":"wF eP", "R03":"wT eF", "R04":"nF",
		"R05":"sP wF", "R06":"wF nS", "R07":"eS",
		"R09":"wT nT sT eC", "R10":"wT eF", "R11":"sT nF", "R12":"wF eT",
		"R14":"wP", "R15":"sT sF", "R16":"eF wB", "R17":"wT nP",
		"R18":"sT sR", "R19":"eS wL", "R20":"wT eB", "R21":"wR nR",
		"R22":"sL eS", "R25":"sR eR", "R26":"eR wR",
		"R27":"wR eR", "R28":"eR wB", "R29":"sR eF", "R30":"wB",
		"R31":"nF", "R32":"sS sF", "R33":"wF", "R34":"eP", "R35":"wT sR",
		"R36":"wF eR", "R37":"wT nF", "R38":"wS", "R40":"nT sR",
		"R41":"sF nT", "R42":"wF sP", "R43":"wR eR", "R44":"wL eS", "R45":"sS eF"
	}
	var models := {"F": CABINET, "S": SHELF, "P": COPIER, "R": RACK, "L": LADDER,
		"B": BIN, "C": COOLER}
	for room in PLAN.data.rooms:
		if room.name == "WC":
			_equip_wc(Vector2i(room.cells[0][0], room.cells[0][1]), room.id == "R39")
			continue
		if room.id == "R24":
			var station := preload("res://scenes/modular/cleaning_station.tscn").instantiate() as Node3D
			station.position = Vector3(30, 0, 31.47)
			station.rotation.y = PI
			add_child(station)
			continue
		var placements := str(slots[room.id]).split(" ")
		for i in placements.size():
			var cell: Array = room.cells[i]
			var edge := placements[i][0]
			var kind := placements[i][1]
			var yaw := _face_into(edge)
			var inward := Vector3.BACK.rotated(Vector3.UP, yaw)
			var wall := Vector3(cell[0] * CELL + 2, 0, cell[1] * CELL + 2) - inward * 2
			if kind == "T":
				_workstation(wall, inward, yaw, room.id in ["R03","R10","R17","R35","R41"])
				continue
			# RACK is a complete bank of cabinets, authored at Floor 5 scale.
			var technical: bool = room.name in ["Tools", "Ducts", "Parts", "Service"]
			var item := _prop(models[kind], wall, yaw, 0.0, 0.0) if kind == "R" else _prop(models[kind], wall, yaw, 2.25, 1.15, technical)
			var bounds := _world_bounds(item)
			var depth := bounds.size.z if edge in ["s", "n"] else bounds.size.x
			item.position += wall + inward * (0.23 + depth / 2) + Vector3.UP * bounds.size.y / 2 - bounds.get_center()
	var auxiliary := preload("res://scripts/floor_06_aux.gd").new()
	auxiliary.name = "Auxiliary"
	add_child(auxiliary)
	_calls.answer_required = not (auxiliary.completed or GameState.has_flag("f06_call_answered")
		or GameState.has_flag("f06_dispatch") or GameState.has_flag("f06_relay"))
	_calls.call_answered.connect(_release_records)
	_notice("R02 / DISPATCH", Vector2i(6, 13), "s", true)
	_notice("R14 / RELAY", Vector2i(4, 11), "e", true)
	_notice("R14 / RELAY", Vector2i(4, 11), "s", true)
	_notice("R25 / COOLING", Vector2i(3, 5), "w")
	_notice("R36 / TRANSFER", Vector2i(6, 3), "n")
	var fan := AudioStreamPlayer3D.new()
	fan.stream = preload("res://scripts/audio/audio_beds.gd").fan()
	fan.position = Vector3(19, 1.4, 22)
	fan.bus = &"Ambience"
	fan.max_distance = 7
	fan.volume_db = -12
	add_child(fan)
	fan.play()


func _release_records() -> void:
	if not _calls.answer_required or not GameState.set_flag("f06_call_answered"):
		return
	_calls.answer_required = false
	for door in record_doors:
		door.unlock()
		door.get_node("RoomSign/NoEntry").hide()


func _notice(message: String, cell: Vector2i, edge: String, record := false) -> void:
	var frame := _door_frames[_canon_key(cell, edge)] as Node3D
	var door := frame.find_child("Door", true, false) as Door
	var outward := _edge_dir(edge).dot(door.global_basis.z) > 0.0
	var plate := Node3D.new()
	plate.name = "RoomSign"
	plate.position = Vector3(0.6, 1.58, 0.0 if outward else -0.05)
	plate.rotation.y = 0.0 if outward else PI
	door.add_child(plate)
	_bit(plate, Vector3(0, 0, 0.004), Vector3(0.54, 0.12, 0.008), _flat(Color("d4d0b9"), 0.8))
	var label := Label3D.new()
	label.position.z = 0.009
	label.double_sided = false
	label.modulate = Color("15212b")
	label.font_size = 48
	label.pixel_size = 0.0011
	label.outline_size = 0
	label.text = message
	plate.add_child(label)
	if record:
		record_doors.append(door)
		door.locked = _calls.answer_required
		var icon := Sprite3D.new()
		icon.name = "NoEntry"
		icon.texture = preload("res://models/no_entry_f07.png")
		icon.pixel_size = 0.135 / icon.texture.get_width()
		icon.position = Vector3(0,-0.16,0.003)
		icon.double_sided = false
		icon.visible = door.locked
		plate.add_child(icon)


func _workstation(wall: Vector3, inward: Vector3, yaw: float, with_phone: bool) -> void:
	var across := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var center := wall + inward * 0.53
	if with_phone:
		_calls.place(self, 6, center - across * 0.48 + Vector3.UP * 0.76, yaw)
	var top := _flat(Color("847466"), 0.55)
	var metal := _flat(Color("43474a"), 0.4, 0.3)
	_solid(center + Vector3.UP * 0.73, (across.abs() * 1.55 + inward.abs() * 0.66) + Vector3.UP * 0.06, top)
	for side in [-1, 1]:
		_solid(center + across * side * 0.68 + Vector3.UP * 0.35, across.abs() * 0.07 + inward.abs() * 0.6 + Vector3.UP * 0.7, metal)
	var book := _prop(preload("res://models/blendkit/books.glb"), center, yaw, 0.22, 0.32)
	var pile := _world_bounds(book)
	book.position += center + across * 0.49 + Vector3.UP * (0.76 + pile.size.y / 2) - pile.get_center()
	var chair := _prop(CHAIR, wall, yaw + PI, 1.05, 0.57)
	var seat := _world_bounds(chair)
	chair.position += wall + inward * 1.18 + Vector3.UP * seat.size.y / 2 - seat.get_center()


func _equip_wc(cell: Vector2i, side_entry: bool) -> void:
	var x := cell.x * CELL
	var z := cell.y * CELL
	var entry := "e" if side_entry else "n"
	WC_FINISH.tile_cell(self, cell, _shell_edge)
	_toilet_stall("s", x, x + CELL, z, z + CELL, x + 1.22, 1.2)
	if side_entry:
		_sink_one("n", x, x + CELL, z, z + CELL, x + 1.25)
	else:
		_sink_one("e", x, x + CELL, z, z + CELL, z + 1.36)
	_prop(BIN, Vector3(x + 2.62, 0, z + 0.48), 0, 0.52, 0.38)
	_wc_symbol(cell, entry, "MULHER" if cell.x in [3, 4] else "HOMEM")
