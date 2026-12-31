extends "res://scripts/personnel_furniture.gd"

# One character per wall bay, indexed by room number. Reserve doorway cells last.
const BAYS := [
	"", "hDA", "hMh", "LS", "wLS", "LLbLb", "", "", "DS", "DF",
	"", "", "LLbLb", "SL", "RS", "SS", "RR",
	"GGGbGAG", "JJJbJ", "TTTATT", "IIIbI", "mmmAm", "MMMPM", "hhAP", "SS",
	"DWPDW", "LS", "DW", "DS", "WWPVAW", "YY", "D", "DW", "DDR", "VD",
	"SR", "DS", "R", "RR", "L", "MMGbA", "SL", "bbA", "bbbb", "bbA",
	"BVWPPW", "XXXXXVVXX", "dddb", "bW", "S", "LL", "uu", "wL", "SL",
	"Lb", "bb", "D", "bb", "Lb", "BVW", "BS", "uu", "YS", "XD", "R", "DR"
]
const SHOWER := preload("res://models/blendkit/shower_set.glb")
const KIT := preload("res://models/blendkit/arcade_kit_1k.glb")
var cabinets: Array[Mesh] = []
var next_cabinet := 0
var dark: Material
var orange: Material
var blue: Material
var glow: Material
var red: Material
var mirror: Material


func install(level: Node3D) -> void:
	host = level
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
	_restroom("R07",48.0,"e")
	_restroom("R10",72.0,"w")
	_showers("R06",40.0)
	_showers("R11",80.0)
	for x in [32,56]:
		_game(Vector3(x,0,56),false)
	_game(Vector3(120,0,60),true)
	for x in [4,8,12]:
		var station := _base(Vector3(x,0,20),PI/2)
		_bench(station)
		_box(station,0,0.5,0,2.4,0.1,0.51,dark)
		for side in [-1,1]:
			_box(station,-0.83,0.61,side*0.52,0.075,1.22,0.075,steel)
			_disc(station,-0.83,1.24,side*0.76,0.22,0.13,dark,Vector3(PI/2,0,0))
		_box(station,-0.83,1.24,0,0.045,0.045,1.87,linen)
		_block(station,2.45,1.24,1.15)
	for x in [44,48,52]:
		for offset in [-0.52,0.52]:
			_machine(_base(Vector3(x+offset,0,20),0),true)
	for x in [76,80]:
		for z in [20,24]:
			for offset in [-1,1]:
				_box(_base(Vector3(x+offset,0,z),0),0,0.022,0,0.76,0.04,1.86,cabinet)
	for x in [84,88,92]:
		for side in [-1,1]:
			_arcade(_base(Vector3(x,0,56+side*0.43),0 if side==1 else PI))
	for x in [44,68,72]:
		_cafe(Vector3(x,0,32 if x==44 else 48))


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
		"D": _desk(at,yaw)
		"W": _seats(at,yaw)
		"B": _counter(at,yaw)
		"V": KITCHEN.vending(host,at,yaw)
		"S": _item(host.SHELF,at,yaw,2.1,1.65)
		"R": _item(host.RACK,at,yaw,2.0,1.2)
		"F": _item(host.CABINET,at,yaw,0,0)
		"A": _item(host.COOLER,at,yaw,1.4,0.65)
		"P": _item(host.PLANT,at,yaw,1.6,0.76)
		"u":
			_item(host.TOILET_MODEL,at-right*0.75,yaw,0.95,0.85)
			_item(host.SINK,wall+front*0.36+right*0.8,yaw,1.1,1.0)
			_box(_base(at,yaw),0.8,1.54,-0.56,0.8,0.8,0.05,mirror)
		"b": _bench(_base(at,yaw))
		"X","T","I","M","J":
			for i in [-1,0,1]:
				var unit := _base(at+right*i*0.98+front*(0.2 if code in ["T","I"] else 0.0),yaw)
				match code:
					"X": _arcade(unit)
					"J": _box(unit,0,0.022,0.405,0.76,0.04,1.86,blue if i else cabinet)
					"M": _box(unit,0,0.022,0.19,0.64,0.04,1.43,blue if i else cabinet)
					_: _machine(unit,code=="T")
		_: _fixture(_base(at,yaw),code)


func _bench(r: Node3D) -> void:
	_block(r,2.6,0.46,0.48)
	for i in [-1,0,1]:
		_box(r,0,0.44,i*0.16,2.6,0.05,0.14,walnut)
	for x in [-1,1]:
		_box(r,x,0.21,0,0.09,0.42,0.46,steel)


func _machine(r: Node3D,tread: bool) -> void:
	_block(r,0.76,1.22,1.48)
	for side in [-1,1]:
		_box(r,side*0.32,0.09,0,0.07,0.16,1.52,steel)
		_box(r,side*0.32,0.68,-0.41,0.055,1.12,0.065,steel)
		_box(r,side*0.32,1.08,-0.22,0.06,0.06,0.4,dark)
	_box(r,0,1.23,-0.4,0.73,0.29,0.13,dark)
	_box(r,0,1.25,-0.33,0.32,0.12,0.02,blue)
	_box(r,0,1.15,-0.33,0.09,0.04,0.02,orange)
	if tread:
		_box(r,0,0.095,0,0.58,0.14,1.51,dark)
	else:
		_box(r,0,0.11,0,0.66,0.1,0.78,steel)
		_disc(r,0,0.38,-0.15,0.28,0.18,orange,Vector3(0,0,PI/2))
		_box(r,0,0.49,0.25,0.07,0.82,0.07,steel)
		_box(r,0,0.9,0.25,0.27,0.1,0.33,dark)
		_box(r,0,0.38,-0.15,0.55,0.07,0.11,dark)


