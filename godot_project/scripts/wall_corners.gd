extends RefCounted
## Close the missing outside quadrant of a two-way bend. Leave straight
## runs, T junctions, open ends and all physics bodies alone.
const WINDOW := "res://scenes/modular/window_wall.tscn"
const DOOR := "res://scenes/modular/door_frame.tscn"
const WALL := "res://scenes/modular/wall_4x3.tscn"


static func install(shell: Node) -> void:
	var ends := {}
	for part in shell.get_children():
		if part.scene_file_path not in [WALL, DOOR, WINDOW] and not part.is_in_group("lift_front"):
			continue
		for side in 2:
			var point := Vector3i((part.transform * Vector3(side * 4, 0, 0)).round())
			if not ends.has(point):
				ends[point] = []
			ends[point].append([part, side])

	var extensions := {}
	for pair in ends.values():
		if pair.size() != 2:
			continue
		# Extend the ordinary wall into a window return, keeping the rail.
		if pair[0][0].is_in_group("lift_front") or (pair[0][0].scene_file_path == WINDOW and not pair[1][0].is_in_group("lift_front")):
			pair.reverse()
		var wall: Node3D = pair[0][0]
		if wall.is_in_group("lift_front"):
			continue
		var other: Node3D = pair[1][0]
		if absf(wall.basis.x.dot(other.basis.x)) > 0.001:
			continue
		if not extensions.has(wall):
			extensions[wall] = [0.0, 0.0]
		extensions[wall][pair[0][1]] = 0.06

	# Share variants across the floor, including modules with two bends.
	var cache := {}
	for wall in extensions:
		var model: Node = wall.get_node("Frame" if wall.scene_file_path == DOOR else "Mesh")
		var visual := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var widths: Array = extensions[wall]
		var key := [visual.mesh, widths]
		if not cache.has(key):
			cache[key] = _extended(visual.mesh, widths)
		visual.mesh = cache[key]


static func landing_wall(source: Mesh, width: float, left: bool) -> ArrayMesh:
	# Trim the inner edge only, retaining the UVs at the corridor joints.
	return _extended(source, [0.0, width - 4.0] if left else [width - 4.0, 0.0])


static func _extended(source: Mesh, widths: Array) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for i in points.size():
			var side := 0 if points[i].x < 0.001 else 1
			if absf(points[i].x - side * 4.0) > 0.001 or widths[side] == 0.0:
				continue
			# The skirting and chair rail project beyond the painted face.
			var depth := absf(points[i].z)
			var delta := (side * 2 - 1) * (depth if widths[side] > 0 and depth > 0.081 else float(widths[side]))
			points[i].x += delta
			if absf(arrays[Mesh.ARRAY_NORMAL][i].x) < 0.5:
				uv[i].x += delta
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_TEX_UV] = uv
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		result.surface_set_material(surface, source.surface_get_material(surface))
	return result
