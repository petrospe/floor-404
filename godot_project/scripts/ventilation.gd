extends Node3D
## Static visual fittings. The modular ceiling has 0.464 m tiles at 0.5 m pitch.
const DIFFUSER := preload("res://models/diffuser.glb")
const EXTRACT := preload("res://models/extract.glb")
const SERVICE := ["storage", "restroom", "toilet", "utility", "janitor", "supply", "fan_room",
	"riser", "valve", "pipe_room", "maint", "parts", "tool_room", "locker", "down_panel", "up_panel", "panel_down", "panel_up"]
const CEILING_Y := 3.375
var ceiling := {}
var wall := {}
var rooms := 0


func add_room(region: Array[Vector2i], cells: Dictionary, faces: Array, hall: bool) -> void:
	rooms += 1
	var use := str(cells[region[0]])
	if use in SERVICE or use.begins_with("store_") or use.begins_with("mech_") or use.begins_with("elec_"):
		if _extract(faces):
			return
	var count := clampi(ceili(region.size() / 4.0), 1, 3)
	if use.begins_with("meeting") or use.begins_with("conference"):
		count = 2
	elif use in ["server", "it_closet"]:
		count = clampi(ceili(region.size() / 2.0), 2, 4)
	elif hall:
		count = region.size()
	var chosen: Array[Vector3] = []
	for i in count:
		var best := Vector3.ZERO
		var distance := -1.0
		for cell in region:
			# Keep clear of the central 1.24 x 0.64 m light panel.
			var at := Vector3(cell.x * 4 + 1.75, CEILING_Y, cell.y * 4 + (0.75 if (cell.x + cell.y) % 2 == 0 else 3.25))
			if region.size() == 1 and i == 1:
				at.z = cell.y * 8 + 4 - at.z
			var nearest := INF
			for prior in chosen:
				nearest = minf(nearest, prior.distance_squared_to(at))
			if nearest > distance:
				best = at
				distance = nearest
		if distance < (64.0 if hall else 0.01):
			break
		chosen.append(best)
		_queue(ceiling, best, Basis(Vector3.RIGHT, PI * 0.5))


func _extract(faces: Array) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.66, 0.32, 0.26)
	query.shape = shape
	for face in faces:
		if face[2] != "wall":
			continue
		var cell: Vector2i = face[0]
		var step: Vector2i = face[1]
		var normal := -Vector3(step.x, 0, step.y)
		var basis := Basis.looking_at(-normal)
		var center := Vector3(cell.x * 4 + 2, 2.84, cell.y * 4 + 2) - normal * 1.94
		for shift: float in [0.0, -1.0, 1.0]:
			var at := center + basis.x * shift
			query.transform = Transform3D(basis, at + normal * 0.20)
			if get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
				_queue(wall, at, basis)
				return true
	return false


func _queue(groups: Dictionary, at: Vector3, basis: Basis) -> void:
	var tile := Vector2i(floori(at.x / 16.0), floori(at.z / 16.0))
	if not groups.has(tile):
		groups[tile] = []
	groups[tile].append(Transform3D(basis, at))
