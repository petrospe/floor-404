extends Node3D
## Floor 5, the detour. Corporate rooms sit on the east band, service rooms on the west.
## The down car still uses the eight-wire panel. The up car does not.
## The maintenance stair is the only route to Floor 6.

const CELL := 4.0
const LIFT := 0.4

const CARPET := preload("res://scenes/modular/carpet_4x4.tscn")
const CONCRETE := preload("res://scenes/modular/concrete_4x4.tscn")
const CEILING := preload("res://scenes/modular/ceiling_4x4.tscn")
const LIGHT := preload("res://scenes/modular/light_panel.tscn")
const FAULTY_LAMP := preload("res://scripts/floor_05_lamp.gd")
const BURNT_ROOMS := ["south_vest", "off_04", "off_07", "gallery", "valve", "cage", "pipe_room"]
const FLICKER_ROOMS := [
	"store_a", "supply", "off_02", "off_03", "off_11", "it_closet", "off_08",
	"meeting_a", "locker", "workshop", "manager_b", "store_d", "break",
]
const FLICKER_HALLS := [
	Vector2i(3, 1), Vector2i(1, 3), Vector2i(5, 2), Vector2i(5, 5),
	Vector2i(1, 6), Vector2i(4, 6), Vector2i(1, 9), Vector2i(5, 9),
	Vector2i(2, 11), Vector2i(5, 11),
]
const WALL := preload("res://scenes/modular/wall_4x3.tscn")
const WINDOW := preload("res://scenes/modular/window_wall.tscn")
const DOOR := preload("res://scenes/modular/door_frame.tscn")
const PLAYER := preload("res://scenes/player.tscn")
const CABIN := preload("res://scripts/elevator_cabin.gd")
const PANEL := preload("res://scripts/electrical_panel.gd")
const STAIR := preload("res://scripts/stair_door.gd")
const STALL_DOOR := preload("res://scripts/door.gd")
const CARD := preload("res://scripts/access_card.gd")
const CONDEMNED := preload("res://scripts/condemned_panel.gd")
const CABINET_LINK := preload("res://scripts/cabinet_panel_link.gd")
const STORY := preload("res://scripts/story/floor_05_story.gd")
const ATMOSPHERE := preload("res://scripts/audio/floor_05_atmosphere.gd")
const TABLE := preload("res://models/blendkit/conference.glb")
const TASK_BOARD := preload("res://scenes/modular/glass_board.tscn")
const BOOKS := preload("res://models/blendkit/books.glb")
const PENCIL_CUP := preload("res://models/blendkit/pencil_cup.glb")
const DESK_TOP := 0.815
const CHAIR := preload("res://models/blendkit/office_chair.glb")
const CRT := preload("res://models/blendkit/crt.glb")
const KEYBOARD := preload("res://models/blendkit/keyboard_white_1k.glb")
const SHELF := preload("res://models/blendkit/shelf.glb")
const CABINET := preload("res://scenes/modular/filing_cabinet.tscn")
const RACK := preload("res://models/blendkit/server_rack.glb")
const PLANT := preload("res://models/blendkit/plant.glb")
const EXTINGUISHER := preload("res://models/blendkit/extinguisher.glb")
const COPIER := preload("res://models/blendkit/copier.glb")
const FRIDGE := preload("res://models/blendkit/fridge.glb")
const TOILET_MODEL := preload("res://models/blendkit/toilet.glb")
const SINK := preload("res://models/blendkit/sink.glb")
const WC_FINISH := preload("res://scripts/restroom_finish.gd")
const BATHROOM_SIGN := preload("res://models/blendkit/bathroom_sign.glb")
const SEALED_DOOR := preload("res://scripts/sealed_fire_door.gd")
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


var panel_access := preload("res://scripts/panel_access.gd").new("F05")


func _ready() -> void:
	add_to_group(&"f05_floor")
	GameState.note_floor(floor_id)
	_define()
	_environment()
	_shell()
	preload("res://scripts/wall_corners.gd").install(self, true)
	_cars()
	_service_panels()
	_build_stair()
	preload("res://scripts/service_finish.gd").install(self, _rooms)
	_furnish()
	_dark_phones()
	_card()
	STORY.install(self)
	_signs()
	var outlet_cells := {}
	for cell in _rooms:
		if not _shaft_cell(cell) and not str(_rooms[cell]).ends_with("car"):
			outlet_cells[cell] = _rooms[cell]
	preload("res://scripts/room_furnishings.gd").install(self, floor_id)
	preload("res://scripts/wall_outlets.gd").new().install(self, outlet_cells, _outlet_edge, [
		[Vector3(0.15, 0.30, 53.0), Vector3.RIGHT],
		[Vector3(0.15, 2.00, 57.6), Vector3.RIGHT],
		[Vector3(3.85, 3.70, 53.2), Vector3.LEFT],
	])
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
	preload("res://scripts/indoor_lighting.gd").install(self)


func _outlet_edge(cell: Vector2i, edge: String) -> String:
	if _shaft_cell(cell + _delta(edge)):
		return "shaft"
	return _kind(cell, edge)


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
	# One unlocked door at each carpet/service threshold. The last link is two bays wide.
	for row in [1, 6, 11]:
		_door(Vector2i(1, row), Vector2i(2, row))
	_overrides[_canon(Vector2i(1, 12), "e")] = "wall"
	# One unlocked door at each carpet/service threshold. The last link is two bays wide.
	for row in [1, 6, 11]:
		_door(Vector2i(1, row), Vector2i(2, row))
	_overrides[_canon(Vector2i(1, 12), "e")] = "wall"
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
					_door_frame(cell, edge, false, "StairDoor")
				continue
			match _kind(cell, edge):
				"wall":
					_lift(_place(WALL, cell, edge))
				"window":
					_lift(_place(WINDOW, cell, edge))
				"door":
					var frame := _place(DOOR, cell, edge)
					panel_access.register(frame, id, _rooms[cell], _rooms.get(other, ""), _delta(edge))
					if _reverse_swing(cell, edge):
						frame.get_node(^"Door").set("open_angle_degrees", -90.0)
				"elevator":
					_shaft_doors(cell, edge)
				_:
					pass


