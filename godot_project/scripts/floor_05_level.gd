extends Node3D
## Floor 5, the detour. Corporate rooms sit on the east band, service rooms on the west.
## The down car still uses the eight-wire panel. The up car does not.
## The maintenance stair is the only way toward Floor 6, and it stops at a sealed landing.

const CELL := 4.0
const LIFT := 0.4

const CARPET := preload("res://scenes/modular/carpet_4x4.tscn")
const CONCRETE := preload("res://scenes/modular/concrete_4x4.tscn")
const CEILING := preload("res://scenes/modular/ceiling_4x4.tscn")
const WALL := preload("res://scenes/modular/wall_4x3.tscn")
const WINDOW := preload("res://scenes/modular/window_wall.tscn")
const DOOR := preload("res://scenes/modular/door_frame.tscn")
const PLAYER := preload("res://scenes/player.tscn")
const CABIN := preload("res://scripts/elevator_cabin.gd")
const PANEL := preload("res://scripts/electrical_panel.gd")
const STAIR := preload("res://scripts/stair_door.gd")
const CARD := preload("res://scripts/access_card.gd")
const CONDEMNED := preload("res://scripts/condemned_panel.gd")
const CABINET_LINK := preload("res://scripts/cabinet_panel_link.gd")
const STORY := preload("res://scripts/story/floor_05_story.gd")
const ATMOSPHERE := preload("res://scripts/audio/floor_05_atmosphere.gd")
const TABLE := preload("res://models/blendkit/conference.glb")
const CHAIR := preload("res://models/blendkit/office_chair.glb")
const CRT := preload("res://models/blendkit/crt.glb")
const KEYBOARD := preload("res://models/blendkit/keyboard.glb")
const SHELF := preload("res://models/blendkit/shelf.glb")
const CABINET := preload("res://models/blendkit/cabinet.glb")
const RACK := preload("res://models/blendkit/server_rack.glb")
const PLANT := preload("res://models/blendkit/plant.glb")
const EXTINGUISHER := preload("res://models/blendkit/extinguisher.glb")
const COPIER := preload("res://models/blendkit/copier.glb")
const FRIDGE := preload("res://models/blendkit/fridge.glb")
const TOILET_MODEL := preload("res://models/blendkit/toilet.glb")
const SINK := preload("res://models/blendkit/sink.glb")
const LADDER := preload("res://models/blendkit/ladder.glb")
const BIN := preload("res://models/blendkit/pedal_bin.glb")
const CONTROL_PANEL := preload("res://models/blendkit/electrical_control_panel.glb")
const WALL_PANEL := preload("res://models/blendkit/electrical_wall_panel.glb")

@export var floor_id: String = "F05"

var _cells: Dictionary = {}
var _rooms: Dictionary = {}
var _overrides: Dictionary = {}
var _car_doors: Dictionary = {}
var _survey: Dictionary = {}

var _concrete := {
	"fan_room": true, "store_a": true, "elec_a": true, "mech_a": true, "store_b": true,
	"valve": true, "maint": true, "workshop": true, "mech_b": true, "elec_b": true,
	"records": true, "supply": true, "janitor": true, "riser": true, "it_closet": true,
	"parts": true, "locker": true, "cage": true, "pipe_room": true, "store_c": true,
	"store_d": true, "tool_room": true, "hall_s": true, "down_panel": true,
	"up_panel": true, "stair_vest": true, "stair_well": true, "upper_landing": true,
	"fire_alcove": true,
}


func _ready() -> void:
	add_to_group(&"f05_floor")
	GameState.note_floor(floor_id)
	_define()
	_environment()
	_shell()
	_cars()
	_service_panels()
	_build_stair()
	_furnish()
	_card()
	STORY.install(self)
	_signs()
	_markers()
	_shots()
	var player := PLAYER.instantiate() as Node3D
	player.position = Vector3(14.0, 0.05, 10.0)
	player.rotation.y = PI
	add_child(player)
	var air := ATMOSPHERE.new()
	add_child(air)
	_survey = _measure()
	print("F05 rooms %d reachable %d dead %d" % [
		int(_survey["rooms"]), int(_survey["reachable"]), int(_survey["dead_ends"]),
	])
	FloorTransition.apply_pending_spawn(self)


func survey() -> Dictionary:
	return _survey


