extends "res://scripts/personnel_furniture.gd"

# One character per wall bay, indexed by room number. Reserve doorway cells last.
const BAYS := [
	"", "hDA", "hMh", "LS", "wLSq", "LLbLbj", "", "", "DS", "DFDDQQQ",
	"", "", "LLbLbj", "SL", "RS", "SSJq", "RRRRDDJ",
	"GGGbGAG", "MMMbM", "", "IIIbII", "mmmAm", "MMMPM", "hhAPbbKK", "SS",
	"DWPDW", "LS", "DW", "DS", "WWPVAW", "YY", "D", "DW", "DDR", "VD",
	"SR", "DS", "R", "RR", "L", "MMGbA", "SL", "bbA", "bbbb", "bbA",
	"BCVWPPW", "XXXXXVVXX", "dddbQQ", "bW", "S", "LL", "", "wLq", "SL",
	"Lb", "bb", "D", "bb", "Lb", "BNVW", "BOS", "", "YS", "XD", "R", "DR"
]
const FIRST_AID := preload("res://models/blendkit/aid_cabinet_1k.glb")
const GREEN_AID := preload("res://models/blendkit/aid_green_1k.glb")
const TROLLEY := preload("res://models/blendkit/med_trolley_1k.glb")
const WHEELCHAIR := preload("res://models/blendkit/wheelchair_1k.glb")
const MEDICAL_BAG := preload("res://models/blendkit/aid_bag_1k.glb")
const FOOSBALL := preload("res://models/blendkit/foosball_1k.glb")
const CLEANING := preload("res://scenes/modular/cleaning_station.tscn")
const WALL_BOX := preload("res://models/blendkit/electrical_wall_panel.glb")
const CONTROL_PANEL := preload("res://models/blendkit/electrical_control_panel.glb")
const SHOWER := preload("res://models/blendkit/shower_set.glb")
const DUMBBELL := preload("res://models/blendkit/dumbbell_1k.glb")
const BENCH_PRESS := preload("res://models/blendkit/bench_press_1k.glb")
const PADDLE := preload("res://models/blendkit/paddle_1k.glb")
const CUE := preload("res://models/blendkit/pool_cue_1k.glb")
const POOL := preload("res://models/blendkit/blue_wolf_1k.glb")
const DARTBOARD := preload("res://models/blendkit/dartboard_1k.glb")
const X4000 := preload("res://models/x4000.glb")
const CYBEX := preload("res://models/cybex_710t.glb")
const WASHER := preload("res://models/blendkit/washer_1k.glb")
const TROPHIES := [preload("res://models/blendkit/trophy_a_1k.glb"), preload("res://models/blendkit/trophy_b_1k.glb")]
var next_trophy := 0
const KIT := preload("res://models/blendkit/arcade_kit_1k.glb")
var cabinets: Array[Mesh] = []
var next_cabinet := 0
var mat_mesh := BoxMesh.new()
var dumbbell_mesh: Mesh
var dark: Material
var orange: Material
var blue: Material
var glow: Material
var red: Material
var mirror: Material


