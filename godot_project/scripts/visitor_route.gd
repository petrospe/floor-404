extends Node
## After Hours. Only completed transactions and released latches survive a reload.
const FLAGS := ["f07_issue", "f07_witness", "f07_return"]
const JOBS := ["ISSUE", "WITNESS", "RETURNS"]
const ROOMS := ["ISSUE", "PRINT", "INTERVIEW", "OBSERVATION", "RETURNS", "DISPOSAL"]
const CORRECT := [0, 3, 4]
const GREEN := Color("7affc3")
const AMBER := Color("ffbe79")
const GUIDE := "A   Collect badge\nB   Witness signature\nC   Return badge"
var selected := [1, 2, 5]
var stage := 0
var local_flags := {}
var doors := {}
var labels := {}
var restrictions := {}
var screens := []
var pads := {}
var host

class Pad extends StaticBody3D:
	var action: Callable
	func interact(_player: Node = null) -> void:
		action.call()


func _has(key: String) -> bool:
	return GameState.has_flag(key) if GameState.session_started else local_flags.has(key)


func _save(key: String) -> bool:
	if not GameState.session_started:
		local_flags[key] = true
		return true
	if GameState.set_flag(key):
		return true
	message("SAVE FAILED   /   PLEASE RETRY")
	return false


func message(text: String) -> void:
	host.preview_label.text = text
	host.preview_label.show()
	host.preview_timer.start(4.0)


func _text(at: Vector3, normal: Vector3, size: float, text: String) -> Label3D:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = atan2(normal.x, normal.z)
	label.font_size = 56
	label.pixel_size = size / 56.0
	label.outline_size = 3
	label.double_sided = false
	label.text = text
	host.add_child(label)
	return label


func _sign(door: Door, normal: Vector3, text: String) -> Label3D:
	var front := door.global_basis.z.dot(normal) > 0
	var plate := Node3D.new()
	plate.name = "RoomSign"
	plate.position = Vector3(0.6,1.58,0.0 if front else -0.05)
	plate.rotation.y = 0.0 if front else PI
	door.add_child(plate)
	host._bit(plate,Vector3(0,0,0.004),Vector3(0.54,0.12,0.008),host._flat(Color("d4d0b9"),0.8))
	var label := Label3D.new()
	label.position.z = 0.009
	label.font_size = 48
	label.pixel_size = 0.00072
	label.outline_size = 0
	label.double_sided = false
	label.modulate = Color.BLACK
	label.text = text
	plate.add_child(label)
	return label


func _restriction(plate: Node3D) -> Sprite3D:
	var icon := Sprite3D.new()
	icon.texture = preload("res://models/no_entry_f07.png")
	icon.pixel_size = 0.135 / icon.texture.get_width()
	icon.position = Vector3(0,-0.16,0.003)
	icon.double_sided = false
	plate.add_child(icon)
	return icon


func _terminal(id: String, action: Callable) -> void:
	var desk: Node3D = host.visitor_desks[id]
	var crt := preload("res://models/blendkit/crt.glb").instantiate() as Node3D
	desk.add_child(crt)
	var bounds: AABB = host._local_aabb(crt)
	crt.position = Vector3(-bounds.get_center().x,0.03-bounds.position.y,-bounds.get_center().z-0.07)
	_screen(crt,id,action)


func _read_guide() -> void:
	StoryReader.open("", {"title":"VISITOR SERVICES / 07", "body":GUIDE})


func _screen(crt: Node3D, id: String, action: Callable) -> void:
	Floor04Story._blank_tube(crt)
	var pad := Pad.new()
	pad.action = action
	crt.add_child(pad)
	pad.position = StoryReadable.CRT_CENTER
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = Vector3(0.68,0.52,0.16)
	pad.add_child(hit)
	host._bit(pad,Vector3.FORWARD*0.03,StoryReadable.CRT_SIZE,host._flat(Color("04130e"),0.85))
	var label := Label3D.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas","Courier New"])
	label.font = font
	label.font_size = 40
	label.pixel_size = 0.00072
	label.position.z = -0.020
	label.outline_size = 0
	label.double_sided = false
	pad.add_child(label)
	pads[id] = label