func _reverse_swing(cell: Vector2i, edge: String) -> bool:
	# Swing away from the long side of the desks and the break table.
	for pair in [["reception", "copy"], ["off_01", "off_02"], ["off_02", "off_11"],
			["off_03", "off_04"], ["off_05", "off_06"], ["off_08", "phone"],
			["off_09", "off_10"], ["manager_a", "manager_b"],
			["meeting_a", "meeting_b"], ["break", "restroom"]]:
		if _between(cell, edge, pair[0], pair[1]):
			return true
	return false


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
	# North wall of the down closet, where the black plate was. Face south, into the room.
	var closet := _wall_cabinet(Vector3(18.0, 0.0, 11.94), PI, "DownPanelCabinet")
	var panel := PANEL.new()
	panel.name = "F05DownElectrical"
	panel.panel_id = "F05_DOWN_PANEL"
	panel.show_plate = false
	# Cabinet origin is flush with the plaster. Housing starts 4 mm forward.
	panel.position = Vector3(0.0, 2.10, -0.004)
	panel.rotation.y = PI
	closet.add_child(panel)
	var cabinet := CONDEMNED.new()
	cabinet.name = "F05UpCabinet"
	cabinet.panel_id = "F05_UP_PANEL"
	# North wall of the up-panel room. Same mount as the down cabinet.
	_mount_control(cabinet, Vector3(30.2, 0.0, 51.94), PI)
	# Passive distribution boxes flank the condemned cabinet, above the rail.
	var distribution := preload("res://models/blendkit/panel.glb")
	for x in [28.58, 29.28, 31.18]:
		_prop(distribution, Vector3(x, 1.25, 51.94), PI, "")


func _wall_cabinet(at: Vector3, yaw: float, node_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.set_script(CABINET_LINK)
	var box := _mount_control(root, at, yaw)
	var body := StaticBody3D.new()
	body.position = box.get_center()
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = box.size
	shape.shape = collision
	body.add_child(shape)
	root.add_child(body)
	return root


## Floor-standing cabinet. Local +Z points into the room and the back sits on the wall.
func _mount_control(root: Node3D, at: Vector3, yaw: float) -> AABB:
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	var mesh := CONTROL_PANEL.instantiate() as Node3D
	mesh.rotation.x = PI * 0.5
	root.add_child(mesh)
	var box := _bounds_in(root, mesh)
	mesh.position.y -= box.position.y
	box = _bounds_in(root, mesh)
	mesh.position.z -= box.position.z
	box = _bounds_in(root, mesh)
	if root is StaticBody3D:
		var shape := CollisionShape3D.new()
		var collision := BoxShape3D.new()
		collision.size = box.size
		shape.shape = collision
		shape.position = box.get_center()
		root.add_child(shape)
	return box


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
	# East jamb of the office door, on the wall. The peg points into the room.
	var hook := Node3D.new()
	hook.name = "FacilitiesHook"
	hook.position = Vector3(3.90, 1.48, 31.15)
	hook.rotation.y = PI
	add_child(hook)
	_peg(hook, Vector3(0.06, 0.0, 0.0), Vector3(0.12, 0.025, 0.03))
	_peg(hook, Vector3(0.0, -0.03, 0.0), Vector3(0.025, 0.08, 0.025))
	var card := CARD.new()
	card.name = "S5Card"
	card.position = Vector3(3.882, 1.36, 31.15)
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
	var doors := _car_doors.get(Vector2i(5, 13)) as Node3D
	# On the right leaf, so the notice rides with the door.
	_paper(_door_leaf(doors), "UpServiceSign", "OUT OF SERVICE", Vector3(0.0, 0.42, -0.046), Vector2(0.46, 0.13), Color(0.55, 0.08, 0.06))
	var sign := preload("res://scripts/exit_sign.gd").new()
	sign.name = "StairExitSign"
	sign.position = Vector3(2, 2.84, 51.94)
	sign.rotation.y = PI
	add_child(sign)


func _door_leaf(doors: Node3D) -> Node3D:
	var best: Node3D = doors
	var best_distance := 10.0
	var want := Vector3(2.4, 1.26, 0.02)
	for child in doors.get_children():
		if not child is MeshInstance3D:
			continue
		var distance := (child as Node3D).position.distance_to(want)
		if distance < best_distance:
			best = child as Node3D
			best_distance = distance
	return best


func _paper(parent: Node3D, node_name: String, text: String, at: Vector3, size: Vector2, ink: Color) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	# Label3D reads on local +Z. Yaw PI turns that face toward the reader.
	root.rotation.y = PI
	parent.add_child(root)
	var sheet := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(size.x, size.y, 0.006)
	sheet.mesh = box
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.90, 0.88, 0.80)
	paper.roughness = 0.84
	sheet.material_override = paper
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(sheet)
	var label := Label3D.new()
	label.text = text
	label.position = Vector3(0.0, 0.0, 0.004)
	label.font_size = 32
	label.pixel_size = 0.00105
	label.width = size.x * 0.86 / label.pixel_size
	label.modulate = ink
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(label)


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
	_marker("FromF06Stair", Vector3(2.96, 3.45, 53.2), PI)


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
	_shot("ShotStairs", Vector3(0.95, 1.58, 53.2), Vector3(0.9, 2.1, 56.2))
	_shot("ShotLanding", Vector3(2.96, 4.98, 53.35), Vector3(2.96, 4.6, 52.3))


func _shot(node_name: String, at: Vector3, look: Vector3) -> void:
	var marker := Node3D.new()
	marker.name = node_name
	marker.position = at
	add_child(marker)
	marker.look_at(look, Vector3.UP)


