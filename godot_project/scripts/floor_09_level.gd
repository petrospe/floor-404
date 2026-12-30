extends "res://scripts/standard_floor.gd"

const PLAN := preload("res://scenes/floors/floor_09_plan.json")
const STRIP := preload("res://scenes/modular/light_panel.tscn")
const TILED := ["R19","R20","R30","R31","R44"]
var furniture := preload("res://scripts/personnel_furniture.gd").new()
var review := preload("res://scripts/personnel_review.gd").new()
var room_names := {}
var openings := {}
var vinyl := ShaderMaterial.new()
var ceramic := StandardMaterial3D.new()


func _ready() -> void:
	vinyl.shader = preload("res://scripts/floor_07_vinyl.gdshader")
	vinyl.set_shader_parameter("tint", Vector3(0.38,0.28,0.29))
	ceramic.albedo_texture = preload("res://models/blendkit/white_tiles.jpg")
	ceramic.albedo_color = Color("fff0d6")
	_environment(false)
	add_child(review)
	super._ready()
	review.install(self)
	_paint_personnel()
	Atmosphere.claim(floor_id)
	Atmosphere.set_music_db(-34)


func _spec(_id: String) -> Dictionary:
	var plan: Dictionary = PLAN.data
	var rooms := {}
	var edges := {}
	var carpet := []
	var cars := []
	for room in plan.rooms:
		room_names[room.id] = room.name
		if room.id not in TILED:
			carpet.append(room.id)
	for z in plan.grid.size():
		for x in plan.grid[z].size():
			var n := int(plan.grid[z][x])
			var id := "hall"
			if n > 0:
				id = "R%02d" % n
			elif n < 0:
				id = "down_car" if n == -8 else "up_car"
			rooms["%d,%d" % [x,z]] = id
	# Half-cell coordinates identify the two cells sharing a doorway.
	for point in plan.door_centres:
		var b := Vector2i(int(point[0]),int(point[1]))
		# StandardFloor names the negative Z edge "s".
		var edge := "w" if point[0] == b.x else "s"
		var a := b + _delta(edge)
		var key := _canon_key(b,edge)
		var destination := -int(plan.grid[b.y][b.x])
		if destination > 0:
			edges[key] = "elevator"
			cars.append({"x":b.x,"z":b.y,"edge":edge,"lit":destination,
				"id":"F09_DOWN" if destination == 8 else "F09_UP"})
		else:
			edges[key] = "door"
			openings[key] = [a,b]
	var start := Vector3(2,0.05,26)
	return {"rooms":rooms,"overrides":edges,"floor":CONCRETE,"code":"09",
		"carpet_rooms":carpet,"cars":cars,"panels":[],
		"continue_at":start,"continue_yaw":0.0,
		"arrivals":{"FromF08":{"at":start,"yaw":0.0}}}


func _paint_personnel() -> void:
	# Apply after corner and lift meshes have been cut. Never edit shared GLBs.
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/floor_08_sage.gdshader")
	paint.set_shader_parameter("upper", Color("d7b4af"))
	paint.set_shader_parameter("lower", Color("793e50"))
	var trim := ShaderMaterial.new()
	trim.shader = paint.shader
	trim.set_shader_parameter("upper", Color("512639"))
	trim.set_shader_parameter("lower", Color("512639"))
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
			trim.set_shader_parameter("plaster", plaster.albedo_texture)
			visual.set_surface_override_material(0, paint)
			visual.set_surface_override_material(1, trim)


func _exit_tree() -> void:
	Atmosphere.release(floor_id)


func _module(packed: PackedScene, cell: Vector2i) -> Node3D:
	var node := super._module(packed, cell)
	var room: String = _rooms[cell]
	if packed == CONCRETE and not room.ends_with("car"):
		var body := node.get_node("Body")
		body.remove_from_group("concrete")
		body.add_to_group("tile")
		body.set_meta("floor_surface", "tile")
		node.get_node("Mesh").set_surface_override_material(0, ceramic if room in TILED else vinyl)
	return node


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car") or (room != "hall" and (cell.x + cell.y) % 2 == 1):
		return
	var panel := STRIP.instantiate() as Node3D
	panel.position = Vector3(cell.x*CELL+2, 3.30, cell.y*CELL+2)
	panel.get_node("Mesh").scale = Vector3(1.45,1,0.65)
	var glow := panel.get_node("Glow") as OmniLight3D
	glow.light_color = Color("deecff") if room in ["R10","R11","R12","R13"] else Color("fff1dc")
	glow.light_energy = 1.05

	glow.omni_range = 6.4
	if room in ["hall","R49"]:
		review.lamps.append(glow)
	if room == "hall":
		panel.add_to_group("corridor_panel")
	add_child(panel)


func _furnish() -> void:
	furniture.install(self)
	for item in get_children():
		if item is ElevatorPanel and item.elevator_id == "F09_UP":
			item.hold_out_of_service = true
	var enamel := _flat(Color("f1e4ca"), 0.8)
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
			label.modulate = Color("391924")
			label.font_size = 48
			label.pixel_size = 0.00090
			label.outline_size = 0
			label.text = id + " / " + str(room_names[id]).to_upper()
			plate.add_child(label)
