class_name Floor04Story
extends RefCounted
## Hand placements for the Floor 4 pilot. The office builder is not rearranged.
## Local +Z on every StoryReadable points at the place a person would stand to read it.

const DESK := Vector3(2.1, 0.0, 43.5)
const TABLE := preload("res://models/blendkit/conference.glb")
const CRT := preload("res://models/blendkit/crt.glb")
const KEYBOARD := preload("res://models/blendkit/keyboard.glb")
const TOWER := preload("res://models/blendkit/tower.glb")
const CHAIR := preload("res://models/blendkit/swivel_chair.glb")
const CHAIR_WOOD := preload("res://models/blendkit/wooden_chair.glb")
const SHELF := preload("res://models/blendkit/shelf.glb")
const BOOKS := preload("res://models/blendkit/books.glb")
const FOLDER := preload("res://models/blendkit/folder.glb")
const PLANT := preload("res://models/blendkit/plant.glb")
const TREE := preload("res://models/blendkit/tree.glb")
const PENCIL := preload("res://models/blendkit/pencil_cup.glb")
const NOTES := preload("res://models/blendkit/sticky_notes.glb")
const BIN := preload("res://models/blendkit/paper_bin.glb")
const WORK := preload("res://models/blendkit/office_workplace.glb")

const _SHIFT := "USER: A. ELLIS\nDEPARTMENT: SOFTWARE ENGINEERING\nLOCATION: FLOOR 04\n\n$ git status\nOn branch main\nnothing to commit, working tree clean\n\n$ build --status\nBUILD IN PROGRESS...\n\nLOCAL TIME: 18:07\nEND OF SHIFT\n\nAll changes saved."


static func install(level: Node3D) -> void:
	if level.get_node_or_null(^"StoryEntries") != null:
		return
	var host := Node3D.new()
	host.name = "StoryEntries"
	level.add_child(host)
	_workstation(level, host)
	_world(host)
	_disappearance(level, host)
	var prompt := StoryPrompt.new()
	prompt.name = "ReadPrompt"
	level.add_child(prompt)


static func _workstation(level: Node3D, host: Node3D) -> void:
	# Private office, cell (2, 0). The player at (9.4, 1.4) looks east.
	# The desk is turned 180 degrees from the first layout, around the same center.
	# Its top is y 0.815, x 10.35–11.38, z 0.93–2.90.
	var desk := _furnish(host, TABLE, Vector3(10.969, 0.0, 1.527), -PI * 0.5)
	desk.name = "EllisDesk"
	_matte_desk(desk)
	# Glass faces west. The base sits on the top, with room in front of the tube.
	var crt := _furnish(host, CRT, Vector3(11.00, 0.815, 1.55), -PI * 0.5, 0.42)
	_on_glass(crt, "f04_ellis_terminal", _SHIFT, true, true)
	# Keyboard and note are on the top, between the player and the glass.
	_furnish(host, KEYBOARD, Vector3(10.60, 0.815, 1.55), -PI * 0.5)
	_readable(host, "f04_ellis_note", "sticky", "Back by 18:10.\nDon't wait on the review.\n— A. Ellis", Vector3(0.15, 0.11, 0.008), Vector3(10.62, 0.870, 1.25), -PI * 0.5, false)
	# Player's left is south. The case stands on the floor under that side of the top.
	_furnish(host, TOWER, Vector3(10.90, 0.0, 1.18), 0.0)
	_furnish(host, CHAIR, Vector3(10.93, 0.0, 3.65), PI, 1.0)
	# Northeast corner. The potted palm with the purple pot and pink stand,
	# native size. Far enough from both walls that the leaves stay inside the room.
	var corner := _furnish(host, TREE, Vector3(10.78, 0.0, 6.92), 0.9)
	corner.name = "EllisCornerPlant"
	_north_wall(host)
	_nameplate(host)
	_desk_life(host)
	_dress_shelf(level)
	_door_plate(level)
	if _find_cubicle(level) == null:
		push_error("Floor 404 could not find the old cubicle to leave as a normal stall")


