extends "res://scripts/standard_floor.gd"

const PLAN := preload("res://scenes/floors/floor_08_plan.json")
const STRIP := preload("res://scenes/modular/light_panel.tscn")

var room_names := {}
var openings := {}
var vinyl := ShaderMaterial.new()
var ceramic := StandardMaterial3D.new()


func _ready() -> void:
	vinyl.shader = preload("res://scripts/floor_07_vinyl.gdshader")
	vinyl.set_shader_parameter("tint", Vector3(0.27, 0.35, 0.31))
	ceramic.albedo_texture = preload("res://models/blendkit/white_tiles.jpg")
	_environment(true)
	super._ready()
	_paint_archive()
	Atmosphere.claim(floor_id)
	Atmosphere.set_music_db(-34)


func _paint_archive() -> void:
	# Apply after corner and lift meshes have been cut. Never edit shared GLBs.
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/floor_08_sage.gdshader")
	var trim := ShaderMaterial.new()
	trim.shader = paint.shader
	trim.set_shader_parameter("is_trim", true)
	for part in get_children():
		if part.scene_file_path not in [WALL.resource_path, DOOR.resource_path] and not part.is_in_group("lift_front"):
			continue
		for visual: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			var mesh := visual.mesh
			if not mesh or mesh.get_surface_count() != 2:
				continue
			var plaster := mesh.surface_get_material(0) as StandardMaterial3D
			if not plaster or plaster.resource_name != "WallPaint":
				continue
			paint.set_shader_parameter("plaster", plaster.albedo_texture)
			visual.set_surface_override_material(0, paint)
			visual.set_surface_override_material(1, trim)


func _exit_tree() -> void:
	Atmosphere.release(floor_id)


func _spec(_id: String) -> Dictionary:
	var plan: Dictionary = PLAN.data
	var rooms := {}
	var edges := {}
	var cars := []
	for z in int(plan.bounds[1]):
		for x in int(plan.bounds[0]):
			rooms["%d,%d" % [x,z]] = "hall"
	for r in plan.rooms:
		room_names[r.id] = r.name
		for z in range(r.z, r.z + r.h):
			for x in range(r.x, r.x + r.w):
				rooms["%d,%d" % [x,z]] = r.id
	for pair in plan.doors:
		var a := Vector2i(pair[0][0], pair[0][1])
		var b := Vector2i(pair[1][0], pair[1][1])
		for edge in ["e", "w", "n", "s"]:
			if _delta(edge) == b - a:
				var key := _canon_key(a, edge)
				edges[key] = "door"
				openings[key] = [a,b]
				break
	for lift in plan.lifts:
		var west: bool = lift.x < lift.exit[0]
		var edge := "e" if west else "w"
		rooms["%d,%d" % [lift.x,lift.z]] = "down_car" if west else "up_car"
		edges[_canon_key(Vector2i(lift.x,lift.z), edge)] = "elevator"
		cars.append({"x":lift.x, "z":lift.z, "id":lift.id, "edge":edge, "lit":7 if west else 9})
	var start := Vector3(6,0.05,34)
	return {"rooms":rooms, "overrides":edges, "floor":CONCRETE, "code":"08",
		"carpet_rooms":["R15","R17","R19","R20","R21"], "cars":cars, "panels":[],
		"continue_at":start, "continue_yaw":-PI/2,
		"arrivals":{"FromF07":{"at":start, "yaw":-PI/2}}}


func _module(packed: PackedScene, cell: Vector2i) -> Node3D:
	var node := super._module(packed, cell)
	var room: String = _rooms[cell]
	if packed == CONCRETE and not room.ends_with("car"):
		var body := node.get_node("Body")
		body.remove_from_group("concrete")
		body.add_to_group("tile")
		body.set_meta("floor_surface", "tile")
		node.get_node("Mesh").set_surface_override_material(0, ceramic if room in ["R18","R22"] else vinyl)
	return node


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car") or (room != "hall" and (cell.x + cell.y) % 2 == 1):
		return
	var panel := STRIP.instantiate() as Node3D
	panel.position = Vector3(cell.x*CELL+2, 3.30, cell.y*CELL+2)
	panel.get_node("Mesh").scale = Vector3(1.45,1,0.65)
	var glow := panel.get_node("Glow") as OmniLight3D
	glow.light_color = Color("dceaff")
	glow.light_energy = 1.05
	glow.omni_range = 6.4
	if room == "hall":
		panel.add_to_group("corridor_panel")
	add_child(panel)


func _furnish() -> void:
	for item in get_children():
		if item is ElevatorPanel:
			item.hold_out_of_service = true
	var enamel := _flat(Color("d4d0b9"), 0.8)
	# Keep lettering readable in the unlit bays between fluorescent strips.
	enamel.emission_enabled = true
	enamel.emission = Color("514f47")
	for key in openings:
		var door := _door_frames[key].get_node("Door") as Door
		var pair: Array = openings[key]
		for i in 2:
			var id: String = _rooms[pair[i]]
			if id == "hall":
				continue
			var dir: Vector2i = pair[1-i] - pair[i]
			var front := door.global_basis.z.dot(Vector3(dir.x,0,dir.y)) > 0
			var plate := Node3D.new()
			plate.position = Vector3(0.6,1.58,0.0 if front else -0.05)
			plate.rotation.y = 0.0 if front else PI
			door.add_child(plate)
			_bit(plate, Vector3(0,0,0.004), Vector3(0.54,0.12,0.008), enamel)
			var label := Label3D.new()
			label.position.z = 0.009
			label.double_sided = false
			label.modulate = Color("15212b")
			label.font_size = 48
			label.pixel_size = 0.00102
			label.outline_size = 0
			label.text = id + " / " + str(room_names[id]).to_upper()
			plate.add_child(label)
