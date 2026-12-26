extends RefCounted

const FINISH := preload("res://scripts/service_finish.gdshader")


static func _technical(rooms: Dictionary, point: Vector3) -> bool:
	var cell := Vector2i(floori(point.x / 4.0), floori(point.z / 4.0))
	# The service aisle is at x=1. The carpeted links cut through its east rooms.
	return cell.x <= 3 and rooms.has(cell) and rooms[cell] not in ["hall_x", "south_vest"]


static func install(level: Node3D, fifth_rooms := {}) -> void:
	var coatings := {}
	var oxide := StandardMaterial3D.new()
	oxide.albedo_color = Color("974939")
	oxide.roughness = 0.47
	for part in level.get_children():
		var framed: bool = part.scene_file_path == level.DOOR.resource_path
		if not framed and part.scene_file_path not in [level.WALL.resource_path, level.WINDOW.resource_path] and not part.is_in_group("lift_front"):
			continue
		var side := 0
		if not fifth_rooms.is_empty():
			var center: Vector3 = part.transform * Vector3(2, 0, 0)
			var offset: Vector3 = part.basis.z * 0.5
			var plus := _technical(fifth_rooms, center + offset)
			var minus := _technical(fifth_rooms, center - offset)
			if not plus and not minus:
				continue
			side = int(plus) - int(minus)
		if framed and part.get_node("Door/Leaf").visible:
			part.get_node("Door/Leaf/DoorLeaf").set_surface_override_material(0, oxide)
			part.get_node("Door/Seal").set_surface_override_material(0, oxide)
		for visual: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			var mesh := visual.mesh
			if not mesh or mesh.get_surface_count() < 2:
				continue
			var base := mesh.surface_get_material(0) as StandardMaterial3D
			if not base or base.resource_name != "WallPaint":
				continue
			for index in 2:
				var source := mesh.surface_get_material(index) as StandardMaterial3D
				var key := [source, side, index]
				if not coatings.has(key):
					var mat := ShaderMaterial.new()
					mat.shader = FINISH
					mat.set_shader_parameter("plaster", base.albedo_texture)
					mat.set_shader_parameter("original", source.albedo_color)
					mat.set_shader_parameter("trim", index == 1)
					mat.set_shader_parameter("side", float(side))
					coatings[key] = mat
				visual.set_surface_override_material(index, coatings[key])
