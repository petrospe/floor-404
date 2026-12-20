extends Node3D
## Switch positions are local until Apply. Only the completed circuit is saved.
signal transferred

const ID := "F06_UP_PANEL"
const COST := [2, 2, 3, 4]
const NAMES := ["A  OFFICE", "B  COOLING", "C  TEST", "D  LIFT", "RESET", "APPLY"]
var mask := 3
var solved := false
var meter: Label3D
var keys: Array[Label3D] = []


class Switch extends StaticBody3D:
	var index: int

	func interact(_player: Node = null) -> void:
		get_parent().press(index)


func _ready() -> void:
	solved = GameState.is_panel_complete(ID)
	mask = 10 if solved else 3
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("29343d")
	var black := StandardMaterial3D.new()
	black.albedo_color = Color("111619")
	_block(self, Vector3.ZERO, Vector3(1.68, 1.16, 0.12), steel)
	_label("06    /    TRANSFER     •     COOLING REQUIRED FOR LIFT", 0.46, 0.05)
	meter = _label("", 0.31, 0.06)
	for i in 6:
		var key := Switch.new()
		key.index = i
		key.position = Vector3((i - 1.5) * 0.4, 0.025, 0.09) if i < 4 else Vector3((i - 4.5) * 0.72, -0.335, 0.09)
		add_child(key)
		var size := Vector3(0.37, 0.32, 0.06) if i < 4 else Vector3(0.64, 0.19, 0.06)
		_block(key, Vector3.ZERO, size, black)
		var hit := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		hit.shape = shape
		key.add_child(hit)
		var text := _label(NAMES[i], key.position.y, 0.046)
		text.position.x = key.position.x
		text.position.z = 0.124
		keys.append(text)
	_refresh()


func _block(parent: Node, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	mesh.material_override = material
	parent.add_child(mesh)


func _label(value: String, y: float, height: float) -> Label3D:
	var label := Label3D.new()
	label.text = value
	label.font_size = 48
	label.pixel_size = height / 48
	label.outline_size = 0
	label.double_sided = false
	label.position = Vector3(0, y, 0.064)
	add_child(label)
	return label


func _process(_delta: float) -> void:
	if solved:
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and player.global_position.distance_to(Vector3(global_position.x, player.global_position.y, global_position.z)) > player.interaction_distance:
		mask = 3
		_refresh()
		set_process(false)


func demand(bits: int) -> int:
	var total := 0
	for i in 4:
		if bits & (1 << i):
			total += COST[i]
	return total


func press(index: int) -> void:
	if solved:
		return
	set_process(true)
	var message := ""
	if index < 4:
		var next := mask ^ (1 << index)
		if demand(next) > 6:
			message = "OVERLOAD   %d / 6" % demand(next)
		else:
			mask = next
	elif index == 4:
		mask = 3
	elif mask & 10 != 10:
		message = "REQUIRED"
		if not mask & 2:
			message += "   B"
		if not mask & 8:
			message += "   D"
	else:
		var before := GameState.to_dictionary().duplicate(true)
		if GameState.complete_panel(ID):
			solved = true
			transferred.emit()
		else:
			GameState.apply_dictionary(before)
			message = "SAVE FAILED   /   RETRY"
	_refresh(message)


func _refresh(message := "") -> void:
	meter.text = "%d / 6    %s" % [demand(mask), "POWER ON   /   LIFT HELD" if solved else message]
	meter.modulate = Color("ffac73") if message != "" else Color("adf9dc")
	for i in 4:
		var on := bool(mask & (1 << i))
		keys[i].text = "%s\n%d   %s" % [NAMES[i], COST[i], "ON" if on else "OFF"]
		keys[i].modulate = Color("75ffce") if on else Color("c2c7ca")
