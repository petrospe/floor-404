extends Node
## Local mechanical effects. Only a successful filing starts the one-shot sequence.
var lamps: Array[OmniLight3D] = []
var stacks: Array[Vector3] = []
var sounds := {}
var rng := RandomNumberGenerator.new()
var printing := false


func _ready() -> void:
	for kind in ["confirm","feed","drawer","paper"]:
		sounds[kind] = _sound(kind)
	var timer := Timer.new()
	add_child(timer)
	timer.timeout.connect(_rustle)
	timer.start(24.0)


func _rustle() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if not player or player.is_input_suspended() or printing:
		return
	for at in stacks:
		if player.global_position.distance_to(at) < 6.5:
			var side := 1 if rng.randf() < 0.5 else -1
			_play("paper" if side == 1 else "drawer",at + Vector3(0,0,side*2.5),-11)
			return


func _play(kind: String, at: Vector3, volume: float) -> void:
	var source := AudioStreamPlayer3D.new()
	source.bus = &"SFX"
	source.stream = sounds[kind]
	source.volume_db = volume
	source.unit_size = 2.5
	source.max_distance = 12
	add_child(source)
	source.global_position = at
	source.finished.connect(source.queue_free)
	source.play()


func finish(job: Node) -> void:
	printing = true
	_play("confirm",job.pads.R20.global_position,-4)
	_play("feed",job.pads.R16.global_position,-3)
	job.copy.scale.y = 0.01
	var feed := create_tween()
	feed.tween_property(job.copy,"scale:y",1.0,1.15)
	feed.tween_callback(func(): printing = false)
	for lamp in lamps:
		var energy := lamp.light_energy
		var pulse := create_tween()
		pulse.tween_interval(absf(lamp.global_position.x-job.pads.R20.global_position.x)*0.004)
		pulse.tween_property(lamp,"light_energy",energy*0.25,0.09)
		pulse.tween_property(lamp,"light_energy",energy,0.16)
		pulse.tween_property(lamp,"light_energy",energy*0.6,0.07)
		pulse.tween_property(lamp,"light_energy",energy,0.18)


func _sound(kind: String) -> AudioStreamWAV:
	var rate := 22050
	var duration := 1.15 if kind == "feed" else 0.48
	var data := PackedByteArray()
	data.resize(int(rate*duration)*2)
	var filtered := 0.0
	for i in int(rate*duration):
		var t := float(i)/rate
		var noise := rng.randf_range(-1,1)
		filtered = lerpf(filtered,noise,0.18)
		var sample := 0.0
		match kind:
			"confirm":
				sample = 0.38*sin(TAU*880*t)*exp(-9*t)
				if t > 0.14:
					sample += 0.34*sin(TAU*1320*(t-0.14))*exp(-10*(t-0.14))
			"feed":
				sample = (0.13*sin(TAU*145*t)+filtered*0.6)*(0.65+0.35*cos(TAU*12*t))
			"drawer":
				sample = (0.6*sin(TAU*105*t)+filtered)*exp(-28*t)
				if t > 0.19:
					sample += (0.32*sin(TAU*154*t)+filtered)*exp(-32*(t-0.19))
			"paper":
				sample = (noise-filtered)*0.16*pow(sin(TAU*3*t),4)
		sample *= smoothstep(0,0.005,t)*smoothstep(0,0.04,duration-t)
		data.encode_s16(i*2,int(clampf(sample,-1,1)*32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.data = data
	return clip
