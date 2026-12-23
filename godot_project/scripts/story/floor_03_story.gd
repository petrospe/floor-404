class_name Floor03Story
extends RefCounted
## Floor 3 notes. The labyrinth is left as generated. Entries attach to
## desks, tables, and one shelf that already exist, spread away from
## every arrival so neither elevator direction is a required route.

const PENCIL := preload("res://models/blendkit/pencil_cup.glb")
const FOLDER := preload("res://models/blendkit/folder.glb")
const BOOKS := preload("res://models/blendkit/books.glb")

const ARRIVALS: Array[Vector2] = [Vector2(66.0, 34.0), Vector2(82.0, 78.0), Vector2(34.0, 6.0)]

const STICKY_IDS: Array[String] = [
	"f03_toner", "f03_calls", "f03_review", "f03_folders", "f03_badge_hours",
	"f03_memory", "f03_repeat", "f03_workday",
	"f03_warm_chairs", "f03_lamps", "f03_identity",
]
const SCREEN_IDS: Array[String] = [
	"f03_directory", "f03_missing_room",
	"f03_watchers", "f03_active_users", "f03_memory_error",
]


static func install(level: Node3D) -> void:
	if level.get_node_or_null(^"StoryEntries") != null:
		return
	var host := Node3D.new()
	host.name = "StoryEntries"
	level.add_child(host)
	var clear := _clear_of(level)
	var meetings_all := _named(level, "MeetingTable", clear, 0.9)
	var screens := _away(_named(level, "DeskScreen", clear, 0.9), meetings_all, 1.6)
	screens.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(a) < _dist(b))
	var philosophical: Array[Node3D] = []
	if screens.size() >= 2:
		philosophical.append(screens[screens.size() - 1])
		philosophical.append(screens[screens.size() - 2])
		screens.remove_at(screens.size() - 1)
		screens.remove_at(screens.size() - 1)
	var ordinary := _separated(_beyond(screens, 12.0), STICKY_IDS.size() + SCREEN_IDS.size(), 4.0)
	if ordinary.size() < STICKY_IDS.size() + SCREEN_IDS.size():
		ordinary = _separated(screens, STICKY_IDS.size() + SCREEN_IDS.size(), 2.4)
	ordinary.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(a) < _dist(b))
	var used: Array[Node3D] = []
	for i in STICKY_IDS.size():
		if i >= ordinary.size():
			break
		_sticky(ordinary[i], STICKY_IDS[i], i < 5)
		used.append(ordinary[i])
	for i in SCREEN_IDS.size():
		var index := STICKY_IDS.size() + i
		if index >= ordinary.size():
			break
		_on_glass(ordinary[index], SCREEN_IDS[i])
		used.append(ordinary[index])
	if philosophical.size() >= 2:
		_on_glass(philosophical[1], "f03_observer")
		_on_glass(philosophical[0], "f03_research")
		used.append(philosophical[0])
		used.append(philosophical[1])
	var meetings := _named(level, "MeetingTable", clear, 0.9)
	meetings = _beyond(meetings, 14.0)
	meetings.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(a) < _dist(b))
	meetings = _away(meetings, used, 1.6)
	if meetings.size() >= 2:
		_on_table(meetings[meetings.size() / 2], "f03_standup", 1.05)
		_on_table(meetings[meetings.size() - 1], "f03_copier", -1.05)
	var breaks := _named(level, "BreakTable", clear, 0.9)
	breaks.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(a) < _dist(b))
	if not breaks.is_empty():
		_on_table(breaks[breaks.size() - 1], "f03_lunch", 0.35)
	var spare := _away(_beyond(screens, 20.0), used, 4.0)
	spare.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(a) > _dist(b))
	if not spare.is_empty():
		_sticky(spare[0], "f03_floor_numbers", false)


static func _sticky(crt: Node3D, entry_id: String, dress: bool) -> void:
	var box := _local_meshes(crt)
	var node := _plate(crt, entry_id, "sticky", Vector3(0.24, 0.15, 0.008), false)
	var y := maxf(0.1, box.position.y + 0.04)
	var z := box.get_center().z
	node.position = Vector3(box.position.x + box.size.x + 0.14, y, z)
	if not _open(node, 0.4):
		node.position.x = box.position.x - 0.14 - 0.24
	if dress:
		var prop_x := box.position.x - 0.22
		if node.position.x < box.get_center().x:
			prop_x = box.position.x + box.size.x + 0.22
		_dress_desk(crt, prop_x, y, z)


static func _on_glass(crt: Node3D, entry_id: String) -> void:
	_blank_tube(crt)
	var node := _plate(crt, entry_id, "screen", StoryReadable.CRT_SIZE, true)
	node.position = StoryReadable.CRT_CENTER


static func _on_table(table: Node3D, entry_id: String, side: float) -> void:
	var node := _plate(table, entry_id, "sheet", Vector3(0.34, 0.16, 0.008), false)
	node.position = Vector3(side, 0.96, 0.42)
	if not _open(node, 0.45):
		node.position.z = -0.42
		node.rotation.y = PI


static func _dress_desk(crt: Node3D, prop_x: float, y: float, z: float) -> void:
	var at := Vector3(prop_x, maxf(0.0, y - 0.08), z)
	var roll := int(absf(crt.global_position.x * 10.0)) % 3
	match roll:
		0:
			_prop(crt, PENCIL, at, 0.45, "F03Pencil")
		1:
			_prop(crt, FOLDER, at + Vector3(0.0, 0.0, 0.08), 0.55, "F03Folder")
		_:
			_prop(crt, BOOKS, at, 0.4, "F03Books")