static func _world(host: Node3D) -> void:
	# North edge of the south break-room counter. The reader stands in the room, looking south.
	_readable(host, "f04_break_coffee", "sheet", "Thursday\nEllis — in\nOkonkwo —\nPatel —", Vector3(0.2, 0.16, 0.008), Vector3(13.05, 1.02, 24.8), 0.0, false)
	# Center security CRT. Chairs sit to the north and face this glass.
	var security := _nearest(host.get_parent(), Vector2(-14.2, 64.4), "Large CRT Monitor")
	if security != null:
		_on_glass(security, "f04_security_badges", "BADGE LOG\n18:02  ALL OUT", true)
	else:
		push_error("Floor 404 could not find the security monitor")
		_readable(host, "f04_security_badges", "screen", "BADGE LOG\n18:02  ALL OUT", Vector3(0.36, 0.22, 0.016), Vector3(-14.2, 1.18, 64.7), 0.0, true)
	# West wall of the down-panel closet, clear of the cabinet on the east wall.
	_readable(host, "f04_down_panel_tag", "sheet", "Cabinet tagged for service.\nLeave the conductors as found.", Vector3(0.24, 0.16, 0.012), Vector3(-3.82, 1.48, 20.75), PI * 0.5, false)
	# West wall of the south stair, beside the flight, not on the red door.
	_readable(host, "f04_stair_wall", "wall", "The stairs only go back.", Vector3(1.7, 0.26, 0.02), Vector3(0.18, 1.62, 71.0), PI * 0.5, false)
	# Open floor of the up-panel room. The east wall is a shelf and the south wall is the cabinet.
	_readable(host, "f04_up_panel_sticky", "sticky", "Do not block\nthe cabinet.", Vector3(0.16, 0.12, 0.008), Vector3(26.0, 1.15, 90.0), 0.0, false)
	# Front face of the east server rack in the aisle at z ≈ 102. The face is the rack's local +Z.
	var rack := _nearest(host.get_parent(), Vector2(-18.563, 102.665), "Industrial Servers")
	if rack != null:
		_on_face(rack, "f04_server_log", "SESSIONS\n18:02:01\nCOUNT 0", Vector3(0.34, 0.2, 0.03), Vector3(0.0, 1.42, 0.362), 0.0, true)
	else:
		push_error("Floor 404 could not find the server rack display")
		_readable(host, "f04_server_log", "screen", "SESSIONS\n18:02:01\nCOUNT 0", Vector3(0.34, 0.24, 0.016), Vector3(-16.22, 1.42, 102.0), -PI * 0.5, true)
	# Just in front of the meeting-room glass board, which faces south.
	_readable(host, "f04_meeting_agenda", "wall", "status\nstaffing\n—", Vector3(0.7, 0.42, 0.02), Vector3(12.0, 1.6, 139.7), PI, false)
	# West wall of the north corridor at cell z = 28.
	_readable(host, "f04_north_watchers", "wall", "They are watching us.", Vector3(2.15, 0.26, 0.02), Vector3(0.18, 1.52, 114.0), PI * 0.5, false)
	# Reachable desk at (26, 26), found after leaving the office. Glass faces north.
	var later := _nearest(host.get_parent(), Vector2(25.9, 25.88), "Large CRT Monitor")
	if later != null:
		_on_glass(later, "f04_build_fail", "BUILD 2003.04\nFAILED", true)
	else:
		push_error("Floor 404 could not find the later build monitor")
		_readable(host, "f04_build_fail", "screen", "BUILD 2003.04\nFAILED", Vector3(0.36, 0.22, 0.016), Vector3(25.9, 1.05, 25.88), 0.0, true)


