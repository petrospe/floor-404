extends Node3D
signal instruction_read
## Dispatch and Relay each supply one constraint for the R25 starter.
const FLAGS := ["f06_dispatch", "f06_relay", "f06_interlock", "f06_exhaust", "f06_pump"]
const ORDER := [3, 4, 2]
const TITLES := ["R02  DISPATCH / 317", "R14  RELAY / 317", "RELAY", "EXHAUST", "PUMP"]
const RECORDS := [
	"18:02   5-UP HOLD\n18:07   5-UP HOLD",
	"18:07   SIX ARRIVAL ACK\n5-UP HOLD"
]
const CLUES := ["Start exhaust\nbefore the pump.", "Close the relay only\nafter the pump starts."]
var controls: Array[AuxKey] = []
var status: Label3D
var completed := false


class AuxKey extends StaticBody3D:
	var index: int
	var caption: Label3D
	var face := StandardMaterial3D.new()

	func interact(_player: Node = null) -> void:
		get_parent().activate(index)
		if index < 2 and get_parent()._active(index):
			get_parent()._read(index)


func _ready() -> void:
	completed = GameState.is_panel_complete("F06_UP_PANEL")
	_station(Vector3(30,0.75,52.68), 0)
	_station(Vector3(18,0.75,47.32), PI)
	var casing := StandardMaterial3D.new()
	casing.albedo_color = Color("29343d")
	_box(self, Vector3(17.5, 1.55, 20.17), Vector3(1.85, 0.86, 0.10), casing)
	_text(self, Vector3(17.5, 1.85, 20.225), "R25   /   LIFT COOLING     -     AUX START", 0.052)
	status = _text(self, Vector3(17.5, 1.68, 20.225), "", 0.047)
	for i in 3:
		_key(Vector3(16.93 + i * 0.57, 1.38, 20.27), 0, Vector3(0.52, 0.32, 0.10))
	_refresh()


func _station(top: Vector3, yaw: float) -> void:
	var floor_node = get_parent()
	var axes := Basis(Vector3.UP, yaw)
	var legs := floor_node._flat(Color("544840"), 0.7) as Material
	floor_node._solid(top, Vector3(1.84,0.06,1.0), floor_node._flat(Color("875f48"),0.6))
	for side in [-1,1]:
		floor_node._solid(top + Vector3(side*0.84,-0.39,0), Vector3(0.06,0.72,0.86), legs)
	var keyboard := preload("res://models/blendkit/keyboard_white_1k.glb")
	var tower := preload("res://models/blendkit/tower.glb")
	floor_node._prop(keyboard,top + axes*Vector3(0,0.03,0.34),yaw,0.075,0.46)
	floor_node._prop(tower,top + axes*Vector3(0.58,-0.75,0),yaw,0.57,0.55)
	var crt := preload("res://models/blendkit/crt.glb").instantiate() as Node3D
	add_child(crt)
	var bounds: AABB = floor_node._local_aabb(crt)
	crt.rotation.y = yaw
	crt.position = top + axes*Vector3(-bounds.get_center().x,0.03-bounds.position.y,-bounds.get_center().z-0.1)
	Floor04Story._blank_tube(crt)
	_key(crt.transform * StoryReadable.CRT_CENTER, yaw, StoryReadable.CRT_SIZE, true)


func _key(at: Vector3, yaw: float, size: Vector3, screen := false) -> void:
	var key := AuxKey.new()
	key.index = controls.size()
	key.position = at
	key.rotation.y = yaw
	add_child(key)
	controls.append(key)
	key.add_to_group("f06_aux_controls")
	var inset := 0.03 if screen else 0.0
	_box(key, Vector3.FORWARD * inset, size, key.face)
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.68,0.52,0.16) if screen else size
	hit.shape = shape
	key.add_child(hit)
	var text_z := size.z * 0.5 - inset + (0.002 if screen else 0.005)
	key.caption = _text(key, Vector3(0, 0, text_z), "", 0.023 if screen else 0.049)


func _box(parent: Node, at: Vector3, size: Vector3, material: Material) -> void:
	var model := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	model.mesh = box
	model.position = at
	model.material_override = material
	parent.add_child(model)


func _text(parent: Node, at: Vector3, value: String, height: float) -> Label3D:
	var label := Label3D.new()
	label.position = at
	label.font_size = 48
	label.pixel_size = height / 48
	label.outline_size = 0
	label.double_sided = false
	label.text = value
	parent.add_child(label)
	return label


func _active(i: int) -> bool:
	return completed or GameState.has_flag(FLAGS[i])


func _refresh(error := "") -> void:
	for key in controls:
		var i := key.index
		var active := _active(i)
		key.face.albedo_color = Color("123634") if active else Color("101921")
		key.caption.modulate = Color("87ffe0") if active else Color("ffe6bf")
		if i < 2:
			key.caption.text = TITLES[i] + "\n\n" + RECORDS[i] + "\n\n"
			key.caption.text += CLUES[i] if active else "[E] READ  /  R25"
		else:
			key.caption.text = TITLES[i] + ("\nON" if active else "\n[ E ]   OFF")
	if _active(2):
		status.text = "AUX READY    /    APPLY AT R36"
	elif not _active(0) or not _active(1):
		status.text = "READ" + ("" if _active(0) else "   R02 DISPATCH") + ("" if _active(1) else "   R14 RELAY")
	else:
		status.text = "START IN ORDER    /    %d OF 3" % (int(_active(3)) + int(_active(4)))
	if error != "":
		status.text = error


func activate(i: int) -> void:
	if _active(i):
		return
	FeedbackBeep.play(controls[i])
	if i >= 2:
		if not _active(0) or not _active(1):
			_refresh()
			return
		for step in ORDER:
			if not _active(step):
				if step != i:
					_refresh("OUT OF ORDER   /   CHECK R02 + R14")
					return
				break
	if not GameState.set_flag(FLAGS[i]):
		if i < 2:
			controls[i].caption.text = "SAVE FAILED\n[E] RETRY"
		else:
			_refresh("SAVE FAILED   /   RETRY")
		return
	_refresh()
	if i < 2:
		instruction_read.emit()
	if i == 2:
		get_parent().get_node("TransferBoard").refresh_auxiliary()


func _read(i: int) -> void:
	StoryReader.open("", {"title":TITLES[i], "body":RECORDS[i] + "\n\nR25  /  AUX START\n" + CLUES[i]})
