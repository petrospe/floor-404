extends "res://scripts/standard_floor.gd"
## Visitor Services. Direct scene previews keep their progress in memory.
const ReceptionCallsScript := preload("res://scripts/reception_calls.gd")
const PLAN := preload("res://scenes/floors/floor_07_plan.json")
const LIGHT := preload("res://scenes/modular/light_panel.tscn")
const FAULT := preload("res://scripts/floor_05_lamp.gd")
const TINT := {"A":"627996", "B":"595961", "C":"798e7c"}
const TEMPERATURE := {"A":"fff0d9", "B":"e0edff", "C":"ffdbaf", "Lobby":"ffe7ca", "hall":"f6f7ff"}
var zones := {}
var finishes := {}
var faults := {}
var changes := []
var stage := 0
var closing := false
var reception_crt: Node3D
var visitor_desks := {}
var visits := preload("res://scripts/visitor_route.gd").new()
var displays: Array[Vector3] = []
var preview_label := Label.new()
var preview_timer := Timer.new()


func _ready() -> void:
	GameState.note_floor(floor_id)
	_environment(false)
	_build(_plan())
	preload("res://scripts/wall_corners.gd").install(self)
	_paint_visitor_services()
	preload("res://scripts/room_furnishings.gd").install(self, floor_id)
	preload("res://scripts/wall_outlets.gd").new().install(self, _rooms, _shell_edge)
	preload("res://scripts/indoor_lighting.gd").install(self)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	overlay.add_child(preview_label)
	preview_label.position = Vector2(22, 18)
	preview_label.add_theme_constant_override("outline_size", 6)
	preview_label.add_theme_font_size_override("font_size", 21)
	preview_timer.one_shot = true
	preview_timer.timeout.connect(preview_label.hide)
	add_child(preview_timer)
	add_child(visits)
	visits.install(self)
	var records_doors: ElevatorDoors = _car_doors[Vector2i(2,0)]
	records_doors.call_locked = not GameState.is_elevator_active("F07_UP")
	if records_doors.call_locked:
		GameState.elevator_activated.connect(_release_records)
		if visits.stage == 3:
			get_node("ReceptionCalls").ring_middle()
	FloorTransition.apply_pending_spawn(self)
	Atmosphere.claim(floor_id)
	var player := get_node("CharacterBody3D")
	player.footstep_triggered.connect(func(surface: StringName):
		player.get_node("Footstep").volume_db = {&"carpet": -8.0, &"marble": -1.0, &"tile": -3.0}.get(surface, -2.0)
	)


func _paint_visitor_services() -> void:
	var satin := _flat(Color("e8e8e2"), 0.42)
	var finishes_by_texture := {}
	var trim := ShaderMaterial.new()
	trim.shader = preload("res://scripts/floor_07_ivory.gdshader")
	trim.set_shader_parameter("trim", true)
	var casing := trim.duplicate() as ShaderMaterial
	casing.set_shader_parameter("door_frame", true)
	for part in get_children():
		var framed := part.scene_file_path == DOOR.resource_path
		if framed:
			part.get_node("Door/Leaf/DoorLeaf").set_surface_override_material(0, satin)
			part.get_node("Door/Seal").set_surface_override_material(0, satin)
		elif part.scene_file_path not in [WALL.resource_path, WINDOW.resource_path] and not part.is_in_group("lift_front"):
			continue
		for visual: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			var mesh := visual.mesh
			if not mesh or mesh.get_surface_count() < 2:
				continue
			var plaster := mesh.surface_get_material(0) as StandardMaterial3D
			if not plaster or plaster.resource_name != "WallPaint":
				continue
			var texture := plaster.albedo_texture
			if not finishes_by_texture.has(texture):
				var paint := ShaderMaterial.new()
				paint.shader = trim.shader
				paint.set_shader_parameter("plaster", texture)
				finishes_by_texture[texture] = paint
			visual.set_surface_override_material(0, finishes_by_texture[texture])
			visual.set_surface_override_material(1, casing if framed else trim)


func _exit_tree() -> void:
	Atmosphere.release(floor_id)