## Two flights, ten risers each. Rise 0.17 m, tread 0.29 m, total 3.40 m.
## The west flight climbs north. The east flight returns south to the fire door.
func _build_stair() -> void:
	var wall := _paint(Color(0.70, 0.70, 0.67), 0.92)
	var concrete := _paint(Color(0.50, 0.51, 0.49), 0.9)
	concrete.cull_mode = BaseMaterial3D.CULL_DISABLED
	var nosing := _paint(Color(0.24, 0.25, 0.26), 0.48)
	var steel := _paint(Color(0.16, 0.17, 0.18), 0.5)
	steel.metallic = 0.4
	var door_steel := _paint(Color(0.21, 0.22, 0.24), 0.42)
	door_steel.metallic = 0.32
	var frame_steel := _paint(Color(0.11, 0.11, 0.12), 0.46)
	frame_steel.metallic = 0.35
	# Shell. The shaft cells have no modular walls, so this box is the enclosure.
	# One slab for the three shaft cells. Meet the vestibule at z = 52
	# without overlapping its tile or doubling up the floor below the stairs.
	_wall_box(Vector3(2.0, -0.12, 58.0), Vector3(CELL, 0.24, 3.0 * CELL), concrete)
	# Start inside the doorway shell at z=52, keeping the far end at 64.18.
	for x in [0.05, 3.95]:
		_wall_box(Vector3(x, 2.95, 58.09), Vector3(0.2, 5.9, 12.18), wall)
	_wall_box(Vector3(2.0, 2.95, 63.98), Vector3(4.24, 5.9, 0.2), wall)
	_wall_box(Vector3(2.0, 5.98, 58.0), Vector3(4.24, 0.16, 12.36), wall)
	# Shell spans 51.96 to 52.11, behind the 51.94 finish and inside the casing.
	_wall_box(Vector3(0.68, 2.95, 52.035), Vector3(1.40, 5.9, 0.15), wall)
	_wall_box(Vector3(3.32, 2.95, 52.035), Vector3(1.40, 5.9, 0.15), wall)
	# Start at 2.48 m behind the black lintel to cover the vestibule finish.
	_wall_box(Vector3(2.0, 4.19, 52.035), Vector3(1.24, 3.42, 0.15), wall)
	# Flights and landings. Collision ramps stay under the treads.
	# Embed the outer ends 1 cm into the side walls (inner faces x=0.15 and 3.85).
	var west := 0.14
	var east := 3.86
	_flight(west, 1.64, 53.95, 1.0, 0.0, concrete, nosing)
	_soffit(west, 1.6, 53.95, 0.0, 56.56, 1.53, concrete)
	_flight(2.16, east, 56.56, -1.0, 1.7, concrete, nosing)
	_soffit(2.2, east, 56.56, 1.7, 53.95, 3.23, concrete)
	_visual(Vector3(2.0, 1.615, 57.56), Vector3(east - west, 0.17, 2.0), concrete)
	# Meet the door wall at z = 52.38 without overlapping its underside at y = 3.23.
	_visual(Vector3(3.01, 3.315, 53.165), Vector3(east - 2.16, 0.17, 1.57), concrete)
	_wall_box(Vector3(1.9, 0.765, 56.56), Vector3(0.52, 1.53, 0.1), concrete)
	_wall_box(Vector3(2.0, 2.95, 58.68), Vector3(east - west, 5.9, 0.16), wall)
	_ramp("FlightLower", 0.34, 1.5, 53.7, 56.45, 0.0, 1.7, 0.55)
	_flat("MidLanding", 0.28, 3.66, 56.5, 58.58, 1.7, 1.0)
	_ramp("FlightUpper", 2.3, 3.62, 56.9, 54.05, 1.7, 3.4, 0.55)
	_flat("UpperLanding", 2.3, 3.62, 53.9, 52.36, 3.4, -1.0)
	_well_rails(steel)
	_wall_handrail(0.26, 54.1, 1.17, 56.56, 2.7, steel)
	_wall_handrail(3.74, 56.56, 2.7, 53.95, 4.4, steel)
	_wall_handrail(3.74, 53.95, 4.4, 52.5, 4.4, steel)
	_fixture(Vector3(0.95, 5.9, 53.35), 1.25)
	_fixture(Vector3(2.0, 5.9, 57.45), 1.35)
	_fixture(Vector3(2.96, 5.9, 53.15), 1.15)
	# Return the wall to the recessed frame and the underside of the upper landing.
	_visual(Vector3(3.0125, 4.565, 52.245), Vector3(east - 2.165, 2.67, 0.27), wall)
	# Steel stop behind the leaf covers the reveal between leaf and jambs.
	_visual(Vector3(2.96, 4.44, 52.39), Vector3(1.08, 2.08, 0.02), frame_steel)
	_fire_door(door_steel, frame_steel, steel)


func _flight(x0: float, x1: float, z_riser: float, direction: float, y_base: float, concrete: Material, nosing: Material) -> void:
	for i in 9:
		var y_top := y_base + float(i + 1) * 0.17
		var front := z_riser + direction * float(i) * 0.29
		var heel := front + direction * 0.29
		_wedge(x0, x1, front, heel, y_top, 0.17, concrete)
		_visual(Vector3((x0 + x1) * 0.5, y_top + 0.008, front + direction * 0.018), Vector3(x1 - x0, 0.016, 0.036), nosing)


func _wedge(x0: float, x1: float, z_riser: float, z_heel: float, y_top: float, rise: float, paint: Material) -> void:
	var y_riser := y_top - rise
	var top_front_l := Vector3(x0, y_top, z_riser)
	var top_front_r := Vector3(x1, y_top, z_riser)
	var top_heel_l := Vector3(x0, y_top, z_heel)
	var top_heel_r := Vector3(x1, y_top, z_heel)
	var bot_l := Vector3(x0, y_riser, z_riser)
	var bot_r := Vector3(x1, y_riser, z_riser)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tri(tool, top_front_l, top_heel_l, top_heel_r)
	_tri(tool, top_front_l, top_heel_r, top_front_r)
	_tri(tool, bot_l, top_front_l, top_front_r)
	_tri(tool, bot_l, top_front_r, bot_r)
	_tri(tool, bot_l, top_heel_l, top_front_l)
	_tri(tool, bot_r, top_front_r, top_heel_r)
	tool.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = paint
	add_child(mesh)


