extends RefCounted
## Synthesized loops. The project has no recorded ambience or music.
## A licensed recording can replace any stream without moving the players.

const MIX := 11025

static var _hvac: AudioStreamWAV
static var _electric: AudioStreamWAV
static var _fan: AudioStreamWAV
static var _machine: AudioStreamWAV
static var _drone: AudioStreamWAV
static var _shaft_air: AudioStreamWAV
static var _slide: AudioStreamWAV
static var _knock: AudioStreamWAV


static func shaft_air() -> AudioStreamWAV:
	if _shaft_air == null:
		_shaft_air = _loop(_air(6.0, 0.012, 36.0), 6.0)
	return _shaft_air


static func shaft_metal(sliding: bool) -> AudioStreamWAV:
	if sliding and _slide != null:
		return _slide
	if not sliding and _knock != null:
		return _knock
	var samples := PackedFloat32Array()
	samples.resize(int(MIX * (1.8 if sliding else 1.1)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 606
	var rumble := 0.0
	for i in samples.size():
		var t := float(i) / MIX
		var noise := rng.randf_range(-1.0, 1.0)
		rumble += (noise - rumble) * 0.12
		# Latch, rolling track, then a second impact at the 0.7 s travel limit.
		var age := t - 0.7 if sliding and t >= 0.7 else t
		var ring := sin(TAU*173*age)*0.43 + sin(TAU*441*age)*0.22 + sin(TAU*973*age)*0.12
		samples[i] = ring*exp(-7*age) + noise*0.52*exp(-65*age)
		if sliding and t < 0.7:
			samples[i] += (rumble*0.85 + noise*0.08)*sin(PI*t/0.7)
	var clip := _pack(samples, MIX)
	if sliding:
		_slide = clip
	else:
		_knock = clip
	return clip


static func hvac() -> AudioStreamWAV:
	if _hvac == null:
		_hvac = _loop(_air(3.0, 0.045, 48.0), 3.0)
	return _hvac


static func electric() -> AudioStreamWAV:
	if _electric == null:
		_electric = _loop(_mains(2.0), 2.0)
	return _electric


static func fan() -> AudioStreamWAV:
	if _fan == null:
		_fan = _loop(_air(2.5, 0.07, 90.0), 2.5)
	return _fan


static func machine() -> AudioStreamWAV:
	if _machine == null:
		_machine = _loop(_machine_body(2.0), 2.0)
	return _machine


static func drone() -> AudioStreamWAV:
	if _drone == null:
		_drone = _loop(_drone_body(16.0), 16.0)
	return _drone


static func _air(seconds: float, tone: float, rate: float) -> PackedFloat32Array:
	var count := int(seconds * MIX)
	var out := PackedFloat32Array()
	out.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4041
	var low := 0.0
	for i in count:
		var white := rng.randf() * 2.0 - 1.0
		low += (white - low) * 0.04
		var time := float(i) / float(MIX)
		var slow := 0.82 + 0.18 * sin(time * TAU * 0.17)
		out[i] = (low * 0.85 + sin(time * TAU * rate) * tone) * slow
	return out


static func _mains(seconds: float) -> PackedFloat32Array:
	var count := int(seconds * MIX)
	var out := PackedFloat32Array()
	out.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4060
	for i in count:
		var time := float(i) / float(MIX)
		var hum := sin(time * TAU * 60.0) * 0.45
		hum += sin(time * TAU * 120.0) * 0.22
		hum += sin(time * TAU * 180.0) * 0.05
		hum += (rng.randf() * 2.0 - 1.0) * 0.03
		out[i] = hum
	return out


static func _machine_body(seconds: float) -> PackedFloat32Array:
	var air := _air(seconds, 0.04, 40.0)
	var mains := _mains(seconds)
	for i in air.size():
		air[i] = air[i] * 0.55 + mains[i] * 0.45
	return air


static func _drone_body(seconds: float) -> PackedFloat32Array:
	# Eight seconds of a low fifth, then eight seconds of silence.
	var count := int(seconds * MIX)
	var out := PackedFloat32Array()
	out.resize(count)
	var audible := MIX * 8
	for i in count:
		if i >= audible:
			out[i] = 0.0
			continue
		var time := float(i) / float(MIX)
		var edge := 1.0
		if time < 1.6:
			edge = time / 1.6
		elif time > 6.4:
			edge = clampf((8.0 - time) / 1.6, 0.0, 1.0)
		var body := sin(time * TAU * 52.0) * 0.55
		body += sin(time * TAU * 77.8) * 0.28 * (0.65 + 0.35 * sin(time * TAU * 0.07))
		body += sin(time * TAU * 104.0) * 0.06
		out[i] = body * edge * 0.55
	return out


static func _loop(samples: PackedFloat32Array, seconds: float) -> AudioStreamWAV:
	var stream := _pack(samples, MIX)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(seconds * MIX)
	return stream


static func _pack(samples: PackedFloat32Array, mix: int) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 14000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix
	stream.stereo = false
	stream.data = bytes
	return stream