func install(level: Node3D) -> void:
	host = level
	mat_mesh.size = Vector3(0.64,0.04,1.86)
	var weight := DUMBBELL.instantiate()
	dumbbell_mesh = weight.find_children("*","MeshInstance3D",true,false)[0].mesh
	weight.free()
	var kit := KIT.instantiate()
	for i in 6:
		cabinets.append(kit.get_node("Cabinet%d" % i).mesh)
	kit.free()
	walnut = host._flat(Color("ac7141"),0.54)
	steel = host._flat(Color("596569"),0.42,0.5)
	linen = host._flat(Color("ece7d7"),0.8)
	cabinet = host._flat(Color("327372"),0.56)
	dark = host._flat(Color("202231"),0.65)
	orange = host._flat(Color("ed8030"),0.52)
	blue = host._flat(Color("185295"),0.62)
	red = host._flat(Color("b42e36"),0.5)
	mirror = host._flat(Color("a7bfca"),0.11,0.65)
	glow = host._flat(Color("63fbc9"),0.4)
	glow.emission_enabled = true
	glow.emission = Color("59ecc6")
	for n in range(1,BAYS.size()):
		_room("R%02d" % n,BAYS[n])
	_first_aid()
	_power_room()
	# R46 and R63, clear of the cabinet rows and doorway cells.
	for x in [84,88,92]:
		_item(FOOSBALL,Vector3(x,0,48),0,0,0)
	_item(FOOSBALL,Vector3(108,0,76),0,0,0)
	_restroom("R07",48.0,"e")
	_restroom("R10",72.0,"w")
	_restroom("R51",8.0,"w",68.0,80.0,"n")
	_restroom("R61",88.0,"w",72.0,80.0,"n")
	_showers("R06",40.0)
	_showers("R11",80.0)
	for x in [32,56]:
		_ping_pong(Vector3(x,0,56))
	_supply_boxes()
	for z in [55,61]:
		_pool_table(Vector3(120,0,z))
		_cue_rack(Vector3(123.90,0,z))
	for x in [4,8,12]:
		var station := _base(Vector3(x,0,20),PI/2)
		var press := BENCH_PRESS.instantiate() as Node3D
		station.add_child(press)
		press.add_to_group("bench_press")
		var size := (press.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).get_aabb().size
		_block(station,size.x,size.y,size.z)
	_cardio()
	for x in [76,80]:
		for z in [20,24]:
			for offset in [-1,1]:
				_exercise_mat(_base(Vector3(x+offset,0,z),0),0,cabinet)
	for z in [52,56,60]:
		for x in [84,88,92]:
			if z == 60 and x == 92:
				continue
			for side in [-1,1]:
				_arcade(_base(Vector3(x,0,z+side*0.43),0 if side==1 else PI))
	for z in [32,36,40]:
		_cafe(Vector3(44,0,z))
	for x in [68,72]:
		for z in [44,48]:
			_cafe(Vector3(x,0,z))
	_cafe(Vector3(72,0,56))
	_cafe(Vector3(84,0,76),2)


func _first_aid() -> void:
	# R01 west wall, above the worktop and clear of the wall rail.
	_table(Vector3(0.56,0,8),PI/2,1.65,0.78)
	for i in 3:
		var model := GREEN_AID if i == 1 else FIRST_AID
		var unit := KITCHEN._item(host,model,Vector3(0,1.28,7.32+i*0.68),PI/2)
		unit.scale = Vector3.ONE*2
		var bounds: AABB = host._world_bounds(unit)
		unit.position.x += 0.10-bounds.position.x
		unit.position.y += 1.28-bounds.position.y
		unit.add_to_group("medical_cabinet")
	var cart := _item(TROLLEY,Vector3(0.55,0,6.1),0,1.20,0)
	cart.add_to_group("medical_cart")
	_item(WHEELCHAIR,Vector3(0.85,0,10.4),PI/2,0,0)
	_equip("h",Vector3(6,0,0),0)
	for x in [2.1,5.9]:
		_privacy_screen(x)
	KITCHEN._item(host,MEDICAL_BAG,Vector3(0.58,0.78,8.25),PI/2)


# Temporary three-panel divider until the licensed screen is available.
func _privacy_screen(x_center: float) -> void:
	var frame := _base(Vector3(x_center,0,3.35),0)
	frame.add_to_group("privacy_screen")
	_block(frame,2.1,2.0,0.44)
	for i in 4:
		var x := (i-1.5)*0.68
		_disc(frame,x,1.04,0,0.018,1.92,steel)
		_box(frame,x,0.075,0,0.04,0.04,0.44,steel)
		for side in [-1,1]:
			_disc(frame,x,0.035,side*0.18,0.035,0.035,dark,Vector3(0,0,PI/2))
	for i in 3:
		var x := (i-1)*0.68
		for h in [0.26,1.97]:
			_box(frame,x,h,0,0.68,0.026,0.026,steel)
		_box(frame,x,1.115,0,0.65,1.69,0.024,linen)
		_box(frame,x,0.36,0,0.65,0.07,0.026,cabinet)