func _tri(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


func _soffit(x0: float, x1: float, z0: float, y0: float, z1: float, y1: float, paint: Material) -> void:
	var top := [Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)]
	var bot: Array[Vector3] = []
	for corner in top:
		bot.append(corner + Vector3(0.0, -0.14, 0.0))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tri(tool, top[0], top[2], top[1])
	_tri(tool, top[0], top[3], top[2])
	_tri(tool, bot[0], bot[1], bot[2])
	_tri(tool, bot[0], bot[2], bot[3])
	_tri(tool, top[0], bot[0], bot[3])
	_tri(tool, top[0], bot[3], top[3])
	_tri(tool, top[1], top[2], bot[2])
	_tri(tool, top[1], bot[2], bot[1])
	_tri(tool, top[0], top[1], bot[1])
	_tri(tool, top[0], bot[1], bot[0])
	_tri(tool, top[3], bot[3], bot[2])
	_tri(tool, top[3], bot[2], top[2])
	tool.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = paint
	add_child(mesh)


func _well_rails(steel: Material) -> void:
	_sloped_guard(1.7, 53.95, 1.17, 56.56, 2.7, 0.0, steel)
	_sloped_guard(2.1, 56.56, 2.7, 53.95, 4.4, 1.7, steel)
	_level_guard(1.64, 2.16, 56.56, 2.7, true, steel)
	_level_guard(2.1, 2.1, 53.95, 4.4, false, steel)
	for z in [53.2, 52.55]:
		_post(2.1, 3.4, 4.4, z, steel)
	_rail(2.1, 53.95, 52.45, 4.4, 4.4, steel)
	_rail(2.1, 53.95, 52.45, 3.9, 3.9, steel)
	_barrier(Vector3(2.12, 3.92, 53.15), Vector3(0.08, 1.04, 1.5))


func _sloped_guard(x: float, z0: float, y0: float, z1: float, y1: float, y_base: float, steel: Material) -> void:
	var direction := signf(z1 - z0)
	_rail(x, z0, z1, y0, y1, steel)
	_rail(x, z0, z1, y0 - 0.5, y1 - 0.5, steel)
	for i in 9:
		var z := z0 + direction * (float(i) + 0.5) * 0.29
		var foot := y_base + float(i + 1) * 0.17
		var along := (z - z0) / (z1 - z0)
		var rail_y := lerpf(y0, y1, along)
		_post(x, foot, rail_y, z, steel)
		_barrier(Vector3(x, (foot + rail_y) * 0.5, z), Vector3(0.07, rail_y - foot, 0.3))


func _level_guard(x0: float, x1: float, z: float, y: float, across: bool, steel: Material) -> void:
	if across:
		_visual(Vector3((x0 + x1) * 0.5, y, z), Vector3(x1 - x0, 0.035, 0.035), steel)
		_visual(Vector3((x0 + x1) * 0.5, y - 0.5, z), Vector3(x1 - x0, 0.028, 0.028), steel)
		_post(x0, y - 1.0, y, z, steel)
		_post(x1, y - 1.0, y, z, steel)
		_barrier(Vector3((x0 + x1) * 0.5, y - 0.48, z), Vector3(x1 - x0, 1.04, 0.07))
	else:
		_post(x0, y - 1.0, y, z, steel)


func _post(x: float, foot: float, top: float, z: float, steel: Material) -> void:
	_visual(Vector3(x, (foot + top) * 0.5, z), Vector3(0.032, top - foot, 0.032), steel)


func _wall_handrail(x: float, z0: float, y0: float, z1: float, y1: float, steel: Material) -> void:
	_rail(x, z0, z1, y0, y1, steel)
	var direction := signf(z1 - z0)
	var span := absf(z1 - z0)
	var count := maxi(int(span / 0.9), 1)
	var wall_x := 0.14 if x < 2.0 else 3.86
	var reach := absf(x - wall_x)
	for i in count + 1:
		var z := z0 + direction * span * float(i) / float(count)
		var y := lerpf(y0, y1, float(i) / float(count))
		_visual(Vector3((x + wall_x) * 0.5, y, z), Vector3(reach, 0.018, 0.022), steel)


func _barrier(at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = size
	shape.shape = collision
	body.add_child(shape)
	add_child(body)


func _fixture(at: Vector3, length: float) -> void:
	var housing := _paint(Color(0.62, 0.63, 0.64), 0.4)
	housing.metallic = 0.45
	_visual(Vector3(at.x, at.y - 0.025, at.z), Vector3(0.18, 0.05, length), housing)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.9, 0.92, 0.88)
	glow.emission_enabled = true
	glow.emission = Color(0.85, 0.9, 0.82)
	glow.emission_energy_multiplier = 1.15
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_visual(Vector3(at.x, at.y - 0.055, at.z), Vector3(0.07, 0.025, length - 0.12), glow)
	var light := OmniLight3D.new()
	light.position = Vector3(at.x, at.y - 0.2, at.z)
	light.light_color = Color(0.96, 0.97, 0.93)
	light.light_energy = 0.72
	light.omni_range = 5.4
	light.shadow_enabled = true
	light.shadow_bias = 0.16
	add_child(light)


func _fire_door(door_steel: Material, frame_steel: Material, bar: Material) -> void:
	var center := 2.96
	var floor_y := 3.4
	_wall_box(Vector3(2.3, 4.65, 52.38), Vector3(0.28, 2.5, 0.14), frame_steel)
	_wall_box(Vector3(3.62, 4.65, 52.38), Vector3(0.28, 2.5, 0.14), frame_steel)
	_wall_box(Vector3(center, 5.68, 52.38), Vector3(1.6, 0.44, 0.14), frame_steel)
	var leaf := StaticBody3D.new()
	leaf.name = "Floor6Door"
	leaf.set_script(SEALED_DOOR)
	leaf.position = Vector3(center, floor_y + 1.0, 52.4)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.94, 2.0, 0.055)
	mesh.mesh = box
	mesh.material_override = door_steel
	leaf.add_child(mesh)
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = Vector3(0.94, 2.0, 0.055)
	shape.shape = collision
	leaf.add_child(shape)
	add_child(leaf)
	_visual(Vector3(center, floor_y + 1.05, 52.47), Vector3(0.7, 0.04, 0.05), bar)
	_plate(leaf, "FLOOR 6", Vector3(0.0, 0.55, 0.04), Vector2(0.42, 0.14))