# Traces of a day that stopped. None of these sit in Ellis's office.
# Sealed rooms east of that office are left alone; every spot below is on an open cell.
static func _disappearance(level: Node3D, host: Node3D) -> void:
	# Side stall off the south corridor. The screen stays an ordinary desktop.
	var soon := _anchored(level, Vector3(14.0, 0.0, 23.55))
	if soon == null:
		push_error("Floor 404 could not find the near cubicle")
	else:
		_readable(soon, "f04_back_soon", "sticky", _body("f04_back_soon"), Vector3(0.15, 0.10, 0.008), Vector3(-0.58, 0.895, 0.72), 0.0, false)
		_part_from(soon, WORK, "coffee_cup_001", Vector3(-0.38, 0.0, 0.52), 0.6, 0.84)
		_nudge(soon, Vector3(0.0, 0.0, 1.42), Vector3(0.0, 0.0, 0.36))
	# Front row of the shared bay. A note on the desk, not on the tube.
	var phone := _anchored(level, Vector3(2.1, 0.0, 43.5))
	if phone == null:
		push_error("Floor 404 could not find the bay cubicle")
	else:
		_readable(phone, "f04_phone_note", "sheet", _body("f04_phone_note"), Vector3(0.18, 0.10, 0.006), Vector3(-0.40, 0.895, 0.64), 0.0, false)
		_sit(_furnish(phone, FOLDER, Vector3(0.46, 0.84, 0.40), 0.3), 0.84)
		_nudge(phone, Vector3(0.0, 0.0, 1.42), Vector3(0.0, 0.0, 0.32))
	# The next stall east. One live draft, not a second note.
	_terminal(level, "f04_unsent_email", Vector2(26.0, 48.91))
	var draft := _anchored(level, Vector3(26.0, 0.0, 48.45))
	if draft != null:
		_part_from(draft, WORK, "coffee_cup_001", Vector3(-0.40, 0.0, 0.55), 0.2, 0.84)
	# Second row. The only new screen that repeats 18:07.
	_terminal(level, "f04_active_session", Vector2(5.4, 47.46))
	var session := _anchored(level, Vector3(5.4, 0.0, 47.0))
	if session != null:
		_nudge(session, Vector3(0.0, 0.0, 1.42), Vector3(0.0, 0.0, 0.40))
	# North meeting room. The wall agenda stays. This is the handout on the table.
	var table := _named_near(level, "PhotoConference", Vector2(10.85, 134.0), 0.4)
	if table == null:
		push_error("Floor 404 could not find the meeting table")
	else:
		_readable(table, "f04_meeting", "sheet", _body("f04_meeting"), Vector3(0.34, 0.13, 0.006), Vector3(0.46, 0.828, 0.18), PI, false)
		_sit(_furnish(table, BOOKS, Vector3(-0.48, 0.763, -0.12), 0.4), 0.763)
		_nudge_away(level, table.global_position, 1.8)
	# Far rooms. Each is a different wing, and none replaces the badge log or the server rack.
	_terminal(level, "f04_internal_chat", Vector2(-8.0, 151.05))
	_terminal(level, "f04_security_exits", Vector2(-14.0, 80.91))
	_terminal(level, "f04_interrupted_log", Vector2(21.9, 97.88))
	var held := _anchored(level, Vector3(22.0, 0.0, 98.0))
	if held != null:
		_sit(_furnish(held, FOLDER, Vector3(0.95, 0.815, 0.22), -0.4), 0.815)


static func _body(entry_id: String) -> String:
	return str(StoryCatalog.entry(entry_id).get("body", ""))


static func _terminal(level: Node3D, entry_id: String, at: Vector2) -> void:
	var crt := _nearest(level, at, "Large CRT Monitor")
	if crt == null:
		push_error("Floor 404 could not find the monitor for %s" % entry_id)
		return
	_on_glass(crt, entry_id, _body(entry_id), true, true)


static func _anchored(level: Node3D, at: Vector3) -> Node3D:
	var geometry := level.get_node_or_null(^"Geometry")
	if geometry == null:
		return null
	var best: Node3D = null
	var best_count := -1
	for child in geometry.get_children():
		if child is Node3D and (child as Node3D).global_position.distance_to(at) < 0.08:
			var count := child.get_child_count()
			if count > best_count:
				best_count = count
				best = child
	return best


static func _named_near(level: Node3D, node_name: String, at: Vector2, limit: float) -> Node3D:
	var best: Node3D = null
	var best_d := limit
	var pending: Array[Node] = [level]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and String(node.name) == node_name:
			var flat := Vector2((node as Node3D).global_position.x, (node as Node3D).global_position.z).distance_to(at)
			if flat < best_d:
				best_d = flat
				best = node
		for child in node.get_children():
			pending.append(child)
	return best


static func _nudge(root: Node3D, near: Vector3, shift: Vector3) -> void:
	for child in root.get_children():
		if child is Node3D and child.is_in_group(&"overlap_movable"):
			var chair := child as Node3D
			if chair.position.distance_to(near) < 0.3:
				chair.position += shift
				return