func _power_room() -> void:
	# R64. Leave the west rack and both door approaches clear.
	for i in 4:
		var unit := _base(Vector3(113.0+i*0.76,1.26,72.12),0)
		unit.add_child(WALL_BOX.instantiate())
		_block(unit,0.525,0.455,0.095)
		unit.get_child(-1).position.z = 0.0475
	for i in 3:
		var unit := _base(Vector3(115.2+i*0.80,0,79.70),PI)
		var panel := CONTROL_PANEL.instantiate() as Node3D
		panel.rotation.x = PI/2
		panel.position.z = -0.154
		unit.add_child(panel)
		_block(unit,0.60,1.905,0.314)


func _detergent_shelf(at: Vector3, yaw: float) -> void:
	var shelf := _base(at,yaw)
	shelf.add_to_group("detergent_shelf")
	shelf.add_child(host.SHELF.instantiate())
	_block(shelf,1.16,2.12,0.47)
	# Board heights in shelf.glb, without the default binders.
	for row in 4:
		var y := 0.58644+row*0.344
		for i in 5:
			var x := (i-2)*0.188
			var color: Material = [linen,blue,cabinet][(i+row)%3]
			if (row+i)%4 == 0:
				_box(shelf,x,y+0.13,0,0.155,0.26,0.18,linen)
				_box(shelf,x,y+0.14,0.092,0.15,0.10,0.006,blue)
			else:
				_disc(shelf,x,y+0.105,0,0.073,0.21,color)
				_disc(shelf,x,y+0.105,0,0.074,0.085,linen if color != linen else blue)
				_disc(shelf,x,y+0.225,0,0.048,0.03,color)
				_disc(shelf,x,y+0.26,0,0.036,0.04,orange)


func _service_counter(at: Vector3, yaw: float, code: String) -> void:
	var right := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var center := at-right*0.49
	var size := right.abs()*2.15 + Vector3.BACK.rotated(Vector3.UP,yaw).abs()*0.88
	host._solid(center+Vector3.UP*0.44,size+Vector3.UP*0.88,cabinet)
	host._solid(center+Vector3.UP*0.90,size+Vector3(0.06,0.04,0.06),steel)
	var top := center+Vector3.UP*0.92
	match code:
		"C": KITCHEN._item(host,KITCHEN.COFFEE,top,yaw)
		"N": KITCHEN.appliances(host,top,yaw,0.51)
		"O":
			for side in [-1,1]:
				KITCHEN._item(host,KITCHEN.OVEN,top+right*side*0.52,yaw)
	_item(host.FRIDGE,at+right*1.14,yaw,2.0,0.96).add_to_group("service_fridge")


func _room(id: String, program: String) -> void:
	var bays := []
	for cell in host._rooms:
		if host._rooms[cell] != id:
			continue
		var walls := []
		var entry := false
		for edge in ["s","e","n","w"]:
			var kind: String = host._shell_edge.call(cell,edge)
			if kind == "wall":
				walls.append(edge)
			elif kind == "door":
				entry = true
		if not walls.is_empty():
			bays.append([cell,walls[(cell.x+cell.y)%walls.size()],entry])
	var used := []
	for code in program:
		if bays.is_empty():
			break
		var best := -1.0
		var choice := 0
		for i in bays.size():
			var distance := 2000.0
			for other in used:
				distance = minf(distance,bays[i][0].distance_squared_to(other))
			if not bays[i][2]:
				distance += 3000
			if distance > best:
				best = distance
				choice = i
		var bay: Array = bays.pop_at(choice)
		var cell: Vector2i = bay[0]
		used.append(cell)
		var yaw: float = host._face_into(bay[1])
		var wall := Vector3(cell.x*4+2,0,cell.y*4+2)-Vector3.BACK.rotated(Vector3.UP,yaw)*2
		_equip(code,wall,yaw)
		fitted[id] = true


func _base(at: Vector3,yaw: float) -> Node3D:
	var root := StaticBody3D.new()
	root.position = at
	root.rotation.y = yaw
	host.add_child(root)
	return root


