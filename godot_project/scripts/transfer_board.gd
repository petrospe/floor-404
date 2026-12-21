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


var faces: Array[StandardMaterial3D] = []
var rockers: Array[Node3D] = []
var motion: Tween
var reticle := Control.new()
var backing := StaticBody3D.new()
var click := AudioStreamPlayer3D.new()
var warning_time := 0.0
var focused := -1
var preview := false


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
	add_child(backing)
	var plate := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = Vector3(1.68, 1.16, 0.12)
	plate.shape = slab
	backing.add_child(plate)
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(reticle)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.hide()
	reticle.draw.connect(_draw_target)
	click.bus = &"SFX"
	click.stream = _switch_sound()
	click.max_distance = 5.0
	click.max_polyphony = 3
	add_child(click)
	for i in 6:
		var key := Switch.new()
		key.index = i
		key.position = Vector3((i - 1.5) * 0.4, 0.025, 0.09) if i < 4 else Vector3((i - 4.5) * 0.72, -0.335, 0.09)
		add_child(key)
		var size := Vector3(0.37, 0.32, 0.06) if i < 4 else Vector3(0.64, 0.19, 0.06)
		var face := black.duplicate() as StandardMaterial3D
		faces.append(face)
		_block(key, Vector3.ZERO, size, face)
		if i < 4:
			var pivot := Node3D.new()
			pivot.position = Vector3(0, -0.077, 0.055)
			key.add_child(pivot)
			var cap := StandardMaterial3D.new()
			cap.albedo_color = Color("849298")
			var stripe := StandardMaterial3D.new()
			stripe.albedo_color = Color("e1e9d8")
			_block(pivot, Vector3.ZERO, Vector3(0.18, 0.118, 0.042), cap)
			_block(pivot, Vector3(0, 0.032, 0.023), Vector3(0.11, 0.009, 0.005), stripe)
			rockers.append(pivot)
		var hit := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		hit.shape = shape
		key.add_child(hit)
		var text := _label(NAMES[i], key.position.y, 0.046)
		text.position.x = key.position.x
		if i < 4:
			text.position.y += 0.066
		text.position.z = 0.124
		keys.append(text)
	_refresh()
	_move_switches(true)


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


func _draw_target() -> void:
	reticle.draw_circle(Vector2.ZERO, 3.5, Color.BLACK, true, -1, true)
	reticle.draw_circle(Vector2.ZERO, 2.2, Color.WHITE, true, -1, true)


func _focus(index: int) -> void:
	if index == focused:
		return
	if focused >= 0:
		faces[focused].emission_enabled = false
	focused = index
	if focused >= 0:
		faces[focused].emission = Color("275769")
		faces[focused].emission_enabled = true


func _process(delta: float) -> void:
	if warning_time > 0:
		warning_time = maxf(0, warning_time - delta)
		if warning_time == 0:
			_refresh()
	var player := get_tree().get_first_node_in_group("player") as Player
	if solved or not player or player.is_input_suspended():
		_focus(-1)
		reticle.hide()
		return
	var hit := player._interaction_ray.get_collider()
	var over_key: bool = hit is Switch and hit.get_parent() == self
	reticle.visible = over_key or hit == backing or (hit is Node and hit.is_in_group("f06_aux_controls"))
	_focus(hit.index if over_key else -1)
	var offset := player.global_position - global_position
	if preview and not reticle.visible and Vector2(offset.x, offset.z).length() > player.interaction_distance:
		preview = false
		warning_time = 0
		mask = 3
		_move_switches()
		_refresh()


func _move_switches(instant := false) -> void:
	if motion:
		motion.kill()
	if not instant:
		motion = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 4:
		var angle := -0.32 if mask & (1 << i) else 0.32
		if instant:
			rockers[i].rotation.x = angle
		else:
			motion.tween_property(rockers[i], "rotation:x", angle, 0.14)


# Two short impulses for the contact and the spring settling.
func _switch_sound() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 604
	var samples := PackedFloat32Array()
	samples.resize(3600)
	for i in samples.size():
		var t := float(i) / 44100.0
		var noise := rng.randf_range(-1, 1)
		samples[i] = (noise + sin(TAU * 1260 * t)) * exp(-310 * t) * 0.55
		if t >= 0.017:
			samples[i] += (noise * 0.35 + sin(TAU * 490 * t)) * exp(-140 * (t - 0.017)) * 0.52
	return preload("res://scripts/audio/audio_beds.gd")._pack(samples, 44100)


func demand(bits: int) -> int:
	var total := 0
	for i in 4:
		if bits & (1 << i):
			total += COST[i]
	return total


func press(index: int) -> void:
	if solved:
		return
	preview = true
	click.play()
	warning_time = 0
	var previous := mask
	var message := ""
	if index < 4:
		var next := mask ^ (1 << index)
		if demand(next) > 6:
			warning_time = 2.0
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
	elif not GameState.has_flag("f06_interlock"):
		message = "AUX OFF   /   SEE R25"
	else:
		var before := GameState.to_dictionary().duplicate(true)
		if GameState.complete_panel(ID):
			solved = true
			transferred.emit()
		else:
			GameState.apply_dictionary(before)
			message = "SAVE FAILED   /   RETRY"
	if previous != mask:
		_move_switches()
	_refresh(message)


func refresh_auxiliary() -> void:
	_refresh()


func _refresh(message := "") -> void:
	if not solved and message.is_empty():
		message = "AUX READY" if GameState.has_flag("f06_interlock") else "AUX OFF   /   SEE R25"
	meter.text = "%d / 6    %s" % [demand(mask), "POWER ON   /   LIFT OUT OF SERVICE" if solved else message]
	meter.modulate = Color("ffac73") if message not in ["", "AUX READY"] else Color("adf9dc")
	for i in 4:
		var on := bool(mask & (1 << i))
		keys[i].text = "%s\n%d   %s" % [NAMES[i], COST[i], "ON" if on else "OFF"]
		keys[i].modulate = Color("75ffce") if on else Color("c2c7ca")