# Sheet origin is the upper left. Both world axes decrease across the page.
func _cell(x: int, y: int) -> Vector2i:
	return Vector2i(15 - x, 17 - y)


func _boundary(x: float, y: float, vertical: bool) -> String:
	return _canon_key(_cell(floori(x), floori(y)), "e" if vertical else "n")


func _plan() -> Dictionary:
	var rooms := {}
	var edges := {}
	var candidates := []
	for r in PLAN.data.rooms:
		if r.type == "lift":
			continue
		var hall: bool = r.type == "hall"
		var zone: String = "hall" if hall else r.id.left(1)
		if r.id == "Lobby" or zone == "R":
			zone = "Lobby"
		elif r.name == "WC":
			zone = "WC"
		for y in range(int(r.y), int(r.y + r.h)):
			for x in range(int(r.x), int(r.x + r.w)):
				var cell := _cell(x, y)
				rooms["%d,%d" % [cell.x, cell.y]] = "hall" if hall else r.id
				zones[cell] = zone
				if r.type in ["office", "service"] and zone != "WC":
					candidates.append(cell)
	# Group neighbouring failures. Keep both exits, the selectors and the lobby lit.
	var rng := RandomNumberGenerator.new()
	rng.seed = 707
	var dark := roundi(rooms.size() * 0.20)
	var intermittent := roundi(rooms.size() * 0.15)
	while faults.size() < dark + intermittent:
		var cell: Vector2i = candidates.pop_at(rng.randi_range(0, candidates.size() - 1))
		faults[cell] = faults.size() < dark
		if faults.size() < dark:
			var adjacent := candidates.find(cell + Vector2i.UP)
			if adjacent >= 0:
				faults[candidates.pop_at(adjacent)] = true
	for item in PLAN.data.doors:
		edges[_boundary(item.x, item.y, item.v)] = "wall" if item.k == "lift" else "door"
	for w in PLAN.data.windows:
		edges[_boundary(w[0], w[1], w[2])] = "window"
	edges[_boundary(7.5, 5, false)] = "wall"
	for y in [0, 1]:
		edges[_boundary(12, y, true)] = "glass"
	edges[_boundary(10, 17.5, true)] = "glass"
	var start := Vector3(38, 0.05, 2)
	rooms["10,0"] = "down_car"
	rooms["2,0"] = "up_car"
	zones[Vector2i(2,0)] = "S"
	edges[_boundary(13,17.5,true)] = "elevator"
	zones[Vector2i(10,0)] = "S"
	edges[_boundary(6,17.5,true)] = "elevator"
	return {"rooms":rooms, "overrides":edges, "floor":CONCRETE, "code":"07",
		"cars":[{"x":10,"z":0,"edge":"w","id":"F07_DOWN","lit":6},{"x":2,"z":0,"edge":"e","id":"F07_UP","lit":8}], "panels":[],
		"continue_at":start, "continue_yaw":PI/2,
		"arrivals":{"FromF06":{"at":start, "yaw":PI/2},"FromF08":{"at":Vector3(14,0.05,2),"yaw":-PI/2}}}


func _module(packed: PackedScene, cell: Vector2i) -> Node3D:
	var node := super._module(packed, cell)
	if packed == CONCRETE:
		var zone: String = zones[cell]
		if zone != "S":
			var surface := "carpet" if zone in TINT else "marble" if zone == "Lobby" else "tile"
			var body := node.get_node("Body")
			body.remove_from_group("concrete")
			body.add_to_group(surface)
			body.set_meta("floor_surface", surface)
			node.get_node("Mesh").set_surface_override_material(0, _finish(zone))
	return node


