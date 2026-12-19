extends AudioStreamPlayer3D
## Shared positional ignitor loop. Only nearby fixtures start a voice.

const IGNITOR := preload("res://audio/f05_ignitor.wav")


func _init() -> void:
	name = "Ballast"
	stream = IGNITOR
	bus = &"Electrical"
	unit_size = 1.8
	max_distance = 5.5
	volume_db = -31.0


func update_listener(distance: float) -> void:
	if distance < 6.0 and not playing:
		var at := global_position
		play(fposmod(at.x * 0.37 + at.z * 0.19, IGNITOR.get_length()))
	elif distance > 7.0 and playing:
		stop()


func set_output(brightness: float) -> void:
	volume_db = lerpf(-13.0, -31.0, brightness)


func _exit_tree() -> void:
	stop()