static func _prop(crt: Node3D, packed: PackedScene, at: Vector3, scale: float, label: String) -> void:
	var node := packed.instantiate() as Node3D
	node.name = label
	crt.add_child(node)
	node.position = at
	node.rotation.y = 0.4
	node.scale = Vector3.ONE * scale


static func _plate(parent: Node, entry_id: String, kind: String, plate: Vector3, terminal: bool) -> StoryReadable:
	var node := StoryReadable.new()
	node.name = entry_id
	node.entry_id = entry_id
	node.kind = kind
	node.world_text = str(StoryCatalog.entry(entry_id).get("body", ""))
	node.plate_size = plate
	node.hum = false
	node.terminal_layout = terminal
	node.scale = Vector3.ONE
	parent.add_child(node)
	return node


static func _blank_tube(host: Node3D) -> void:
	var pending: Array[Node] = [host]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mesh_node := node as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var source := mesh_node.get_active_material(surface)
				if source == preload("res://models/blendkit/crt.tres"):
					var tube := source.duplicate() as ShaderMaterial
					tube.set_shader_parameter("show_desktop", false)
					mesh_node.set_surface_override_material(surface, tube)
				elif source is StandardMaterial3D and (source as StandardMaterial3D).emission_enabled:
					var blank := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
					blank.emission_enabled = false
					blank.emission_texture = null
					mesh_node.set_surface_override_material(surface, blank)
		for child in node.get_children():
			pending.append(child)


static func _named(level: Node, prefix: String, blocked: Array[Vector3], gap: float) -> Array[Node3D]:
	var found: Array[Node3D] = []
	var pending: Array[Node] = [level]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and String(node.name).begins_with(prefix) and _clear(node as Node3D, blocked, gap):
			found.append(node as Node3D)
		for child in node.get_children():
			pending.append(child)
	return found


static func _clear_of(level: Node) -> Array[Vector3]:
	var points: Array[Vector3] = []
	var pending: Array[Node] = [level]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		var take := node is Door or node is ElevatorPanel or node.is_in_group(&"electrical_panel")
		if take and node is Node3D:
			points.append((node as Node3D).global_position)
		for child in node.get_children():
			pending.append(child)
	return points


static func _clear(node: Node3D, blocked: Array[Vector3], gap: float) -> bool:
	for point in blocked:
		if node.global_position.distance_to(point) < gap:
			return false
	return true


static func _local_meshes(root: Node3D) -> AABB:
	var box := AABB()
	var started := false
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and not String(node.name).begins_with("f03_"):
			var mesh := node as MeshInstance3D
			var ab := mesh.get_aabb()
			var xform := root.global_transform.affine_inverse() * mesh.global_transform
			for i in 8:
				var corner := Vector3(
					ab.position.x if (i & 1) == 0 else ab.end.x,
					ab.position.y if (i & 2) == 0 else ab.end.y,
					ab.position.z if (i & 4) == 0 else ab.end.z
				)
				var local: Vector3 = xform * corner
				if not started:
					box = AABB(local, Vector3.ZERO)
					started = true
				else:
					box = box.expand(local)
		for child in node.get_children():
			pending.append(child)
	if not started:
		box = AABB(Vector3(-0.2, 0.0, -0.1), Vector3(0.4, 0.4, 0.3))
	return box


static func _open(node: Node3D, reach: float) -> bool:
	var world := node.get_world_3d()
	if world == null:
		return true
	var space: PhysicsDirectSpaceState3D = world.direct_space_state
	var ahead := node.global_position + node.global_transform.basis.z * reach
	var query := PhysicsRayQueryParameters3D.create(node.global_position + node.global_transform.basis.z * 0.05, ahead)
	query.exclude = [node]
	return space.intersect_ray(query).is_empty()


static func _away(nodes: Array[Node3D], others: Array[Node3D], gap: float) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for node in nodes:
		if _apart(node, others, gap):
			found.append(node)
	return found


static func _beyond(nodes: Array[Node3D], min_dist: float) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for node in nodes:
		if _dist(node) >= min_dist:
			found.append(node)
	return found


static func _separated(pool: Array[Node3D], count: int, gap: float) -> Array[Node3D]:
	var chosen: Array[Node3D] = []
	if pool.is_empty() or count <= 0:
		return chosen
	var step := maxi(1, int(float(pool.size()) / float(count)))
	var index := 0
	var spins := 0
	while chosen.size() < count and chosen.size() < pool.size() and spins < pool.size() * 3:
		var node: Node3D = pool[index % pool.size()]
		if not chosen.has(node) and _apart(node, chosen, gap):
			chosen.append(node)
		index += step
		if index >= pool.size():
			step = 1
			index = spins % pool.size()
		spins += 1
	return chosen


static func _apart(node: Node3D, others: Array[Node3D], gap: float) -> bool:
	for other in others:
		if node.global_position.distance_to(other.global_position) < gap:
			return false
	return true


static func _dist(node: Node3D) -> float:
	var flat := Vector2(node.global_position.x, node.global_position.z)
	var best := 9999.0
	for mark in ARRIVALS:
		best = minf(best, flat.distance_to(mark))
	return best
