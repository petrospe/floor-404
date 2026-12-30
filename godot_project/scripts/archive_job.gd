extends Node
## The Second Copy. Direct scene previews keep the transaction in memory.
const FILES := {
	"317-A": "ELLIS   /   18:01   /   ORIGINAL",
	"317-B": "ELLIS   /   18:17   /   REPRINT",
	"317-C": "ELIAS   /   18:07   /   REPRINT",
	"317-R": "ELLIS   /   18:07   /   REPRINT",
	"371-R": "ELLIS   /   18:07   /   REPRINT",
	"713-R": "ELLIS   /   18:17   /   REPRINT",
}
const SCREENS := {"R03":"PRINT LOG", "R12":"DISPATCH", "R20":"RELEASE"}
var slip := false
var held := ""
var closed := false
signal filed
var copy: Node3D
var pads := {}
var labels := {}
var folders := {}

class Pad extends StaticBody3D:
	var action: Callable
	func interact(_player: Node = null) -> void:
		action.call()


func restore() -> void:
	closed = GameState.has_flag("f08_closed")
	slip = closed or GameState.has_flag("f08_slip")
	held = ""
	if not closed:
		for id in FILES:
			if GameState.has_flag("f08_" + id):
				held = id
				break
	_refresh()


func _change(receipt: bool, file: String, done := false) -> String:
	if not GameState.save_archive(receipt,file,done):
		return "WRITE ERROR. No changes made. Please retry."
	slip = receipt
	held = file
	closed = done
	_refresh()
	if done:
		filed.emit()
	return ""


func _refresh() -> void:
	for id in folders:
		folders[id].visible = held != id and not (closed and id == "317-R")
		var action := "[E] RETURN" if held == id else "[E] TAKE"
		if closed:
			action = "FILED" if id == "317-R" else "ON HOLD"
		labels[id].text = id + "\n" + action
	if copy:
		copy.visible = closed
		labels.R16.visible = not closed
	if labels.has("R20"):
		labels.R20.text = "FILE CLOSED\n[E] REPORT" if closed else "RELEASE\n[E] SUBMIT"


func _submit() -> String:
	if not closed:
		if not slip:
			return "MISSING JOB SLIP\nCollect the receipt at R16 / Intake."
		if held.is_empty():
			return "NO FILE INSERTED\nBring a folder matching the receipt."
		var held_before_submit := held
		var mismatch := ""
		if not held.begins_with("317-"):
			mismatch = "JOB NUMBER"
		elif held == "317-C":
			mismatch = "SIGNATURE"
		elif held in ["317-A","317-B"]:
			mismatch = "PRINT TIME / COPY TYPE"
		var error := _change(true,"",mismatch.is_empty())
		if error != "":
			return error
		if mismatch != "":
			return "REJECTED   /   " + held_before_submit + "\n>> " + mismatch + " MISMATCH <<\nFolder returned to shelf."
	return "317   /   FILE CLOSED\n\nORIGINAL: MISSING\nCOPIES REMAINING: 1\n\nNEXT DEPARTMENT: PERSONNEL\nFLOOR 09   /   LIFT READY"


func _body(id: String) -> String:
	match id:
		"R16":
			if closed:
				return "JOB 317-R   /   AUTOMATIC COPY\n\nRECEIVED BY: A. ELLIS\nCOLLECTED BY: A. ELLIS\n\nWITNESS REQUIRED\n\nYour signature is already here."
			if not slip:
				var error := _change(true,held)
				if error != "":
					return error
			return "JOB SLIP   /   317\nELLIS   /   18:07\n\nLocate the second copy. Check R03 / Print for the shelf.\nRoute by desk stamp at R12 / Dispatch.\n\nSigned: ELLIS"
		"R03":
			return "18:01    317    ELLIS    ORIGINAL    A\n18:07    371    ELLIS    REPRINT      D\n18:07    317    ELLIS    REPRINT      D\n18:17    713    ELLIS    REPRINT      D\n\nA   /   R23        D   /   R29"
		"R29":
			return "STACK D   /   TRANSFER NOTICE\n\nAll reprints moved to R30 / Hold Shelf.\nCheck the job number and time before release."
		"R12":
			return "ROUTE BY STAMP\n\nDAY DESK     /   RETURNS\nNIGHT DESK   /   R20 RELEASE\nINTERNAL     /   AUDIT"
		"R20":
			return _submit()
	if closed:
		return "FILE CLOSED. Withdrawals suspended."
	var previous := held
	var error := _change(slip,"" if previous == id else id)
	if error != "":
		return error
	if held == "":
		return id + " returned to shelf."
	var stamp := "DAY DESK" if id == "317-A" else "NIGHT DESK"
	return FILES[id] + "\nSTAMP: " + stamp + "\n\nHolding " + id + (". Returned " + previous if previous != "" else "") + ".\nCheck routing at R12 / Dispatch."


func _read(id: String) -> void:
	StoryReader.open("", {"title":id + "   /   " + SCREENS.get(id,"ARCHIVE"), "body":_body(id)})


func _pad(parent: Node3D, id: String, at: Vector3, yaw: float, size: Vector3) -> Pad:
	var pad := Pad.new()
	parent.add_child(pad)
	pad.position = at
	pad.rotation.y = yaw
	pad.action = _read.bind(id)
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	pad.add_child(hit)
	pads[id] = pad
	return pad


func _label(id: String, at: Vector3, caption: String, color: Color) -> void:
	var label := Label3D.new()
	label.position = at
	label.font_size = 40
	label.pixel_size = 0.00072
	label.modulate = color
	label.outline_size = 0
	label.double_sided = false
	label.text = caption
	pads[id].add_child(label)
	labels[id] = label


func screen(host, crt: Node3D, id: String) -> void:
	Floor04Story._blank_tube(crt)
	var pad := _pad(crt,id,StoryReadable.CRT_CENTER,0,Vector3(0.68,0.52,0.16))
	host._bit(pad,Vector3.FORWARD*0.03,StoryReadable.CRT_SIZE,host._flat(Color("04130e"),0.85))
	_label(id,Vector3.FORWARD*0.020,SCREENS[id]+"\n[E] READ",Color("7affc3"))


func card(host, id: String, at: Vector3, yaw: float, caption: String) -> void:
	var pad := _pad(host,id,at,yaw,Vector3(0.42,0.32,0.20))
	host._bit(pad,Vector3.ZERO,Vector3(0.31,0.17,0.014),host._flat(Color("eadcae"),0.8))
	_label(id,Vector3.BACK*0.009,caption,Color("1a2224"))
	if id == "R16":
		copy = Node3D.new()
		pad.add_child(copy)
		copy.position = Vector3(0,0.12,0.011)
		host._bit(copy,Vector3(0,-0.12,0),Vector3(0.34,0.24,0.002),host._flat(Color("fffaf0"),0.85))
		var caption_copy := labels[id].duplicate() as Label3D
		caption_copy.position = Vector3(0,-0.12,0.002)
		caption_copy.text = "317-R   /   COPY\n[E] WITNESS"
		copy.add_child(caption_copy)


func folder(host, id: String, at: Vector3, yaw: float) -> void:
	var pad := _pad(host,id,at,yaw,Vector3(0.43,0.40,0.86))
	var model: Node3D = host.MANILLA.instantiate()
	pad.add_child(model)
	folders[id] = model
	host._bit(pad,Vector3(0,-0.12,0.39),Vector3(0.32,0.105,0.018),host._flat(Color("eadcae"),0.8))
	_label(id,Vector3(0,-0.12,0.401),"",Color("1a2224"))
