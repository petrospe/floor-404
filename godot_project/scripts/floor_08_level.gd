extends "res://scripts/standard_floor.gd"

const PLAN := preload("res://scenes/floors/floor_08_plan.json")
const STRIP := preload("res://scenes/modular/light_panel.tscn")

var job := preload("res://scripts/archive_job.gd").new()
var archive_fx := preload("res://scripts/archive_effects.gd").new()
var room_names := {}
var openings := {}
var vinyl := ShaderMaterial.new()
var ceramic := StandardMaterial3D.new()


func _ready() -> void:
	vinyl.shader = preload("res://scripts/floor_07_vinyl.gdshader")
	vinyl.set_shader_parameter("tint", Vector3(0.27, 0.35, 0.31))
	ceramic.albedo_texture = preload("res://models/blendkit/white_tiles.jpg")
	_environment(true)
	add_child(job)
	super._ready()
	job.restore()
	_car_doors[Vector2i(19,8)].call_locked = not job.closed
	job.filed.connect(_release_personnel)
	add_child(archive_fx)
	job.filed.connect(archive_fx.finish.bind(job))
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
		"arrivals":{"FromF07":{"at":start, "yaw":-PI/2},
			"FromF09":{"at":Vector3(74,0.05,34),"yaw":PI/2}}}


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
	if room in ["hall","R20"]:
		archive_fx.lamps.append(glow)
	glow.omni_range = 6.4
	if room == "hall":
		panel.add_to_group("corridor_panel")
	add_child(panel)


func _release_personnel() -> void:
	_car_doors[Vector2i(19,8)].call_locked = false
	GameState.elevator_activated.emit("F08_UP")


func _furnish() -> void:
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
	_fit_rooms()


const BAY := preload("res://scripts/archive_bay.gd")
const KEYBOARD := preload("res://models/blendkit/keyboard_white_1k.glb")
const TOWER := preload("res://models/blendkit/tower.glb")
const BOOKS := preload("res://models/blendkit/books.glb")
const MANILLA := preload("res://models/blendkit/records_break/manilla.glb")
const BINDER := preload("res://models/blendkit/records_break/folders.glb")


func _bay(x: float, z: float, across := false, notice_box := false) -> void:
	var unit := BAY.new()
	unit.position = Vector3(x,0,z)
	unit.rotation.y = 0.0 if across else PI/2
	unit.build(hash(Vector2(x,z)),notice_box)
	unit.add_to_group("archive_bays")
	add_child(unit)


func _place_item(model: PackedScene, at: Vector3, yaw: float, height: float, span: float) -> Node3D:
	var obj := _prop(model, at, yaw, height, span)
	var bounds := _world_bounds(obj)
	obj.position += at + Vector3.UP * bounds.size.y * 0.5 - bounds.get_center()
	return obj


func _desk(x: float, z: float, yaw: float, computer := true, room := "") -> void:
	var center := Vector3(x,0,z)
	var forward := Vector3.BACK.rotated(Vector3.UP,yaw)
	var right := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var wood := _flat(Color("826349"),0.6)
	var legs := _flat(Color("414c4b"),0.65)
	_solid(center + Vector3.UP*0.75, right.abs()*2.2 + forward.abs()*0.96 + Vector3.UP*0.06,wood)
	for side in [-1,1]:
		_solid(center + right*side*1.01 + Vector3.UP*0.36, right.abs()*0.07 + forward.abs()*0.84 + Vector3.UP*0.72, legs)
	var surface := center + Vector3.UP*0.78
	if computer:
		var crt := _place_item(CRT,surface-forward*0.13,yaw,0.52,0.62)
		if room in job.SCREENS:
			job.screen(self,crt,room)
		_place_item(KEYBOARD,surface+forward*0.30,yaw,0.075,0.46)
		_place_item(TOWER,center+right*0.75,yaw,0.57,0.53)
	_place_item(BOOKS,surface-right*0.72,yaw,0.19,0.4)
	_place_item(MANILLA,surface+right*0.59+forward*0.21,yaw+0.12,0.05,0.33)
	for index in 4:
		_place_item(BINDER,surface+right*(0.62+index*0.068)-forward*0.24,yaw,0.33,0.28)
	var shift := 0.78 if room in job.SCREENS else 0.24
	_place_item(SWIVEL,center+forward*1.03+right*shift,yaw+PI-0.18,1.08,0.7)


func _files(x: float, z: float, count: int, yaw := 0.0) -> void:
	# Native cabinet width is 0.449 m. Leave 3 cm between adjacent cases.
	for i in count:
		var at := Vector3(x,0,z) + Vector3.RIGHT.rotated(Vector3.UP,yaw) * (i-(count-1)*0.5)*0.48
		_place_item(CABINET,at,yaw,0.0,0.0)


