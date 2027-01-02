extends RefCounted
## Personnel furniture. Each letter reserves a different four-metre wall bay.
const KEYBOARD := preload("res://models/blendkit/keyboard_white_1k.glb")
const TOWER := preload("res://models/blendkit/tower.glb")
const PHONE := preload("res://models/blendkit/ip_phone_1k.glb")
const FILE := preload("res://models/blendkit/records_break/manilla.glb")
const BOOKS := preload("res://models/blendkit/books.glb")
const KITCHEN := preload("res://scripts/break_equipment.gd")
# D workstation, F filing, S stocked shelf, W waiting seats, P plant,
# C copier, B break counter, A water, T consultation, R equipment.
const PROGRAM := {
	"R01":"DDFCP", "R02":"DTFP", "R03":"DFS", "R04":"DCFFDWSP",
	"R05":"DFCP", "R06":"DSF", "R08":"TTDW", "R09":"DTF",
	"R13":"DRSW", "R15":"DDCF", "R16":"DWFP", "R17":"DDCFW",
	"R18":"DRRF", "R21":"WWASP", "R22":"TFP", "R23":"TDF",
	"R24":"TDS", "R25":"DRRCF", "R26":"CSF", "R27":"FFFFSC",
	"R28":"SSR", "R29":"DFFS", "R31":"BVA", "R32":"WTPA",
	"R33":"DFW", "R34":"TDP", "R35":"TFS", "R36":"TDSWP",
	"R37":"DTFW", "R38":"SSS", "R39":"SSC", "R40":"TTDWP",
	"R41":"DFW", "R42":"DFCP", "R43":"DTWA", "R45":"TWP",
	"R46":"WWPAP", "R47":"DTSSWP", "R48":"DCFW", "R49":"DWCFWAP",
	"R50":"DFCS"
}
var host
var walnut: Material
var steel: Material
var linen: Material
var cabinet: Material
var fitted := {}


func install(level: Node3D) -> void:
	host = level
	walnut = host._flat(Color("714537"),0.54)
	steel = host._flat(Color("41383d"),0.48,0.28)
	linen = host._flat(Color("d4e0d8"),0.85)
	cabinet = host._flat(Color("d8c6ae"),0.72)
	for id in PROGRAM:
		_office(id,PROGRAM[id])
	_intake()
	_boardroom()
	_interview(Vector3(92,0,4))
	_interview(Vector3(100,0,8))
	_interview(Vector3(108,0,4))
	_break_room()
	_infirmary()
	_restrooms()
	for id in ["R07","R10","R11","R12","R14","R19","R20","R30","R44"]:
		fitted[id] = true
	# Seat banks in the central waiting area, clear of the Intake route.
	_seats(Vector3(54.9,0,26),-PI/2)
	_item(host.PLANT,Vector3(55.2,0,28.5),0,1.5,0.75)


func _item(scene: PackedScene, at: Vector3, yaw: float, height: float, span: float) -> Node3D:
	var model: Node3D = host._prop(scene,at,yaw,height,span)
	var bounds: AABB = host._world_bounds(model)
	model.position += at + Vector3.UP*bounds.size.y*0.5 - bounds.get_center()
	return model


func _office(id: String, program: String) -> void:
	var bays := []
	var entrances := {}
	for cell in host._rooms:
		if host._rooms[cell] != id:
			continue
		for edge in ["s","e","n","w"]:
			if host._shell_edge.call(cell,edge) == "door":
				entrances[cell] = true
			elif host._shell_edge.call(cell,edge) == "wall":
				bays.append([cell,edge])
	# Spread workstations along different walls, leaving cell centres clear.
	var used := {}
	for code in program:
		var best := -1
		var score := -1.0
		for i in bays.size():
			var cell: Vector2i = bays[i][0]
			if used.has(cell) or (entrances.has(cell) and code in ["D","T","B"]):
				continue
			var distance := 1000.0
			for other in used:
				distance = minf(distance,cell.distance_squared_to(other))
			if distance > score:
				score = distance
				best = i
		if best < 0:
			break
		var bay: Array = bays[best]
		used[bay[0]] = true
		var yaw: float = host._face_into(bay[1])
		var front := Vector3.BACK.rotated(Vector3.UP,yaw)
		var wall := Vector3(bay[0].x*4+2,0,bay[0].y*4+2)-front*2
		var at := wall + front*0.70
		match code:
			"D": _desk(at,yaw,id)
			"T": _consult(at,yaw)
			"F":
				for j in 5:
					_item(host.CABINET,at+Vector3.RIGHT.rotated(Vector3.UP,yaw)*(j-2)*0.48,yaw,0,0)
			"W": _seats(at,yaw)
			"B": _counter(at,yaw)
			"V": KITCHEN.vending(host,at,yaw)
			"S": _item(host.SHELF,at,yaw,2.1,1.65)
			"R": _item(host.RACK,at,yaw,0,0)
			"C": _item(host.COPIER,at,yaw,1.25,1.05)
			"A": _item(host.COOLER,at,yaw,1.4,0.65)
			"P": _item(host.PLANT,at,yaw,1.6,0.76)
	if not used.is_empty():
		fitted[id] = true