func _finish(zone: String) -> Material:
	if finishes.has(zone):
		return finishes[zone]
	var mat := _flat(Color.WHITE, 0.95)
	if zone in TINT:
		var weave := ShaderMaterial.new()
		weave.shader = preload("res://scripts/floor_07_carpet.gdshader")
		weave.set_shader_parameter("tint", Color(TINT[zone]))
		weave.set_shader_parameter("fibres", preload("res://models/office/carpet_4x4_carpet.png"))
		finishes[zone] = weave
		return weave
	elif zone == "Lobby":
		mat.albedo_texture = preload("res://models/blendkit/sink_marble_45_color.jpg")
		mat.roughness = 0.36
	elif zone == "WC":
		mat.albedo_texture = preload("res://models/blendkit/white_tiles.jpg")
		mat.roughness = 0.52
	else:
		var vinyl := ShaderMaterial.new()
		vinyl.shader = preload("res://scripts/floor_07_vinyl.gdshader")
		finishes[zone] = vinyl
		return vinyl
	finishes[zone] = mat
	return mat


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car"):
		return
	var panel := LIGHT.instantiate() as Node3D
	panel.position = Vector3(cell.x * CELL + 2, 3.30, cell.y * CELL + 2)
	var glow := panel.get_node("Glow") as OmniLight3D
	var zone: String = zones[cell]
	glow.light_color = Color(TEMPERATURE.get(zone, "ffe7ca"))
	glow.light_energy = 0.58 if zone == "S" else 1.05 if zone == "Lobby" else 0.85
	glow.omni_range = 6.4
	if room == "hall":
		panel.add_to_group("corridor_panel")
	if faults.has(cell):
		panel.set_script(FAULT)
		panel.set("burnt", faults[cell])
	add_child(panel)
	var phase := 0
	if zone == "A" and not faults.has(cell) and cell.y % 2 == 0:
		phase = 1
	elif room in ["B04","B05"] and cell.y == 17:
		phase = 2
	elif zone == "Lobby" and room == "hall":
		phase = 3
	if phase:
		var mesh := panel.get_node("Mesh/LightPanel") as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(i) as StandardMaterial3D
			if source and source.emission_enabled:
				mesh.set_surface_override_material(i, source.duplicate())
				changes.append([phase, glow, mesh, i])
				break


func _release_records(id: String) -> void:
	if id == "F07_UP":
		_car_doors[Vector2i(2,0)].call_locked = false
		visits.message("LINE 02   /   LIFT 08 READY")


func start_closing() -> void:
	closing = true
	var calls := get_node("ReceptionCalls") as ReceptionCallsScript
	calls.lobby_reached.connect(_close_lobby, CONNECT_ONE_SHOT)
	calls.ring_middle()


func _close_lobby() -> void:
	# Start at the corridor and leave the row over the displays until last.
	var sequence := create_tween().set_parallel()
	for change in changes:
		if change[0] == 3:
			var glow: OmniLight3D = change[1]
			var delay := clampf((20.0-glow.global_position.z)/4.0,0.0,5.0)*0.85
			sequence.tween_callback(_switch_panel.bind(change,false)).set_delay(delay)
	await sequence.finished
	closing = false


func set_stage(value: int) -> void:
	stage = clampi(value, 0, 3)
	for change in changes:
		var on: bool = stage >= change[0] if change[0] == 2 else stage < change[0]
		if not (closing and change[0] == 3):
			_switch_panel(change,on)


func _switch_panel(change: Array, on: bool) -> void:
	change[1].visible = on
	var mat: StandardMaterial3D = change[2].get_active_material(change[3])
	mat.emission_enabled = on
	mat.albedo_color = Color.WHITE if on else Color("222326")


func _show_stage() -> void:
	var names := ["Arrival", "A lights out", "B interview lights on", "Reception closed"]
	preview_label.text = "F%d   /   %s" % [stage + 1, names[stage]]
	preview_label.show()
	preview_timer.start(3.0)


func _unhandled_key_input(event: InputEvent) -> void:
	if GameState.session_started:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode in [KEY_F1, KEY_F2, KEY_F3, KEY_F4]:
		set_stage(event.keycode - KEY_F1)
		_show_stage()
	elif event.keycode in [KEY_F5, KEY_F6, KEY_F7, KEY_F8]:
		var player := get_node("CharacterBody3D")
		if player.is_input_suspended():
			return
		var views := [Vector3(45, 0.05, 34), Vector3(22, 0.05, 66), Vector3(19, 0.05, 34), Vector3(33, 0.05, 5)]
		var index: int = event.keycode - KEY_F5
		var yaw: float = [PI/2, PI, -PI/2, PI][index]
		player.travel_to(Transform3D(Basis(Vector3.UP, yaw), views[index]))
		player.get_node("Camera3D").rotation.x = 0
		_show_stage()