func install(level: Node3D) -> void:
	host = level
	while stage < 3 and _has(FLAGS[stage]):
		selected[stage] = CORRECT[stage]
		stage += 1
	var clues := {
		"PRINT":"COLLECTIONS AT ISSUE",
		"INTERVIEW":"WITNESS DESK IN OBSERVATION",
		"DISPOSAL":"BLANKS ONLY\nSIGNED PASSES TO RETURNS",
		"RB":"RECEPTION   /   [E] RELEASE",
		"RC":"RECEPTION   /   [E] RELEASE",
	}
	var index := {"A":0, "B":2, "C":4}
	for item in host.PLAN.data.doors:
		var key := str(item.k)
		if key in ["door","lift"]:
			continue
		var frame: Node3D = host._door_frames[host._boundary(item.x,item.y,item.v)]
		var center := frame.to_global(Vector3(2,0,0))
		var normal := Vector3.FORWARD
		if index.has(key):
			normal = {"A":Vector3.RIGHT,"B":Vector3.FORWARD,"C":Vector3.LEFT}[key]
			var second: bool = item.x > 12 if key == "B" else item.y > 10
			key = ROOMS[index[key] + int(second)]
		elif key == "RC":
			normal = Vector3.RIGHT
		elif key == "BC":
			normal = Vector3.BACK
		var door := frame.get_node("Door") as Door
		doors[key] = door
		if clues.has(key):
			_sign(door,-normal,clues[key])
		door.locked_attempted.connect(_rejected.bind(key,center,normal))
		labels[key] = _sign(door,normal,"")
		restrictions[key] = _restriction(labels[key].get_parent())
	for i in 3:
		var auxiliary: Door = doors[ROOMS[CORRECT[i] ^ 1]]
		if stage < 3:
			auxiliary.interaction_enabled = false
			auxiliary._target_open = true
			auxiliary._apply_open_amount(1.0)
		_terminal("ABC"[i],select_room.bind(i))
		screens.append(_text(host.displays[[1,0,2][i]],Vector3.BACK,0.095,""))
		_terminal(["issue","witness","return"][i],complete.bind(i))
	_screen(host.reception_crt,"guide",_read_guide)
	pads.guide.text = "VISITOR SERVICES / 07\n\n" + GUIDE + "\n\n[E] READ"
	pads.guide.pixel_size = 0.00062
	pads.guide.modulate = GREEN
	_text(Vector3(12.25,2.85,2),Vector3.RIGHT,0.085,"08   /   LIFT HELD")
	refresh()


func select_room(i: int) -> void:
	var current: Door = doors[ROOMS[selected[i]]]
	if stage > i:
		message("ALREADY LOGGED")
		return
	if selected[i] == CORRECT[i] and (current.is_open() or current._open_amount > 0.001):
		message("CLOSE " + ROOMS[selected[i]] + " BEFORE SWITCHING")
		return
	selected[i] ^= 1
	refresh()
	message(ROOMS[selected[i]] + "   /   READY")


func complete(i: int) -> void:
	if stage != i:
		message("ALREADY LOGGED" if stage > i else "REQUIRED   /   " + JOBS[stage])
		return
	if selected[i] != CORRECT[i] or not _save(FLAGS[i]):
		return
	stage += 1
	refresh()
	message(["BADGE ISSUED   /   B OPEN","SIGNATURE WITNESSED   /   C OPEN","PASS RETURNED   /   LIFT HELD"][i])


func _rejected(player: Node3D, key: String, center: Vector3, normal: Vector3) -> void:
	if player and (player.global_position-center).dot(normal) < 0:
		if key in ["RB","RC"]:
			if not _save("f07_"+key):
				return
			refresh()
			message("RECEPTION SHORTCUT RELEASED")
		var door: Door = doors[key]
		door.unlock()
		door.interact(player)
		refresh()
		return
	message(labels[key].text)


func refresh() -> void:
	host.set_stage(stage)
	for i in 6:
		var ready := i not in CORRECT or i in selected
		if i not in CORRECT and stage == 3:
			doors[ROOMS[i]].interaction_enabled = true
		_status(ROOMS[i], ready, ROOMS[i])
	for key in ["RB","RC"]:
		_status(key, _has("f07_"+key), "RECEPTION" if _has("f07_"+key) else "STAFF RETURN ONLY")
	_status("AB",stage >= 1,"B   /   INTERVIEWS" if stage >= 1 else "B   /   BADGE REQUIRED")
	_status("BC",stage >= 2,"C   /   RELEASE" if stage >= 2 else "C   /   SIGNATURE REQUIRED")
	for i in 3:
		var wing := "ABC"[i]
		var target: String = ROOMS[CORRECT[i]]
		var access := "READY" if selected[i] == CORRECT[i] else "HELD"
		var command := "LOGGED" if stage > i else "[E] LOCK" if access == "READY" else "[E] UNLOCK"
		pads[wing].text = wing + " / " + target + "\n" + access + "\n\n" + command
		pads[wing].modulate = GREEN
		var pad: Label3D = pads[["issue","witness","return"][i]]
		var prompt: String = ["TAKE BADGE","WITNESS PASS","RETURN PASS"][i] if stage <= i else "LOGGED"
		pad.text = "07 / " + JOBS[i] + "\n\n> " + prompt + ("\n[E]" if stage <= i else "")
		pad.modulate = Color(0.62,0.93,0.7)
		var state := "COMPLETE" if stage > i else "NOW SERVING" if stage == i else "WAITING"
		screens[i].text = wing + "    /    " + ["BADGES","INTERVIEWS","RELEASE"][i] + "\n\n" + state
		screens[i].modulate = GREEN if stage >= i else AMBER
	if stage == 3:
		screens[1].text = "ACTIVE USERS: 1\nVISITORS: 0"
		screens[2].text = "PASS RETURNED\nLIFT HELD"


func _status(key: String, ready: bool, title: String) -> void:
	doors[key].locked = not ready
	labels[key].text = title + ("\nREADY" if ready else "\nHELD")
	restrictions[key].visible = not ready
