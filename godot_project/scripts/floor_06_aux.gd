extends Node3D
## Dispatch and Relay each supply one constraint for the R25 starter.
const FLAGS := ["f06_dispatch", "f06_relay", "f06_interlock", "f06_exhaust", "f06_pump"]
const ORDER := [3, 4, 2]
const TITLES := ["R02    DISPATCH    /    317", "R14    RELAY    /    317", "RELAY", "EXHAUST", "PUMP"]
const RECORDS := [
	"18:02   5-UP HOLD     /     18:07   5-UP HOLD",
	"18:07   SIX ARRIVAL ACK     /     5-UP HOLD"
]
const CLUES := ["Start exhaust before the pump.", "Close the relay only after the pump starts."]
var controls: Array[AuxKey] = []
var status: Label3D
var completed := false


class AuxKey extends StaticBody3D:
	var index: int
	var caption: Label3D
	var face := StandardMaterial3D.new()

	func interact(_player: Node = null) -> void:
		get_parent().activate(index)


func _ready() -> void:
	completed = GameState.is_panel_complete("F06_UP_PANEL")
	_key(Vector3(30, 1.6, 52.17), 0, Vector3(1.44, 0.56, 0.09))
	_key(Vector3(18, 1.6, 47.83), PI, Vector3(1.44, 0.56, 0.09))
	var casing := StandardMaterial3D.new()
	casing.albedo_color = Color("29343d")
	_box(self, Vector3(17.5, 1.55, 20.17), Vector3(1.85, 0.86, 0.10), casing)
	_text(self, Vector3(17.5, 1.85, 20.225), "R25   /   LIFT COOLING     -     AUX START", 0.052)
	status = _text(self, Vector3(17.5, 1.68, 20.225), "", 0.047)
	for i in 3:
		_key(Vector3(16.93 + i * 0.57, 1.38, 20.27), 0, Vector3(0.52, 0.32, 0.10))
	_refresh()


func _key(at: Vector3, yaw: float, size: Vector3) -> void:
	var key := AuxKey.new()
	key.index = controls.size()
	key.position = at
	key.rotation.y = yaw
	add_child(key)
	controls.append(key)
	key.add_to_group("f06_aux_controls")
	_box(key, Vector3.ZERO, size, key.face)
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	hit.shape = shape
	key.add_child(hit)
	key.caption = _text(key, Vector3(0, 0, size.z * 0.5 + 0.005), "", 0.049)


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
			key.caption.text = TITLES[i] + "\n" + RECORDS[i] + "\n\n"
			key.caption.text += CLUES[i] if active else "[ E ]    Read R25 start instruction"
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
			controls[i].caption.text = "SAVE FAILED   /   [ E ] RETRY"
		else:
			_refresh("SAVE FAILED   /   RETRY")
		return
	_refresh()
	if i == 2:
		get_parent().get_node("TransferBoard").refresh_auxiliary()