func _block(root: Node3D,w: float,h: float,d: float) -> void:
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(w,h,d)
	collision.shape = box
	collision.position.y = h/2
	root.add_child(collision)


func _exercise_mat(parent: Node3D, offset: float, material: Material) -> void:
	var mat := MeshInstance3D.new()
	mat.mesh = mat_mesh
	mat.position = Vector3(0,0.022,offset)
	mat.material_override = material
	mat.add_to_group("exercise_mat")
	parent.add_child(mat)


func _box(root: Node3D,x: float,y: float,z: float,w: float,h: float,d: float,mat: Material) -> void:
	host._bit(root,Vector3(x,y,z),Vector3(w,h,d),mat)


func _disc(root: Node3D,x: float,y: float,z: float,r: float,h: float,mat: Material,axis := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = 20
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = Vector3(x,y,z)
	part.rotation = axis
	part.material_override = mat
	root.add_child(part)


func _equip(code: String,wall: Vector3,yaw: float) -> void:
	var front := Vector3.BACK.rotated(Vector3.UP,yaw)
	var right := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var at := wall+front*0.69
	match code:
		"d":
			for offset in [-1.35,-0.45,0.45,1.35]:
				var board := DARTBOARD.instantiate() as Node3D
				board.position = wall+front*0.102+right*offset+Vector3.UP*1.73
				board.rotation.y = yaw
				host.add_child(board)
		"j":
			var station := CLEANING.instantiate() as Node3D
			station.position = at
			station.rotation.y = yaw
			host.add_child(station)
		"q": _detergent_shelf(at,yaw)
		"Q": _bookcase(at,yaw)
		"J": _item(host.LADDER,at,yaw,0,0)
		"D": _desk(at,yaw)
		"W": _seats(at,yaw)
		"B": _counter(at,yaw)
		"C","N","O": _service_counter(at,yaw,code)
		"V": KITCHEN.vending(host,at,yaw)
		"S": _item(host.SHELF,at,yaw,2.1,1.65)
		"R": _item(host.RACK,at,yaw,0,0)
		"F": _item(host.CABINET,at,yaw,0,0)
		"A": _item(host.COOLER,at,yaw,1.4,0.65)
		"P": _item(host.PLANT,at,yaw,1.6,0.76)
		"u":
			_item(host.TOILET_MODEL,at-right*0.75,yaw,0.95,0.85)
			var sink: Node3D = host.WC_FINISH.make_sink(host.SINK)
			sink.position = wall+front*0.40+right*0.8
			sink.rotation.y = yaw
			host.add_child(sink)
			host._box_around(sink)
			_box(_base(at,yaw),0.8,1.54,-0.56,0.8,0.8,0.05,mirror)
		"b": _bench(_base(at,yaw))
		"X","I","M":
			for i in [-1,0,1]:
				var unit := _base(at+right*i*0.98+front*(0.2 if code == "I" else 0.0),yaw)
				match code:
					"X": _arcade(unit)
					"M": _exercise_mat(unit,0.405,blue if i else cabinet)
					_: _bike(unit)
		_: _fixture(_base(at,yaw),code)


func _bench(r: Node3D) -> void:
	_block(r,2.6,0.46,0.48)
	for i in [-1,0,1]:
		_box(r,0,0.44,i*0.16,2.6,0.05,0.14,walnut)
	for x in [-1,1]:
		_box(r,x,0.21,0,0.09,0.42,0.46,steel)


func _cardio() -> void:
	# Leave the R19 doors and the centre of each 4 m bay accessible.
	_item(host.COOLER,Vector3(52.7,0,14),PI/2,1.4,0.65)
	# Console ends meet the skirting. Leave walk-through gaps at the door axes.
	_treadmill_row([53,55,56,57,59],8,1)
	_treadmill_row([41,43,48,49],16,1)
	_treadmill_row([57,59],20,-1)
	_treadmill_row([44,45,47,48,49,51,52,53],24,-1)
	_treadmill_row([41,43],28,-1)
	fitted["R19"] = true


func _treadmill_row(centres: Array, wall_z: float, direction: int) -> void:
	const SIZE := Vector3(0.84,1.508,2.12)
	var z := wall_z+direction*(0.14+SIZE.z/2)
	for x in centres:
		var unit := _base(Vector3(x,0,z),0 if direction > 0 else PI)
		unit.add_child(CYBEX.instantiate())
		_block(unit,SIZE.x,SIZE.y,SIZE.z)


func _bike(r: Node3D) -> void:
	var bike := X4000.instantiate() as Node3D
	r.add_child(bike)
	var size: Vector3 = host._local_aabb(bike).size
	_block(r,size.x,size.y,size.z)


func _fixture(r: Node3D,code: String) -> void:
	match code:
		"L","K":
			var count := 4 if code=="K" else 6
			_block(r,count*0.45,1.9,0.54)
			_box(r,0,0.95,0,count*0.45,1.9,0.54,steel)
			for i in count:
				var x := (i-(count-1)*0.5)*0.45
				_box(r,x,0.98,0.28,0.433,1.81,0.03,cabinet if i%3 else blue)
				_box(r,x+0.14,1,0.31,0.04,0.15,0.04,linen)
				for j in 3:
					_box(r,x,1.65+j*0.04,0.30,0.23,0.016,0.01,dark)
		"G":
			_block(r,2.5,1.345,0.65)
			for x in [-1.12,1.12]:
				_box(r,x,0.6,0,0.09,1.2,0.55,steel)
			var rack := MultiMeshInstance3D.new()
			rack.multimesh = MultiMesh.new()
			rack.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			rack.multimesh.mesh = dumbbell_mesh
			rack.multimesh.instance_count = 12
			r.add_child(rack)
			rack.add_to_group("dumbbell_rack")
			for row in 3:
				var y := 0.35 + row*0.37
				_box(r,0,y,0,2.44,0.065,0.43,steel)
			for i in rack.multimesh.instance_count:
				rack.multimesh.set_instance_transform(i,dumbbell_transform(i))
		"m":
			_box(r,0,1.55,-0.55,3.55,2.25,0.07,mirror)
			_box(r,0,1.02,-0.3,3.55,0.065,0.065,walnut)
			for x in [-1.4,1.4]:
				_box(r,x,1.01,-0.42,0.04,0.04,0.24,steel)
		"h":
			_bench(r)
			_box(r,0,0.54,0,2.19,0.16,0.76,cabinet)
			_box(r,0.81,0.67,0,0.47,0.1,0.64,linen)
		"w":
			r.position -= r.basis.z*0.18
			var size := Vector3(0.60,0.85,0.55)*1.25
			var pitch := size.x+0.03
			_block(r,3*pitch+size.x,size.y,size.z)
			for i in 4:
				var washer := WASHER.instantiate() as Node3D
				washer.scale = Vector3.ONE*1.25
				washer.position.x = (i-1.5)*pitch
				r.add_child(washer)
				washer.add_to_group("laundry_washer")
		"Y":
			_block(r,2.4,0.92,0.6)
			_box(r,0,0.46,0,2.4,0.92,0.6,walnut)
			for x in [-0.72,0,0.72]:
				var cup := TROPHIES[next_trophy].instantiate() as Node3D
				cup.position = Vector3(x,0.92,0)
				r.add_child(cup)
				cup.add_to_group("award_cup")
				next_trophy = (next_trophy+1)%TROPHIES.size()


func _arcade(r: Node3D) -> void:
	var model := MeshInstance3D.new()
	model.mesh = cabinets[next_cabinet]
	next_cabinet = (next_cabinet + 1) % cabinets.size()
	r.add_child(model)
	r.add_to_group("arcade_cabinet")
	var size := model.get_aabb().size
	_block(r,size.x,size.y,size.z)


func _bookcase(at: Vector3,yaw: float) -> void:
	var shelf := _base(at,yaw)
	shelf.add_to_group("office_bookcase")
	shelf.add_child(host.SHELF.instantiate())
	_block(shelf,1.16,2.12,0.47)
	for row in 4:
		var y := 0.58644+row*0.344
		var side := 1 if row%2 else -1
		for i in 7:
			var books := BOOKS.instantiate() as Node3D
			shelf.add_child(books)
			books.rotation.z = PI/2
			books.position = Vector3(side*(i*0.071-0.42),y+0.121,0.04)
		for i in 3:
			KITCHEN._item(shelf,BOOKS,Vector3(side*0.29,y+i*0.067,0.05),i*0.06)


func _supply_boxes() -> void:
	var cardboard: Material = host._flat(Color("a77a4e"),0.82)
	var tape: Material = host._flat(Color("d3b27e"),0.57)
	for column in 4:
		var count: int = [2,3,3,2][column]
		var stack := _base(Vector3(116+(column-1.5)*0.52,0,0.5),0)
		_block(stack,0.5,count*0.39,0.48)
		for i in count:
			var y := i*0.39
			_box(stack,0,y+0.194,0,0.5,0.388,0.48,cardboard)
			_box(stack,0,y+0.389,0,0.065,0.002,0.48,tape)
			_box(stack,0,y+0.31,0.241,0.065,0.16,0.002,tape)
			_box(stack,-0.13,y+0.19,0.241,0.14,0.08,0.002,linen)


func _pool_table(at: Vector3) -> void:
	var r := _base(at,0)
	r.add_to_group("pool_table")
	r.add_child(POOL.instantiate())
	_block(r,1.371,0.801,2.37)
	for side in [-1,1]:
		_box(r,0,2.81,side*0.56,0.025,1.06,0.025,steel)
	_box(r,0,2.26,0,0.52,0.22,1.65,dark)
	_box(r,0,2.14,0,0.46,0.03,1.56,glow)
	var lamp := SpotLight3D.new()
	r.add_child(lamp)
	lamp.position.y = 2.10
	lamp.rotation.x = -PI/2
	lamp.spot_range = 2.6
	lamp.spot_angle = 52
	lamp.light_energy = 1.4
	lamp.light_color = Color("e6fff6")
	var ball := SphereMesh.new()
	ball.radius = 0.036
	ball.height = 0.072
	for i in 7:
		var part := MeshInstance3D.new()
		part.mesh = ball
		part.position = Vector3(sin(i*3.6)*0.43,0.76835+ball.radius,(i-3)*0.28)
		part.material_override = [linen,red,orange,blue,dark][i%5]
		r.add_child(part)
		part.add_to_group("pool_ball")


func _ping_pong(at: Vector3) -> void:
	var r := _base(at,0)
	r.add_to_group("ping_pong")
	_block(r,1.53,0.79,2.74)
	for side in [-1,1]:
		for end in [-1,1]:
			_box(r,side*0.61,0.36,end*1.14,0.11,0.72,0.11,steel)
	_box(r,0,0.72,0,1.53,0.08,2.74,blue)
	for side in [-1,1]:
		_box(r,side*0.74,0.76,0,0.02,0.006,2.74,linen)
		_box(r,0,0.76,side*1.34,1.53,0.006,0.02,linen)
		var paddle := PADDLE.instantiate() as Node3D
		paddle.position = Vector3(side*0.4,0.76,side*1.04)
		paddle.rotation.y = 0 if side==1 else PI
		r.add_child(paddle)
	_box(r,0,0.764,0,0.012,0.004,2.66,linen)
	_table_net(r)


func _table_net(r: Node3D) -> void:
	for side in [-1,1]:
		_box(r,side*0.84,0.746,0,0.186,0.024,0.052,steel)
		_disc(r,side*0.92,0.827,0,0.012,0.185,dark)
	_box(r,0,0.909,0,1.84,0.012,0.006,linen)
	_box(r,0,0.77,0,1.84,0.004,0.004,dark)
	# Real gaps between threads, batched into a single draw per table.
	var net := MultiMeshInstance3D.new()
	var thread := BoxMesh.new()
	thread.material = dark
	net.multimesh = MultiMesh.new()
	net.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	net.multimesh.mesh = thread
	net.multimesh.instance_count = 183+13
	for i in 183:
		var pos := Vector3((i-91)*0.01,0.837,0)
		net.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(0.0016,0.136,0.0016)),pos))
	for i in 13:
		var pos := Vector3(0,0.78+i*0.01,0.001)
		net.multimesh.set_instance_transform(183+i,Transform3D(Basis.from_scale(Vector3(1.84,0.0016,0.0016)),pos))
	net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.add_child(net)
	net.add_to_group("table_net")