func _fixture(r: Node3D,code: String) -> void:
	match code:
		"L":
			_block(r,2.7,1.9,0.54)
			_box(r,0,0.95,0,2.7,1.9,0.54,steel)
			for i in 6:
				var x := (i-2.5)*0.45
				_box(r,x,0.98,0.28,0.433,1.81,0.03,cabinet if i%3 else blue)
				_box(r,x+0.14,1,0.31,0.04,0.15,0.04,linen)
				for j in 3:
					_box(r,x,1.65+j*0.04,0.30,0.23,0.016,0.01,dark)
		"G":
			_block(r,2.5,1.28,0.65)
			for x in [-1.12,1.12]:
				_box(r,x,0.6,0,0.09,1.2,0.55,steel)
			for y in [0.35,0.72,1.09]:
				_box(r,0,y,0,2.44,0.065,0.43,steel)
				for i in [-2,-1,0,1,2]:
					_box(r,i*0.46,y+0.16,0,0.34,0.045,0.045,linen)
					for side in [-1,1]:
						_disc(r,i*0.46+side*0.14,y+0.16,0,0.13,0.105,dark,Vector3(0,0,PI/2))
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
			_block(r,2.3,0.94,0.7)
			for x in [-0.76,0,0.76]:
				_box(r,x,0.47,0,0.74,0.94,0.7,linen)
				_disc(r,x,0.43,0.36,0.26,0.06,steel,Vector3(PI/2,0,0))
				_disc(r,x,0.43,0.4,0.21,0.04,dark,Vector3(PI/2,0,0))
				_box(r,x,0.84,0.36,0.4,0.08,0.03,steel)
		"d":
			for x in [-0.78,0.78]:
				for i in 6:
					_disc(r,x,1.73,-0.54+i*0.012,[0.26,0.22,0.2,0.14,0.12,0.03][i],0.06,[dark,red,linen,cabinet,dark,red][i],Vector3(PI/2,0,0))
		"Y":
			_block(r,2.4,0.92,0.6)
			_box(r,0,0.46,0,2.4,0.92,0.6,walnut)
			for x in [-0.72,0,0.72]:
				_disc(r,x,0.98,0,0.15,0.12,dark)
				_disc(r,x,1.18,0,0.045,0.28,orange)
				_disc(r,x,1.4,0,0.17,0.22,orange)


func _arcade(r: Node3D) -> void:
	var model := MeshInstance3D.new()
	model.mesh = cabinets[next_cabinet]
	next_cabinet = (next_cabinet + 1) % cabinets.size()
	r.add_child(model)
	r.add_to_group("arcade_cabinet")
	var size := model.get_aabb().size
	_block(r,size.x,size.y,size.z)


func _game(at: Vector3,pool: bool) -> void:
	var r := _base(at,0)
	r.add_to_group("pool_table" if pool else "ping_pong")
	_block(r,1.53,0.79,2.74)
	for side in [-1,1]:
		for end in [-1,1]:
			_box(r,side*0.61,0.36,end*1.14,0.11,0.72,0.11,steel)
	_box(r,0,0.72,0,1.53,0.08,2.74,cabinet if pool else blue)
	for side in [-1,1]:
		_box(r,side*0.74,0.76,0,0.09 if pool else 0.02,0.13 if pool else 0.006,2.74,walnut if pool else linen)
		_box(r,0,0.76,side*1.34,1.53,0.13 if pool else 0.006,0.09 if pool else 0.02,walnut if pool else linen)
		if pool:
			for z in [-1.31,0,1.31]:
				_disc(r,side*0.704,0.825,z,0.068,0.012,dark)
			_box(r,0,2.81,side*0.56,0.025,1.06,0.025,steel)
		else:
			_disc(r,side*0.4,0.775,side,0.092,0.024,red if side==1 else dark)
			_box(r,side*0.4,0.775,side*1.14,0.045,0.025,0.14,walnut)
	if pool:
		_box(r,0,2.26,0,0.52,0.22,1.65,dark)
		_box(r,0,2.14,0,0.46,0.03,1.56,glow)
		for i in 7:
			var ball := SphereMesh.new()
			ball.radius = 0.036
			ball.height = 0.072
			var part := MeshInstance3D.new()
			part.mesh = ball
			part.position = Vector3(sin(i*3.6)*0.47,0.796,(i-3)*0.28)
			part.material_override = [linen,red,orange,blue,dark][i%5]
			r.add_child(part)
	else:
		_box(r,0,0.764,0,0.012,0.004,2.66,linen)
		_box(r,0,0.84,0,1.79,0.16,0.014,dark)
		_box(r,0,0.92,0,1.8,0.015,0.02,linen)


func _cafe(at: Vector3) -> void:
	var r := _base(at,0)
	_block(r,1.12,0.76,1.12)
	_disc(r,0,0.74,0,0.6,0.06,walnut)
	_disc(r,0,0.36,0,0.065,0.72,steel)
	_disc(r,0,0.035,0,0.33,0.07,dark)
	for i in 4:
		var yaw := i*PI/2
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


func _restroom(id: String, west: float, edge: String) -> void:
	# Floor 04 spacing leaves 0.96 m at the sink end and 0.24 m at the far end.
	var pitch := (8.0-0.96-0.24)/5
	for i in 5:
		host._toilet_stall(edge,west,west+8,0,8,0.96+(i+0.5)*pitch,pitch)
	for i in 4:
		var along := 0.96+i*1.45
		host._sink_one("s",west,west+8,0,8,west+(along if edge=="e" else 8-along))
	fitted[id] = true