func _plate(parent: Node3D, text: String, at: Vector3, size: Vector2) -> void:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(size.x, size.y, 0.008)
	board.mesh = box
	board.position = Vector3(0.0, 0.0, -0.004)
	board.material_override = _paint(Color(0.86, 0.84, 0.76), 0.7)
	root.add_child(board)
	var label := Label3D.new()
	label.text = text
	label.position = Vector3(0.0, 0.0, 0.006)
	label.font_size = 28
	label.pixel_size = 0.001
	label.width = size.x * 0.86 / label.pixel_size
	label.modulate = Color(0.12, 0.1, 0.08)
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(label)


## One stall and a wall sink, matching the Floor 3 bowl: back to the wall, scaled, with a stall door.
func _restroom() -> void:
	WC_FINISH.tile_cell(self, Vector2i(7, 11), _kind)
	var wall_z := 47.90
	var scale := 1.48
	var gap := 0.250 * scale + 0.06
	var toilet := TOILET_MODEL.instantiate() as Node3D
	toilet.name = "RestroomToilet"
	toilet.position = Vector3(30.60, 0.0, wall_z - gap)
	toilet.rotation.y = PI
	toilet.scale = Vector3(scale, scale, scale)
	add_child(toilet)
	_block_prop(toilet)
	var bay0 := 30.05
	var bay1 := 31.15
	var front_z := wall_z - (gap + 0.369 * scale + 0.42)
	_stall_side(bay0, wall_z, front_z)
	_stall_side(bay1, wall_z, front_z)
	var door_w := 0.72
	var flank := (bay1 - bay0 - door_w) * 0.5
	_stall_fill(bay0 + flank * 0.5, front_z, flank)
	_stall_fill(bay1 - flank * 0.5, front_z, flank)
	_stall_door(Vector3(bay1 - flank, 0.0, front_z), door_w)
	var sink := WC_FINISH.make_sink(SINK)
	sink.name = "RestroomSink"
	# South wall. Local +Z faces into the room, the same way Floor 3 hangs a sink.
	sink.position = Vector3(29.30, 0.0, 44.40)
	sink.rotation.y = 0.0
	add_child(sink)
	_block_prop(sink)
	_mirror(Vector3(29.30, 1.62, 44.111))
	var bin := _prop(BIN, Vector3(30.30, 0.02, 44.40), 0.0, "RestroomBin")
	var bounds := _bounds_in(bin, bin)
	var factor := minf(0.52 / bounds.size.y, 0.38 / maxf(bounds.size.x, bounds.size.z))
	bin.scale = Vector3.ONE * factor
	bin.position.y -= bounds.position.y * factor
	_wc_signs()


## Same three plates as Floor 3, on the break-room side of the restroom door.
func _wc_signs() -> void:
	var corridor := Vector3(-1.0, 0.0, 0.0)
	var yaw := atan2(corridor.x, corridor.z)
	var tokens: Array[String] = ["DEFICIENTE", "MULHER", "HOMEM"]
	var alongs: Array[float] = [0.28, 0.72, 1.16]
	for i in tokens.size():
		var at := Vector3(28.1, 1.55, 44.0 + alongs[i]) + corridor * 0.16
		_wc_plate(at, yaw, tokens[i])


func _wc_plate(at: Vector3, yaw: float, token: String) -> void:
	var mount := Node3D.new()
	mount.name = "WcSymbol"
	mount.position = at
	mount.rotation.y = yaw
	add_child(mount)
	var sign := BATHROOM_SIGN.instantiate() as Node3D
	mount.add_child(sign)
	var plate := _find_plate(sign, token)
	if plate == null:
		mount.queue_free()
		return
	_keep_plate(sign, plate)
	_cull_sign_back(plate)
	sign.rotation.x = PI * 0.5
	sign.scale = Vector3(1.35, 1.35, 1.35)
	WC_FINISH.seat_sign(mount, sign, plate)


func _find_plate(root: Node, token: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and str(node.name).to_upper().contains(token):
			return node as MeshInstance3D
		for child in node.get_children():
			pending.append(child)
	return null


func _keep_plate(root: Node, plate: MeshInstance3D) -> void:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and node != plate:
			node.visible = false
		for child in node.get_children():
			pending.append(child)


func _cull_sign_back(plate: MeshInstance3D) -> void:
	var source := plate.mesh
	if source == null:
		return
	var cleaned := ArrayMesh.new()
	for surface in source.get_surface_count():
		var tool := MeshDataTool.new()
		if tool.create_from_surface(source, surface) != OK:
			continue
		var builder := SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		var format: int = source.surface_get_format(surface)
		var has_uv := (format & Mesh.ARRAY_FORMAT_TEX_UV) != 0
		var has_uv2 := (format & Mesh.ARRAY_FORMAT_TEX_UV2) != 0
		var has_tangent := (format & Mesh.ARRAY_FORMAT_TANGENT) != 0
		var has_color := (format & Mesh.ARRAY_FORMAT_COLOR) != 0
		for face in tool.get_face_count():
			if tool.get_face_normal(face).z < 0.5:
				continue
			for corner in 3:
				var idx := tool.get_face_vertex(face, corner)
				builder.set_normal(tool.get_vertex_normal(idx))
				if has_uv:
					builder.set_uv(tool.get_vertex_uv(idx))
				if has_uv2:
					builder.set_uv2(tool.get_vertex_uv2(idx))
				if has_tangent:
					builder.set_tangent(tool.get_vertex_tangent(idx))
				if has_color:
					builder.set_color(tool.get_vertex_color(idx))
				builder.add_vertex(tool.get_vertex(idx))
		var material := plate.get_active_material(surface)
		if material is BaseMaterial3D:
			var front := material.duplicate() as BaseMaterial3D
			front.cull_mode = BaseMaterial3D.CULL_BACK
			builder.set_material(front)
		elif material != null:
			builder.set_material(material)
		builder.commit(cleaned)
	plate.mesh = cleaned


func _stall_paint() -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.86, 0.87, 0.86)
	paint.roughness = 0.55
	return paint


func _stall_side(x: float, z0: float, z1: float) -> void:
	_wall_box(Vector3(x, 1.06, (z0 + z1) * 0.5), Vector3(0.04, 1.92, absf(z1 - z0)), _stall_paint())


func _stall_fill(x: float, z: float, width: float) -> void:
	if width < 0.04:
		return
	_wall_box(Vector3(x, 1.02, z), Vector3(width, 1.80, 0.04), _stall_paint())


