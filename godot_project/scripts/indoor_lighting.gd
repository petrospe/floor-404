extends RefCounted
## Run after the floor has placed fixtures, props and elevators.
static func install(level: Node) -> void:
	for node in level.find_children("*", "OmniLight3D", true, false):
		var lamp := node as OmniLight3D
		lamp.shadow_enabled = true
		# Fade the light before its shadow so distant rooms don't leak.
		if lamp.get_parent().is_in_group(&"corridor_panel"):
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 24.0
			lamp.distance_fade_length = 16.0
			_fade_diffuser(lamp)
		elif not lamp.distance_fade_enabled:
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 10.0 if lamp.omni_range < 2.0 else 16.0
			lamp.distance_fade_length = 8.0
		lamp.distance_fade_shadow = lamp.distance_fade_begin + lamp.distance_fade_length


static func _fade_diffuser(lamp: OmniLight3D) -> void:
	var panel := lamp.get_parent()
	var mesh := panel.get_node("Mesh/LightPanel") as MeshInstance3D
	for i in mesh.mesh.get_surface_count():
		var source := mesh.get_active_material(i) as StandardMaterial3D
		if not source or not source.emission_enabled:
			continue
		var fade := DiffuserFade.new()
		fade.lamp = lamp
		if panel.has_method("set_distance_factor"):
			fade.faulty = panel.set_distance_factor
		else:
			fade.material = source.duplicate()
			fade.energy = source.emission_energy_multiplier
			mesh.set_surface_override_material(i, fade.material)
		lamp.add_child(fade)
		break


class DiffuserFade extends Node:
	var lamp: OmniLight3D
	var material: StandardMaterial3D
	var energy: float
	var faulty: Callable
	var previous := -1.0

	func _process(_delta: float) -> void:
		var camera := get_viewport().get_camera_3d()
		if not camera:
			return
		var distance := camera.global_position.distance_to(lamp.global_position)
		var start := lamp.distance_fade_begin
		var factor := 1.0 - smoothstep(start, start + lamp.distance_fade_length, distance)
		if is_equal_approx(previous, factor):
			return
		previous = factor
		if faulty.is_valid():
			faulty.call(factor)
		else:
			material.emission_energy_multiplier = energy * factor