func _define() -> void:
	# West band is service. East band is corporate. Three cross halls join them.
	_cell(5, 0, "down_car")
	_cell(0, 1, "fan_room")
	_cell(1, 1, "hall_s")
	_cell(2, 1, "hall_x")
	_cell(3, 1, "hall_x")
	_cell(4, 1, "hall_x")
	_cell(5, 1, "down_lobby")
	_cell(6, 1, "reception")
	_cell(7, 1, "copy")
	_cell(0, 2, "store_a")
	_cell(1, 2, "hall_s")
	_cell(2, 2, "supply")
	_cell(3, 2, "south_vest")
	_cell(4, 2, "down_panel")
	_cell(5, 2, "hall_c")
	_cell(6, 2, "off_01")
	_cell(7, 2, "off_02")
	_cell(8, 2, "off_11")
	_cell(0, 3, "elec_a")
	_cell(1, 3, "hall_s")
	_cell(2, 3, "janitor")
	_cell(3, 3, "riser")
	_cell(5, 3, "hall_c")
	_cell(6, 3, "off_03")
	_cell(7, 3, "off_04")
	_cell(8, 3, "off_12")
	_cell(0, 4, "mech_a")
	_cell(1, 4, "hall_s")
	_cell(2, 4, "it_closet")
	_cell(5, 4, "hall_c")
	_cell(6, 4, "off_05")
	_cell(7, 4, "off_06")
	_cell(0, 5, "store_b")
	_cell(1, 5, "hall_s")
	_cell(2, 5, "parts")
	_cell(5, 5, "hall_c")
	_cell(6, 5, "off_07")
	_cell(7, 5, "off_08")
	_cell(8, 5, "phone")
	_cell(0, 6, "valve")
	_cell(1, 6, "hall_s")
	_cell(2, 6, "hall_x")
	_cell(3, 6, "hall_x")
	_cell(4, 6, "hall_x")
	_cell(5, 6, "hall_c")
	_cell(6, 6, "meeting_a")
	_cell(7, 6, "meeting_b")
	_cell(0, 7, "maint")
	_cell(1, 7, "hall_s")
	_cell(2, 7, "locker")
	_cell(5, 7, "hall_c")
	_cell(6, 7, "off_09")
	_cell(7, 7, "off_10")
	_cell(0, 8, "workshop")
	_cell(1, 8, "hall_s")
	_cell(2, 8, "cage")
	_cell(3, 8, "pipe_room")
	_cell(5, 8, "hall_c")
	_cell(6, 8, "manager_a")
	_cell(7, 8, "manager_b")
	_cell(0, 9, "mech_b")
	_cell(1, 9, "hall_s")
	_cell(2, 9, "store_c")
	_cell(5, 9, "hall_c")
	_cell(6, 9, "admin")
	_cell(7, 9, "admin")
	_cell(8, 9, "gallery")
	_cell(0, 10, "elec_b")
	_cell(1, 10, "hall_s")
	_cell(2, 10, "store_d")
	_cell(5, 10, "hall_c")
	_cell(6, 10, "conference")
	_cell(7, 10, "conference")
	_cell(0, 11, "records")
	_cell(1, 11, "hall_s")
	_cell(2, 11, "hall_x")
	_cell(3, 11, "hall_x")
	_cell(4, 11, "hall_x")
	_cell(5, 11, "hall_c")
	_cell(6, 11, "break")
	_cell(7, 11, "restroom")
	_cell(0, 12, "stair_vest")
	_cell(1, 12, "hall_s")
	_cell(2, 12, "hall_x")
	_cell(3, 12, "hall_x")
	_cell(4, 12, "hall_x")
	_cell(5, 12, "up_lobby")
	_cell(6, 12, "up_lobby")
	_cell(7, 12, "up_panel")
	_cell(0, 13, "stair_well")
	_cell(2, 13, "tool_room")
	_cell(5, 13, "up_car")
	_cell(6, 13, "fire_alcove")
	_cell(0, 14, "stair_well")
	_cell(0, 15, "upper_landing")
	_open(Vector2i(4, 1), Vector2i(5, 1))
	_open(Vector2i(5, 1), Vector2i(5, 2))
	_open(Vector2i(5, 11), Vector2i(5, 12))
	_open(Vector2i(4, 12), Vector2i(5, 12))
	_open(Vector2i(0, 14), Vector2i(0, 15))
	_elevator(Vector2i(5, 0), Vector2i(5, 1))
	_elevator(Vector2i(5, 13), Vector2i(5, 12))
	for pair in [
		[Vector2i(0, 1), Vector2i(1, 1)], [Vector2i(0, 2), Vector2i(1, 2)],
		[Vector2i(2, 2), Vector2i(1, 2)], [Vector2i(3, 2), Vector2i(3, 1)],
		[Vector2i(4, 2), Vector2i(4, 1)], [Vector2i(6, 1), Vector2i(5, 1)],
		[Vector2i(7, 1), Vector2i(6, 1)], [Vector2i(0, 3), Vector2i(1, 3)],
		[Vector2i(2, 3), Vector2i(1, 3)], [Vector2i(3, 3), Vector2i(2, 3)],
		[Vector2i(0, 4), Vector2i(1, 4)], [Vector2i(2, 4), Vector2i(1, 4)],
		[Vector2i(0, 5), Vector2i(1, 5)], [Vector2i(2, 5), Vector2i(1, 5)],
		[Vector2i(0, 6), Vector2i(1, 6)], [Vector2i(0, 7), Vector2i(1, 7)],
		[Vector2i(2, 7), Vector2i(1, 7)], [Vector2i(0, 8), Vector2i(1, 8)],
		[Vector2i(2, 8), Vector2i(1, 8)], [Vector2i(3, 8), Vector2i(2, 8)],
		[Vector2i(0, 9), Vector2i(1, 9)], [Vector2i(2, 9), Vector2i(1, 9)],
		[Vector2i(0, 10), Vector2i(1, 10)], [Vector2i(2, 10), Vector2i(1, 10)],
		[Vector2i(0, 11), Vector2i(1, 11)], [Vector2i(0, 12), Vector2i(1, 12)],
		[Vector2i(0, 12), Vector2i(0, 13)], [Vector2i(2, 13), Vector2i(2, 12)],
		[Vector2i(6, 13), Vector2i(6, 12)], [Vector2i(7, 12), Vector2i(6, 12)],
		[Vector2i(6, 2), Vector2i(5, 2)], [Vector2i(6, 2), Vector2i(7, 2)],
		[Vector2i(7, 2), Vector2i(8, 2)], [Vector2i(6, 3), Vector2i(5, 3)],
		[Vector2i(6, 3), Vector2i(7, 3)], [Vector2i(7, 3), Vector2i(8, 3)],
		[Vector2i(6, 4), Vector2i(5, 4)], [Vector2i(6, 4), Vector2i(7, 4)],
		[Vector2i(6, 5), Vector2i(5, 5)], [Vector2i(6, 5), Vector2i(7, 5)],
		[Vector2i(7, 5), Vector2i(8, 5)], [Vector2i(6, 6), Vector2i(5, 6)],
		[Vector2i(6, 6), Vector2i(7, 6)], [Vector2i(6, 7), Vector2i(5, 7)],
		[Vector2i(6, 7), Vector2i(7, 7)], [Vector2i(6, 8), Vector2i(5, 8)],
		[Vector2i(6, 8), Vector2i(7, 8)], [Vector2i(6, 9), Vector2i(5, 9)],
		[Vector2i(7, 9), Vector2i(8, 9)], [Vector2i(6, 10), Vector2i(5, 10)],
		[Vector2i(6, 11), Vector2i(5, 11)], [Vector2i(6, 11), Vector2i(7, 11)],
		[Vector2i(0, 2), Vector2i(0, 3)], [Vector2i(0, 3), Vector2i(0, 4)],
		[Vector2i(0, 4), Vector2i(0, 5)], [Vector2i(0, 7), Vector2i(0, 8)],
		[Vector2i(0, 8), Vector2i(0, 9)], [Vector2i(0, 9), Vector2i(0, 10)],
		[Vector2i(0, 11), Vector2i(0, 12)], [Vector2i(2, 2), Vector2i(2, 3)],
		[Vector2i(2, 4), Vector2i(2, 5)], [Vector2i(2, 7), Vector2i(2, 8)],
		[Vector2i(2, 8), Vector2i(2, 9)], [Vector2i(3, 3), Vector2i(3, 2)], [Vector2i(3, 2), Vector2i(4, 2)],
		[Vector2i(7, 1), Vector2i(7, 2)], [Vector2i(8, 2), Vector2i(8, 3)],
		[Vector2i(7, 3), Vector2i(7, 4)], [Vector2i(7, 4), Vector2i(7, 5)],
		[Vector2i(7, 6), Vector2i(7, 7)], [Vector2i(7, 7), Vector2i(7, 8)],
		[Vector2i(6, 10), Vector2i(6, 11)],
	]:
		var left: Vector2i = pair[0]
		var right: Vector2i = pair[1]
		_door(left, right)