func _stall_door(hinge: Vector3, width: float) -> void:
	var body := AnimatableBody3D.new()
	body.name = "StallDoor"
	body.position = hinge
	body.rotation.y = PI
	body.sync_to_physics = true
	body.set_script(STALL_DOOR)
	body.set("open_angle_degrees", -85.0)
	body.set("duration", 0.4)
	add_child(body)
	var height := 1.80
	var thick := 0.04
	var mesh_node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width, height, thick)
	mesh_node.mesh = box
	mesh_node.position = Vector3(width * 0.5, 0.12 + height * 0.5, 0.0)
	mesh_node.material_override = _stall_paint()
	body.add_child(mesh_node)
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = box.size
	shape.shape = collision
	shape.position = mesh_node.position
	body.add_child(shape)
	DoorKnob.attach(body, Vector3(width - 0.09, 0.98, thick * 0.5), false, 0.11)


func _mirror(at: Vector3) -> void:
	var mirror := preload("res://models/blendkit/mirror.glb").instantiate() as Node3D
	mirror.position = at
	mirror.rotation.x = PI * 0.5
	mirror.scale = Vector3.ONE * 1.6
	add_child(mirror)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.012, 0.012, 0.014)
	glass.metallic = 0.62
	glass.roughness = 0.07
	for mesh in mirror.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = glass


func _dark_phones() -> void:
	var calls := preload("res://scripts/office_calls.gd").new()
	var paint := _paint(Color("504840"), 0.65)
	for cell in [Vector2i(7,3), Vector2i(6,5), Vector2i(8,9)]:
		for edge in ["e", "w", "n", "s"]:
			if _kind(cell, edge) != "wall":
				continue
			var d := _delta(edge)
			var outward := Vector3(d.x, 0, d.y)
			var at := Vector3(cell.x * CELL + 2, 0.88, cell.y * CELL + 2) + outward * 1.72
			_wall_box(at, Vector3(0.62, 0.05, 0.62) - outward.abs() * 0.22, paint)
			calls.place(self, 5, at + Vector3.UP * 0.025, atan2(-outward.x, -outward.z))
			break


func _furnish() -> void:
	# Keep NightDesk clear for the log.
	_desk(Vector3(26.2, 0.0, 11.2), "CorporateDesk", -0.39, true)
	_desk(Vector3(26.2, 0.0, 19.2), "", 0.41, false)
	_desk(Vector3(26.2, 0.0, 31.2), "", -0.42, false)
	_desk(Vector3(26.0, 0.0, 35.2), "ManagerDesk", 0.40, true)
	var meeting := _prop(TABLE, Vector3(26.2, 0.0, 27.15), 0.0, "MeetingTable")
	_on_surface(meeting, PENCIL_CUP, Vector3(0.39, DESK_TOP, 0.03), 0.4)
	_on_surface(meeting, BOOKS, Vector3(-0.41, DESK_TOP, -0.12), -0.12)
	_prop(CHAIR, Vector3(26.2, 0.0, 26.15), 0.0, "")
	_prop(CRT, Vector3(26.2, DESK_TOP, 27.35), PI, "MeetingCRT")
	_prop(TABLE, Vector3(28.0, 0.0, 42.0), PI * 0.5, "ConferenceTable")
	_prop(CHAIR, Vector3(26.6, 0.0, 42.0), -PI * 0.5, "")
	_prop(CHAIR, Vector3(29.4, 0.0, 42.0), PI * 0.5, "")
	# Keep the lobby-to-copy route straight across reception at z = 6.
	var reception := _prop(TABLE, Vector3(25.3, 0.0, 4.75), 0.0, "ReceptionDesk")
	_on_surface(reception, PENCIL_CUP, Vector3(0.34, DESK_TOP, -0.12), -0.3)
	_on_surface(reception, BOOKS, Vector3(-0.26, DESK_TOP, 0.14), 0.24)
	_prop(CHAIR, Vector3(27.5, 0.0, 4.75), -PI * 0.5, "")
	_prop(PLANT, Vector3(27.4, 0.0, 7.35), 0.2, "")
	_prop(COPIER, Vector3(31.35, 0.0, 5.35), -PI * 0.5, "")
	# North wall of the break room, clear of both door swings.
	_prop(FRIDGE, Vector3(24.6, 0.0, 47.52), PI, "BreakFridge")
	# The table mesh extends 1.44 m to the right of its pivot. Leave room for the vendor.
	var break_table := _prop(TABLE, Vector3(25.72, 0, 47.23), 0, "BreakTable")
	break_table.scale.x = 0.87
	_prop(CHAIR, Vector3(24.65, 0, 44.65), 0.55, "")
	var equipment := preload("res://scripts/break_equipment.gd")
	equipment.vending(self,Vector3(27.4,0,47.32),PI)
	equipment.appliances(self,Vector3(25.8,0.815,47.23),PI,0.46)
	_restroom()
	_prop(RACK, Vector3(0.65, 0.0, 18.0), PI * 0.5, "MechanicalBay")
	_prop(RACK, Vector3(11.28, 0.0, 22.0), -PI * 0.5, "")
	_prop(RACK, Vector3(0.85, 0.0, 37.4), PI * 0.5, "")
	# Beside the elec_a door, on the west jamb. The opening itself is x 1.4–2.6.
	_prop(WALL_PANEL, Vector3(0.70, 1.35, 15.94), PI, "ElecWallPanel")
	_prop(WALL_PANEL, Vector3(2.0, 1.35, 43.94), PI, "")
	_prop(WALL_PANEL, Vector3(14.2, 1.35, 15.94), PI, "")
	_stock_shelf(Vector3(0.7, 0.0, 9.2), [-0.26, 0.18, -0.08])
	_stock_shelf(Vector3(0.7, 0.0, 21.2), [0.20, -0.24, 0.27])
	_stock_shelf(Vector3(0.7, 0.0, 41.2), [0.06, 0.26, -0.22])
	_stock_shelf(Vector3(8.55, 0.0, 8.95), [-0.18, -0.04, 0.23])
	_prop(CABINET, Vector3(0.85, 0.0, 34.6), PI * 0.5, "")
	_prop(LADDER, Vector3(0.75, 0.0, 33.05), 0.0, "")
	_prop(BIN, Vector3(8.65, 0.0, 12.65), 0.2, "")
	# South wall. The north door used to swing through the old desk.
	_prop(TABLE, Vector3(1.74, 0.0, 28.73), PI, "NightDesk")
	_prop(CHAIR, Vector3(1.74, 0.0, 29.58), PI, "")
	_prop(EXTINGUISHER, Vector3(24.6, 0.0, 48.6), 0.0, "")
	_prop(EXTINGUISHER, Vector3(27.58, 0.0, 53.75), 0.2, "AlcoveExtinguisher")
	var alcove := _prop(SHELF, Vector3(25.28, 0, 55.55), PI, "AlcoveShelf")
	preload("res://scripts/shelf_stock.gd").new().fill(alcove, alcove.position, true)
	_prop(LADDER, Vector3(27.03, 0, 55.08), 0.0, "AlcoveLadder")
	# Stair approach, service bays, down panel and office corridor.
	for spot in [Vector2(5.2, 51.60), Vector2(4.40, 40.55), Vector2(4.40, 16.55),
			Vector2(16.55, 7.60), Vector2(20.40, 21.2), Vector2(20.40, 38.5)]:
		var unit := _prop(EXTINGUISHER, Vector3(spot.x, 0, spot.y), 0.0, "")
		var bounds := _bounds_in(unit, unit)
		unit.position += Vector3.UP * bounds.size.y * 0.5 - bounds.get_center()
		unit.add_to_group(&"hall_extinguishers")
	_prop(CABINET, Vector3(9.2, 0.0, 53.2), PI, "")
	_furnish_offices()
	_furnish_service()