func _cue_rack(at: Vector3) -> void:
	var rack := _base(at,-PI/2)
	rack.add_to_group("cue_rack")
	for side in [-1,1]:
		_box(rack,side*0.44,1.04,0.017,0.055,1.23,0.034,walnut)
	_box(rack,0,0.45,0.076,0.98,0.06,0.152,walnut)
	_box(rack,0,1.55,0.032,0.98,0.075,0.064,walnut)
	for i in 5:
		var x := (i-2)*0.18
		_disc(rack,x,0.484,0.09,0.035,0.008,dark)
		for side in [-1,1]:
			_box(rack,x+side*0.018,1.55,0.085,0.009,0.032,0.054,steel)
		var cue := CUE.instantiate() as Node3D
		cue.position = Vector3(x,0.488,0.09)
		rack.add_child(cue)


func _cafe(at: Vector3, chairs := 4) -> void:
	var r := _base(at,0)
	_block(r,1.12,0.76,1.12)
	_disc(r,0,0.74,0,0.6,0.06,walnut)
	_disc(r,0,0.36,0,0.065,0.72,steel)
	_disc(r,0,0.035,0,0.33,0.07,dark)
	r.add_to_group("round_table")
	for i in chairs:
		var yaw := i*TAU/chairs
		_item(host.CHAIR,at-Vector3.BACK.rotated(Vector3.UP,yaw)*0.94,yaw,1.05,0.61)


