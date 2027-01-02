extends "res://scripts/standard_floor.gd"

const PLAN := preload("res://scenes/floors/floor_10_plan.json")
const STRIP := preload("res://scenes/modular/light_panel.tscn")
const WASHROOM_SIGNS := {"R06":"HOMEM", "R07":"HOMEM", "R10":"MULHER", "R11":"MULHER", "R51":"HOMEM", "R61":"MULHER"}
const TILED := ["R05","R06","R07","R10","R11","R12","R51","R60","R61"]
const FINISHES := [
	["R17","R18","R19","R20","R23","R40"],
	["R21","R22","R43","R47","R48"],
	["R42","R44"],
	["R45","R46","R62","R63"]
]
var panel_access := preload("res://scripts/panel_access.gd").new("F10",FINISHES[2])
var match_log := preload("res://scripts/change_ends.gd").new()
var furniture := preload("res://scripts/recreation_furniture.gd").new()
var surfaces := {}
var room_names := {}
var openings := {}
var vinyl := ShaderMaterial.new()
var ceramic := StandardMaterial3D.new()


func _ready() -> void:
	vinyl.shader = preload("res://scripts/floor_07_vinyl.gdshader")
	vinyl.set_shader_parameter("tint", Vector3(0.34,0.41,0.38))
	ceramic.albedo_texture = preload("res://models/blendkit/white_tiles.jpg")
	ceramic.albedo_color = Color("fff0d6")
	_environment(false)
	for i in FINISHES.size():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/recreation_floor.gdshader")
		mat.set_shader_parameter("finish",i)
		for id in FINISHES[i]:
			surfaces[id] = mat
	super._ready()

	_paint_recreation()
	add_child(match_log)
	match_log.install(self)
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
		if room.id in FINISHES[3]:
			carpet.append(room.id)
	for z in plan.grid.size():
		for x in plan.grid[z].size():
			var n := int(plan.grid[z][x])
			var id := "hall"
			if n > 0:
				id = "R%02d" % n
			elif n < 0:
				id = "down_car" if n == -9 else "up_car"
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
				"id":"F10_DOWN" if destination == 9 else "F10_UP"})
		else:
			edges[key] = "door"
			openings[key] = [a,b]
	var start := Vector3(2,0.05,34)
	return {"rooms":rooms,"overrides":edges,"floor":CONCRETE,"code":"10",
		"carpet_rooms":carpet,"cars":cars,"panels":[],
		"continue_at":start,"continue_yaw":0.0,
		"arrivals":{"FromF09":{"at":start,"yaw":0.0}}}


func _paint_recreation() -> void:
	# Apply after corner and lift meshes have been cut. Never edit shared GLBs.
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/floor_08_sage.gdshader")
	paint.set_shader_parameter("upper", Color("eee6cf"))
	paint.set_shader_parameter("lower", Color("246969"))
	var trim := ShaderMaterial.new()
	trim.shader = paint.shader
	trim.set_shader_parameter("upper", Color("153f42"))
	trim.set_shader_parameter("lower", Color("153f42"))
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
	if surfaces.has(room) and packed in [CARPET,CONCRETE]:
		for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = surfaces[room]
	return node


func _lamp(cell: Vector2i, room: String) -> void:
	if room.ends_with("car") or (room != "hall" and (cell.x + cell.y) % 2 == 1):
		return
	var panel := STRIP.instantiate() as Node3D
	panel.position = Vector3(cell.x*CELL+2, 3.30, cell.y*CELL+2)
	panel.get_node("Mesh").scale = Vector3(1.45,1,0.65)
	var glow := panel.get_node("Glow") as OmniLight3D
	glow.light_color = Color("deecff") if room in ["R17","R19","R42","R44"] else Color("fff1dc")
	glow.light_energy = 1.05

	glow.omni_range = 6.4
	if room == "R46":
		glow.light_energy = 0.53
		glow.light_color = Color("dfc6ff")
	if room == "hall":
		panel.add_to_group("corridor_panel")
	add_child(panel)


func _furnish() -> void:
	furniture.install(self)
	for cell in _rooms:
		if _rooms[cell] in WASHROOM_SIGNS:
			WC_FINISH.tile_cell(self,cell,_shell_edge)
	# Tile sheets end on grid lines. Wrap the exposed 112 mm returns at convex corners.
	_tile_return(Vector3(44,1.6,8),Vector3.LEFT,Vector3.FORWARD)
	_tile_return(Vector3(84,1.6,8),Vector3.RIGHT,Vector3.FORWARD)
	_tile_return(Vector3(88,1.6,8),Vector3.LEFT,Vector3.BACK)
	_tile_return(Vector3(12,1.6,72),Vector3.LEFT,Vector3.BACK)
	_car_doors[Vector2i(31,9)].call_locked = not GameState.is_elevator_active("F10_UP")
	var teal := _flat(Color("245458"),0.54)
	var amber := _flat(Color("ba582c"),0.52)
	var enamel := _flat(Color("f1e4ca"), 0.8)
	# Keep lettering readable in the unlit bays between fluorescent strips.
	enamel.emission_enabled = true
	enamel.emission = Color("514f47")
	for key in openings:
		var door := _door_frames[key].get_node("Door") as Door
		var pair: Array = openings[key]
		panel_access.register(_door_frames[key],key,_rooms[pair[0]],_rooms[pair[1]],pair[1]-pair[0])
		var court: bool = _rooms[pair[0]] in FINISHES[2] or _rooms[pair[1]] in FINISHES[2]
		door.get_node("Leaf/DoorLeaf").set_surface_override_material(0,amber if court else teal)
		door.get_node("Seal").set_surface_override_material(0,amber if court else teal)
		for i in 2:
			var id: String = _rooms[pair[i]]
			if id == "hall":
				continue
			var dir: Vector2i = pair[1-i] - pair[i]
			if id in WASHROOM_SIGNS:
				for edge in ["n","s","e","w"]:
					if _delta(edge) == dir:
						_wc_symbol(pair[i],edge,WASHROOM_SIGNS[id])
						var mount := door.get_node("WcSymbol") as Node3D
						mount.position.y = 1.30
						var icon := _find_plate(mount,WASHROOM_SIGNS[id])
						for surface in icon.mesh.get_surface_count():
							var mat := icon.get_active_material(surface).duplicate() as StandardMaterial3D
							mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
							icon.set_surface_override_material(surface,mat)
						break
			var front := door.global_basis.z.dot(Vector3(dir.x,0,dir.y)) > 0
			var plate := Node3D.new()
			plate.position = Vector3(0.6,1.58,0.0 if front else -0.05)
			plate.rotation.y = 0.0 if front else PI
			door.add_child(plate)
			_bit(plate, Vector3(0,0,0.004), Vector3(0.54,0.12,0.008), enamel)
			var label := Label3D.new()
			label.position.z = 0.009
			label.double_sided = false
			label.modulate = Color("113b3a")
			label.font_size = 48
			label.pixel_size = 0.00090
			label.outline_size = 0
			label.text = id + " / " + str(room_names[id]).to_upper()
			plate.add_child(label)


func _tile_return(corner: Vector3, a: Vector3, b: Vector3) -> void:
	for normal: Vector3 in [a,b]:
		var tangent := Vector3.UP.cross(normal)
		var extension := b if normal == a else a
		var offset := 0.0 if tangent.dot(extension) > 0 else -0.112
		WC_FINISH._sheet(self,corner+normal*0.112+extension*0.056,normal,Vector2(0.112,3.2),Vector2(offset,0))
