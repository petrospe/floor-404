extends Node3D
## Installed only on failed and intermittent Floor 5 panels.

const BALLAST := preload("res://scripts/audio/lamp_ballast.gd")
var burnt := false
var _diffuser: StandardMaterial3D
var _glow: OmniLight3D
var _buzz: BALLAST
var _energy: float
var _emission: float
var _distance_factor := 1.0
var _output := 1.0
var _color: Color
var _rng := RandomNumberGenerator.new()
var _remaining: float
var _duration := 0.0


func _ready() -> void:
	_glow = get_node("Glow")
	_energy = _glow.light_energy
	for mesh in find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(i) as StandardMaterial3D
			if source and source.emission_enabled:
				# Never dim the shared material used by the other floors.
				_diffuser = source.duplicate()
				mesh.set_surface_override_material(i, _diffuser)
	if not _diffuser:
		push_error("Missing luminous diffuser on Floor 5")
		set_process(false)
		return
	_emission = _diffuser.emission_energy_multiplier
	_color = _diffuser.albedo_color
	if burnt:
		_set_output(0.0)
		set_process(false)
		return
	_rng.seed = hash(position)
	_remaining = _rng.randf_range(0.6, 5.5)
	_buzz = BALLAST.new()
	add_child(_buzz)
	_set_output(1.0)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		_buzz.update_listener(global_position.distance_to(camera.global_position))
	_remaining -= delta
	if _remaining <= 0.0:
		_duration = _rng.randf_range(0.26, 0.58)
		_remaining = _duration + _rng.randf_range(2.2, 6.5)
		_set_output(0.0)
	elif _duration > 0.0:
		_duration = maxf(0.0, _duration - delta)
		_set_output(1.0 - smoothstep(0.0, 0.19, _duration))


func set_distance_factor(factor: float) -> void:
	_distance_factor = factor
	_diffuser.emission_energy_multiplier = _emission * _output * factor


func _set_output(factor: float) -> void:
	_output = factor
	_glow.light_energy = _energy * factor
	_diffuser.emission_energy_multiplier = _emission * factor * _distance_factor
	_diffuser.albedo_color = Color(0.12, 0.13, 0.14).lerp(_color, factor)
	if _buzz:
		_buzz.set_output(factor)