func _showers(id: String, west: float) -> void:
	_shower_row(Vector3(west+4,0,0),0,4)
	# The two alcoves face in opposite directions.
	_shower_row(Vector3(west+4,0,10),-PI/2 if id == "R06" else PI/2,2)
	for side in [-1,1]:
		var seat := _base(Vector3(west+4+side*3.35,0,3.2),-side*PI/2)
		seat.add_to_group("shower_bench")
		_bench(seat)
	fitted[id] = true

func _shower_row(center: Vector3, yaw: float, count: int) -> void:
	var room := _base(center,yaw)
	for i in count:
		var x := (i-(count-1)*0.5)*1.25
		_box(room,x,1.21,0.12,1.23,2.42,0.18,linen)
		_box(room,x,0.02,0.79,1.22,0.04,1.16,linen)
		_disc(room,x,0.045,0.79,0.1,0.01,steel)
		var shower := SHOWER.instantiate() as Node3D
		shower.position = Vector3(x,1.0,0.208)
		room.add_child(shower)
		shower.add_to_group("shower_set")


func _restroom(id: String, west: float, edge: String, south := 0.0, north := 8.0, sink_edge := "s") -> void:
	# Floor 04 spacing leaves 0.96 m at the sink end and 0.24 m at the far end.
	var pitch := (8.0-0.96-0.24)/5
	for i in 5:
		host._toilet_stall(edge,west,west+8,south,north,south+0.96+(i+0.5)*pitch,pitch)
	for i in 4:
		var along := 0.96+i*1.45
		host._sink_one(sink_edge,west,west+8,south,north,west+(along if edge=="e" else 8-along))
	fitted[id] = true


func dumbbell_transform(index: int) -> Transform3D:
	var bounds := dumbbell_mesh.get_aabb()
	var radial := 0.22/bounds.size.y
	var basis := Basis.from_scale(Vector3(0.49/bounds.size.x,radial,radial))
	var shelf := 0.3825 + floori(index/4.0)*0.37
	var at := Vector3((index%4-1.5)*0.535,shelf-bounds.position.y*radial,0.06)
	return Transform3D(basis,at)
