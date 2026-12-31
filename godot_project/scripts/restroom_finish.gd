extends RefCounted
## Floor 04 finish, applied per 4 m cell independently of fixture count.
const TILE := preload("res://models/blendkit/white_tiles.jpg")
const NORMALS := {"n": Vector3.FORWARD, "s": Vector3.BACK, "e": Vector3.LEFT, "w": Vector3.RIGHT}


static func make_sink(scene: PackedScene) -> Node3D:
	var sink := scene.instantiate() as Node3D
	# Raise the 66.8 cm counter to 82 cm before fitting collision boxes.
	# Keep the physics parent unscaled and preserve the original footprint.
	for child in sink.get_children():
		if child is Node3D:
			child.transform = child.transform.scaled(Vector3(1,1.23,1))
	return sink


static func tile_cell(parent: Node3D, cell: Vector2i, edge_kind: Callable) -> void:
	var center := Vector3(cell.x * 4 + 2, 0, cell.y * 4 + 2)
	_sheet(parent, center + Vector3.UP * 0.02, Vector3.UP, Vector2(4, 4), Vector2.ZERO)
	for edge in NORMALS:
		var normal: Vector3 = NORMALS[edge]
		var face := center - normal * (2.0 - 0.112)
		match edge_kind.call(cell, edge):
			"wall":
				_strip(parent, face, normal, Rect2(0, 0, 4, 3.2))
			"door":
				_strip(parent, face, normal, Rect2(0, 0, 1.28, 2.5))
				_strip(parent, face, normal, Rect2(2.72, 0, 1.28, 2.5))
				_strip(parent, face, normal, Rect2(0, 2.5, 4, 0.7))
			"window":
				# WindowWall is stretched from 3.0 to 3.4 m with the shell.
				_strip(parent, face, normal, Rect2(0, 0, 4, 1.02))
				_strip(parent, face, normal, Rect2(0, 1.02, 0.7, 1.87))
				_strip(parent, face, normal, Rect2(3.3, 1.02, 0.7, 1.87))
				_strip(parent, face, normal, Rect2(0, 2.89, 4, 0.31))


static func _strip(parent: Node3D, face: Vector3, normal: Vector3, rect: Rect2) -> void:
	var mid := rect.get_center()
	var at := face + Vector3.UP * mid.y + Vector3.UP.cross(normal) * (mid.x - 2.0)
	_sheet(parent, at, normal, rect.size, Vector2(rect.position.x, 3.2 - rect.end.y))


static func _sheet(parent: Node3D, at: Vector3, normal: Vector3, size: Vector2, offset: Vector2) -> void:
	var floor_tile := normal == Vector3.UP
	var span := 4.0 if floor_tile else 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = TILE
	mat.roughness = 0.34
	mat.uv1_scale = Vector3(size.x / span, size.y / span, 1)
	mat.uv1_offset = Vector3(offset.x / span, offset.y / span, 0)
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	sheet.name = "TileFloor" if floor_tile else "TileWall"
	sheet.mesh = quad
	sheet.material_override = mat
	sheet.position = at
	if floor_tile:
		sheet.rotation.x = -PI / 2
	else:
		sheet.rotation.y = atan2(normal.x, normal.z)
	parent.add_child(sheet)


static func seat_sign(mount: Node3D, sign: Node3D, plate: MeshInstance3D) -> void:
	# The imported symbols have different pivots. Seat the remaining front
	# surface directly against the mount after rotation and scaling.
	sign.position = -mount.to_local(plate.global_position)
	var local := mount.global_transform.affine_inverse() * plate.global_transform
	var bounds := local * plate.get_aabb()
	sign.position.z += 0.001 - bounds.position.z
