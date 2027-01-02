extends Node
## The Second Chair. Evidence can be read in any order.
const FORM := preload("res://scripts/personnel_form.gd")
const HEADINGS := {"R14":"INTAKE", "R04":"ATTENDANCE", "R16":"ID PHOTOS", "R11":"INTERVIEW B", "R33":"WITNESS", "R49":"SIGN-OFF"}
const TEXT := {
	"R14":"NOW SERVING    /    A. ELLIS\n\n18:07   ATTENDANCE DISPUTED\n\nCollect your badge at R16 / ID Photos. Check the attendance ledger at R04, then visit the room listed for your appointment.\n\nCertify the witness at R49 / Sign-off.",
	"R04":"18:07    A    412    CANCELLED\n18:07    B    412    PRESENT\n18:07    C    421    PRESENT\n\nA   R10     /     B   R11     /     C   R12\n\nUse the badge number, not the surname.",
	"R16":"BADGE COLLECTED   /   2003\n\n412    A. ELLIS    SOFTWARE ENGINEERING\n421    A. ELIAS    PERSONNEL\n\nReturn lift to 08 enabled.\nAttendance ledger at R04.",
	"R11":"INTERVIEW B    /    18:07\n\n01    SUBJECT    Signed in at reception.\n02    WITNESS    Signed in here.\n\nBoth chairs were occupied.\nSee R33 / Witness for the seat register.",
	"R33":"SEAT REGISTER    /    18:07\n\nROOM      SEAT      BADGE\nB             01           412\nB             02           412\nC             01           421\nC             02           417\n\nSubmit the witness details at R49 / Sign-off."
}
const REPORT := "ATTENDANCE CONFIRMED\n\nTWO SIGNATURES\nONE EMPLOYEE\n\nWELCOME BACK, MR. ELLIS."
var pads := {}
var labels := {}
var lamps: Array[OmniLight3D] = []
var phone: Node3D
var ring := AudioStreamPlayer3D.new()
var prompt := Label.new()
var choices := [-1,-1,-1]
var down: ElevatorDoors
var up: ElevatorDoors

class Pad extends StaticBody3D:
	var action: Callable
	func interact(_player: Node = null) -> void:
		action.call()


func install(host) -> void:
	down = host._car_doors[Vector2i(0,7)]
	up = host._car_doors[Vector2i(29,7)]
	up.call_locked = not GameState.is_elevator_active("F09_UP")
	down.call_locked = not GameState.is_elevator_active("F09_DOWN")
	phone.add_child(ring)
	ring.bus = &"SFX"
	ring.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	ring.max_distance = 145
	ring.volume_db = -9
	ring.finished.connect(_repeat_ring)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.position += Vector2(-110,-90)
	prompt.add_theme_font_size_override("font_size",22)
	prompt.add_theme_constant_override("outline_size",6)
	prompt.text = "[E]   Answer reception"
	prompt.hide()
	_refresh()
	_repeat_ring()


func _pending() -> bool:
	return GameState.has_flag("f09_verified") and not GameState.has_flag("f09_answered")


func _repeat_ring() -> void:
	if _pending():
		ring.stream = preload("res://audio/reception_ring.wav")
		ring.play()


func _near_phone() -> bool:
	if not _pending():
		return false
	var player := get_tree().get_first_node_in_group("player") as Player
	if not player or player.is_input_suspended():
		return false
	var offset := player.global_position - ring.global_position
	return Vector2(offset.x,offset.z).length() < 1.05


func _process(_delta: float) -> void:
	prompt.visible = _near_phone()


func _input(event: InputEvent) -> void:
	if not ((InputMap.has_action("interact") and event.is_action_pressed("interact")) or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E)):
		return
	if not _near_phone():
		return
	get_viewport().set_input_as_handled()
	if not GameState.set_flag("f09_answered"):
		prompt.text = "Save failed. Press E to retry."
		return
	up.call_locked = false
	GameState.elevator_activated.emit("F09_UP")
	prompt.hide()
	ring.stream = preload("res://audio/out_of_service_europe_105771.mp3")
	ring.play()
	_refresh()
	StoryReader.open("",{"title":"PERSONNEL   /   09","body":report()})
	_bounce()


