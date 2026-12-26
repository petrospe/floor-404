extends "res://scripts/reception_calls.gd"

signal call_answered
var answer_required := false

const PHONE := preload("res://models/blendkit/ip_phone_1k.glb")
var level: int
var powered := true
var approached := {}
var remote := false
var remaining := 0.0
var chance := 0.25
var rng := RandomNumberGenerator.new()


func place(host: Node3D, number: int, at: Vector3, yaw: float) -> void:
	if not is_inside_tree():
		level = number
		name = "OfficeCalls"
		host.add_child(self)
		max_distance = 8.0
	var unit := PHONE.instantiate() as Node3D
	host.add_child(unit, true)
	unit.global_position = at
	unit.rotation.y = yaw
	phones.append(unit)


func cut_power() -> void:
	powered = false
	stop()
	active = null
	prompt.hide()
	set_process(false)


func _blocked(player: Node3D, phone: Node3D) -> bool:
	var query := PhysicsRayQueryParameters3D.create(player.global_position + Vector3.UP * 1.5,
		phone.global_position + Vector3.UP * 0.14, 1, [player.get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _near(player: Node3D, phone: Node3D) -> bool:
	return super._near(player, phone) and not _blocked(player, phone)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player or not powered or player.is_input_suspended():
		prompt.hide()
		return
	# A required call must not depend on the ambient roll or a remote phone.
	if answer_required and not (answered and playing):
		for phone in phones:
			if _near(player, phone):
				if active != phone or answered or not playing:
					_ring(phone, false)
				prompt.show()
				return
		stop()
		active = null
		prompt.hide()
		return
	if active:
		remaining -= delta
		if _near(player, active):
			remote = false
			approached[active] = true
		prompt.visible = not remote and not answered
		if answered and playing:
			return
		if remaining <= 0 or player.global_position.distance_to(active.global_position) > 7.0 or (not remote and not _near(player, active)):
			stop()
			active = null
			prompt.hide()
	var nearby: Node3D
	for phone in phones:
		if _near(player, phone):
			nearby = phone
			break
	for phone in phones:
		var offset := player.global_position - phone.global_position
		var distance := Vector2(offset.x, offset.z).length()
		if distance > 7.0:
			approached.erase(phone)
		if active or (nearby and nearby != phone) or approached.has(phone) or distance >= 5.0:
			continue
		# A wall between the listener and a nearby desk can prompt a search.
		var through_wall := distance > 2.0 and _blocked(player, phone)
		if not through_wall and not _near(player, phone):
			continue
		approached[phone] = true
		if rng.randf() >= chance:
			continue
		_ring(phone, through_wall)


func _ring(phone: Node3D, distant: bool) -> void:
	active = phone
	remote = distant
	answered = false
	remaining = 15.0
	global_position = phone.global_position + Vector3.UP * 0.08
	stream = RING
	volume_db = -4.0
	play()
	prompt.visible = not remote


func _play_answer() -> void:
	if level in [3, 4]:
		_play_clip(preload("res://audio/dialing_tone_europe_105990.mp3"))
	elif level == 6:
		_play_clip(ANSWER)
		call_answered.emit()