func _cell(x: int, z: int, room: String) -> void:
	var cell := Vector2i(x, z)
	_cells[cell] = true
	_rooms[cell] = room


func _door(a: Vector2i, b: Vector2i) -> void:
	_overrides[_canon(a, _edge_to(a, b))] = "door"


func _open(a: Vector2i, b: Vector2i) -> void:
	_overrides[_canon(a, _edge_to(a, b))] = "open"


func _elevator(a: Vector2i, b: Vector2i) -> void:
	_overrides[_canon(a, _edge_to(a, b))] = "elevator"


func _shell() -> void:
	for key in _cells.keys():
		var cell: Vector2i = key
		var room := str(_rooms[cell])
		if _shaft_room(room):
			continue
		var tile: PackedScene = CONCRETE if _concrete.has(room) else CARPET
		_module(tile, cell)
		_module(CEILING, cell).position.y += LIFT
		_lamp(cell, room)
	var seen: Dictionary = {}
	for key in _cells.keys():
		var cell: Vector2i = key
		for edge in ["n", "s", "e", "w"]:
			var id := _canon(cell, edge)
			if seen.has(id):
				continue
			seen[id] = true
			var other := cell + _delta(edge)
			if _shaft_cell(cell) or _shaft_cell(other):
				if _stair_entrance(cell, other):
					var frame := _door_frame(cell, edge, false, "StairDoor")
					_above_opening(frame)
				continue
			match _kind(cell, edge):
				"wall":
					_lift(_place(WALL, cell, edge))
				"window":
					_lift(_place(WINDOW, cell, edge))
				"door":
					_above_opening(_place(DOOR, cell, edge))
				"elevator":
					_shaft_doors(cell, edge)
				_:
					pass


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.013, 0.016)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.4, 0.38)
	env.ambient_light_energy = 0.12
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.94
	env.glow_enabled = true
	env.glow_intensity = 0.16
	env.glow_strength = 0.7
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.15
	env.fog_enabled = true
	env.fog_light_color = Color(0.03, 0.032, 0.036)
	env.fog_density = 0.008
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)