static func _nudge_away(level: Node3D, origin: Vector3, reach: float) -> void:
	var best: Node3D = null
	var best_d := reach
	var pending: Array[Node] = [level]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and node.is_in_group(&"overlap_movable"):
			var chair := node as Node3D
			var flat := Vector2(chair.global_position.x - origin.x, chair.global_position.z - origin.z)
			var distance := flat.length()
			if distance > 0.2 and distance < best_d:
				best_d = distance
				best = chair
		for child in node.get_children():
			pending.append(child)
	if best == null:
		return
	var away := Vector2(best.global_position.x - origin.x, best.global_position.z - origin.z).normalized()
	best.global_position += Vector3(away.x, 0.0, away.y) * 0.4


# The replacement display faces local +Z inside the CRT bezel.
static func _on_glass(crt: Node3D, entry_id: String, text: String, hum: bool, terminal := false) -> void:
	_blank_tube(crt)
	_on_face(crt, entry_id, text, StoryReadable.CRT_SIZE, StoryReadable.CRT_CENTER, 0.0, hum, terminal)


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


static func _on_face(host: Node3D, entry_id: String, text: String, plate: Vector3, at: Vector3, yaw: float, hum: bool, terminal := false) -> void:
	var node := StoryReadable.new()
	node.name = entry_id
	node.entry_id = entry_id
	node.kind = "screen"
	node.world_text = text
	node.plate_size = plate
	node.hum = hum
	node.terminal_layout = terminal
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE
	host.add_child(node)


static func _nearest(root: Node, world_xz: Vector2, name_prefix: String) -> Node3D:
	var best: Node3D = null
	var best_d := 0.45
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is Node3D and String(node.name).begins_with(name_prefix):
			var at := (node as Node3D).global_position
			var flat := Vector2(at.x, at.z).distance_to(world_xz)
			if flat < best_d:
				best_d = flat
				best = node as Node3D
		for child in node.get_children():
			pending.append(child)
	return best


static func _readable(parent: Node3D, entry_id: String, kind: String, glass: String, plate: Vector3, at: Vector3, yaw: float, hum: bool) -> void:
	var node := StoryReadable.new()
	node.name = entry_id
	node.entry_id = entry_id
	node.kind = kind
	node.world_text = glass
	node.plate_size = plate
	node.hum = hum
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE
	parent.add_child(node)


static func _nameplate(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EllisNameplate"
	root.position = Vector3(10.70, 0.849, 1.95)
	root.rotation.y = -PI * 0.5
	parent.add_child(root)
	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.20, 0.068, 0.006)
	board.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.15, 0.16)
	mat.roughness = 0.55
	board.material_override = mat
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(board)
	var label := Label3D.new()
	label.text = "A. ELLIS\nSOFTWARE ENGINEERING\nDESK 4-12"
	label.position = Vector3(0.0, 0.0, 0.004)
	label.pixel_size = 0.00062
	label.font_size = 22
	label.modulate = Color(0.93, 0.91, 0.84)
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.width = 280
	label.scale = Vector3.ONE
	root.add_child(label)


static func _matte_desk(root: Node3D) -> void:
	# This instance only. Other conference tables keep their own finish.
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mesh_node := node as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var source := mesh_node.get_active_material(surface)
				if source is StandardMaterial3D:
					mesh_node.set_surface_override_material(surface, _laminate(source as StandardMaterial3D))
		for child in node.get_children():
			pending.append(child)


static func _laminate(source: StandardMaterial3D) -> StandardMaterial3D:
	var copy := source.duplicate() as StandardMaterial3D
	copy.albedo_texture = null
	copy.metallic_texture = null
	copy.roughness_texture = null
	copy.albedo_color = Color(0.20, 0.13, 0.09)
	copy.metallic = 0.0
	copy.roughness = 0.86
	copy.metallic_specular = 0.12
	return copy