func _partition(at: Vector3, span: float, trim: Material) -> void:
	# Keep the original collision span. Draw one sheet after the exterior rain.
	var body := StaticBody3D.new()
	body.position = at + Vector3.UP*1.7
	add_child(body)
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = Vector3(0.035,3.4,span)
	body.add_child(hit)
	var glass := _flat(Color("91babb2e"), 0.18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.render_priority = 1
	var pane := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(span-0.24,3.4)
	pane.mesh = sheet
	pane.rotation.y = PI/2
	pane.material_override = glass
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(pane)
	# End posts straddle the inside wall faces, 10 cm from each grid line.
	for y in [0.12,1.04,3.28]:
		_bit(self, at + Vector3.UP*y, Vector3(0.09,0.07,span-0.24), trim)
	for side in [-1,1]:
		_bit(self, at + Vector3(0,1.70,side*(span*0.5-0.12)), Vector3(0.08,3.4,0.06), trim)
	for z in range(2,int(span),2):
		_bit(self, at + Vector3(0,1.70,z-span*0.5), Vector3(0.08,3.4,0.06), trim)


func _furnish() -> void:
	for room in PLAN.data.rooms:
		if room.type not in ["hall", "lift"]:
			_fit_room(room)
	var trim := _flat(Color("343942"), 0.42, 0.45)
	_partition(Vector3(24,0,2), 4.0, trim)
	_partition(Vector3(16,0,68), 8.0, trim)

	_reception(trim)


const DESKTOP := preload("res://models/blendkit/tower.glb")
const KEYBOARD := preload("res://models/blendkit/keyboard_white_1k.glb")
const PENCILS := preload("res://models/blendkit/pencil_cup.glb")
const ACCESSORIES := preload("res://scripts/reception_accessories.gd")


func _reception(trim: Material) -> void:
	var wood := _flat(Color("78553d"), 0.65)
	var laminate := _flat(Color("a28260"), 0.55)
	# Visitors approach from -Z. Staff sit at the low worktop facing -Z.
	_solid(Vector3(32,0.54,11.44), Vector3(7.2,1.08,0.12), wood)
	_solid(Vector3(32,1.12,11.44), Vector3(7.32,0.08,0.46), trim)
	_solid(Vector3(32,0.75,12.08), Vector3(7.2,0.06,1.16), laminate)
	for x in [28.44,30.80,33.20,35.56]:
		_solid(Vector3(x,0.36,12.07), Vector3(0.08,0.72,1.14), wood)
	for x in [29.6,32.0,34.4]:
		var monitor := _reception_item(CRT, Vector3(x,0.78,11.99), 0.55, 0.64)
		if reception_crt == null:
			reception_crt = monitor
		_reception_item(KEYBOARD, Vector3(x,0.78,12.47), 0.075, 0.46)
		_reception_item(DESKTOP, Vector3(x+0.87,0,12.22), 0.57, 0.55)
		_reception_item(SWIVEL, Vector3(x - (0.72 if x == 29.6 else 0.0),0,13.25), 1.14, 0.71, PI)
		if x != 32.0:
			_reception_item(PENCILS, Vector3(x+0.52,0.78,12.10), 0.20, 0.14)
	ACCESSORIES.install(self)
	for x in [31.0,33.0]:
		_counter_lamp(x, trim)
	_lobby_equipment()
	for at in [Vector3(27,0,12), Vector3(24.85,0,19.1), Vector3(39.15,0,19.1), Vector3(24.9,0,0.83), Vector3(37.1,0,0.83)]:
		_reception_item(PLANT, at, 1.65, 1.15)
	for z in [4.5,5.5,6.5]:
		_prop(CHAIR, Vector3(21,0,z), PI/2, 1.0, 0.8)


func _lobby_equipment() -> void:
	const TV := preload("res://models/blendkit/tv_led_1k.glb")
	const CAMERA := preload("res://models/blendkit/camera.glb")
	var spacing := 0.0
	for index in [0,-1,1]:
		var tv := TV.instantiate() as Node3D
		add_child(tv)
		var bounds := _world_bounds(tv)
		spacing = bounds.size.x + 1.0
		displays.append(Vector3(32 + index * spacing, 1.89, 0.1 + bounds.size.z))
		tv.position += Vector3(32 + index * spacing, 1.89, 0.099) - Vector3(bounds.get_center().x, bounds.get_center().y, bounds.position.z)
		_box_around(tv)

	for back in [false,true]:
		for x in [25.0,39.0]:
			var mount := Node3D.new()
			mount.name = "SecurityCamera"
			add_child(mount, true)
			mount.position = Vector3(x, 2.85, 19.9 if back else 0.1)
			mount.rotation.y = PI if back else 0.0
			var camera := CAMERA.instantiate() as Node3D
			camera.rotation.x = PI * 0.5
			mount.add_child(camera)
			var bounds := _world_bounds(camera)
			mount.position.z += mount.position.z - (bounds.end.z if back else bounds.position.z)
			_box_around(mount)
			var led := OmniLight3D.new()
			led.name = "CameraLedLight"
			led.position = Vector3(0, -0.04, 0.1)
			led.light_color = Color(1.0, 0.12, 0.08)
			led.light_energy = 0.35
			led.omni_range = 0.23
			mount.add_child(led)


func _counter_lamp(x: float, trim: Material) -> void:
	_bit(self, Vector3(x,1.18,11.44), Vector3(0.26,0.04,0.18), trim)
	_bit(self, Vector3(x,1.40,11.44), Vector3(0.03,0.44,0.03), trim)
	_bit(self, Vector3(x,1.65,11.37), Vector3(0.42,0.09,0.20), trim)

	var bulb := _flat(Color.WHITE, 0.4)
	bulb.emission_enabled = true
	bulb.emission = Color("ffe6bc")
	bulb.emission_energy_multiplier = 2.4
	_bit(self, Vector3(x,1.59,11.33), Vector3(0.36,0.03,0.11), bulb)
	var lamp := SpotLight3D.new()
	lamp.position = Vector3(x,1.56,11.33)
	lamp.rotation.x = -PI/2
	lamp.light_color = Color("ffe1af")
	lamp.spot_range = 1.8
	lamp.spot_angle = 60.0
	lamp.light_energy = 0.6
	add_child(lamp)


# The imported models have different origins. Seat each mesh by its actual bounds.
func _reception_item(model: PackedScene, at: Vector3, height: float, span: float, yaw := 0.0) -> Node3D:
	var item := _prop(model, at, yaw, height, span)
	if model == SWIVEL:
		item.scale *= 1.26
	var bounds := _world_bounds(item)
	item.position += at + Vector3.UP * bounds.size.y * 0.5 - bounds.get_center()
	return item


const CLEANING := preload("res://scenes/modular/cleaning_station.tscn")
const BOOKS := preload("res://models/blendkit/books.glb")


func _fit_room(room: Dictionary) -> void:
	var cells: Array[Vector2i] = []
	for y in range(int(room.y), int(room.y + room.h)):
		for x in range(int(room.x), int(room.x + room.w)):
			cells.append(_cell(x, y))
	if room.name == "WC":
		_washroom(cells)
		return
	if room.id in ["A07","C07"]:
		var left: bool = room.id == "A07"
		_station("A" if left else "C", Vector3(40 if left else 24,0,26), Vector3.RIGHT if left else Vector3.LEFT, PI/2 if left else -PI/2)
		_station("rack" if left else "cabinet",Vector3(44 if left else 20,0,28),Vector3.FORWARD,PI)
		return
	if room.id == "B06":
		_station("B", Vector3(6,0,72), Vector3.FORWARD, PI)
		_station("seats", Vector3(8,0,68), Vector3.LEFT, -PI/2)
		return
	if room.id == "B04":
		# A single chair faces the observation glass across a narrow writing table.
		_station("desk", Vector3(18.9,0,68.6), Vector3.RIGHT, PI/2)
		_prop(PLANT, Vector3(23,0,71), 0, 1.65, 1.1)
		return
	if room.id == "B05":
		_station("witness", Vector3(16,0,68.6), Vector3.LEFT, -PI/2)
		_station("rack", Vector3(8,0,70), Vector3.RIGHT, PI/2)
		_station("cabinet", Vector3(8,0,66), Vector3.RIGHT, PI/2)
		return
	if room.id in ["A05", "C05"]:
		var issue: bool = room.id == "A05"
		var direction := Vector3.RIGHT if issue else Vector3.LEFT
		var origin := Vector3(40 if issue else 24,0,34)
		_station("issue" if issue else "return", origin + direction*1.65, direction, PI/2 if issue else -PI/2)
		_station("cabinet", origin, direction, PI/2 if issue else -PI/2)
		_station("terminal", origin + direction*6 + Vector3.BACK*2, Vector3.FORWARD, PI)
		_station("plant", origin + direction*3.5 + Vector3.FORWARD*2, Vector3.BACK, 0)
		return
	# One station per bay. Keep the centre line free even in the narrow suites.
	var pieces: Array
	match room.name:
		"Store", "Archive", "Supplies", "Records", "Files":
			pieces = ["shelf", "cabinet", "ladder", "shelf"]
		"Copy", "Print", "Scans", "Disposal":
			pieces = ["copier", "files", "bin"]
		"Mops":
			pieces = ["clean", "shelf", "bin"]
		"Break", "Staff":
			pieces = ["pantry", "fridge", "cooler", "seats"]
		"Queue", "Waiting", "Seating":
			pieces = ["seats", "seats", "cooler"]
		"Lockers", "Keys", "Coats", "Bags", "Holds":
			pieces = ["cabinet", "cabinet"]
		"Monitor", "Video", "Security", "Camera":
			pieces = ["terminal", "rack", "cabinet", "terminal"]
		"Briefing", "Debrief", "Counsel":
			pieces = ["desk", "seats", "plant", "shelf"]
		"Passes", "Counter", "Tray", "Checkout":
			pieces = ["counter", "terminal", "cabinet", "plant"]
		"Sorting", "Dispatch", "Mail", "Outbox", "Envelopes":
			pieces = ["files", "shelf", "cabinet", "copier", "shelf", "bin"]
		_:
			pieces = ["terminal", "files", "plant", "cabinet"] if int(room.id.substr(1)) % 2 else ["desk", "shelf", "copier", "plant"]
	# Prefer bays away from door swings for the deeper furniture.
	var slots := []
	for cell in cells:
		var edges := ["s","n","e","w"] if room.w > room.h else ["e","w","n","s"]
		if (cell.x + cell.y) % 2:
			edges.reverse()
		var doorway := false
		var wall := ""
		for edge in edges:
			var kind: String = _shell_edge.call(cell, edge)
			if kind == "door":
				doorway = true
			elif kind == "wall" and wall.is_empty():
				wall = edge
		if wall.is_empty():
			continue
		if doorway:
			slots.append([cell, wall])
		else:
			slots.push_front([cell, wall])
	for i in mini(slots.size(), pieces.size()):
		var cell: Vector2i = slots[i][0]
		var edge: String = slots[i][1]
		var inward := -_edge_dir(edge)
		var wall := Vector3(cell.x * CELL + 2, 0, cell.y * CELL + 2) - inward * 2
		_station(pieces[i], wall, inward, _face_into(edge))


func _station(kind: String, wall: Vector3, inward: Vector3, yaw: float) -> void:
	var across := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	match kind:
		"pantry":
			var equipment := preload("res://scripts/break_equipment.gd")
			equipment.vending(self,wall+inward*0.62-across*1.03,yaw)
			var at := wall+inward*0.50+across*0.46
			_solid(at+Vector3.UP*0.42,across.abs()*1.75+inward.abs()*0.64+Vector3.UP*0.84,_flat(Color("d4d1bf"),0.6))
			_solid(at+Vector3.UP*0.86,across.abs()*1.83+inward.abs()*0.72+Vector3.UP*0.04,_flat(Color("454548"),0.4))
			equipment.appliances(self,at+Vector3.UP*0.88,yaw,0.43)
		"clean":
			var cart := CLEANING.instantiate() as Node3D
			cart.position = wall + inward * 0.60
			cart.rotation.y = yaw
			add_child(cart)
		"counter", "desk", "terminal", "files", "issue", "return", "witness", "A", "B", "C":
			var top := Node3D.new()
			top.position = wall + inward * 0.59 + Vector3.UP * 0.75
			top.rotation.y = yaw
			add_child(top)
			var selector := kind in ["A", "B", "C"]
			var computer := selector or kind in ["terminal", "issue", "return", "witness"]
			var extra := 0.12 if computer else 0.0
			_solid(top.position + inward*extra*0.5, across.abs()*1.84 + inward.abs()*(0.78+extra) + Vector3.UP*0.06, _flat(Color("875f48"), 0.6))
			for side in [-1,1]:
				_solid(top.position + across*0.84*side - Vector3.UP*0.39, across.abs()*0.06 + inward.abs()*0.70 + Vector3.UP*0.72, _flat(Color("544840"), 0.7))
			if computer:
				_reception_item(KEYBOARD, top.position + inward*0.38 + Vector3.UP*0.03, 0.075, 0.46, yaw)
				_reception_item(DESKTOP, top.position + across*0.59 - Vector3.UP*0.75, 0.57, 0.55, yaw)
			if kind == "terminal":
				_on_table(CRT, top, -inward*0.07, yaw, 0.52, 0.68)
			if kind == "counter":
				var tray := _flat(Color("344052"), 0.45)
				_bit(top, Vector3(0,0.05,0), Vector3(0.42,0.04,0.32), tray)
				_bit(top, Vector3(0,0.072,0), Vector3(0.34,0.005,0.25), _flat(Color("ddd7bb"), 0.8))
			if selector or kind in ["issue", "return", "witness"]:
				visitor_desks[kind] = top
			if not selector and kind != "witness":
				_on_table(BOOKS, top, across*0.61, yaw, 0.22, 0.33)
			if kind == "witness" or kind == "B":
				_prop(CHAIR, wall + inward*1.35 - across*0.78, yaw + PI, 1.0, 0.56)
			if kind in ["desk", "terminal"]:
				_prop(CHAIR, wall + inward*1.35, yaw + PI, 1.0, 0.56)
		"seats":
			for i in [-1, 0, 1]:
				_prop(CHAIR, wall + inward*0.62 + across*i*0.78, yaw, 1.0, 0.62)
		_:
			var models := {"plant":PLANT, "shelf":SHELF, "ladder":LADDER, "rack":RACK,
				"bin":BIN, "fridge":FRIDGE, "cooler":COOLER, "chair":CHAIR,
				"cabinet":CABINET, "copier":COPIER}
			var obj := _prop(models[kind], wall, yaw, 2.15, 1.75 if kind == "shelf" else 1.25)
			if kind == "rack":
				obj.scale *= 1.95 / _world_bounds(obj).size.y
			var box := _world_bounds(obj)
			var depth := box.size.dot(inward.abs())
			obj.position += wall + inward*(0.21 + depth/2) + Vector3.UP*box.size.y/2 - box.get_center()


func _washroom(cells: Array[Vector2i]) -> void:
	for cell in cells:
		WC_FINISH.tile_cell(self, cell, _shell_edge)
		for edge in ["n","s","e","w"]:
			if _shell_edge.call(cell, edge) == "door":
				_wc_symbol(cell, edge, "MULHER" if cell.x == 1 else "HOMEM")
	var x: float = cells.back().x * CELL
	var z: float = cells.back().y * CELL
	if cells.size() == 3:
		for offset in [1.25, 2.75]:
			_toilet_stall("w", x, x+12, z, z+4, z+offset, 1.25)
		_sink_one("e", x, x+12, z, z+4, z+2)
		_prop(BIN, Vector3(x+11.5,0,z+0.6), 0, 0.52, 0.38)
	else:
		_toilet_stall("n", x, x+4, z, z+8, x+2, 1.25)
		_sink_one("s", x, x+4, z, z+8, x+2)
		_prop(BIN, Vector3(x+0.6,0,z+0.5), 0, 0.52, 0.38)