func _furnish_offices() -> void:
	# Leave offices 04 and 07 and the gallery stripped. Keep cross-room routes open.
	_desk(Vector3(29.95, 0, 11.23), "", -0.42, false)
	_desk(Vector3(25.85, 0, 15.18), "", 0.43, true)
	_desk(Vector3(33.95, 0, 15.15), "", -0.42, true)
	_desk(Vector3(30.1, 0, 23.2), "", 0.43, false)
	_desk(Vector3(30.3, 0, 35.2), "", -0.4, true)
	_desk(Vector3(25.8, 0, 39.2), "", 0.42, false)
	# Window office 11 faces the opposite way, away from its north door.
	var desk := _prop(TABLE, Vector3(34, 0, 8.75), PI, "")
	_on_surface(desk, BOOKS, Vector3(0.39, DESK_TOP, -0.1), -0.15)
	_prop(CHAIR, Vector3(34, 0, 9.6), PI, "")
	_prop(CRT, Vector3(34, DESK_TOP, 8.57), 0, "")
	_prop(KEYBOARD, Vector3(34, DESK_TOP, 8.9), 0, "")
	for at in [Vector3(24.65, 0, 8.65), Vector3(35.3, 0, 8.7),
			Vector3(28.7, 0, 20.65), Vector3(28.65, 0, 28.7),
			Vector3(24.65, 0, 32.65), Vector3(28.65, 0, 32.65)]:
		_prop(CABINET, at, 0, "")
	for at in [Vector3(27.3, 0, 12.58), Vector3(27.3, 0, 16.58),
			Vector3(35.25, 0, 12.7), Vector3(27.25, 0, 28.58), Vector3(31.3, 0, 40.7)]:
		_prop(PLANT, at, 0.4, "")
	_prop(COPIER, Vector3(31.35, 0, 17.8), -PI * 0.5, "")
	_prop(CHAIR, Vector3(34.85, 0, 22.7), -PI * 0.25, "")
	_prop(CHAIR, Vector3(31.1, 0, 25.1), -PI * 0.4, "")
	_stock_shelf(Vector3(24.45, 0, 36.9), [0.2, -0.18, 0.08])
	_prop(COPIER, Vector3(29.65, 0, 39.2), PI, "")
	for at in [Vector3(26, 1.62, 15.9), Vector3(26, 1.62, 27.9),
			Vector3(30.35, 1.62, 43.9), Vector3(29.65, 1.62, 39.9)]:
		var board := TASK_BOARD.instantiate() as Node3D
		board.position = at
		board.rotation = Vector3(PI * 0.5, PI, 0)
		add_child(board)


func _furnish_service() -> void:
	# Keep the four-way cage, pipe room, valve room and south vestibule clear.
	_prop(RACK, Vector3(0.75, 0, 6), PI * 0.5, "")
	_prop(RACK, Vector3(11.25, 0, 18), -PI * 0.5, "")
	_prop(CABINET, Vector3(8.7, 0, 16.65), 0, "")
	_prop(LADDER, Vector3(0.8, 0, 11.05), 0, "")
	_prop(CABINET, Vector3(11.3, 0, 8.7), 0, "")
	# North wall of the janitor room, clear of the west/east route.
	var station := preload("res://scenes/modular/cleaning_station.tscn").instantiate() as Node3D
	station.position = Vector3(10, 0, 15.47)
	station.rotation.y = PI
	add_child(station)
	_prop(CABINET, Vector3(8.65, 0, 23.3), PI, "")
	_prop(CABINET, Vector3(0.65, 0, 31.3), PI, "")
	for z in [28.85, 30.0, 31.15]:
		_prop(CABINET, Vector3(11.45, 0, z), -PI * 0.5, "")
	_stock_shelf(Vector3(11.45, 0, 38.7), [-0.2, 0.15, 0.24])
	_prop(LADDER, Vector3(11.2, 0, 36.95), 0, "")
	_stock_shelf(Vector3(11.5, 0, 41.15), [0.15, -0.22, 0.12])
	_prop(CABINET, Vector3(11.35, 0, 43.25), PI, "")
	_stock_shelf(Vector3(0.55, 0, 45.0), [0.22, -0.15, 0.04])
	_stock_shelf(Vector3(0.55, 0, 46.65), [-0.15, 0.23, -0.21])
	_prop(CABINET, Vector3(3.35, 0, 47.3), PI, "")