static func _desk_life(host: Node3D) -> void:
	# North end of the top, clear of the tube, keyboard, and note.
	_part_from(host, WORK, "coffee_cup_001", Vector3(10.48, 0.0, 2.02), 0.4, 0.815)
	_sit(_furnish(host, PENCIL, Vector3(11.16, 0.815, 2.18), 0.3), 0.815)
	var notes := _furnish(host, NOTES, Vector3(10.72, 0.815, 2.22), 0.2)
	notes.scale = Vector3(0.38, 0.38, 0.38)
	_sit(notes, 0.815)
	_sit(_furnish(host, BOOKS, Vector3(10.78, 0.815, 2.52), -0.2), 0.815)
	_furnish(host, PLANT, Vector3(11.16, 0.815, 2.68), 0.6, 0.30)
	_calendar(host)
	_sit(_furnish(host, BIN, Vector3(11.48, 0.0, 3.12), 0.4), 0.0)


static func _north_wall(host: Node3D) -> void:
	# North wall, west of the corner palm. The shelf faces south.
	# Its back sits just clear of the wall at z 7.9.
	var shelf := _furnish(host, SHELF, Vector3(8.90, 0.0, 7.60), PI)
	shelf.name = "EllisWallShelf"
	# Same stacks as the other shelves. Board tops are 0.614, 0.958 and 1.303.
	_furnish(shelf, BOOKS, Vector3(-0.28, 0.612, 0.0), 0.2)
	_flat_folder(shelf, Vector3(0.22, 0.612, 0.0))
	_furnish(shelf, BOOKS, Vector3(0.02, 0.956, 0.0), -0.3)
	_furnish(shelf, BOOKS, Vector3(-0.08, 1.301, 0.0), 0.15)
	# From inside the room the chair is to the right of the shelf, back to the wall.
	var chair := _furnish(host, CHAIR_WOOD, Vector3(7.85, 0.0, 7.54), PI)
	chair.name = "EllisSideChair"


static func _flat_folder(parent: Node3D, at: Vector3) -> void:
	var node := FOLDER.instantiate() as Node3D
	node.position = at
	node.rotation.z = PI * 0.5
	parent.add_child(node)
	var min_y := 1000.0
	var pending: Array[Node] = [node]
	while not pending.is_empty():
		var item: Node = pending.pop_back()
		if item is MeshInstance3D and (item as MeshInstance3D).mesh != null:
			var ab := (item as MeshInstance3D).get_aabb()
			for i in 8:
				var corner := Vector3(
					ab.position.x if (i & 1) == 0 else ab.end.x,
					ab.position.y if (i & 2) == 0 else ab.end.y,
					ab.position.z if (i & 4) == 0 else ab.end.z
				)
				min_y = minf(min_y, ((item as MeshInstance3D).global_transform * corner).y)
		for child in item.get_children():
			pending.append(child)
	if min_y < 500.0:
		node.global_position.y += parent.global_position.y + at.y - min_y
	_collide(node)


static func _dress_shelf(level: Node3D) -> void:
	var geometry := level.get_node_or_null(^"Geometry")
	if geometry == null:
		return
	var shelf: Node3D = null
	for child in geometry.get_children():
		if child is Node3D and (child as Node3D).global_position.distance_to(Vector3(10.0, 0.0, 0.4)) < 0.08:
			shelf = child
			break
	if shelf == null:
		push_error("Floor 404 could not find the office shelf")
		return
	_sit(_furnish(shelf, BOOKS, Vector3(0.26, 0.956, 0.0), -0.2), 0.956)
	_sit(_furnish(shelf, FOLDER, Vector3(0.16, 1.301, 0.0), 0.5), 1.301)


static func _door_plate(level: Node3D) -> void:
	var door: Node3D = null
	var best := 1.2
	for node in level.find_children("*", "Door", true, false):
		var at := (node as Node3D).global_position
		var flat := Vector2(at.x, at.z).distance_to(Vector2(4.0, 6.6))
		if flat < best:
			best = flat
			door = node
	if door == null:
		push_error("Floor 404 could not find the office door")
		return
	var plate := Node3D.new()
	plate.name = "OfficeDoorPlate"
	# Corridor face of the west wall is x 3.9. The plate sits just proud of it,
	# north of the leaf, so the ray to the door stays clear.
	plate.position = Vector3(3.892, 1.48, door.global_position.z + 0.62)
	plate.rotation.y = -PI * 0.5
	level.add_child(plate)
	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.26, 0.096, 0.008)
	board.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.16, 0.17)
	mat.roughness = 0.62
	mat.metallic = 0.04
	board.material_override = mat
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plate.add_child(board)
	var label := Label3D.new()
	label.name = "DoorPlateText"
	label.text = "A. ELLIS\nSOFTWARE ENGINEERING\n4-12"
	label.position = Vector3(0.0, 0.0, 0.005)
	label.pixel_size = 0.00072
	label.font_size = 22
	label.width = 320
	label.modulate = Color(0.93, 0.91, 0.84)
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.scale = Vector3.ONE
	plate.add_child(label)


