extends RefCounted
## Run after the floor has placed fixtures, props and elevators.
static func install(level: Node) -> void:
	for node in level.find_children("*", "OmniLight3D", true, false):
		var lamp := node as OmniLight3D
		lamp.shadow_enabled = true
		# Fade the light before its shadow so distant rooms don't leak.
		if not lamp.distance_fade_enabled:
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 10.0 if lamp.omni_range < 2.0 else 16.0
			lamp.distance_fade_length = 8.0
		lamp.distance_fade_shadow = lamp.distance_fade_begin + lamp.distance_fade_length
