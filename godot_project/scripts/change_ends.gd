extends Node

const TV := preload("res://models/blendkit/tv_led_1k.glb")
const BUTTON := preload("res://models/blendkit/result_button.glb")
const STATIONS := {
	"R25": [10,28,"CHECK-IN   /   MATCH 17","412   ELLIS   vs   421   ELIAS\nRESULT DISPUTED"],
	"R42": [30,44,"COURT A   /   MATCH 17","11   WINDOW    412   ELLIS\n09   DOOR         421   ELIAS"],
	"R44": [58,44,"COURT B   /   MATCH 17","11   WINDOW    421   ELIAS\n09   DOOR         412   ELLIS"],
	"R46": [94,40,"REPLAY   /   MATCH 17",""],
	"R43": [46,44,"GALLERY   /   MATCH 17",""]
}
const NOTICES := {
	"R29": [46,24,"LOUNGE   /   NOTICE","Please return cups\nto the cafe."],
	"R31": [62,32,"RESULTS   /   PRINTER","Paper tray empty.\nUse the office printer."],
	"R32": [70,32,"OFFICIALS   /   ROTA","Weekend shifts posted\nin the staff room."],
	"R33": [82,28,"REPLAY   /   SERVICE","Clean tape heads\nafter each shift."],
	"R45": [70,40,"CAFE   /   MENU","Soup of the day\nLeek and potato"],
	"R47": [114,48,"DARTS   /   NOTICE","Spare flights available\nat reception."],
	"R48": [118,52,"POOL   /   CARE","Keep drinks away\nfrom the felt."],
	"R65": [126,64,"CONTROL   /   HVAC","Night ventilation\nAutomatic mode"],
	"R09": [70,0,"OFFICE   /   MAIL","Internal mail collected\nevery weekday."],
	"R56": [50,72,"SCORING   /   SUPPLIES","Return used batteries\nto maintenance."]
}
const REPLAY := [
	"18:02   /   OPENING FRAME\n\n412 Ellis stands at the window. 421 Elias stands by the door.",
	"18:05   /   CHANGE OF ENDS\n\nThe players cross at the net. The operator leaves the magnetic names in their opening positions.",
	"18:07   /   FINAL FRAME\n\nWindow 11. Door 9. The winner faces the camera with the window behind them. Their sleeve covers the number.\n\nThe coin return drops a badge marked 412. Confirm the result at R43."
]
const RECEIPT := "WINNER   421   ELIAS   /   11\nLOSER      412   ELLIS   /   09\n\nSPECTATORS   1\nSPECTATOR    412   ELLIS\n\nClearance recorded. Floor 11 is out of service. Return to 09 remains available."
var pads := {}
var labels := {}
var seen := {}
var frame := 0
var swapped := false
var button: Node3D
var submit_label: Label3D
var seat: Node3D

class ControlPad extends StaticBody3D:
	var action: Callable
	func interact(_player: Node = null) -> void:
		action.call()


func install(host) -> void:
	var rim = host._flat(Color("342a22"),0.54)
	var steel = host._flat(Color("414950"),0.36,0.42)
	var screens := STATIONS.merged(NOTICES)
	for id in screens:
		var spec: Array = screens[id]
		var at := Vector3(spec[0],1.89,spec[1]+0.128)
		var board := _pad(host,id,at,Vector3(1.445,0.894,0.06))
		var tv := TV.instantiate() as Node3D
		board.add_child(tv)
		var bounds: AABB = host._world_bounds(tv)
		tv.global_position += at - bounds.get_center()
		_text(board,0.255,spec[2],Color("ffd58c"))
		labels[id] = _text(board,0.01,spec[3],Color("efffef"))
		_text(board,-0.26,"[E]  "+str({"R43":"SWAP NAMES","R46":"NEXT FRAME"}.get(id,"READ")),Color("82ebcd"))
	var confirm := _pad(host,"confirm",pads.R43.position+Vector3(0.99,-0.28,0.045),Vector3(0.37,0.47,0.15))
	host._bit(confirm,Vector3(0,0,-0.05),Vector3(0.36,0.46,0.05),steel)
	submit_label = _text(confirm,0.156,"[E] SUBMIT",Color("ffd58c"))
	submit_label.position.z = -0.022
	submit_label.pixel_size = 0.00115
	button = BUTTON.instantiate() as Node3D
	confirm.add_child(button)
	button.rotation.x = PI/2
	button.position = Vector3(0,-0.045,-0.025)
	seat = Node3D.new()
	host.add_child(seat)
	seat.position = Vector3(46,0.48,44.13)
	host._bit(seat,Vector3(0,0,0.21),Vector3(0.54,0.065,0.42),rim)
	_refresh()