func _fit_rooms() -> void:
	for r in PLAN.data.rooms:
		var x := float(r.x)*CELL
		var z := float(r.z)*CELL
		var width := float(r.w)*CELL
		var depth := float(r.h)*CELL
		match r.id:
			"R18","R22":
				for dx in int(r.w):
					for dz in int(r.h):
						WC_FINISH.tile_cell(self, Vector2i(r.x+dx,r.z+dz), _shell_edge)
				for offset in [4.0,6.0,8.0,10.0,12.0]:
					_toilet_stall("n",x,x+width,z,z+depth,x+offset,1.45)
				for offset in [2.0,4.0,6.0]:
					_sink_one("w" if x == 0 else "e",x,x+width,z,z+depth,z+offset)
			"R15":
				preload("res://scripts/break_equipment.gd").vending(self,Vector3(8,0,16.65),0)
				_solid(Vector3(5,0.42,16.5),Vector3(3.2,0.84,0.64),_flat(Color("d4d1bf"),0.6))
				_solid(Vector3(5,0.86,16.5),Vector3(3.3,0.04,0.72),_flat(Color("454548"),0.4))
				_place_item(preload("res://models/blendkit/microwave_1k.glb"),Vector3(4.3,0.88,16.5),0,0.35,0.55)
				_place_item(preload("res://models/blendkit/coffee_maker_1k.glb"),Vector3(5.8,0.88,16.5),0,0.41,0.55)
				_place_item(FRIDGE,Vector3(1,0,17),0,2.0,1.0)
				_place_item(COOLER,Vector3(2.4,0,16.65),0,1.4,0.65)
				for tx in [4.0,10.0]:
					_place_item(TABLE,Vector3(tx,0,20),0,0.82,2.6)
					for side in [-1,1]:
						_place_item(CHAIR,Vector3(tx,0,20+side*1.14),PI if side > 0 else 0.0,1.1,0.72)
				_place_item(PLANT,Vector3(14.9,0,22.9),0,1.6,0.85)
			"R16","R20":
				# Keep the approach from each lift clear for the future interactions.
				var station := 7.0 if x == 0 else 73.0
				_desk(station,28,0,true,r.id)
				var copier := _place_item(COPIER,Vector3(12 if x == 0 else 68,0,28),0,1.25,1.05)
				if r.id == "R16":
					var top := _world_bounds(copier).end.y
					_bit(self,Vector3(12,top-0.051,28),Vector3(0.42,0.12,0.32),_flat(Color("393c40"),0.7))
					job.card(self,r.id,Vector3(12,top+0.016,28),0,"INTAKE\n[E] JOB SLIP")
					job.pads.R16.rotation.x = -PI/2
				_files(10 if x == 0 else 70,24.65,5)
				_bay(x+width-0.7 if x > 0 else 0.7,28)
				_place_item(PLANT,Vector3(x+8,0,31.25),0,1.4,0.7)
			"R17":
				_files(0.65,40,9,PI/2)
				_files(8,36.65,12)
				_bay(12,40,true)
			"R19","R21":
				_desk(68,z+4,0)
				_desk(76,z+4,PI)
				_files(72,z+0.65,8)
				if r.id == "R21":
					_place_item(RACK,Vector3(79,0,40),-PI/2,2.0,1.65)
				else:
					_bay(72,z+depth-0.65,true)
			"R23","R25","R27","R29":
				for offset in [3.9,6.4,9.6,12.1]:
					_bay(x+4,z+offset,false,r.id == "R29" and offset == 3.9)
				for offset in [5.0,8.0,11.0]:
					_bay(x+0.7,z+offset)
				_files(x+7.35,z+8,3,-PI/2)
				if r.id == "R23":
					job.folder(self,"317-A",Vector3(x+7.35,1.35,z+8),-PI/2)
				archive_fx.stacks.append(Vector3(x+4,1.3,z+8))
				if r.id == "R29":
					job.card(self,r.id,Vector3(x+4,1.48,z+2.763),PI,"STACK D\n[E] NOTICE")
			"R24","R26","R28","R30":
				_files(x+2.6,z+0.65,6)
				_bay(x+4,z+8,true)
				_desk(x+4,z+4,0,r.id == "R24")
				if r.id == "R28":
					for offset in [2,4,6]:
						_place_item(COPIER,Vector3(x+offset,0,z+12),PI,1.25,1.05)
				else:
					_files(x+4,z+12,5,PI)
					if r.id == "R30":
						for i in 5:
							job.folder(self,["371-R","317-B","317-R","317-C","713-R"][i],Vector3(x+4+(i-2)*0.48,1.35,z+12),PI)
			_:
				# Outer galleries face one another across the central stacks.
				var north := z == 0
				var yaw := 0.0 if north else PI
				var back := z+0.65 if north else z+depth-0.65
				_files(x+width*0.5,back,int(width/1.5),yaw)
				if r.id in ["R01","R05","R08","R14"]:
					for dx in range(4,int(width),4):
						_bay(x+dx,z+4)
						_bay(x+dx,z+8)
				else:
					_desk(x+4,z+(4 if north else 8),yaw,r.id not in ["R04","R09","R13"],r.id)
					if width >= 12:
						_bay(x+width-4,z+6)
					if r.id in ["R02","R03","R09","R12","R13"]:
						_place_item(COPIER,Vector3(x+width-1.1,0,back),yaw,1.25,1.05)
				_bay(x+0.7,z+(9 if north else 3))