func _table(at: Vector3, yaw: float, width: float, depth: float) -> void:
	var across := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var size := across.abs()*width + Vector3.BACK.rotated(Vector3.UP,yaw).abs()*depth
	host._solid(at+Vector3.UP*0.75,size+Vector3.UP*0.06,walnut)
	for side in [-1,1]:
		host._solid(at+across*side*(width/2-0.1)+Vector3.UP*0.36,size-across.abs()*(width-0.08)+Vector3.UP*0.72,steel)


func _desk(at: Vector3, yaw: float, id := "") -> void:
	_table(at,yaw,2.4,0.98)
	var top := at+Vector3.UP*0.78
	var front := Vector3.BACK.rotated(Vector3.UP,yaw)
	var right := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var crt := _item(host.CRT,top-front*0.14,yaw,0.52,0.62)
	if id in ["R04","R14","R33","R49"] and not host.review.pads.has(id):
		host.review.screen(host,crt,id)
	_item(KEYBOARD,top+front*0.30,yaw,0.075,0.46)
	_item(TOWER,at+right*0.82,yaw,0.57,0.53)
	var phone := _item(PHONE,top-right*0.78,yaw+0.12,0.22,0.31)
	if id == "R14":
		host.review.phone = phone
	if id == "R16":
		host.review.paper(host,id,top+right*0.70+front*0.22,yaw,"412   /   ID")
	else:
		_item(FILE,top+right*0.70+front*0.22,yaw-0.12,0.05,0.33)
	_item(BOOKS,top+right*0.75-front*0.2,yaw,0.18,0.35)
	_item(host.SWIVEL,at+front*0.62+right*1.49,yaw+PI+0.58,1.08,0.68)


func _seats(at: Vector3, yaw: float) -> void:
	for i in [-1,0,1]:
		_item(host.CHAIR,at+Vector3.RIGHT.rotated(Vector3.UP,yaw)*i*0.86,yaw,1.08,0.70)


func _consult(at: Vector3, yaw: float) -> void:
	_table(at,yaw,1.42,0.87)
	_item(FILE,at+Vector3.UP*0.78,yaw+0.16,0.05,0.33)
	for side in [-1,1]:
		_item(host.CHAIR,at+Vector3.RIGHT.rotated(Vector3.UP,yaw)*side*1.14,yaw-side*PI/2,1.08,0.70)


func _intake() -> void:
	for x in [9.6,12.0]:
		_desk(Vector3(x,0,24),0,"R14" if x < 10 else "")
		host._solid(Vector3(x,0.51,23.44),Vector3(2.4,1.02,0.1),walnut)
	host._solid(Vector3(10.8,1.05,23.44),Vector3(4.96,0.06,0.38),steel)
	_seats(Vector3(4.7,0,26),PI/2)
	_item(host.PLANT,Vector3(4.8,0,28),0,1.6,0.75)
	_item(host.COOLER,Vector3(11.45,0,30),-PI/2,1.4,0.65)
	for i in 5:
		_item(host.CABINET,Vector3(7+i*0.48,0,31.35),PI,0,0)


func _boardroom() -> void:
	_table(Vector3(60,0,8),0,9.6,1.54)
	for side in [-1,1]:
		for i in 8:
			var x := 55.8+i*1.2
			_item(host.SWIVEL,Vector3(x,0,8+side*1.28),PI if side > 0 else 0.0,1.12,0.73)
			if i % 2 == 0:
				_item(FILE,Vector3(x,0.78,8+side*0.46),0.05*i,0.05,0.33)
		_item(host.PLANT,Vector3(60+side*6.8,0,1),0,1.8,0.84)
		_seats(Vector3(60+side*2,0,15.3),PI)
	# Recessed whiteboard and marker ledge.
	host._bit(host,Vector3(60,1.72,0.17),Vector3(4.3,1.5,0.10),steel)
	host._bit(host,Vector3(60,1.72,0.23),Vector3(4.2,1.4,0.03),linen)
	host._bit(host,Vector3(60,0.98,0.29),Vector3(4.3,0.03,0.15),steel)
	# R07 rear alcoves flank the waiting seats.
	_desk(Vector3(68.4,0,19.30),PI,"R07")
	_desk(Vector3(50.22,0,19.30),PI,"R07")
	_item(host.COOLER,Vector3(71.3,0,17),-PI/2,1.4,0.65)
	KITCHEN.vending(host,Vector3(71.3,0,18.55),-PI/2)