static func _calendar(host: Node3D) -> void:
	var root := Node3D.new()
	root.name = "DeskCalendar"
	root.position = Vector3(11.02, 0.860, 2.36)
	root.rotation.y = -PI * 0.5
	host.add_child(root)
	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.11, 0.086, 0.004)
	board.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.91, 0.86)
	mat.roughness = 0.78
	board.material_override = mat
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(board)
	var label := Label3D.new()
	label.text = "NOVEMBER\nM  T  W  T  F\n1  2  3  4  5"
	label.position = Vector3(0.0, 0.0, 0.003)
	label.pixel_size = 0.00042
	label.font_size = 20
	label.width = 220
	label.modulate = Color(0.12, 0.1, 0.08)
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.scale = Vector3.ONE
	root.add_child(label)


static func _sit(node: Node3D, surface_y: float) -> void:
	var box := _mesh_aabb(node)
	node.position.y = surface_y - box.position.y * node.scale.y


static func _part_from(host: Node3D, packed: PackedScene, part_name: String, at: Vector3, yaw: float, surface_y: float) -> void:
	var scene := packed.instantiate() as Node3D
	var source := scene.find_child(part_name, true, false) as Node3D
	if source == null:
		push_error("Floor 404 could not find %s" % part_name)
		scene.free()
		return
	var copy := source.duplicate() as Node3D
	copy.name = "EllisMug"
	scene.free()
	copy.position = at
	copy.rotation = Vector3(0.0, yaw, 0.0)
	copy.scale = Vector3.ONE
	host.add_child(copy)
	var box := _mesh_aabb(copy)
	copy.position.y += surface_y - (copy.position.y + box.position.y)
	_collide(copy)


static func _furnish(parent: Node3D, packed: PackedScene, at: Vector3, yaw: float, fit_height: float = -1.0) -> Node3D:
	var node := packed.instantiate() as Node3D
	node.position = at
	node.rotation.y = yaw
	parent.add_child(node)
	if fit_height > 0.0:
		var box := _mesh_aabb(node)
		if box.size.y > 0.001:
			var fitted := fit_height / box.size.y
			node.scale = Vector3(fitted, fitted, fitted)
			node.position.y = at.y - box.position.y * fitted
	_collide(node)
	return node


static func _collide(root: Node3D) -> void:
	var box := _mesh_aabb(root)
	if box.size.length() < 0.001:
		return
	var body := StaticBody3D.new()
	body.position = box.get_center()
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	shape_node.shape = shape
	body.add_child(shape_node)
	root.add_child(body)


static func _mesh_aabb(root_node: Node3D) -> AABB:
	var merged := AABB()
	var has := false
	var pending: Array[Node] = [root_node]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mesh_node := node as MeshInstance3D
			var ab := mesh_node.get_aabb()
			var to_root := root_node.global_transform.affine_inverse() * mesh_node.global_transform
			for i in 8:
				var corner := Vector3(
					ab.position.x if (i & 1) == 0 else ab.end.x,
					ab.position.y if (i & 2) == 0 else ab.end.y,
					ab.position.z if (i & 4) == 0 else ab.end.z
				)
				var point := to_root * corner
				if not has:
					merged = AABB(point, Vector3.ZERO)
					has = true
				else:
					merged = merged.expand(point)
		if node is StaticBody3D:
			continue
		for child in node.get_children():
			pending.append(child)
	return merged


static func _find_cubicle(level: Node3D) -> Node3D:
	var geometry := level.get_node_or_null(^"Geometry")
	if geometry == null:
		return null
	for child in geometry.get_children():
		if child is Node3D and (child as Node3D).position.distance_to(DESK) < 0.05:
			return child as Node3D
	return null