func _bounce() -> void:
	# A hollow impact behind the east landing, audible back at Intake.
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(6000)
	for i in 3000:
		var t := float(i)/clip.mix_rate
		var wave := sin(TAU*732*t)+0.4*sin(TAU*1590*t)
		bytes.encode_s16(i*2,int(14500*wave*exp(-43*t)))
	clip.data = bytes
	var sound := AudioStreamPlayer3D.new()
	add_child(sound)
	sound.global_position = Vector3(118,1,30)
	sound.stream = clip
	sound.bus = &"SFX"
	sound.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	sound.max_distance = 150
	sound.finished.connect(sound.queue_free)
	create_tween().tween_interval(1.6).finished.connect(sound.play)


func _refresh() -> void:
	if GameState.has_flag("f09_badge"):
		labels.R16.text = "412   /   FILE\n[E] READ"
	if GameState.has_flag("f09_verified"):
		labels.R49.text = "CONFIRMED\n[E] REPORT"
		labels.R14.text = "A. ELLIS + 1\n[E] INTAKE"


func report() -> String:
	return REPORT + ("\n\nAnswer the ringing phone at R14 / Intake." if _pending() else "\n\nNEXT: STAFF RECREATION   /   10\nCLEARANCE GRANTED   /   LIFT READY   /   CHECK IN AT R25")


func submit() -> String:
	if GameState.has_flag("f09_verified"):
		return report()
	if not GameState.has_flag("f09_badge"):
		return "Collect your badge at R16 / ID Photos."
	if -1 in choices:
		return "Complete all three fields."
	if choices[0] != 1:
		return "Room does not match the attendance ledger."
	if choices[1] != 1:
		return "That seat belongs to the subject."
	if choices[2] != 0:
		return "Badge does not match the witness register."
	if not GameState.set_flag("f09_verified"):
		return "Save failed. Please retry."
	_refresh()
	_repeat_ring()
	for lamp in lamps:
		var energy := lamp.light_energy
		var pulse := create_tween()
		pulse.tween_property(lamp,"light_energy",energy*0.2,0.12)
		pulse.tween_property(lamp,"light_energy",energy,0.28)
	return report()


func read(id: String) -> void:
	if StoryReader.is_open():
		return
	if id == "R49" and not GameState.has_flag("f09_verified"):
		var form := FORM.new()
		form.review = self
		form.layer = 30
		add_child(form)
		return
	var body: String = TEXT.get(id,"")
	if id == "R16" and down.call_locked:
		if GameState.set_flag("f09_badge"):
			down.call_locked = false
			GameState.elevator_activated.emit("F09_DOWN")
			_refresh()
		else:
			body = "Save failed. Collect badge again."
	if id == "R49":
		body = report()
	if id == "R14" and GameState.has_flag("f09_verified"):
		body = "NOW SERVING   /   A. ELLIS + 1\n\n" + report()
	StoryReader.open("",{"title":id+"   /   "+HEADINGS[id],"body":body})


func _pad(parent: Node3D, id: String, at: Vector3, size: Vector3) -> Pad:
	var pad := Pad.new()
	parent.add_child(pad)
	pad.position = at
	pad.action = read.bind(id)
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	pad.add_child(hit)
	pads[id] = pad
	var label := Label3D.new()
	label.font_size = 40
	label.pixel_size = 0.00072
	label.outline_size = 0
	label.double_sided = false
	pad.add_child(label)
	labels[id] = label
	return pad


func screen(host, crt: Node3D, id: String) -> void:
	Floor04Story._blank_tube(crt)
	var pad := _pad(crt,id,StoryReadable.CRT_CENTER,Vector3(0.68,0.52,0.16))
	host._bit(pad,Vector3.FORWARD*0.03,StoryReadable.CRT_SIZE,host._flat(Color("04130e"),0.85))
	labels[id].position.z = -0.020
	labels[id].text = HEADINGS[id]+("\n[E] VERIFY" if id == "R49" else "\n[E] READ")
	labels[id].modulate = Color("7affc3")


func paper(host, id: String, at: Vector3, yaw: float, title: String) -> void:
	var pad := _pad(host,id,at,Vector3(0.39,0.28,0.15))
	pad.rotation = Vector3(-PI/2,yaw,0)
	host._bit(pad,Vector3.BACK*0.004,Vector3(0.34,0.22,0.008),host._flat(Color("efdebd"),0.85))
	labels[id].position.z = 0.010
	labels[id].text = title+("\n[E] TAKE" if id == "R16" else "\n[E] READ")
	labels[id].modulate = Color("421628")