func _interview(at: Vector3) -> void:
	_table(at,0,2.1,1.0)
	for side in [-1,1]:
		_item(host.CHAIR,at+Vector3.BACK*side*1.06,PI if side > 0 else 0.0,1.1,0.75)
	if at.x == 100:
		host.review.paper(host,"R11",at+Vector3(0.35,0.78,0),0,"B   /   SEATS")
		# Brass seat markers flush with each side of the interview table.
		for side in [-1,1]:
			var plate := Node3D.new()
			host.add_child(plate)
			plate.position = at+Vector3(0,0.785,0.40*side)
			plate.rotation = Vector3(-PI/2,PI if side < 0 else 0.0,0)
			host._bit(plate,Vector3.ZERO,Vector3(0.36,0.095,0.01),host._flat(Color("d6bb84"),0.5))
			var label := Label3D.new()
			label.position.z = 0.007
			label.font_size = 40
			label.pixel_size = 0.00081
			label.modulate = Color("27180e")
			label.outline_size = 0
			label.double_sided = false
			label.text = "01   SUBJECT" if side < 0 else "02   WITNESS"
			plate.add_child(label)
	else:
		_item(FILE,at+Vector3(0.35,0.78,0),-0.15,0.05,0.34)
	_item(BOOKS,at+Vector3(-0.74,0.78,0),0,0.17,0.33)
	for i in 3:
		_item(host.CABINET,at+Vector3(-3.3,0,0.48*i),PI/2,0,0)
	_item(host.PLANT,at+Vector3(3.2,0,-2.8),0,1.55,0.75)


func _counter(at: Vector3, yaw: float) -> void:
	var size := Vector3.RIGHT.rotated(Vector3.UP,yaw).abs()*3.0 + Vector3.BACK.rotated(Vector3.UP,yaw).abs()*0.88
	host._solid(at+Vector3.UP*0.44,size+Vector3.UP*0.88,cabinet)
	host._solid(at+Vector3.UP*0.90,size+Vector3(0.06,0.04,0.06),steel)
	KITCHEN.appliances(host,at+Vector3.UP*0.92,yaw,0.62)


func _break_room() -> void:
	_counter(Vector3(40,0,32.7),0)
	KITCHEN.vending(host,Vector3(43.2,0,37),-PI/2)
	_item(host.FRIDGE,Vector3(37.1,0,32.8),0,2.0,1.0)
	_item(host.COOLER,Vector3(42.8,0,32.65),0,1.4,0.65)
	for at in [Vector3(40,0,40),Vector3(36,0,48)]:
		_table(at,0,2.3,1.0)
		for side in [-1,1]:
			for x in [-0.62,0.62]:
				_item(host.CHAIR,at+Vector3(x,0,side*1.06),PI if side > 0 else 0.0,1.1,0.7)
	_item(host.BIN,Vector3(36.5,0,37),0,0.65,0.48)
	_item(host.PLANT,Vector3(32.7,0,44.7),0,1.6,0.75)


func _infirmary() -> void:
	_desk(Vector3(62,0,40.7),0)
	_item(host.COOLER,Vector3(66.9,0,48),-PI/2,1.4,0.65)
	_seats(Vector3(67.3,0,52),-PI/2)
	for x in [55.1,59.1,63.1]:
		host._solid(Vector3(x,0.31,60.35),Vector3(1.0,0.62,2.24),steel)
		host._solid(Vector3(x,0.70,60.35),Vector3(1.06,0.16,2.28),linen)
		host._bit(host,Vector3(x,0.85,61.11),Vector3(0.82,0.14,0.40),cabinet)
		host._solid(Vector3(x,0.58,61.55),Vector3(1.08,1.16,0.07),cabinet)
		host._solid(Vector3(x+1.12,0.36,60.95),Vector3(0.62,0.72,0.65),cabinet)
	for x in [57.1,61.1]:
		host._solid(Vector3(x,1.15,61.25),Vector3(0.05,1.94,3.8),linen)
		host._bit(host,Vector3(x,2.14,61.25),Vector3(0.065,0.04,3.85),steel)
	for i in 6:
		_item(host.CABINET,Vector3(52.65,0,51+i*0.48),PI/2,0,0)


func _restrooms() -> void:
	for cell in host._rooms:
		if host._rooms[cell] in ["R19","R20"]:
			host.WC_FINISH.tile_cell(host,cell,host._shell_edge)
	for z in [21.0,23.0,25.0,27.0,29.0]:
		host._toilet_stall("e",56,60,16,32,z,1.96)
		host._toilet_stall("w",60,68,16,32,z,1.96)
	for z in [22.0,24.0,26.0]:
		host._sink_one("w",56,60,16,32,z)
		host._sink_one("e",60,68,16,32,z)