func _pad(host,id: String,at: Vector3,size: Vector3) -> ControlPad:
	var pad := ControlPad.new()
	host.add_child(pad)
	pad.position = at
	pad.action = use_station.bind(id)
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	pad.add_child(hit)
	pads[id] = pad
	return pad


func _text(parent: Node3D,y: float,content: String,tint: Color) -> Label3D:
	var label := Label3D.new()
	parent.add_child(label)
	label.position = Vector3(0,y,0.032)
	label.text = content
	label.font_size = 48
	label.pixel_size = 0.00155
	label.modulate = tint
	label.outline_size = 0
	label.double_sided = false
	return label


func _refresh() -> void:
	var done := GameState.has_flag("f10_result")
	labels.R46.text = "FRAME   %02d / 03\n%s" % [frame+1,REPLAY[frame].get_slice("\n",0)]
	labels.R43.text = "FINAL   /   ELIAS   11 - 9\nSPECTATORS   1" if done else STATIONS["R44" if swapped else "R42"][3]
	submit_label.text = "[E] RECEIPT" if done else "[E] SUBMIT"
	submit_label.modulate = Color("82ebcd") if done else Color("ffd58c")
	seat.rotation.x = -PI/2 if done else 0.0
	if done:
		pads.R43.get_child(-1).text = "[E]  RECEIPT"


func use_station(id: String) -> void:
	if NOTICES.has(id):
		StoryReader.open("",{"title":NOTICES[id][2],"body":NOTICES[id][3]})
		return
	var body := ""
	match id:
		"R25":
			body = "412 ELLIS vs 421 ELIAS\n\nTwo courts filed different winners. Read both boards at R42 and R44. Step through all three replay frames at R46 Arcade.\n\nAt R43 Gallery, swap the names on the board if needed. Press the red button to submit the result."
		"R42","R44":
			seen[id] = true
			body = STATIONS[id][3]+"\n\nCompare R42 and R44. Review the tape in R46 before filing at R43."
		"R46":
			body = REPLAY[frame]
			frame = (frame+1)%3
			if frame == 0:
				seen.R46 = true
		"R43":
			if not GameState.has_flag("f10_result"):
				swapped = not swapped
				_refresh()
				return
			body = RECEIPT
		"confirm":
			var press := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			press.tween_property(button,"position:z",-0.043,0.07)
			press.tween_property(button,"position:z",-0.025,0.12)
			body = submit()
	_refresh()
	StoryReader.open("",{"title":"MATCH 17   /   "+("R43" if id == "confirm" else id),"body":body})


func submit() -> String:
	if GameState.has_flag("f10_result"):
		return RECEIPT
	for id in ["R42","R44","R46"]:
		if not seen.has(id):
			return "Review all three frames in R46 Arcade." if id == "R46" else "Read the score at "+id+"."
	if not swapped:
		return "CHECK THE CHANGE OF ENDS\n\nThe score stays with the end. Use the board to swap the names, then press the red button again."
	if not GameState.set_flag("f10_result"):
		return "Save failed. Press the red button again."
	_refresh()
	seat.rotation.x = 0
	create_tween().tween_property(seat,"rotation:x",-PI/2,0.45).set_trans(Tween.TRANS_SINE)
	return RECEIPT