func _cars() -> void:
	_finish_car(Vector2i(5, 0), "n", "F05_DOWN", 4, "F05DownPanel")
	var up := _finish_car(Vector2i(5, 13), "s", "F05_UP", 6, "F05UpPanel")
	up.hold_out_of_service = true
	up.configure(up.elevator_id, up.lamp_material)


func _finish_car(cell: Vector2i, edge: String, elevator_id: String, lit_floor: int, node_name: String) -> ElevatorPanel:
	var center := Vector3(float(cell.x) * CELL + 2.0, 0.0, float(cell.y) * CELL + 2.0)
	var door_dir := Vector3(_delta(edge).x, 0.0, _delta(edge).y)
	var doors := _car_doors.get(cell) as ElevatorDoors
	if doors == null:
		push_error("Floor 404 elevator %s has no shaft" % elevator_id)
	else:
		doors.set_car_bounds(center)
	var panel := CABIN.install(self, center, door_dir, lit_floor, elevator_id)
	panel.name = node_name
	panel.home_doors = doors
	return panel


func _service_panels() -> void:
	var panel := PANEL.new()
	panel.name = "F05DownElectrical"
	panel.panel_id = "F05_DOWN_PANEL"
	panel.show_plate = false
	panel.position = Vector3(18.0, 1.25, 11.7)
	add_child(panel)
	# North wall of the down closet, where the black plate was. Face south, into the room.
	_wall_cabinet(Vector3(18.0, 0.0, 11.88), PI, "DownPanelCabinet")
	var cabinet := CONDEMNED.new()
	cabinet.name = "F05UpCabinet"
	cabinet.panel_id = "F05_UP_PANEL"
	cabinet.position = Vector3(30.0, 0.0, 51.35)
	cabinet.rotation.y = PI
	add_child(cabinet)
	var face := CONTROL_PANEL.instantiate() as Node3D
	face.rotation.x = PI * 0.5
	cabinet.add_child(face)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 1.9, 0.45)
	shape.shape = box
	shape.position = Vector3(0.0, 0.95, 0.15)
	cabinet.add_child(shape)