func _desk(at: Vector3, node_name: String, cup_x: float, with_books: bool) -> void:
	var desk := _prop(TABLE, at, 0.0, node_name)
	_on_surface(desk, PENCIL_CUP, Vector3(cup_x, DESK_TOP, 0.12), cup_x)
	if with_books:
		_on_surface(desk, BOOKS, Vector3(-cup_x, DESK_TOP, -0.12), cup_x * 0.45)
	_prop(CHAIR, at + Vector3(0.0, 0.0, -0.85), 0.0, "")
	_prop(CRT, at + Vector3(0.0, DESK_TOP, 0.18), PI, "CorporateCRT" if node_name == "CorporateDesk" else "")
	_prop(KEYBOARD, at + Vector3(0.0, DESK_TOP, -0.15), PI, "")


func _stock_shelf(at: Vector3, offsets: Array[float]) -> void:
	var shelf := _prop(SHELF, at, PI * 0.5, "")
	# Measured top faces of the lower three boards in shelf.glb.
	for i in offsets.size():
		_on_surface(shelf, BOOKS, Vector3(offsets[i], 0.5864 + i * 0.344, 0.0), offsets[i] * 0.35)


func _on_surface(parent: Node3D, scene: PackedScene, at: Vector3, yaw: float) -> void:
	var item := scene.instantiate() as Node3D
	item.rotation.y = yaw
	parent.add_child(item)
	item.position = at - Vector3.UP * _bounds_in(parent, item).position.y


func _prop(scene: PackedScene, at: Vector3, yaw: float, node_name: String) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = at
	node.rotation.y = yaw
	if node_name != "":
		node.name = node_name
	add_child(node)
	# Desktop accessories sit inside the desk footprint. Keep reader rays clear.
	if scene != CRT and scene != KEYBOARD and scene != WALL_PANEL:
		_block_prop(node)
	return node


func _block_prop(node: Node3D) -> void:
	var bounds := _bounds_in(node, node)
	if not bounds.has_volume():
		return
	var body := StaticBody3D.new()
	body.position = bounds.get_center()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = bounds.size
	collision.shape = shape
	body.add_child(collision)
	node.add_child(body)


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car"):
		return
	var panel := LIGHT.instantiate() as Node3D
	panel.position = Vector3(cell.x * CELL + 2.0, 2.9 + LIFT, cell.y * CELL + 2.0)
	if room in BURNT_ROOMS or room in FLICKER_ROOMS or cell in FLICKER_HALLS:
		panel.set_script(FAULTY_LAMP)
		panel.set("burnt", room in BURNT_ROOMS)
	# Keep the original Floor 5 light height and falloff below the fixture.
	var light := panel.get_node(^"Glow") as OmniLight3D
	if _hall(room):
		panel.add_to_group(&"corridor_panel")
	light.position.y = 2.95 - panel.position.y
	light.omni_attenuation = 1.0
	light.light_indirect_energy = 1.0
	light.shadow_enabled = false
	light.omni_range = 7.5
	# Limit spill through partitions adjacent to unlit rooms.
	for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _rooms.get(cell + offset, "") in BURNT_ROOMS:
			light.omni_range = 4.0
			break
	if _concrete.has(room):
		light.light_color = Color(0.7, 0.78, 0.84)
		light.light_energy = 0.62
		if room.begins_with("mech") or room.begins_with("elec"):
			light.light_energy = 0.48
			light.light_color = Color(0.58, 0.7, 0.8)
	else:
		light.light_color = Color(0.96, 0.93, 0.84)
		light.light_energy = 1.02
	add_child(panel)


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


func _between(cell: Vector2i, edge: String, left: String, right: String) -> bool:
	var other := cell + _delta(edge)
	var here := str(_rooms.get(cell, ""))
	var there := str(_rooms.get(other, ""))
	return (here == left and there == right) or (here == right and there == left)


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
	# Keep the hinge, collision, audio and S5 lock on the original body.
	for part in ["Leaf", "HandleFront", "HandleBack", "Seal"]:
		leaf.get_node(part).hide()
	var steel := _paint(Color("44494d"), 0.45)
	steel.metallic = 0.35
	var trim := _paint(Color("222629"), 0.55)
	var silver := _paint(Color("999fa2"), 0.32)
	silver.metallic = 0.5
	_fire_part(leaf, Vector3(0.6, 1.18, -0.025), Vector3(1.2, 2.36, 0.06), steel)
	_fire_part(leaf, Vector3(0.6, 1.04, -0.095), Vector3(0.94, 0.055, 0.08), silver)
	_fire_part(frame, Vector3(2, 2.43, 0), Vector3(1.444, 0.144, 0.246), trim)
	for x in [1.34, 2.66]:
		_fire_part(frame, Vector3(x, 1.179, 0), Vector3(0.124, 2.358, 0.246), trim)
	_place_node(frame, cell, edge)
	return frame


func _fire_part(parent: Node, at: Vector3, size: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	part.mesh = box
	part.material_override = material
	part.position = at
	parent.add_child(part)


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


## Invisible climb. z0/y0 is the low end. The high end may be toward -Z.
## Both ends are pulled under so the capsule does not meet a vertical riser.
func _ramp(node_name: String, x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, tail: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.add_to_group(&"concrete")
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	var drop := 0.45
	var inset := 0.4
	var direction := signf(z1 - z0)
	var end_z := z1 + direction * tail
	for x in [x0, x1]:
		pts.append(Vector3(x, y0, z0))
		pts.append(Vector3(x, y0 - drop, z0 + direction * inset))
		pts.append(Vector3(x, y1, z1))
		pts.append(Vector3(x, y1, end_z))
		pts.append(Vector3(x, y1 - drop, end_z - direction * inset))
	shape.points = pts
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


## Landing. direction is +1 when the player arrives walking north, -1 when walking south.
func _flat(node_name: String, x0: float, x1: float, z_near: float, z_far: float, top: float, direction: float) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.add_to_group(&"concrete")
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	var inset := 0.34 * direction
	for x in [x0, x1]:
		pts.append(Vector3(x, top, z_near))
		pts.append(Vector3(x, top - 0.4, z_near + inset))
		pts.append(Vector3(x, top, z_far))
		pts.append(Vector3(x, top - 0.4, z_far))
	shape.points = pts
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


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
