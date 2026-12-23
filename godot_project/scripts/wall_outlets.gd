extends Node3D
## Build once, after physics has registered the furnished floor.
const MODEL := preload("res://models/schuko.glb")
const EDGES := {"n": Vector2i(0, 1), "s": Vector2i(0, -1), "e": Vector2i(1, 0), "w": Vector2i(-1, 0)}
var rooms := 0
var missing: Array[Vector2i] = []
var placements := {}
var _query := PhysicsShapeQueryParameters3D.new()


func install(level: Node3D, cells: Dictionary, edge_kind: Callable, landings: Array = []) -> void:
	name = "WallOutlets"
	level.add_child(self)
	await level.get_tree().physics_frame
	if not is_inside_tree():
		return
	_build(cells, edge_kind, landings)


func _build(cells: Dictionary, edge_kind: Callable, landings: Array) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.24, 0.18, 0.35)
	_query.shape = shape
	var vents := preload("res://scripts/ventilation.gd").new()
	vents.name = "Ventilation"
	get_parent().add_child(vents)
	var visited := {}
	for start: Vector2i in cells:
		if visited.has(start):
			continue
		var queue: Array[Vector2i] = [start]
		visited[start] = true
		var candidates := []
		var doors := []
		var region: Array[Vector2i] = []
		var hall_cells := 0
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_back()
			region.append(cell)
			if str(cells[cell]).begins_with("hall") or cells[cell] == "corridor":
				hall_cells += 1
			for edge in EDGES:
				var step: Vector2i = EDGES[edge]
				var other := cell + step
				var kind: String = edge_kind.call(cell, edge)
				if kind == "none" and cells.has(other) and not visited.has(other):
					queue.append(other)
					visited[other] = true
				elif kind in ["wall", "window", "door"]:
					var face := [cell, step, kind, cells[cell]]
					if kind == "door":
						doors.append(face)
					else:
						candidates.append(face)
		var area := region.size()
		vents.add_room(region, cells, candidates, hall_cells * 2 >= area)
		rooms += 1
		var spots: Array[Vector3] = []
		var limit := clampi(ceili(sqrt(float(area))) + 1, 2, 4)
		if hall_cells * 2 >= area:
			limit = maxi(1, ceili(area * 0.4))
		elif cells[start] in ["storage", "restroom", "toilet", "utility", "janitor", "supply"]:
			limit = 2
		# Sample the perimeter before trying nearby alternatives and door jambs.
		var spread := []
		for i in mini(limit, candidates.size()):
			spread.append(candidates[floori(float(i * candidates.size()) / limit)])
		for face in spread + candidates + doors:
			if spots.size() >= limit:
				break
			_place(face[0], face[1], face[2], face[3], spots)
		if spots.is_empty():
			missing.append(start)
	for pair in landings:
		_add(pair[0], pair[1], false)
	_flush(self, MODEL, placements)
	_flush(vents, vents.DIFFUSER, vents.ceiling)
	_flush(vents, vents.EXTRACT, vents.wall)


func _place(cell: Vector2i, step: Vector2i, kind: String, room: String, spots: Array[Vector3]) -> void:
	var normal := -Vector3(step.x, 0, step.y)
	var right := Vector3.UP.cross(normal)
	var height := 1.28 if room in ["break", "kitchen", "restroom", "toilet"] and kind != "window" else 0.30
	var center := Vector3(cell.x * 4 + 2, height, cell.y * 4 + 2)
	var depth := 0.06 if kind in ["wall", "window"] else 0.08
	var base := center - normal * (2.0 - depth)
	var hall := room.begins_with("hall") or room == "corridor"
	var spacing := 8.0 if hall else 3.2
	var offsets := [-1.4, 1.4] if kind == "door" else [-0.85, 0.85, 0.0, 1.45, -1.45]
	if (cell.x + cell.y) % 2 == 0:
		offsets.reverse()
	for offset: float in offsets:
		var at := base + right * offset
		var close := false
		for point in spots:
			if point.distance_squared_to(at) < spacing * spacing:
				close = true
				break
		if close:
			continue
		_query.transform = Transform3D(Basis.looking_at(-normal), at + normal * 0.245)
		if not get_world_3d().direct_space_state.intersect_shape(_query, 1).is_empty():
			continue
		var twin := not hall and room not in ["storage", "restroom", "toilet"] and (cell.x + 3 * cell.y + step.x) % 3 != 0
		_add(at, normal, twin)
		spots.append(at)
		return


func _add(at: Vector3, normal: Vector3, twin: bool) -> void:
	var tile := Vector2i(floori(at.x / 16.0), floori(at.z / 16.0))
	if not placements.has(tile):
		placements[tile] = []
	var basis := Basis.looking_at(-normal)
	for shift: float in ([-0.043, 0.043] if twin else [0.0]):
		placements[tile].append(Transform3D(basis, at + basis.x * shift))


func _flush(parent: Node3D, source: PackedScene, groups: Dictionary) -> void:
	var model := source.instantiate()
	var part := model as MeshInstance3D
	if part == null:
		part = model.find_children("*", "MeshInstance3D", true, false)[0]
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.48
	paint.metallic = 0.0 if source == MODEL else 0.28
	for transforms in groups.values():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = part.mesh
		batch.instance_count = transforms.size()
		for i in transforms.size():
			batch.set_instance_transform(i, transforms[i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.material_override = paint
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 22.0
		parent.add_child(node)
	model.free()