func _wall_cabinet(at: Vector3, yaw: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.set_script(CABINET_LINK)
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	var mesh := CONTROL_PANEL.instantiate() as Node3D
	mesh.rotation.x = PI * 0.5
	root.add_child(mesh)
	var box := _bounds_in(root, mesh)
	mesh.position.y -= box.position.y
	box = _bounds_in(root, mesh)
	# Local +Z points into the room, so the back of the box sits on the wall.
	mesh.position.z -= box.position.z
	box = _bounds_in(root, mesh)
	var body := StaticBody3D.new()
	body.position = box.get_center()
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = box.size
	shape.shape = collision
	body.add_child(shape)
	root.add_child(body)


func _bounds_in(root: Node3D, mesh: Node3D) -> AABB:
	var merged := AABB()
	var has := false
	var pending: Array[Node] = [mesh]
	while not pending.is_empty():
		var item: Node = pending.pop_back()
		for child in item.get_children():
			pending.append(child)
		if item is MeshInstance3D and (item as MeshInstance3D).mesh != null:
			var mesh_node := item as MeshInstance3D
			var ab := mesh_node.get_aabb()
			var to_root := root.global_transform.affine_inverse() * mesh_node.global_transform
			for i in 8:
				var corner := Vector3(
					ab.position.x if (i & 1) == 0 else ab.end.x,
					ab.position.y if (i & 2) == 0 else ab.end.y,
					ab.position.z if (i & 4) == 0 else ab.end.z
				)
				var point := to_root * corner
				if not has:
					merged = AABB(point, Vector3.ZERO)
					has = true
				else:
					merged = merged.expand(point)
	return merged


func _card() -> void:
	var hook := Node3D.new()
	hook.name = "FacilitiesHook"
	hook.position = Vector3(3.72, 1.48, 28.62)
	add_child(hook)
	_peg(hook, Vector3(0.08, 0.0, 0.0), Vector3(0.16, 0.03, 0.04))
	_peg(hook, Vector3(-0.02, -0.04, 0.0), Vector3(0.03, 0.1, 0.03))
	var card := CARD.new()
	card.name = "S5Card"
	card.position = Vector3(3.48, 1.28, 28.62)
	# Local +Z points west, into the maintenance office.
	card.rotation.y = -PI * 0.5
	add_child(card)


func _peg(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.45, 0.46, 0.48)
	paint.metallic = 0.6
	paint.roughness = 0.35
	mesh.material_override = paint
	parent.add_child(mesh)


func _signs() -> void:
	_label("UpServiceSign", "OUT OF SERVICE", Vector3(22.0, 2.08, 51.42), PI, Color(0.75, 0.14, 0.1), 0.0017)
	_label("StairSign", "STAIR S5", Vector3(2.0, 2.32, 51.7), PI, Color(0.9, 0.88, 0.8), 0.0028)
	_label("UpperSign", "FLOOR 6\nSHAFT NOT IN SERVICE", Vector3(2.0, 4.62, 63.58), PI, Color(0.82, 0.18, 0.14), 0.00105)


func _label(node_name: String, text: String, at: Vector3, yaw: float, color: Color, pixel: float) -> void:
	var label := Label3D.new()
	label.name = node_name
	label.text = text
	label.position = at
	label.rotation.y = yaw
	label.font_size = 42
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 4
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(label)


func _markers() -> void:
	_marker("ContinueSpawn", Vector3(14.0, 0.05, 10.0), PI)
	_marker("FromF04", Vector3(22.0, 0.05, 6.4), PI)


func _shots() -> void:
	_shot("ShotArrival", Vector3(22.0, 1.55, 7.5), Vector3(22.0, 1.35, 3.6))
	_shot("ShotCorporateHall", Vector3(22.0, 1.58, 16.0), Vector3(22.0, 1.4, 24.0))
	_shot("ShotOffice", Vector3(25.3, 1.55, 10.55), Vector3(26.4, 1.15, 11.2))
	_shot("ShotServiceHall", Vector3(6.0, 1.58, 16.0), Vector3(6.0, 1.4, 26.0))
	_shot("ShotMech", Vector3(2.6, 1.55, 16.6), Vector3(1.1, 1.3, 18.2))
	_shot("ShotMaint", Vector3(1.55, 1.42, 29.2), Vector3(1.52, 0.95, 30.15))
	_shot("ShotCard", Vector3(2.55, 1.38, 28.62), Vector3(3.5, 1.28, 28.62))
	_shot("ShotUpCar", Vector3(22.0, 1.58, 49.2), Vector3(22.0, 1.45, 52.4))
	_shot("ShotStairDoor", Vector3(2.0, 1.55, 49.6), Vector3(2.0, 1.4, 52.2))
	_shot("ShotStairs", Vector3(2.0, 1.15, 53.2), Vector3(2.0, 1.9, 56.2))
	_shot("ShotLanding", Vector3(2.0, 4.75, 61.2), Vector3(2.0, 4.55, 63.8))


func _shot(node_name: String, at: Vector3, look: Vector3) -> void:
	var marker := Node3D.new()
	marker.name = node_name
	marker.position = at
	add_child(marker)
	marker.look_at(look, Vector3.UP)


func _build_stair() -> void:
	var concrete := _paint(Color(0.42, 0.43, 0.45), 0.86)
	var rail := _paint(Color(0.62, 0.63, 0.66), 0.4)
	rail.metallic = 0.7
	# Threshold, first flight, mid landing, second flight, upper landing.
	_slab(1.2, 2.8, 52.02, 52.45, 0.04, concrete)
	_ramp("FlightLower", 1.2, 2.8, 52.3, 56.15, 0.04, 1.62, concrete, 0.55)
	_flat("MidLanding", 1.2, 2.8, 56.5, 57.35, 1.62, concrete)
	_ramp("FlightUpper", 1.2, 2.8, 57.15, 60.15, 1.62, 3.22, concrete, 0.55)
	_flat("UpperLanding", 1.2, 2.8, 60.5, 63.82, 3.22, concrete)
	_steps(1.2, 2.8, 52.45, 56.2, 0.08, 1.55, concrete)
	_steps(1.2, 2.8, 57.2, 60.25, 1.68, 3.16, concrete)
	_rail(1.28, 52.45, 56.3, 0.95, 2.52, rail)
	_rail(2.72, 52.45, 56.3, 0.95, 2.52, rail)
	_rail(1.28, 57.15, 60.35, 2.52, 4.12, rail)
	_rail(2.72, 57.15, 60.35, 2.52, 4.12, rail)
	_wall_box(Vector3(1.12, 3.2, 58.0), Vector3(0.16, 6.4, 11.5), concrete)
	_wall_box(Vector3(2.88, 3.2, 58.0), Vector3(0.16, 6.4, 11.5), concrete)
	_wall_box(Vector3(0.08, 3.2, 58.0), Vector3(0.16, 6.4, 12.0), concrete)
	_wall_box(Vector3(3.92, 3.2, 58.0), Vector3(0.16, 6.4, 12.0), concrete)
	_wall_box(Vector3(2.0, 1.55, 63.94), Vector3(4.0, 3.1, 0.16), concrete)
	_wall_box(Vector3(0.7, 4.85, 63.94), Vector3(1.4, 3.5, 0.16), concrete)
	_wall_box(Vector3(3.3, 4.85, 63.94), Vector3(1.4, 3.5, 0.16), concrete)
	_wall_box(Vector3(2.0, 6.35, 58.0), Vector3(4.0, 0.2, 12.0), concrete)
	var seal := _door_frame(Vector2i(0, 15), "n", true, "UpperSeal")
	seal.position.y = 3.22
	_stair_light(Vector3(2.0, 2.4, 54.0))
	_stair_light(Vector3(2.0, 3.6, 57.4))
	_stair_light(Vector3(2.0, 5.05, 61.4))


func _stair_light(at: Vector3) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(0.68, 0.76, 0.82)
	light.light_energy = 0.75
	light.omni_range = 6.0
	light.shadow_enabled = false
	add_child(light)


func _furnish() -> void:
	_desk(Vector3(26.2, 0.0, 11.2), "CorporateDesk")
	_desk(Vector3(26.2, 0.0, 19.2), "")
	_desk(Vector3(26.2, 0.0, 31.2), "")
	_desk(Vector3(26.4, 0.0, 35.3), "ManagerDesk")
	_prop(TABLE, Vector3(26.2, 0.0, 27.15), 0.0, "MeetingTable")
	_prop(CHAIR, Vector3(26.2, 0.0, 26.15), 0.0, "")
	_prop(CRT, Vector3(26.2, 0.82, 27.35), PI, "")
	_prop(TABLE, Vector3(28.0, 0.0, 42.0), PI * 0.5, "ConferenceTable")
	_prop(CHAIR, Vector3(26.6, 0.0, 42.0), -PI * 0.5, "")
	_prop(CHAIR, Vector3(29.4, 0.0, 42.0), PI * 0.5, "")
	_prop(TABLE, Vector3(26.6, 0.0, 6.2), 0.0, "ReceptionDesk")
	_prop(CHAIR, Vector3(26.6, 0.0, 5.35), 0.0, "")
	_prop(PLANT, Vector3(27.4, 0.0, 7.35), 0.2, "")
	_prop(COPIER, Vector3(29.15, 0.0, 5.35), PI * 0.5, "")
	_prop(FRIDGE, Vector3(26.8, 0.0, 46.6), 0.0, "")
	_prop(TOILET_MODEL, Vector3(30.5, 0.0, 46.2), -PI * 0.5, "")
	_prop(SINK, Vector3(30.6, 0.0, 44.6), -PI * 0.5, "")
	_prop(RACK, Vector3(0.85, 0.0, 17.2), PI * 0.5, "MechanicalBay")
	_prop(RACK, Vector3(0.85, 0.0, 18.8), PI * 0.5, "")
	_prop(RACK, Vector3(0.85, 0.0, 37.4), PI * 0.5, "")
	# Beside the elec_a door, on the west jamb. The opening itself is x 1.4–2.6.
	_prop(WALL_PANEL, Vector3(0.70, 1.35, 15.896), PI, "ElecWallPanel")
	_prop(WALL_PANEL, Vector3(2.0, 1.35, 43.82), PI, "")
	_prop(WALL_PANEL, Vector3(14.2, 1.35, 15.82), PI, "")
	_prop(SHELF, Vector3(0.7, 0.0, 9.2), PI * 0.5, "")
	_prop(SHELF, Vector3(0.7, 0.0, 21.2), PI * 0.5, "")
	_prop(SHELF, Vector3(0.7, 0.0, 41.2), PI * 0.5, "")
	_prop(SHELF, Vector3(6.6, 0.0, 9.3), -PI * 0.5, "")
	_prop(CABINET, Vector3(0.85, 0.0, 34.6), PI * 0.5, "")
	_prop(LADDER, Vector3(2.5, 0.0, 34.7), 0.4, "")
	_prop(BIN, Vector3(6.4, 0.0, 13.4), 0.2, "")
	_prop(TABLE, Vector3(1.55, 0.0, 30.45), 0.0, "NightDesk")
	_prop(CHAIR, Vector3(1.55, 0.0, 29.45), 0.0, "")
	_prop(EXTINGUISHER, Vector3(24.6, 0.0, 48.6), 0.0, "")
	_prop(EXTINGUISHER, Vector3(26.5, 0.0, 54.4), 0.2, "")
	_prop(CABINET, Vector3(9.2, 0.0, 53.2), PI, "")


func _desk(at: Vector3, node_name: String) -> void:
	_prop(TABLE, at, 0.0, node_name)
	_prop(CHAIR, at + Vector3(0.0, 0.0, -0.85), 0.0, "")
	_prop(CRT, at + Vector3(0.0, 0.82, 0.18), PI, "")
	_prop(KEYBOARD, at + Vector3(0.0, 0.82, -0.15), PI, "")


func _prop(scene: PackedScene, at: Vector3, yaw: float, node_name: String) -> void:
	var node := scene.instantiate() as Node3D
	node.position = at
	node.rotation.y = yaw
	if node_name != "":
		node.name = node_name
	add_child(node)


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car"):
		return
	var light := OmniLight3D.new()
	light.position = Vector3(cell.x * CELL + 2.0, 2.95, cell.y * CELL + 2.0)
	light.shadow_enabled = false
	light.omni_range = 7.5
	if _concrete.has(room):
		light.light_color = Color(0.7, 0.78, 0.84)
		light.light_energy = 0.62
		if room.begins_with("mech") or room.begins_with("elec"):
			light.light_energy = 0.48
			light.light_color = Color(0.58, 0.7, 0.8)
	else:
		light.light_color = Color(0.96, 0.93, 0.84)
		light.light_energy = 1.02
	add_child(light)


func _measure() -> Dictionary:
	var names: Dictionary = {}
	for key in _rooms.keys():
		var room := str(_rooms[key])
		if _hall(room) or room.ends_with("car"):
			continue
		names[room] = true
	var seen: Dictionary = {}
	var queue: Array[Vector2i] = [Vector2i(5, 1)]
	seen[Vector2i(5, 1)] = true
	var head := 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for edge in ["n", "s", "e", "w"]:
			var other: Vector2i = cell + _delta(edge)
			if not _cells.has(other) or seen.has(other):
				continue
			var kind := _kind(cell, edge)
			if kind == "wall" or kind == "window":
				continue
			seen[other] = true
			queue.append(other)
	var reached: Dictionary = {}
	var missed: Array[String] = []
	for room_name in names.keys():
		var hit := false
		for key in _rooms.keys():
			if str(_rooms[key]) != str(room_name):
				continue
			if seen.has(key):
				hit = true
				break
		if hit:
			reached[room_name] = true
		else:
			missed.append(str(room_name))
	var dead: Array[String] = []
	for room_name in names.keys():
		var neighbors: Dictionary = {}
		for key in _rooms.keys():
			if str(_rooms[key]) != str(room_name):
				continue
			var cell: Vector2i = key
			for edge in ["n", "s", "e", "w"]:
				var other: Vector2i = cell + _delta(edge)
				if not _cells.has(other):
					continue
				var kind := _kind(cell, edge)
				if kind == "wall" or kind == "window":
					continue
				var next := str(_rooms[other])
				if next != str(room_name):
					neighbors[next] = true
		if neighbors.size() == 1:
			dead.append(str(room_name))
	return {
		"rooms": names.size(),
		"reachable": reached.size(),
		"missed": missed,
		"dead_ends": dead.size(),
		"dead": dead,
		"cells": _cells.size(),
	}


func _kind(cell: Vector2i, edge: String) -> String:
	var key := _canon(cell, edge)
	if _overrides.has(key):
		return str(_overrides[key])
	var other := cell + _delta(edge)
	if not _cells.has(other):
		if edge == "e" and _window_room(str(_rooms.get(cell, ""))):
			return "window"
		return "wall"
	var here := str(_rooms[cell])
	var there := str(_rooms[other])
	if here == there or (_hall(here) and _hall(there)):
		return "none"
	return "wall"


func _window_room(room: String) -> bool:
	if room == "" or _hall(room) or room.ends_with("car") or _shaft_room(room):
		return false
	return not _concrete.has(room)


func _hall(room: String) -> bool:
	return room.begins_with("hall")


func _shaft_room(room: String) -> bool:
	return room == "stair_well" or room == "upper_landing"


func _shaft_cell(cell: Vector2i) -> bool:
	return _cells.has(cell) and _shaft_room(str(_rooms[cell]))


func _stair_entrance(a: Vector2i, b: Vector2i) -> bool:
	if not _cells.has(a) or not _cells.has(b):
		return false
	var left := str(_rooms[a])
	var right := str(_rooms[b])
	return (left == "stair_vest" and right == "stair_well") or (left == "stair_well" and right == "stair_vest")


func _door_frame(cell: Vector2i, edge: String, seal: bool, node_name: String) -> Node3D:
	var frame := DOOR.instantiate() as Node3D
	frame.name = node_name
	var leaf := frame.get_node(^"Door")
	leaf.set_script(STAIR)
	leaf.set("upper_seal", seal)
	_place_node(frame, cell, edge)
	return frame


func _shaft_doors(cell: Vector2i, edge: String) -> void:
	var doors := ElevatorDoors.new()
	doors.build("05", _outside_z(cell, edge))
	_place_node(doors, cell, edge)
	doors.set_car_here(true)
	_car_doors[_car_beside(cell, edge)] = doors


func _outside_z(cell: Vector2i, edge: String) -> float:
	var owner := cell
	var side := edge
	var other := cell + _delta(edge)
	if _cells.has(other) and (other.x < cell.x or (other.x == cell.x and other.y < cell.y)):
		owner = other
		side = _opposite(edge)
	var ahead := owner + _delta(side)
	var into_car := str(_rooms.get(ahead, "")).ends_with("car")
	return -0.12 if into_car else 0.12


func _car_beside(cell: Vector2i, edge: String) -> Vector2i:
	if str(_rooms.get(cell, "")).ends_with("car"):
		return cell
	var other := cell + _delta(edge)
	if str(_rooms.get(other, "")).ends_with("car"):
		return other
	return cell


func _ramp(node_name: String, x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, paint: Material, tail: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	# The underside is inset so neither end of the flight presents a riser to the capsule.
	var drop := 0.45
	var inset := 0.4
	var end_z := z1 + tail
	for x in [x0, x1]:
		pts.append(Vector3(x, y0, z0))
		pts.append(Vector3(x, y0 - drop, z0 + inset))
		pts.append(Vector3(x, y1, z1))
		pts.append(Vector3(x, y1, end_z))
		pts.append(Vector3(x, y1 - drop, end_z - inset))
	shape.points = pts
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(x0, y0, z0)
	var b := Vector3(x1, y0, z0)
	var c := Vector3(x1, y1, z1)
	var d := Vector3(x0, y1, z1)
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)
	tool.add_vertex(a)
	tool.add_vertex(c)
	tool.add_vertex(d)
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = paint
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _steps(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, paint: Material) -> void:
	var count := 8
	for i in count:
		var t := (float(i) + 0.5) / float(count)
		var z := lerpf(z0, z1, t)
		var y := lerpf(y0, y1, t)
		_visual(Vector3((x0 + x1) * 0.5, y, z), Vector3(x1 - x0 - 0.08, 0.035, 0.22), paint)


func _slab(x0: float, x1: float, z0: float, z1: float, top: float, paint: Material) -> void:
	_wall_box(Vector3((x0 + x1) * 0.5, top - 0.08, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.12, z1 - z0), paint)


## Flat tread whose near edge slopes back under the flight, so the capsule does not hit a riser.
func _flat(node_name: String, x0: float, x1: float, z0: float, z1: float, top: float, paint: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	var inset := 0.34
	for x in [x0, x1]:
		pts.append(Vector3(x, top, z0))
		pts.append(Vector3(x, top - 0.4, z0 + inset))
		pts.append(Vector3(x, top, z1))
		pts.append(Vector3(x, top - 0.4, z1))
	shape.points = pts
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	_visual(Vector3((x0 + x1) * 0.5, top - 0.02, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.04, z1 - z0), paint)


func _rail(x: float, z0: float, z1: float, y0: float, y1: float, paint: Material) -> void:
	var length := Vector2(z1 - z0, y1 - y0).length()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.04, 0.04, length)
	mesh.mesh = box
	mesh.position = Vector3(x, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	mesh.rotation.x = -atan2(y1 - y0, z1 - z0)
	mesh.material_override = paint
	add_child(mesh)


func _wall_box(at: Vector3, size: Vector3, paint: Material) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = paint
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = size
	shape.shape = collision
	body.add_child(shape)
	add_child(body)


func _visual(at: Vector3, size: Vector3, paint: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	mesh.material_override = paint
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _paint(color: Color, rough: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	return material


func _above_opening(node: Node3D) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(4.0, LIFT, 0.16)
	mesh.mesh = box
	mesh.position = Vector3(2.0, 3.0 + LIFT * 0.5, 0.0)
	mesh.material_override = _paint(Color(0.73, 0.69, 0.6), 0.82)
	node.add_child(mesh)


func _module(packed: PackedScene, cell: Vector2i) -> Node3D:
	var node := packed.instantiate() as Node3D
	node.position = Vector3(cell.x * CELL, 0.0, cell.y * CELL)
	add_child(node)
	return node


func _place(packed: PackedScene, cell: Vector2i, edge: String) -> Node3D:
	var node := packed.instantiate() as Node3D
	_place_node(node, cell, edge)
	return node


func _place_node(node: Node3D, cell: Vector2i, edge: String) -> void:
	var owner := cell
	var side := edge
	var other := cell + _delta(edge)
	if _cells.has(other) and (other.x < cell.x or (other.x == cell.x and other.y < cell.y)):
		owner = other
		side = _opposite(edge)
	var pos := Vector3(owner.x * CELL, 0.0, owner.y * CELL)
	var rot := 0.0
	match side:
		"n":
			pos.z += CELL
		"s":
			pos.x += CELL
			rot = PI
		"e":
			pos.x += CELL
			pos.z += CELL
			rot = PI * 0.5
		"w":
			rot = -PI * 0.5
	node.position = pos
	node.rotation.y = rot
	add_child(node)


func _lift(node: Node3D) -> void:
	node.scale.y = (3.0 + LIFT) / 3.0


func _marker(marker_name: String, at: Vector3, yaw: float) -> void:
	var marker := Node3D.new()
	marker.name = marker_name
	marker.position = at
	marker.rotation.y = yaw
	add_child(marker)


func _canon(cell: Vector2i, edge: String) -> String:
	var owner := cell
	var side := edge
	var other := cell + _delta(edge)
	if other.x < cell.x or (other.x == cell.x and other.y < cell.y):
		owner = other
		side = _opposite(edge)
	return "%d,%d,%s" % [owner.x, owner.y, side]


func _edge_to(a: Vector2i, b: Vector2i) -> String:
	var step := b - a
	if step == Vector2i(0, 1):
		return "n"
	if step == Vector2i(0, -1):
		return "s"
	if step == Vector2i(1, 0):
		return "e"
	return "w"


func _delta(edge: String) -> Vector2i:
	match edge:
		"n":
			return Vector2i(0, 1)
		"s":
			return Vector2i(0, -1)
		"e":
			return Vector2i(1, 0)
		_:
			return Vector2i(-1, 0)


func _opposite(edge: String) -> String:
	match edge:
		"n":
			return "s"
		"s":
			return "n"
		"e":
			return "w"
		_:
			return "e"
