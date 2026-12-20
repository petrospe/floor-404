extends "res://scripts/standard_floor.gd"
## Technical Services. The plan owns the walkable cells and shared edges.
const PLAN := preload("res://scenes/floors/floor_06_plan.json")
const LIGHT := preload("res://scenes/modular/light_panel.tscn")
const FIRE := preload("res://scripts/sealed_fire_door.gd")


func _ready() -> void:
	_environment(true)
	super._ready()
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
	# The stair geometry lives on Five. Both lift fronts and the void stay solid.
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
	var start := Vector3(2.96, 0.05, 50.6)
	return {
		"rooms": rooms, "overrides": edges, "floor": CONCRETE, "carpet_rooms": carpet,
		"cars": [], "panels": [], "continue_at": start, "continue_yaw": 0.0,
		"arrivals": {
			"FromStair": {"at": start, "yaw": 0.0},
			"FromF07": {"at": Vector3(22, 0.05, 6), "yaw": PI}
		}
	}


func _lamp(cell: Vector2i, room: String) -> void:
	var panel := LIGHT.instantiate() as Node3D
	panel.position = Vector3(cell.x * CELL + 2, 2.9 + LIFT, cell.y * CELL + 2)
	var glow := panel.get_node("Glow") as OmniLight3D
	glow.position.y = 2.95 - panel.position.y
	glow.light_color = Color(0.75, 0.85, 0.97)
	glow.light_energy = 0.95 if room == "hall" else 0.68
	glow.omni_range = 6.2
	glow.shadow_enabled = false
	add_child(panel)


func _furnish() -> void:
	var steel := _flat(Color("44494d"), 0.45, 0.35)
	var trim := _flat(Color("222629"), 0.55)
	var silver := _flat(Color("999fa2"), 0.32, 0.5)
	var door := FIRE.new()
	door.name = "Floor5Door"
	door.return_to_five = true
	door.position = Vector3(2.96, 1, 51.84)
	add_child(door)
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1, 2, 0.08)
	hit.shape = shape
	door.add_child(hit)
	_bit(door, Vector3.ZERO, shape.size, steel)
	var sign := Label3D.new()
	sign.text = "FLOOR 5"
	sign.font_size = 48
	sign.pixel_size = 0.002
	sign.position = Vector3(0, 0.54, -0.045)
	sign.rotation.y = PI
	sign.double_sided = false
	door.add_child(sign)
	_bit(door, Vector3(0, 0.04, -0.07), Vector3(0.75, 0.055, 0.07), silver)
	_bit(door, Vector3(0, 1.04, 0), Vector3(1.16, 0.08, 0.1), trim)
	for side in [-1, 1]:
		_bit(door, Vector3(0.54 * side, 0, 0), Vector3(0.08, 2, 0.1), trim)
	# Opposing faces on solid walls. No call buttons or legacy activation path.
	for side in [-1, 1]:
		var z := 52.0 if side == 1 else 4.0
		_bit(self, Vector3(22, 1.2, z - side * 0.13), Vector3(2.12, 2.4, 0.06), trim)
		for half in [-1, 1]:
			_bit(self, Vector3(22 + half * 0.47, 1.12, z - side * 0.17), Vector3(0.925, 2.24, 0.04), steel)
		var red := _flat(Color("a31910"), 0.5)
		red.emission_enabled = true
		red.emission = Color("fd3218")
		_bit(self, Vector3(22, 2.32, z - side * 0.17), Vector3(0.16, 0.045, 0.025), red)
