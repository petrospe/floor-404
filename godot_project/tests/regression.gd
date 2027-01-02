extends Node

const OPTIONAL_RECORDS := ["f05_carbon", "f05_reprint", "f05_callback", "f05_yellow_copy", "f05_collection"]
var reading_spots := {}

func _ready() -> void:
	var temp := OS.get_environment("F404_TEST").replace("\\", "/")
	var actual := OS.get_user_data_dir().replace("\\", "/")
	print("Test directory ", actual)
	if not temp.get_file().begins_with("f404-") or actual != temp + "/Godot/app_userdata/Floor 404" or SaveManager.has_save():
		push_error("Refusing non-isolated or reused user data")
		get_tree().quit(2)
		return
	# Keep this observer alive when change_scene_to_file frees the departing level.
	get_tree().current_scene = null
	run.call_deferred()

# Control experiment: a caller owned by a departing scene cannot report completion.
class SceneCaller extends Node:
	func depart(id: String, marker: String, observer: Node) -> void:
		await FloorTransition.go_to(id, marker)
		observer.returned = true

var failures := 0
var checks := 0
var level: Node
var player: Player
var returned := false
var capture := OS.get_environment("F404_CAPTURE")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func run() -> void:
	var window := get_window()
	var atlas := window.positional_shadow_atlas_size
	check(WindowControls.quality == 0 and is_equal_approx(window.scaling_3d_scale, 1.0), "Default graphics High")
	for index in [1, 2, 0]:
		WindowControls.select_quality(index)
		var config := ConfigFile.new()
		var saved: bool = config.load(WindowControls.GRAPHICS_FILE) == OK and config.get_value("graphics", "quality") == WindowControls.PRESETS[index]
		check(saved and window.positional_shadow_atlas_size == (atlas >> index) and is_equal_approx(window.scaling_3d_scale, WindowControls.SCALES[index]), "Graphics " + WindowControls.PRESETS[index])
	if OS.get_environment("F404_CAPTURE_SIX") == "1" and not capture.is_empty():
		await capture_six()
		return
	check_registry()
	await check_ten_preview()
	await check_nine_preview()
	await check_eight_preview()
	var music := Atmosphere.get_node("MusicBed")
	GameState.begin_session()
	await travel("F03", "ContinueSpawn")
	check_panel_access("F03", 2)
	await open_room_doors()
	check_doorways()
	check_indoor_lights(GameState.current_floor)
	check_restrooms(GameState.current_floor)
	await travel("F05", "FromF04")
	check_panel_access("F05", 3)
	await floor_five()
	await solve_panel()
	await travel("F04", "FromF05", "F05_DOWN")
	await check_furnished_routes()
	check_doorways()
	check_indoor_lights(GameState.current_floor)
	check_restrooms(GameState.current_floor)
	check(GameState.complete_panel("F04_UP_PANEL"), "activate return car")
	await travel("F05", "FromF04", "F04_UP")
	var stair := level.get_node("StairDoor/Door") as Door
	check(not level.get_node("S5Card").visible and not stair.locked and not stair.is_open(), "card absent and stair closed but unlocked on revisit")
	stair.interact(player)
	check(stair.is_open(), "unlocked stair reopens without another card")
	check(GameState.continue_floor() == "F05" and GameState.is_panel_complete("F05_DOWN_PANEL"), "progress survives round trip")
	await check_optional_records()
	get_tree().unload_current_scene()
	for frame in 6:
		await get_tree().process_frame
	check(Atmosphere.active_floor == "" and is_instance_valid(music) and Atmosphere.get_node("MusicBed") == music, "release floor audio and retain music")
	check(not Atmosphere._rain.playing, "window rain stops on unload")
	print("REGRESSION ", "PASS" if failures == 0 else "FAIL", " checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)

func check_optional_records() -> void:
	check(GameState.discovered_entries.is_empty(), "S5 round trip without reading anything")
	await open_room_doors()
	var order := OPTIONAL_RECORDS.duplicate()
	order.reverse()
	player.set_physics_process(false)
	for id in order:
		if not reading_spots.has(id):
			check(false, "missing reading spot " + id)
			continue
		var target := level.find_child(id, true, false) as Node3D
		player.global_position = reading_spots[id]
		player._camera.position = Vector3.UP * Player.EYE_HEIGHT
		player._camera.look_at(target.global_position)
		player._try_interact()
		check(StoryReader.is_open() and GameState.discovered_entries.has(id), "read " + id)
		for child in get_tree().root.get_children():
			if child is StoryReader:
				child._close()
		await get_tree().process_frame
	player.set_physics_process(true)
	check(SaveManager.load_save() and GameState.discovered_entries == order, "optional records persist in reverse order")


func check_panel_mounts(id: String) -> void:
	var walls := []
	var boxes := []
	for node in level.find_children("*", "Node3D", true, false):
		match node.scene_file_path.get_file():
			"wall_4x3.tscn", "window_wall.tscn", "door_frame.tscn":
				walls.append(node)
			"panel.glb", "electrical_wall_panel.glb":
				boxes.append(node)
	var missed := []
	for box in boxes:
		var rear := INF
		var inverse: Transform3D = box.global_transform.affine_inverse()
		for mesh in box.find_children("*", "MeshInstance3D", true, false):
			var bounds: AABB = inverse * mesh.global_transform * mesh.get_aabb()
			rear = minf(rear, bounds.position.z)
		for x in [-0.19, 0.19]:
			var point: Vector3 = box.to_global(Vector3(x, 0.23, rear))
			var touching := false
			for wall in walls:
				if wall.to_local(point).abs().z > 0.15 or absf(wall.to_local(point).x - 2) > 2:
					continue
				var model: Node = wall.get_node("Frame" if wall.has_node("Frame") else "Mesh")
				for mesh in model.find_children("*", "MeshInstance3D", true, false):
					var local: Vector3 = mesh.to_local(point)
					var faces: PackedVector3Array = mesh.mesh.get_faces()
					for i in range(0, faces.size(), 3):
						var hit = Geometry3D.segment_intersects_triangle(local + Vector3.BACK * 0.01, local + Vector3.FORWARD * 0.01, faces[i], faces[i + 1], faces[i + 2])
						if hit != null and local.distance_to(hit) < 0.001:
							touching = true
							break
			if not touching:
				missed.append(point)
	check(boxes.size() == (0 if id == "F06" else 6) and missed.is_empty(), "%s distribution boxes %d gaps %s" % [id, boxes.size(), missed])


func check_window_rain(id: String) -> void:
	if id != "F07":
		check_panel_mounts(id)
	var rain := Atmosphere._rain
	var clip := rain.stream as AudioStreamWAV
	var windows := 0
	var valid := clip != null and clip.loop_mode == AudioStreamWAV.LOOP_FORWARD and rain.bus == &"Ambience"
	for node in level.find_children("*", "Node3D", true, false):
		if node.scene_file_path != "res://scenes/modular/window_wall.tscn":
			continue
		windows += 1
		var pane_fx := node.get_node_or_null("RainOnGlass") as MeshInstance3D
		valid = valid and pane_fx != null and pane_fx.mesh is BoxMesh and pane_fx.visible
		valid = valid and pane_fx.get_active_material(0) is ShaderMaterial and pane_fx.get_active_material(0).shader != null
		var glass: Vector3 = node.to_global(Vector3(2, 1.6, 0))
		Atmosphere._update_rain(glass + node.global_basis.z)
		valid = valid and rain.playing and rain.global_position.distance_to(glass) < 0.1
	Atmosphere._update_rain(Vector3(1000, 0, 1000))
	check(windows > 0 and valid and not rain.playing, "%s rain near %d windows and silent away" % [id, windows])
	var camera := get_viewport().get_camera_3d()
	var pane := get_tree().get_first_node_in_group("rain_windows") as Node3D
	if camera == null or pane == null:
		check(false, id + " rain camera and window available")
		return
	var original := camera.position
	# Keep head bob from restoring the eye offset during the probe.
	var was_processing := player.is_physics_processing()
	player.set_physics_process(false)
	camera.global_position = pane.to_global(Vector3(2, 1.6, 1))
	await get_tree().process_frame
	await get_tree().process_frame
	check(rain.playing and rain.global_position.distance_to(camera.global_position) < 1.2, id + " rain follows active camera")
	camera.position = original
	player.set_physics_process(was_processing)


func check_ventilation(id: String) -> void:
	var vents := level.get_node("Ventilation")
	var valid: bool = vents.rooms == level.get_node("WallOutlets").rooms
	var panels := 0
	var extracts := 0
	var space := player.get_world_3d().direct_space_state
	for group in vents.ceiling.values():
		for t: Transform3D in group:
			var x := fposmod(t.origin.x, 4.0)
			var z := fposmod(t.origin.z, 4.0)
			valid = valid and is_equal_approx(fposmod(x, 0.5), 0.25) and is_equal_approx(fposmod(z, 0.5), 0.25)
			valid = valid and (absf(x - 2) > 0.85 or absf(z - 2) > 0.55) and t.basis.z.is_equal_approx(Vector3.DOWN)
			panels += 1
	for group in vents.wall.values():
		for t: Transform3D in group:
			var ray := PhysicsRayQueryParameters3D.create(t.origin + t.basis.z * 0.15, t.origin - t.basis.z * 0.05)
			valid = valid and not space.intersect_ray(ray).is_empty()
			extracts += 1
	var drawn := 0
	for batch in vents.get_children():
		drawn += batch.multimesh.instance_count
	check(valid and panels > 0 and extracts > 0 and drawn == panels + extracts and drawn >= vents.rooms, "%s ventilation %d ceiling %d wall" % [id, panels, extracts])


func check_outlets(id: String) -> void:
	check_ventilation(id)
	var outlets := level.get_node("WallOutlets")
	var count := 0
	var unsupported := []
	var space := player.get_world_3d().direct_space_state
	for node in outlets.get_children():
		var batch: MultiMesh = node.multimesh
		count += batch.instance_count
		for i in batch.instance_count:
			# Dummy rendering does not retain per-instance transforms.
			var t: Transform3D = outlets.placements.values()[node.get_index()][i]
			if DisplayServer.get_name() != "headless" and not batch.get_instance_transform(i).is_equal_approx(t):
				unsupported.append(t.origin)
			var ray := PhysicsRayQueryParameters3D.create(t.origin + t.basis.z * 0.13, t.origin - t.basis.z * 0.05)
			if space.intersect_ray(ray).is_empty():
				unsupported.append(t.origin)
	check(outlets.rooms > 0 and outlets.missing.is_empty(), "%s outlet rooms %d missing %s" % [id, outlets.rooms, outlets.missing])
	check(count >= outlets.rooms and unsupported.is_empty(), "%s sockets %d unsupported %s" % [id, count, unsupported.slice(0, 6)])


func check_cleaning_station(id: String) -> void:
	var stations := level.find_children("CleaningStation", "StaticBody3D", true, false)
	check(stations.size() == 1, id + " cleaning station")
	if stations.size() != 1:
		return
	var station := stations[0] as StaticBody3D
	var aligned := true
	for pair in [["Cart", "CartBody"], ["Broom", "BroomBody"], ["Supplies", "BucketBody"]]:
		var prop := station.get_node(pair[0])
		var collider := station.get_node(pair[1]) as CollisionShape3D
		var bounds := AABB()
		for mesh: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
			var box := (station.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
			bounds = bounds.merge(box) if bounds.has_volume() else box
		var delta := bounds.get_center() - collider.position
		aligned = aligned and bounds.has_volume() and absf(bounds.position.y) < 0.015 and Vector2(delta.x, delta.z).length() < 0.11
	check(aligned, id + " cleaning meshes grounded and aligned with colliders")
	var space := station.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.exclude = [station.get_rid()]
	var hits := []
	for child in station.get_children():
		if child is CollisionShape3D:
			query.shape = child.shape
			query.transform = child.global_transform.translated(Vector3.UP * 0.02)
			for hit in space.intersect_shape(query):
				hits.append(hit.collider.get_path())
	check(hits.is_empty(), id + " cleaning equipment clear of walls and props " + str(hits))


func check_registry() -> void:
	var gains := {"Master": 0.0, "Music": -2.0, "Ambience": 6.0, "Electrical": 3.0, "SFX": 0.0}
	for bus in gains:
		var index := AudioServer.get_bus_index(bus)
		check(index >= 0 and is_equal_approx(AudioServer.get_bus_volume_db(index), gains[bus]), "Mix gain " + bus)
	var limiter := AudioServer.get_bus_effect(0, 0) as AudioEffectHardLimiter
	check(limiter != null and AudioServer.is_bus_effect_enabled(0, 0) and is_equal_approx(limiter.ceiling_db, -1.0), "Master limiter ceiling")
	var valid := true
	for id in FloorRegistry._elevators:
		var e := FloorRegistry.elevator(id)
		valid = valid and FloorRegistry.has_floor(e.source) and FloorRegistry.has_floor(e.destination) and FloorRegistry.elevator_id_for_panel(e.panel) == id
	check(valid and FloorRegistry.scene_path("F06") != "" and FloorRegistry.scene_path("F07") != "" and not FloorRegistry.scene_path("F08").is_empty(), "registry routes and panel mappings")
	var counts := {}
	for id in StoryCatalog.ENTRIES:
		var floor_id: String = StoryCatalog.entry(id).floor
		counts[floor_id] = counts.get(floor_id, 0) + 1
	check(counts == {"F03":22, "F04":19, "F05":8}, "49 unique catalog keys by floor")
	for path in ["res://scenes/title.tscn", "res://scenes/ui/electrical_panel_ui.tscn", "res://audio/step_sound.mp3"]:
		check(ResourceLoader.exists(path) and load(path) != null, path)
	for id in FloorRegistry._floors:
		var path := FloorRegistry.scene_path(id)
		if path != "":
			check(load(path) is PackedScene, path)

func direct_trip(id: String, marker: String) -> void:
	await FloorTransition.go_to(id, marker)
	returned = true

func travel(id: String, marker: String, car := "") -> void:
	print("START ", id, " ", marker, " ", car)
	var old: WeakRef = weakref(level) if level != null else null
	returned = false
	var transient := car.is_empty() and level != null
	if transient:
		var caller := SceneCaller.new()
		level.add_child(caller)
		caller.depart(id, marker, self)
	elif car.is_empty():
		direct_trip(id, marker)
	else:
		for node in level.find_children("*", "StaticBody3D", true, false):
			if node is ElevatorPanel and node.elevator_id == car:
				node.interact(player)
				break
	check(FloorTransition.arriving, "transition started")
	var deadline := Time.get_ticks_msec() + 45000
	while FloorTransition.arriving or (car.is_empty() and not transient and not returned):
		if Time.get_ticks_msec() > deadline:
			push_error("Transition timed out: " + id)
			get_tree().quit(3)
			return
		await get_tree().process_frame
	await get_tree().physics_frame
	if transient:
		check(not returned and old.get_ref() == null, "scene-local await lost while transition completes")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	await check_window_rain(id)
	check_cleaning_station(id)
	check_outlets(id)
	check(level.scene_file_path == FloorRegistry.scene_path(id) and (old == null or old.get_ref() == null), id + " replaces previous scene")
	var step := player.get_node_or_null("Footstep") as AudioStreamPlayer
	check(step != null and step.bus == &"SFX" and is_equal_approx(step.volume_db, -2.0), id + " footstep mix")
	check(Atmosphere.active_floor == id and GameState.current_floor == id, id + " audio and current floor")
	check(not player.is_input_suspended() and FloorTransition.pending_marker.is_empty() and player.position.distance_to(level.find_child(marker, true, false).global_position) < 0.15, id + " arrival " + marker)
	check(level.find_child("ContinueSpawn", true, false) != null, id + " ContinueSpawn")
	check_furniture(id)
	check_board_ink(id)
	check_cabinets(id)
	if id in ["F03", "F04"]:
		check_ballasts(id)
	for route in FloorRegistry._elevators.values():
		if route.source == "F06" and route.destination == "F05":
			continue # Condemned shaft, stair return checked separately.
		if route.destination == id and FloorRegistry.scene_path(route.source) != "":
			check(level.find_child(route.arrival, true, false) != null, id + " " + route.arrival)

const CABINET_SCENE := "res://scenes/modular/filing_cabinet.tscn"


func check_cabinets(id: String) -> void:
	var count := 0
	var fronts := 0
	for cabinet in level.find_children("*", "Node3D", true, false):
		if cabinet.scene_file_path != CABINET_SCENE:
			continue
		count += 1
		for i in range(1, 5):
			var front := cabinet.get_node_or_null("Drawers/Drawer%d" % i) as MeshInstance3D
			if not front or not front.is_visible_in_tree() or not front.mesh:
				continue
			var mat := front.get_active_material(0) as BaseMaterial3D
			if mat and mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and mat.albedo_color.v >= 0.9 and mat.albedo_color.s < 0.05:
				fronts += 1
	check(count > 0 and fronts == count * 4, "%s opaque white fronts %d on %d cabinets" % [id, fronts, count])


func check_board_ink(id: String) -> void:
	var count := 0
	var invalid := []
	for board in level.find_children("*", "Node3D", true, false):
		if board.scene_file_path != "res://scenes/modular/glass_board.tscn":
			continue
		count += 1
		var glass := board.find_child("White Board_001", true, false) as MeshInstance3D
		var ink := board.find_child("White Board_002", true, false) as MeshInstance3D
		if glass == null or ink == null:
			invalid.append(board.global_position)
			continue
		var gap := ink.position.y + ink.get_aabb().position.y - glass.position.y - glass.get_aabb().end.y
		if gap < 0.0009 or gap > 0.0011:
			invalid.append(board.global_position)
	check(count > 0 and invalid.is_empty(), "%s ink clearance on %d boards, invalid %s" % [id, count, invalid])


func capsule_query() -> PhysicsShapeQueryParameters3D:
	var query := PhysicsShapeQueryParameters3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = Player.BODY_RADIUS
	capsule.height = Player.BODY_HEIGHT
	query.shape = capsule
	query.collision_mask = player.collision_mask
	query.exclude = [player.get_rid()]
	return query


func check_furniture(id: String) -> void:
	var space := player.get_world_3d().direct_space_state
	var query := capsule_query()
	var counts := {}
	var missed := []
	for prop in level.find_children("*", "Node3D", true, false):
		var model := prop.scene_file_path.get_file()
		if model not in ["conference.glb", "shelf.glb", "copier.glb", "office_chair.glb"]:
			continue
		counts[model] = counts.get(model, 0) + 1
		var center: Vector3 = prop.global_position
		center.y = Player.BODY_HEIGHT * 0.5 + 0.05
		query.transform = Transform3D(Basis.IDENTITY, center)
		var blocked := false
		for hit in space.intersect_shape(query):
			if prop.is_ancestor_of(hit.collider):
				blocked = true
				break
		if not blocked:
			missed.append([model, center])
	check(counts.has("conference.glb") and counts.has("shelf.glb") and missed.is_empty(), "%s capsule overlaps %s missing %s" % [id, counts, missed])


func check_break_equipment(id: String, expected: int, vending := -1, coffee := -1) -> void:
	var counts := {"vending.glb":0, "microwave_1k.glb":0, "coffee_maker_1k.glb":0}
	for node in level.find_children("*", "Node3D", true, false):
		var file: String = node.scene_file_path.get_file()
		if counts.has(file) and not node.is_queued_for_deletion():
			counts[file] += 1
			if file in ["microwave_1k.glb","coffee_maker_1k.glb"]:
				var bounds := AABB()
				for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
					var box: AABB = (node.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
					bounds = bounds.merge(box) if bounds.has_volume() else box
				var target := Vector3(0.55,0.33,0.40) if file == "microwave_1k.glb" else Vector3(0.24,0.43,0.50)
				check((bounds.size * node.global_basis.get_scale()).distance_to(target) < 0.001,id+" size "+file)
	var machines: int = counts["vending.glb"]
	counts.erase("vending.glb")
	check(machines == (expected if vending < 0 else vending) and counts["microwave_1k.glb"] == expected and counts["coffee_maker_1k.glb"] == (expected if coffee < 0 else coffee), "%s break equipment %s" % [id, counts.merged({"vending.glb":machines})])


# A second entrance can hide a blocked doorway from the room flood fill.
func check_room_furnishings(id: String) -> void:
	var decor := level.get_node("RoomFurnishings") as Node3D
	var obstacles := []
	var space := decor.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	query.shape = shape
	var count := 0
	var full_size := true
	for bay in decor.get_children():
		for model in bay.get_children():
			full_size = full_size and model.global_basis.get_scale().is_equal_approx(Vector3.ONE)
			var bodies := model.find_children("*","StaticBody3D",true,false)
			if bodies.is_empty():
				continue
			var body := bodies.back() as StaticBody3D
			count += 1
			var size: Vector3 = body.get_child(0).shape.size
			shape.size = size - Vector3.ONE*0.02
			query.transform = body.global_transform
			query.exclude = [body.get_rid()]
			for hit in space.intersect_shape(query,1):
				obstacles.append([model.scene_file_path.get_file(),body.global_position,hit.collider.name])
	check(count > 0 and full_size,id+" full scale furnishings "+str(count))
	check(obstacles.is_empty(),id+" furniture conflicts "+str(obstacles))


func check_doorways(preview_id := "") -> void:
	var space := player.get_world_3d().direct_space_state
	var floor_id := GameState.current_floor if preview_id.is_empty() else preview_id
	check_room_furnishings(floor_id)
	if floor_id not in ["F06", "F10"]:
		check_break_equipment(floor_id, {"F03":5,"F04":3,"F05":1,"F08":1,"F09":2}[floor_id],3 if floor_id == "F09" else -1)
	if floor_id in ["F05", "F06"]:
		var units := get_tree().get_nodes_in_group(&"hall_extinguishers")
		var conflicts := []
		for unit in units:
			var probe := PhysicsShapeQueryParameters3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(0.44, 0.72, 0.44)
			probe.shape = box
			probe.transform.origin = unit.global_position + Vector3.UP * 0.39
			for hit in space.intersect_shape(probe):
				if not unit.is_ancestor_of(hit.collider) and hit.collider != player:
					conflicts.append([unit.global_position, hit.collider.name])
		check(units.size() == (6 if floor_id == "F05" else 10) and conflicts.is_empty(), "%s hall extinguishers %d conflicts %s" % [floor_id, units.size(), conflicts])
	var query := capsule_query()
	var blocked := []
	var tested := 0
	var id := floor_id
	var locked := 0
	for frame in level.find_children("*", "Node3D", true, false):
		if frame.scene_file_path != "res://scenes/modular/door_frame.tscn":
			continue
		if frame.get_node("Door").locked:
			locked += 1
			continue
		tested += 1
		# Sweep a player-sized capsule across both approaches with steering room.
		for x: float in [1.88, 2.0, 2.12]:
			var start: Vector3 = frame.to_global(Vector3(x, 0.9, -1.2))
			var end: Vector3 = frame.to_global(Vector3(x, 0.9, 1.2))
			query.transform = Transform3D(Basis.IDENTITY, start)
			query.motion = end - start
			if not space.intersect_shape(query, 1).is_empty() or space.cast_motion(query)[0] < 1.0:
				blocked.append([start, end])
				break
	var expected := {"F03":152, "F04":108, "F05":75, "F06":71, "F08":56, "F09":94, "F10":127}
	check(tested == expected[id] and locked == int(id == "F04") and blocked.is_empty(),
		"%s doorways tested: %d, locked: %d, blocked: %s" % [id, tested, locked, blocked])


func check_panel_access(id: String, expected: int) -> void:
	var access = level.panel_access
	if id == "F05":
		for row in [1, 6, 11]:
			var cell := Vector2i(1, row)
			var entry := access.ordinary.get(level._canon(cell, "e")) as Door
			check(entry != null and not entry.locked and not entry.is_open(), "F05 service door at row %d" % row)
		check(level._kind(Vector2i(1, 12), "e") == "wall", "F05 wide link has no bypass")
	check(access.entrances.size() == expected and GameState.opened_doors[id].is_empty(), id + " separate door count")
	for door in access.entrances:
		door.interact(player)
		check(door.locked and not door.is_open() and door.get_node("NoEntry").visible, id + " panel door secured")
	var todo := [Vector2i(floori(player.position.x/4), floori(player.position.z/4))]
	var seen := {}
	var route: Array[Door] = []
	while not todo.is_empty() and route.size() < 10:
		var cell: Vector2i = todo.pop_front()
		if seen.has(cell):
			continue
		seen[cell] = true
		for side in ["n","s","e","w"]:
			var other: Vector2i = cell + level._delta(side)
			if seen.has(other) or not level._cells.has(other):
				continue
			var edge: String = level._canon_key(cell,side) if id in ["F03","F10"] else level._canon(cell,side)
			var kind: String = level._edge_kind(cell,side) if id == "F03" else (level._shell_edge.call(cell,side) if id == "F10" else level._kind(cell,side))
			if access.ordinary.has(edge) and not route.has(access.ordinary[edge]):
				route.append(access.ordinary[edge])
			elif kind != "none":
				continue
			todo.append(other)
	check(route.size() >= 10, id + " ten reachable doors before panels")
	if route.size() < 10:
		return
	for i in 9:
		route[i].interact(player)
	check(SaveManager.load_save() and GameState.opened_doors[id].size() == 9, id + " nine doors persisted")
	route[0].interact(player)
	route[0].interact(player)
	check(GameState.opened_doors[id].size() == 9 and access.entrances.all(func(d): return d.locked), id + " duplicate ignored")
	route[9].interact(player)
	check(SaveManager.load_save() and GameState.opened_doors[id].size() == 10, id + " tenth door saved")
	check(access.entrances.all(func(d): return not d.locked and not d.get_node("NoEntry").visible), id + " all panel doors released")


func open_room_doors() -> void:
	for door in level.find_children("*", "Node3D", true, false):
		if door is Door and not door.locked and not door.is_open():
			door.interact(player)
	await get_tree().create_timer(0.8).timeout
	await get_tree().physics_frame


# Sample the furnished plate with doors open. The stair climb is separate.
func check_furnished_routes() -> void:
	await open_room_doors()
	var space := player.get_world_3d().direct_space_state
	var query := capsule_query()
	var floor_id: String = GameState.current_floor
	var rooms := {}
	var marker := "FromF04"
	var target_ids := ["f05_car_tag", "f05_facilities_log", "f05_stair_plate", "S5Card"]
	if floor_id == "F04":
		marker = "FromF05"
		target_ids = ["f04_security_exits", "f04_server_log"]
		# Require a reachable sample in each floor-level tile except lifts and raised landings.
		for tile in level._cells:
			if tile not in [Vector2i(6, 2), Vector2i(-6, 50), Vector2i(0, 18), Vector2i(5, 42)]:
				rooms[tile] = str(tile)
	else:
		rooms = level._rooms
		target_ids.append_array(OPTIONAL_RECORDS)
	var missing := {}
	for room in rooms.values():
		if not room.ends_with("car") and room not in ["stair_well", "upper_landing"]:
			missing[room] = true
	const STEP := 0.2
	var arrival: Vector3 = level.find_child(marker, true, false).global_position
	var start := Vector2i(roundi(arrival.x / STEP), roundi(arrival.z / STEP))
	var targets := {}
	for id in target_ids:
		targets[id] = level.find_child(id, true, false)
	var queue: Array[Vector2i] = [start]
	var visited := {start: true}
	while not queue.is_empty():
		var point := queue.pop_back() as Vector2i
		var at := Vector3(point.x * STEP, Player.BODY_HEIGHT * 0.5 + 0.05, point.y * STEP)
		var cell := Vector2i(floori(at.x / level.CELL), floori(at.z / level.CELL))
		if not rooms.has(cell):
			continue
		query.transform = Transform3D(Basis.IDENTITY, at)
		if not space.intersect_shape(query, 1).is_empty():
			continue
		missing.erase(rooms[cell])
		var eye := Vector3(at.x, Player.EYE_HEIGHT, at.z)
		for id in targets.keys():
			var target: Node3D = targets[id]
			if target == null or eye.distance_to(target.global_position) > player.interaction_distance:
				continue
			var ray := PhysicsRayQueryParameters3D.create(eye, target.global_position)
			ray.exclude = query.exclude
			if space.intersect_ray(ray).get("collider") == target:
				if id in OPTIONAL_RECORDS:
					var facing := target.global_basis.z if target.kind == "screen" else -target.global_basis.y
					if facing.dot(eye - target.global_position) < 0.65 or eye.distance_to(target.global_position) > 1.65:
						continue
					reading_spots[id] = Vector3(at.x, 0.05, at.z)
				targets.erase(id)
		for direction: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbor := point + direction
			if not visited.has(neighbor):
				visited[neighbor] = true
				queue.append(neighbor)
	check(missing.is_empty(), floor_id + " furnished rooms and halls, unreachable: " + str(missing.keys()))
	check(targets.is_empty(), floor_id + " targets without reachable interaction point: " + str(targets.keys()))


func check_sink_sizes(id: String) -> void:
	var count := 0
	var valid := true
	for sink in level.find_children("*","Node3D",true,false):
		if sink.scene_file_path.get_file() != "sink.glb" or sink.is_queued_for_deletion():
			continue
		count += 1
		var bounds := AABB()
		for mesh: MeshInstance3D in sink.find_children("*","MeshInstance3D",true,false):
			var box := mesh.global_transform * mesh.get_aabb()
			bounds = bounds.merge(box) if bounds.has_volume() else box
		var span := Vector3(maxf(bounds.size.x,bounds.size.z),bounds.end.y,minf(bounds.size.x,bounds.size.z))
		if span.distance_to(Vector3(1.245,1.062,0.558)) > 0.01:
			print(id," sink dimensions ",span)
			valid = false
	check(count > 0 and valid,"%s sink dimensions x%d" % [id,count])


func check_restrooms(id: String) -> void:
	check_sink_sizes(id)
	var sinks := []
	var mirrors := []
	var floors := 0
	var walls := 0
	for part in level.find_children("*", "Node3D", true, false):
		match part.scene_file_path.get_file():
			"sink.glb": sinks.append(part)
			"mirror.glb": mirrors.append(part)
		if part is MeshInstance3D and part.material_override is StandardMaterial3D:
			var texture: Texture2D = part.material_override.albedo_texture
			if texture and texture.resource_path.ends_with("/white_tiles.jpg"):
				if part.global_position.y < 0.05:
					floors += 1
				else:
					walls += 1
	var valid := floors > 0 and walls > 0 and not sinks.is_empty()
	for sink in sinks:
		var target: Vector3 = sink.global_position + Vector3.UP * 1.62
		var found := false
		for mirror in mirrors:
			if mirror.global_position.distance_to(target) < 0.5:
				found = true
				mirrors.erase(mirror)
				break
		valid = valid and found
	check(valid, "%s tiled restrooms with mirrors above %d sinks" % [id, sinks.size()])


func check_indoor_lights(id: String) -> void:
	var lamps := level.find_children("*", "Light3D", true, false)
	var valid := not lamps.is_empty()
	for lamp in lamps:
		valid = valid and lamp.shadow_enabled
		if lamp is OmniLight3D:
			valid = valid and lamp.distance_fade_enabled and lamp.distance_fade_shadow >= lamp.distance_fade_begin + lamp.distance_fade_length
			if lamp.name == "CameraLedLight":
				valid = valid and lamp.omni_range < 0.25
	var panels := 0
	var halls := 0
	var fade_ok := true
	var clear := true
	for lamp in lamps:
		var panel := lamp.get_parent()
		if panel.scene_file_path != "res://scenes/modular/light_panel.tscn":
			continue
		panels += 1
		if panel.is_in_group(&"corridor_panel"):
			halls += 1
			fade_ok = fade_ok and lamp.distance_fade_begin == 24.0 and lamp.distance_fade_length == 16.0
		else:
			fade_ok = fade_ok and lamp.distance_fade_begin < 24.0
		var housing := panel.get_node_or_null("Mesh/LightPanel") as MeshInstance3D
		clear = clear and housing != null and housing.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check(fade_ok and halls > 0, "%s extended fade limited to %d corridor lights" % [id, halls])
	check(clear and panels > 0, "%s non-shadowing housings on %d ceiling panels" % [id, panels])
	check(valid, "%s shadow coverage for %d indoor lights" % [id, lamps.size()])


func check_ballasts(id: String) -> void:
	var lamps: Array = level._flicker_lights
	var sounds := level.find_children("Ballast", "AudioStreamPlayer3D", true, false)
	var valid := not lamps.is_empty() and sounds.size() == lamps.size()
	for glow in lamps:
		var sound := glow.get_parent().get_node_or_null("Ballast") as AudioStreamPlayer3D
		if not sound or not glow.is_visible_in_tree():
			valid = false
			continue
		var loop := sound.stream as AudioStreamWAV
		valid = valid and loop != null and loop.resource_path == "res://audio/f05_ignitor.wav"
		valid = valid and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and sound.bus == &"Electrical"
		valid = valid and is_equal_approx(sound.max_distance, 5.5)
	check(valid, "%s ignitor loops on %d of %d flickering fixtures" % [id, sounds.size(), lamps.size()])
	if not valid:
		return
	var camera := get_viewport().get_camera_3d()
	var original := camera.global_position
	camera.global_position = lamps[0].global_position + Vector3.DOWN * 1.5
	level._process(0.0)
	var sound: AudioStreamPlayer3D = level._ballasts[0]
	var factor: float = lamps[0].light_energy / level._flicker_energy[0]
	var synced := sound.playing and absf(sound.volume_db - lerpf(-13, -31, inverse_lerp(0.72, 1.0, factor))) < 0.01
	camera.global_position += Vector3.RIGHT * 10
	level._process(0.0)
	check(synced and not sound.playing, id + " nearby buzz follows brightness and stops at distance")
	camera.global_position = original
	level._process(0.0)


func check_ceiling_panels() -> void:
	var expected := {}
	for cell in level._rooms:
		var room: String = level._rooms[cell]
		if not room.ends_with("car") and room not in ["stair_well", "upper_landing"]:
			expected[cell] = true
	var dark := 0
	var halls := 0
	var faults := {}
	var panels := {}
	var valid := true
	for panel in level.get_children():
		if panel.scene_file_path != "res://scenes/modular/light_panel.tscn":
			continue
		var cell := Vector2i(floori(panel.position.x / level.CELL), floori(panel.position.z / level.CELL))
		var glow := panel.get_node_or_null("Glow") as OmniLight3D
		valid = valid and not panels.has(cell) and panel.get_node("Mesh").is_visible_in_tree()
		valid = valid and glow != null and glow.is_visible_in_tree()
		var room: String = level._rooms[cell]
		var buzz := panel.get_node_or_null("Ballast") as AudioStreamPlayer3D
		if room in level.BURNT_ROOMS:
			dark += 1
			valid = valid and not buzz and glow.light_energy == 0 and panel._diffuser.emission_energy_multiplier == 0
		elif buzz:
			if level._hall(room):
				halls += 1
			else:
				faults[room] = true
			buzz.update_listener(8.0)
			valid = valid and not buzz.playing
			buzz.update_listener(2.0)
			var loop := buzz.stream as AudioStreamWAV
			valid = valid and loop != null and loop.resource_path == "res://audio/f05_ignitor.wav"
			valid = valid and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_begin == 0
			valid = valid and loop.loop_end == loop.mix_rate * 4 and is_equal_approx(loop.get_length(), 4.0)
			valid = valid and buzz.playing and buzz.bus == &"Electrical" and buzz.max_distance <= 6.0
			# Test the local flicker cycle even if this fixture is beyond the camera fade.
			var previous_factor: float = panel._distance_factor
			panel.set_distance_factor(1.0)
			panel._process(panel._remaining + 0.01)
			var dim: float = glow.light_energy
			var noise := buzz.volume_db
			var emission: float = panel._diffuser.emission_energy_multiplier
			panel._process(0.7)
			valid = valid and glow.light_energy > dim and buzz.volume_db < noise and panel._diffuser.emission_energy_multiplier > emission
			panel.set_distance_factor(0.0)
			valid = valid and panel._diffuser.emission_energy_multiplier == 0 and glow.light_energy > dim
			panel.set_distance_factor(previous_factor)
		else:
			valid = valid and glow.light_energy > 0
		panels[cell] = true
	check(valid and panels == expected, "F05 ceiling panels with matching light and audio states: %d" % panels.size())


	check(dark == 7 and halls == 10 and faults.size() == 13, "F05 burnt %d, flickering halls %d, furnished rooms %d" % [dark, halls, faults.size()])


func floor_five() -> void:
	check_ceiling_panels()
	var survey: Dictionary = level.survey()
	check(survey.rooms == 55 and survey.reachable == 55, "55 connected rooms in builder graph")
	for id in ["ContinueSpawn", "FromF04"]:
		var marker := level.get_node(id) as Node3D
		player.travel_to(marker.global_transform)
		for i in 20:
			await get_tree().physics_frame
		check(player.is_on_floor() and player.position.distance_to(marker.position) < 0.12 and not player.test_move(player.global_transform, Vector3.UP * 0.05), id + " capsule settled with clearance")
	var up := level.find_child("F05UpPanel", true, false) as ElevatorPanel
	up.interact(player)
	check(up.hold_out_of_service and not FloorTransition.arriving, "condemned car inactive")
	var legacy := {"save_version":1, "completed_panels":["F05_UP_PANEL"], "activated_elevators":["F05_UP"], "last_activation_floor":"F05"}
	var file := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	check(SaveManager.load_save() and GameState.continue_floor() == "F05" and GameState.world_flags.is_empty() and GameState.is_elevator_active("F05_UP"), "legacy v1 load without flags or current floor")
	up.interact(player)
	check(not up._in_service() and not FloorTransition.arriving and up.lamp_material.emission.r > up.lamp_material.emission.g, "legacy up activation blocked and red")
	await check_furnished_routes()
	var eyes := {"f05_car_tag":Vector3(24.39,1.58,50.7), "f05_facilities_log":Vector3(1.32,1.58,29.7), "f05_stair_plate":Vector3(1.3,1.58,50.45), "S5Card":Vector3(2.8,1.58,31.15)}
	for id in eyes:
		var target := level.find_child(id, true, false) as Node3D
		var ray := PhysicsRayQueryParameters3D.create(eyes[id], target.global_position)
		var hit := player.get_world_3d().direct_space_state.intersect_ray(ray)
		check(hit.get("collider") == target and target.global_position.distance_to(eyes[id]) < player.interaction_distance, id + " interaction ray")
	var door := level.get_node("StairDoor/Door")
	door.interact(player)
	check(door.locked and not door.is_open(), "locked before card")
	var card := level.get_node("S5Card")
	card.interact(player)
	check(not card.visible and reload_flag("f05_stair_key"), "card pickup saved")
	await stairs(door)

func reload_flag(id: String) -> bool:
	GameState.reset()
	return SaveManager.load_save() and GameState.has_flag(id)

func solve_panel() -> void:
	var mounted := 0
	for item in level.get_children():
		if item.name in ["F05UpCabinet", "DownPanelCabinet"] or item.scene_file_path == "res://models/blendkit/panel.glb":
			var bounds: AABB = level._bounds_in(level, item)
			var face := 11.94 if item.name == "DownPanelCabinet" else 51.94
			if absf(bounds.end.z - face) < 0.001:
				mounted += 1
	check(mounted == 5, "F05 five electrical boxes flush with plaster")
	var panel := level.find_child("F05DownElectrical", true, false)
	panel.interact(player)
	for ui in get_tree().root.get_children():
		if ui is ElectricalPanelUI:
			await get_tree().process_frame
			ui._try_socket(ui._solution[0])
			ui._try_socket(ui._solution[2])
			check(ui._step == 1 and not GameState.is_elevator_active("F05_DOWN"), "wrong wire preserves first match")
			for i in range(1, 8):
				ui._try_socket(ui._solution[i])
			check(ui._step == 8 and GameState.is_elevator_active("F05_DOWN"), "eight wires activate down car")
			await get_tree().create_timer(1.4).timeout
			GameState.reset()
			check(SaveManager.load_save() and GameState.is_panel_complete("F05_DOWN_PANEL") and GameState.is_elevator_active("F05_DOWN"), "repaired panel and elevator persist")
			return
	check(false, "panel UI opened")

# The player can clear a doorway even when the open handle clips a desk.
func check_open_leaves() -> void:
	var furniture := {}
	for prop in level.get_children():
		if prop is Node3D and (prop.scene_file_path.begins_with("res://models/blendkit/") or prop.scene_file_path == CABINET_SCENE):
			furniture[prop] = level._bounds_in(level, prop)
	var hits := []
	var tested := 0
	for leaf in level.find_children("Door", "Node3D", true, false):
		if leaf.get_parent().scene_file_path != "res://scenes/modular/door_frame.tscn":
			continue
		tested += 1
		var bounds: AABB = level._bounds_in(level, leaf)
		for prop in furniture:
			if bounds.intersects(furniture[prop]):
				hits.append([leaf.global_position, prop.name])
	check(tested == 75 and not furniture.is_empty() and hits.is_empty(), "F05 open doors overlapping furniture: " + str(hits))


func stairs(door: Node) -> void:
	door.interact(player)
	check(door.is_open() and reload_flag("f05_stair_unlocked"), "stair unlock saved")


	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(2, 0.02, 50.3)))
	await get_tree().create_timer(0.9).timeout
	check_open_leaves()
	check_doorways()
	check_indoor_lights(GameState.current_floor)
	check_restrooms(GameState.current_floor)
	player.set_physics_process(false)
	await shot("01_entrance", Vector3(1.7, 1.24, 53.8))
	await walk(2, 53.14)
	await walk(0.94, 53.14)
	await shot("07_upper_landing_underside", Vector3(2.96, 3.23, 52.38))
	await shot("02_first_flight", Vector3(0.94, 1.98, 57))
	await walk(0.94, 55.2)
	check(player.test_move(player.global_transform, Vector3.RIGHT), "lower flight guard")
	await walk(0.94, 57.65)
	check(player.is_on_floor() and absf(player.position.y - 1.7) < 0.08, "mid landing support")
	await shot("03_intermediate_landing", Vector3(2.8, 3.35, 54.8))
	await walk(2.96, 57.65)
	await shot("04_upper_flight", Vector3(2.96, 4.0, 53.2))
	await walk(2.96, 55.35)
	check(player.test_move(player.global_transform, Vector3.LEFT), "upper flight guard")
	await walk(2.96, 53.83)
	check(player.position.y > 3.2 and player.is_on_floor(), "upper landing support")
	await shot("05_fire_door", Vector3(2.96, 4.48, 52.4))
	await shot("06_looking_down", Vector3(2.45, 2.45, 57.5))
	check(player.test_move(player.global_transform, Vector3.LEFT * 1.2), "landing guard")
	await stair_trip("Floor6Door", "F06", "FromStair")
	check_outlets("F06")
	await check_window_rain("F06")
	await check_record_access()
	var stocked := 0
	for shelf in level.find_children("*", "Node3D", true, false):
		if shelf.scene_file_path != "res://models/blendkit/shelf.glb":
			continue
		var stock := shelf.get_node_or_null("ShelfStock") as MeshInstance3D
		if stock and stock.mesh and stock.mesh.get_surface_count() == 1:
			var bounds := stock.get_aabb()
			if bounds.position.y >= 0.586 and bounds.end.y < 2.0 and absf(bounds.position.x) < 0.54 and bounds.end.x < 0.54 and bounds.position.z > -0.15 and bounds.end.z < 0.148:
				stocked += 1
	check(stocked == 19, "F06 stocked shelves inside board edges %d" % stocked)
	await open_room_doors()
	check_doorways()
	check_indoor_lights(GameState.current_floor)
	check_restrooms(GameState.current_floor)
	level._car_doors[Vector2i(5,0)].force_open()
	await get_tree().create_timer(0.9).timeout
	check_six_routes()
	var counts := {}
	var racks_ok := true
	for item in level.find_children("*", "Node3D", true, false):
		var model := item.scene_file_path.get_file()
		if model in ["server_rack.glb", "toilet.glb", "sink.glb", "mirror.glb"]:
			counts[model] = counts.get(model, 0) + 1
		if model == "server_rack.glb":
			var bounds: AABB = level._world_bounds(item)
			racks_ok = racks_ok and item.scale.is_equal_approx(Vector3.ONE) and absf(bounds.position.y) < 0.01 and absf(bounds.size.y - 2.058) < 0.01
	check(counts.get("server_rack.glb") == 16 and racks_ok, "F06 full scale grounded server banks")
	for model in ["toilet.glb", "sink.glb", "mirror.glb"]:
		check(counts.get(model) == 4, "F06 four " + model)
	check(level.find_children("WcSymbol", "Node3D", true, false).size() == 4, "F06 restroom signs")
	check_office_power(true)
	var board := level.get_node("TransferBoard")
	var old_pose := player.global_transform
	player.set_physics_process(false)
	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(26, 0, 13.7)))
	await get_tree().physics_frame
	for i in [0, 1, 2, 3, 4, 5]:
		player._camera.look_at(board.keys[i].global_position)
		player._interaction_ray.force_raycast_update()
		await get_tree().process_frame
		await get_tree().process_frame
		check(board.reticle.visible and board.focused == i and board.faces[i].emission_enabled, "F06 reticle and focus %d" % i)
		var key := player._interaction_ray.get_collider()
		check(key != null and key.get_parent() == board and key.index == i, "F06 player ray key %d" % i)
	player._camera.look_at(board.keys[0].global_position)
	player._try_interact()
	check(board.mask == 2 and board.click.stream != null and board.click.bus == &"SFX", "F06 player toggles A")
	await get_tree().create_timer(0.2).timeout
	check(board.rockers[0].rotation.x > 0 and board.rockers[1].rotation.x < 0, "F06 rocker positions")
	player.travel_to(old_pose)
	player.set_physics_process(true)
	await get_tree().process_frame
	await get_tree().process_frame
	check(board.mask == 3 and not board.reticle.visible, "F06 leaving cancels preview")
	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(26, 0, 13.7)))
	var valid := []
	for bits in 16:
		if board.demand(bits) <= 6 and (bits & 10) == 10:
			valid.append(bits)
	check(valid == [10], "F06 unique load")
	board.press(3)
	check(board.mask == 3 and board.meter.text.contains("OVERLOAD"), "F06 overload rejected")
	await get_tree().create_timer(2.1).timeout
	check(board.mask == 3 and not board.meter.text.contains("OVERLOAD"), "F06 overload cleared")
	board.press(5)
	check(not board.solved and board.meter.text.contains("REQUIRED"), "F06 incomplete rejected")
	board.press(0)
	board.press(4)
	check(board.mask == 3, "F06 reset")
	board.press(0)
	board.press(3)
	board.press(5)
	check(not board.solved and board.meter.text.contains("R25"), "F06 transfer requires auxiliaries")
	var aux := level.get_node("Auxiliary")
	for key in aux.controls:
		var eye: Vector3 = key.global_position + key.global_basis.z * 1.5
		eye.y = Player.EYE_HEIGHT
		var ray := PhysicsRayQueryParameters3D.create(eye, key.global_position, player.collision_mask, [player.get_rid()])
		check(player.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == key, "F06 auxiliary key sightline %d" % key.index)
		if key.index < 2:
			for side in [-1,1]:
				ray.to = key.global_position + key.global_basis.x * side * 0.27
				check(player.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == key, "F06 CRT off-centre aim %d" % key.index)
	aux.activate(3)
	var landing = level.get_node("SealedLanding")
	check(not landing._open, "F06 shaft closed before first record")
	aux.activate(1)
	check(landing._open and landing._close_timer.is_stopped(), "F06 relay alone reveals shaft")
	check(landing.get_node("DoorImpact").playing and landing.get_node("ShaftAir").playing, "F06 opening and shaft sounds")
	await get_tree().create_timer(1.13).timeout
	check(level.shaft_lamps.size() == 3 and level.shaft_lamps.all(func(l): return not l.visible), "F06 three hall panels dip")
	await get_tree().create_timer(0.45).timeout
	check(level.shaft_lamps.all(func(l): return l.visible), "F06 hall panels recover")
	var threshold := PhysicsRayQueryParameters3D.create(Vector3(22,1,51),Vector3(22,1,53),player.collision_mask,[player.get_rid()])
	check(player.get_world_3d().direct_space_state.intersect_ray(threshold).get("collider") == landing, "F06 shaft threshold blocks entry")
	aux.activate(3)
	check(not GameState.has_flag("f06_exhaust"), "F06 both records required")
	aux.activate(0)
	aux.activate(4)
	check(not GameState.has_flag("f06_pump"), "F06 pump blocked before exhaust")
	aux.activate(3)
	aux.activate(2)
	check(SaveManager.load_save() and GameState.has_flag("f06_exhaust") and not GameState.has_flag("f06_interlock"), "F06 wrong order keeps saved step")
	aux.activate(4)
	aux.activate(2)
	check(GameState.has_flag("f06_interlock") and board.meter.text.contains("READY"), "F06 auxiliary start")
	board.press(5)
	check(board.solved and SaveManager.load_save() and GameState.is_panel_complete("F06_UP_PANEL") and GameState.is_elevator_active("F06_UP") and not FloorTransition.arriving, "F06 transfer persists")
	check_office_power(false)
	await check_seven()
	# Simulate a pre-auxiliary solved save without the five new flags.
	var legacy := GameState.to_dictionary().duplicate(true)
	legacy.world_flags = ["f05_stair_key", "f05_stair_unlocked"]
	GameState.apply_dictionary(legacy)
	await FloorTransition.go_to("F06", "ContinueSpawn")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	check_office_power(false)
	check(level.get_node("Auxiliary").completed and level.get_node("TransferBoard").solved, "F06 previous solves stay valid")
	check(level.get_node("SealedLanding")._open, "F06 restored shaft remains open")
	check(level.get_node("SealedLanding/ShaftAir").playing and not level.has_node("SealedLanding/DoorImpact"), "F06 restore ambience without impact")
	await get_tree().physics_frame
	await stair_trip("Floor5Door", "F05", "FromF06Stair")
	player.set_physics_process(false)
	await walk(2.96, 57.65)
	await walk(0.94, 57.65)
	await walk(0.94, 53.14)
	await walk(2, 53.14)
	var exit_door := level.get_node("StairDoor/Door") as Door
	var eye := player.global_position + Vector3.UP * Player.EYE_HEIGHT
	var ray := PhysicsRayQueryParameters3D.create(eye, eye + Vector3.FORWARD * player.interaction_distance, player.collision_mask, [player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(ray)
	check(not exit_door.is_open() and not exit_door.locked and hit.get("collider") == exit_door, "S5 closed and reachable from stairs")
	exit_door.interact(player)
	await get_tree().create_timer(0.7).timeout
	await walk(2, 50.5)
	check(player.is_on_floor() and absf(player.position.y) < 0.08, "back to vestibule")
	player.set_physics_process(true)

func stair_trip(door: String, id: String, marker: String) -> void:
	var eye := player.global_position + Vector3.UP * Player.EYE_HEIGHT
	var target := level.get_node(door) as Node3D
	var ray := PhysicsRayQueryParameters3D.create(eye, target.global_position, player.collision_mask, [player.get_rid()])
	check(eye.distance_to(target.global_position) < player.interaction_distance and player.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == target, "visible stair interaction " + door)
	target.interact(player)
	check(FloorTransition.arriving, "start stair trip to " + id)
	var deadline := Time.get_ticks_msec() + 45000
	while FloorTransition.arriving and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	if FloorTransition.arriving or get_tree().current_scene.scene_file_path != FloorRegistry.scene_path(id):
		push_error("Stair trip failed " + id)
		get_tree().quit(3)
		return
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	for i in 8:
		await get_tree().physics_frame
	check(player.is_on_floor() and player.position.distance_to(level.get_node(marker).position) < 0.13 and not player.is_input_suspended(), id + " safe stair arrival")
	check(SaveManager.load_save() and GameState.continue_floor() == id and GameState.has_flag("f05_stair_unlocked") and Atmosphere.active_floor == id, id + " stair persistence and audio")


func check_office_power(powered: bool) -> void:
	var valid := true
	var offices := 0
	for panel in level.get_children():
		if panel.scene_file_path != "res://scenes/modular/light_panel.tscn":
			continue
		var glow := panel.get_node("Glow") as OmniLight3D
		var office: bool = glow in level.office_lights
		if office:
			offices += 1
		var lit := false
		for mesh: MeshInstance3D in panel.find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				var mat := mesh.get_active_material(i) as StandardMaterial3D
				if mat and mat.emission_enabled:
					lit = true
		var expected: bool = powered or (not office and glow not in level.hall_cutoff)
		valid = valid and lit == expected and (glow.light_energy > 0) == expected
	check(valid and offices == 43 and level.hall_cutoff.size() == 32, "F06 office lights and diffusers %d powered %s" % [offices, powered])


func check_seven() -> void:
	await ride_seven("F06_UP", "F07", "FromF06")
	check_sink_sizes("F07")
	check_room_furnishings("F07")
	check_break_equipment("F07", 2)
	await check_window_rain("F07")
	var route = level.visits
	check(not GameState.is_elevator_active("F07_UP"), "F07 records lift held before return")
	check(route.stage == 0 and route.selected == [1,2,5] and not route.doors.INTERVIEW.locked and route.doors.OBSERVATION.locked, "F07 initial desk routing")
	for id in ["A","B","C","issue","witness","return","guide"]:
		var screen: Label3D = route.pads[id]
		var eye := screen.global_position + screen.global_basis.z * 1.9
		eye.y = 1.65
		for side in [-1,1]:
			var aim: Vector3 = screen.global_position + screen.global_basis.x * side * 0.27
			var query := PhysicsRayQueryParameters3D.create(eye,aim)
			var result := player.get_world_3d().direct_space_state.intersect_ray(query)
			check(result.get("collider") == screen.get_parent(),"F07 off-centre aim " + id)
	for mask in 8:
		for i in 3:
			var target := 2*i + ((mask >> i) & 1)
			if route.selected[i] != target:
				route.pads["ABC"[i]].get_parent().interact(player)
			check(not route.doors[route.ROOMS[target]].locked and route.doors[route.ROOMS[target ^ 1]].locked, "F07 routing %d desk %d" % [mask,i])
		for key in route.doors:
			check(route.restrictions[key].visible == route.doors[key].locked, "F07 restriction %d %s" % [mask,key])
	route.complete(1)
	check(route.stage == 0 and route.doors.AB.locked and route.doors.BC.locked, "F07 no signature without badge")
	for i in 3:
		if route.selected[i] != route.CORRECT[i]:
			route.select_room(i)
		var pad = route.pads[["issue","witness","return"][i]]
		var at: Vector3 = pad.global_position + pad.global_basis.z * 1.65
		at.y = 1.65
		var ray := PhysicsRayQueryParameters3D.create(at, pad.global_position - pad.global_basis.z * 0.06)
		var reader = player.get_world_3d().direct_space_state.intersect_ray(ray).get("collider")
		check(reader != null and reader.has_method("interact"), "F07 reader in reach %d" % i)
		reader.interact(player)
		reader.interact(player)
		check(route.stage == i+1 and SaveManager.load_save() and GameState.has_flag(route.FLAGS[i]), "F07 idempotent and saved step %d" % i)
		if i == 2:
			var calls = level.get_node("ReceptionCalls")
			check(calls.active == calls.phones[1] and calls.playing and calls.waiting_for_lobby and not calls.prompt.visible, "F07 distant closing call")
			var landing = level._car_doors[Vector2i(2,0)]
			landing.call_here()
			check(landing.call_locked and not landing._open and not GameState.is_elevator_active("F07_UP"), "F07 pass alone cannot call records lift")
			var restored = load("res://scenes/floors/floor_07.tscn").instantiate()
			add_child(restored)
			check(restored.get_node("ReceptionCalls").closing_call and restored._car_doors[Vector2i(2,0)].call_locked, "F07 pending line restored")
			restored.free()
			player.set_physics_process(false)
			player.global_position = calls.active.global_position + Vector3(0,-0.75,0.8)
			calls._process(0.0)
			var answer := InputEventKey.new()
			answer.keycode = KEY_E
			answer.pressed = true
			calls._input(answer)
			check(calls.answered and calls.max_distance == 6 and calls.stream.resource_path.ends_with("out_of_service_europe_105771.mp3"), "F07 answer closing call")
			check(not landing.call_locked and GameState.is_elevator_active("F07_UP") and SaveManager.load_save() and GameState.has_flag("f07_line02"), "F07 answered line unlocks records and saves")
			var panels: Array = level.changes.filter(func(change): return change[0] == 3)
			await get_tree().create_timer(2.0).timeout
			check(panels.any(func(c): return c[1].visible) and panels.any(func(c): return not c[1].visible), "F07 staged blackout")
			await get_tree().create_timer(3.0).timeout
			check(not level.closing and panels.all(func(c): return not c[1].visible), "F07 blackout complete")
		await FloorTransition.go_to("F07","ContinueSpawn")
		level = get_tree().current_scene
		player = get_tree().get_first_node_in_group("player")
		route = level.visits
		check(route.stage == i+1 and route.doors.OBSERVATION.locked == (i == 0), "F07 restored step %d" % i)
	for key in ["RC","RB"]:
		var normal: Vector3 = route.labels[key].global_basis.z
		var point: Vector3 = route.labels[key].global_position
		point.y = 0.05
		player.global_position = point + normal
		route.doors[key].interact(player)
		check(route.doors[key].locked, "F07 lobby cannot bypass "+key)
		player.global_position = point - normal
		route.doors[key].interact(player)
		check(not route.doors[key].locked and GameState.has_flag("f07_"+key), "F07 wing release "+key)
	check(not level.closing and not level.get_node("ReceptionCalls").closing_call, "F07 no closing replay")
	check(GameState.is_elevator_active("F07_UP") and route.screens[1].text == "ACTIVE USERS: 1" and route.screens[2].text == "VISITORS: 0", "F07 final display and release")
	await ride_seven("F07_UP","F08","FromF07")
	check(not GameState.is_elevator_active("F08_UP"), "F08 onward lift held")
	level.job._body("R16")
	level.job._body("317-C")
	check(SaveManager.load_save() and GameState.current_floor == "F08", "F08 saved floor")
	await FloorTransition.go_to("F08","ContinueSpawn")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	check(level.job.held == "317-C" and level.job.slip, "F08 Continue restores job")
	level.job._body("317-R")
	check(level.job._body("R20").contains("LIFT READY") and GameState.is_elevator_active("F08_UP"), "F08 filing releases Personnel")
	await ride_seven("F08_UP","F09","FromF08")
	await check_personnel()
	await FloorTransition.go_to("F09","ContinueSpawn")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	check(not level.review.ring.playing and not level.review._pending() and level.review.report().contains("CLEARANCE GRANTED"), "F09 completed call stays silent")
	await ride_seven("F09_UP","F10","FromF09")
	check_panel_access("F10",7)
	var logbook = level.match_log
	for id in logbook.NOTICES:
		var at: Vector3 = logbook.pads[id].position
		check(level._rooms.get(Vector2i(floori(at.x/4),floori(at.z/4))) == id and is_equal_approx(at.y,1.89),"F10 notice "+id)
	check(GameState.is_elevator_active("F10_DOWN") and not GameState.is_elevator_active("F10_UP"),"F10 return and conference locks")
	check(logbook.submit().contains("R42"),"F10 requires records")
	for station in ["R25","R42","R44","R46","R46","R46"]:
		logbook.pads[station].interact(player)
		await close_personnel_notice()
	check(logbook.submit().contains("CHANGE OF ENDS"),"F10 wrong winner")
	logbook.pads.R43.interact(player)
	logbook.pads.confirm.interact(player)
	check(StoryReader.is_open() and logbook.submit_label.text.contains("RECEIPT"),"F10 button shows receipt")
	await close_personnel_notice()
	check(logbook.submit().contains("WINNER") and SaveManager.load_save() and GameState.has_flag("f10_result"),"F10 result saved")
	await FloorTransition.go_to("F10","ContinueSpawn")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	check(level.panel_access.entrances.all(func(d): return not d.locked),"F10 courts restored")
	check(level.match_log.labels.R43.text.contains("FINAL"),"F10 restored")
	await ride_seven("F10_DOWN","F09","FromF10")
	await ride_seven("F09_DOWN","F08","FromF09")
	check(level.job.closed and not level._car_doors[Vector2i(19,8)].call_locked, "F08 old closed job enables return trip")
	await ride_seven("F08_DOWN","F07","FromF08")
	await ride_seven("F07_DOWN","F06","FromF07")


func close_personnel_notice() -> void:
	for node in get_tree().root.get_children():
		if node is StoryReader:
			node._close()
	await get_tree().process_frame


func check_personnel() -> void:
	var review = level.review
	check(review.down.call_locked and review.up.call_locked and review.pads.size() == 6, "F09 initial locks and clues")
	check(review.submit().contains("R16"), "F09 requires badge")
	review.pads.R16.interact(player)
	check(not review.down.call_locked and GameState.is_elevator_active("F09_DOWN"), "F09 badge releases return lift")
	await close_personnel_notice()
	review.read("R49")
	var form = review.get_child(review.get_child_count()-1)
	for i in 3:
		form._step(i,1)
	form._confirm()
	check(form.status.text.contains("Room"), "F09 reject wrong room")
	form._step(0,1)
	form._confirm()
	check(form.status.text.contains("seat"), "F09 reject subject")
	form._step(1,1)
	form._step(2,1)
	form._confirm()
	check(form.status.text.contains("Badge"), "F09 reject wrong witness")
	form._step(2,-1)
	form._confirm()
	await get_tree().process_frame
	await get_tree().process_frame
	check(StoryReader.is_open() and review.ring.playing and review._pending(), "F09 confirmed and ringing")
	await close_personnel_notice()
	check(SaveManager.load_save() and GameState.current_floor == "F09", "F09 Continue floor")
	await FloorTransition.go_to("F09","ContinueSpawn")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	review = level.review
	check(review.ring.playing and not review.down.call_locked, "F09 restore pending call and badge")
	player.global_position = review.phone.global_position + Vector3(0,-0.75,0.8)
	var answer := InputEventKey.new()
	answer.keycode = KEY_E
	answer.pressed = true
	review._input(answer)
	check(SaveManager.load_save() and GameState.has_flag("f09_answered") and not review.up.call_locked, "F09 clearance saved, 10 ready")
	await close_personnel_notice()


func ride_seven(car: String, destination: String, marker: String) -> void:
	for node in level.find_children("*","StaticBody3D",true,false):
		if node is ElevatorPanel and node.elevator_id == car:
			node.interact(player)
			break
	check(FloorTransition.arriving, car + " started")
	var deadline := Time.get_ticks_msec() + 45000
	while FloorTransition.arriving and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	check(not FloorTransition.arriving and GameState.current_floor == destination and player.position.distance_to(level.get_node(marker).position) < 0.15, car + " safe arrival")


func check_record_access() -> void:
	var calls = level.get_node("OfficeCalls")
	var origin := player.global_transform
	var physics := player.is_physics_processing()
	player.set_physics_process(false)
	check(level.record_doors.size() == 3, "F06 includes Audit entrance")
	for door in level.record_doors:
		door.interact(player)
		check(door.locked and not door.is_open() and door.get_node("RoomSign/NoEntry").visible, "F06 record entrance locked")
	for phone in calls.phones:
		var at: Vector3 = phone.global_position + phone.global_basis.z * 0.8 - phone.global_basis.x * 0.24
		at.y = 0.05
		player.global_position = at
		calls._process(0.0)
		check(calls.active == phone and calls.playing and calls.prompt.visible, "F06 guaranteed call at desk")
	check(level.record_doors.all(func(d): return d.locked), "F06 ringing alone does not grant access")
	var answer := InputEventKey.new()
	answer.keycode = KEY_E
	answer.pressed = true
	calls._input(answer)
	check(calls.answered and SaveManager.load_save() and GameState.has_flag("f06_call_answered"), "F06 answer saved")
	for door in level.record_doors:
		check(not door.locked and not door.get_node("RoomSign/NoEntry").visible, "F06 record access granted")
	player.global_transform = origin
	player.set_physics_process(physics)
	await get_tree().physics_frame


func check_archive_job() -> void:
	var job = level.job
	check(job.pads.size() == 11, "F08 archive stations")
	for id in job.pads:
		var pad: Node3D = job.pads[id]
		var eye := pad.global_position + (Vector3.BACK if id == "R16" else pad.global_basis.z.normalized())*1.3
		eye.y = 1.60
		var ray := PhysicsRayQueryParameters3D.create(eye,pad.global_position,1,[player.get_rid()])
		var hit := pad.get_world_3d().direct_space_state.intersect_ray(ray)
		check(hit.get("collider") == pad, "F08 interaction sightline " + id)
	job._body("371-R")
	check(job._body("R20").contains("SLIP") and job.held == "371-R", "F08 folder before slip")
	job._body("R16")
	check(job._body("R20").contains("JOB NUMBER") and job.held == "", "F08 reject wrong number")
	job._body("317-A")
	check(job._body("R20").contains("PRINT TIME") and not job.closed, "F08 reject original")
	check(not GameState.session_started, "F08 isolated preview")
	job._body("317-B")
	check(job._body("R20").contains("PRINT TIME"), "F08 decoy time")
	job._body("317-C")
	check(job._body("R20").contains("SIGNATURE"), "F08 decoy signature")
	GameState.begin_session()
	for id in ["317-B","317-C","713-R","317-A","371-R","317-R"]:
		job._body(id)
		GameState.reset()
		check(SaveManager.load_save(), "F08 reload " + id)
		GameState.begin_session()
		job.restore()
		check(job.slip and job.held == id and not job.folders[id].visible, "F08 restore " + id)
	var fx = level.archive_fx
	check(not fx.printing and not job.copy.visible, "F08 no print on rejection")
	check(job._body("R20").contains("FILE CLOSED"), "F08 submit")
	check(fx.printing and job.copy.visible and fx.stacks.size() == 4 and fx.sounds.size() == 4, "F08 print and sound sources")
	await get_tree().create_timer(0.23).timeout
	check(fx.lamps.any(func(lamp): return lamp.light_energy < 1.0), "F08 light pulse")
	await get_tree().create_timer(1.2).timeout
	check(not fx.printing and fx.lamps.all(func(lamp): return is_equal_approx(lamp.light_energy,1.05)), "F08 restored lights")
	GameState.reset()
	check(SaveManager.load_save(), "F08 reload closure")
	GameState.begin_session()
	job.restore()
	check(job.closed and job.held == "" and job._body("R20").contains("LIFT READY"), "F08 persistent closure")
	check(job.copy.visible and job._body("R16").contains("WITNESS REQUIRED") and not fx.printing, "F08 copy survives without replay")
	SaveManager.erase()
	GameState.reset()
	GameState.session_started = false


func check_ten_preview() -> void:
	level = load("res://scenes/floors/floor_10.tscn").instantiate()
	add_child(level)
	check_sink_sizes("F10")
	player = get_tree().get_first_node_in_group("player")
	check(level.room_names.size() == 65 and level._door_frames.size() == 127 and level._car_doors.size() == 2, "F10 layout")
	check(not FloorRegistry.scene_path("F10").is_empty(), "F10 registered")
	var washers := {"R04":0,"R52":0}
	for washer in get_tree().get_nodes_in_group("laundry_washer"):
		var cell := Vector2i(washer.global_position.x/4,washer.global_position.z/4)
		var room: String = level._rooms[cell]
		washers[room] = washers.get(room,0)+1
		var bounds: AABB = washer.global_transform.orthonormalized().affine_inverse() * level._world_bounds(washer)
		check(bounds.size.distance_to(Vector3(0.75,1.0625,0.6875)) < 0.001 and absf(bounds.position.y) < 0.001,"F10 washer " + room)
	check(washers == {"R04":4,"R52":4},"F10 laundry rows %s" % [washers])
	var weights := 0
	for rack in get_tree().get_nodes_in_group("dumbbell_rack"):
		var fitted: bool = rack.multimesh.instance_count == 12
		for i in rack.multimesh.instance_count:
			var box: AABB = level.furniture.dumbbell_transform(i) * rack.multimesh.mesh.get_aabb()
			var shelf := 0.3825 + floori(i/4.0)*0.37
			fitted = fitted and absf(box.position.y-shelf) < 0.001 and absf(box.size.y-0.22) < 0.001
			fitted = fitted and box.position.x > -1.075 and box.end.x < 1.075 and box.end.z < 0.215
		check(fitted,"F10 dumbbell shelf fit")
		weights += rack.multimesh.instance_count
	check(weights == 72 and get_tree().get_nodes_in_group("bench_press").size() == 3, "F10 gym weights %d and three presses" % weights)
	var mats := get_tree().get_nodes_in_group("exercise_mat")
	var correct_size := mats.size() == 41
	for mat in mats:
		var size: Vector3 = mat.get_aabb().size
		correct_size = correct_size and size.is_equal_approx(Vector3(0.64,0.04,1.86))
	# Mats have no physics collider. Compare their actual world bounds with furniture.
	var mat_conflicts := []
	for prop in level.find_children("*","Node3D",true,false):
		if not prop.scene_file_path.contains("blendkit/"):
			continue
		var bounds: AABB = level._world_bounds(prop)
		if bounds.position.y > 0.05:
			continue
		for mat in mats:
			var mat_box: AABB = mat.global_transform * mat.get_aabb()
			if mat_box.intersects(bounds):
				mat_conflicts.append([prop.scene_file_path.get_file(),mat_box.get_center()])
	check(mat_conflicts.is_empty(),"F10 mat overlaps "+str(mat_conflicts))
	check(correct_size, "F10 exercise mats 186 x 64 x 4 cm, count %d" % mats.size())
	check(level.furniture.fitted.size() == 65, "F10 all rooms furnished")
	check(get_tree().get_nodes_in_group("ping_pong").size() == 2 and get_tree().get_nodes_in_group("pool_table").size() == 2, "F10 games")
	var variants := {}
	var machines := get_tree().get_nodes_in_group("arcade_cabinet")
	for machine in machines:
		variants[machine.get_child(0).mesh] = true
	check(machines.size() == 40 and variants.size() == 6, "F10 arcade cabinets %d variants %d" % [machines.size(),variants.size()])
	check(get_tree().get_nodes_in_group("shower_set").size() == 12 and get_tree().get_nodes_in_group("shower_bench").size() == 4, "F10 showers and benches")
	var tiled := {}
	for sheet in level.get_children():
		if sheet is MeshInstance3D and sheet.mesh is QuadMesh and sheet.material_override is StandardMaterial3D and sheet.material_override.albedo_texture == level.WC_FINISH.TILE:
			if sheet.global_basis.z.y > 0.99:
				tiled[Vector2i(sheet.position.x/4,sheet.position.z/4)] = true
	for cell in level._rooms:
		if level._rooms[cell] in ["R06","R07","R10","R11","R51","R61"]:
			check(tiled.has(cell), "F10 washroom tiles " + str(cell))
	for entry in [[Vector2i(10,1),"w","HOMEM"],[Vector2i(22,2),"s","MULHER"],[Vector2i(12,1),"n","HOMEM"],[Vector2i(19,1),"n","MULHER"],[Vector2i(3,18),"s","HOMEM"],[Vector2i(23,18),"s","MULHER"]]:
		var frame: Node3D = level._door_frames[level._canon_key(entry[0],entry[1])]
		var mount := frame.get_node_or_null("Door/WcSymbol") as Node3D
		check(mount != null and mount.global_basis.z.dot(level._edge_dir(entry[1])) > 0.99 and level._find_plate(mount,entry[2]).visible, "F10 exterior washroom sign " + entry[2])
	var rows := [0,0,0,0]
	for shower in get_tree().get_nodes_in_group("shower_set"):
		var bounds: AABB = level._world_bounds(shower)
		var east := bounds.get_center().x > 64
		var side := bounds.get_center().z > 8
		rows[(2 if east else 0) + int(side)] += 1
		var depth := bounds.position.z
		if side:
			depth = bounds.position.x - 84 if east else 44 - bounds.end.x
		check(absf(depth-0.21) < 0.01 and bounds.end.y > 2.1, "F10 shower mounted " + str(shower.global_position))
	check(rows == [4,2,4,2], "F10 shower layout %s" % [rows])
	check_break_equipment("F10",6,6,5)
	var equipment := {
		"electrical_wall_panel.glb":4,"electrical_control_panel.glb":3,"cleaning_station.tscn":2,
		"aid_cabinet_1k.glb":2,"aid_green_1k.glb":1,"med_trolley_1k.glb":1,"wheelchair_1k.glb":1,"aid_bag_1k.glb":1,"foosball_1k.glb":4,"cybex_710t.glb":21,"x4000.glb":15,"dartboard_1k.glb":12,"paddle_1k.glb":4,"pool_cue_1k.glb":10,"blue_wolf_1k.glb":2,"ladder.glb":2
	}
	var workstations := {"R09":0,"R16":0}
	var rack_count := 0
	for model in level.find_children("*","Node3D",true,false):
		var asset_name: String = model.scene_file_path.get_file()
		if asset_name == "crt.glb":
			var room_id: String = level._rooms.get(Vector2i(floori(model.global_position.x/4),floori(model.global_position.z/4)),"")
			if workstations.has(room_id):
				workstations[room_id] += 1
		if asset_name == "dartboard_1k.glb":
			var centre: Vector3 = model.global_position
			var cell := Vector2i(floori(centre.x/4),floori(centre.z/4))
			check(level._rooms.get(cell) == "R47" and is_equal_approx(centre.y,1.73),"F10 dartboard "+str(centre))
		if asset_name == "x4000.glb":
			var bike_bounds: AABB = level._world_bounds(model)
			var bike_cell := Vector2i(floori(model.global_position.x/4),floori(model.global_position.z/4))
			check(level._rooms.get(bike_cell) == "R20" and absf(bike_bounds.position.y)<0.001 and absf(bike_bounds.size.y-1.306)<0.01,"F10 X4000 "+str(model.global_position))
		if asset_name == "cybex_710t.glb":
			var centre: Vector3 = model.global_position
			var wall: Vector3 = centre-model.global_basis.z*1.20
			var bay := Vector2i(floori(centre.x/4),floori(centre.z/4))
			var edge := "s" if wall.z < centre.z else "n"
			check(level._rooms.get(bay) == "R19" and level._shell_edge.call(bay,edge) == "wall" and is_equal_approx(wall.z,snappedf(wall.z,4.0)), "F10 Cybex against wall "+str(centre))
		if equipment.has(asset_name):
			equipment[asset_name] -= 1
		if model.scene_file_path != "res://models/blendkit/server_rack.glb":
			continue
		rack_count += 1
		var dims: Vector3 = level._world_bounds(model).size
		var rack_size := Vector3(maxf(dims.x,dims.z),dims.y,minf(dims.x,dims.z))
		check(rack_size.distance_to(Vector3(2.309,2.058,0.662)) < 0.005,"F10 rack %s size %s" % [model.position,rack_size])
	check(workstations == {"R09":3,"R16":2},"F10 workstations "+str(workstations))
	check(rack_count == 12,"F10 server count %d" % rack_count)
	for asset in equipment:
		check(equipment[asset] == 0,"F10 count "+asset)
	for unit in get_tree().get_nodes_in_group("medical_cabinet"):
		var bounds: AABB = level._world_bounds(unit)
		check(absf(bounds.position.x-0.10)<0.001 and absf(bounds.size.y-0.711)<0.002,"F10 flush double-size first aid cabinet")
	for group in ["medical_cart","privacy_screen"]:
		var item := get_tree().get_first_node_in_group(group)
		var height: float = 1.2 if group == "medical_cart" else 2.0
		check(item != null and absf(level._world_bounds(item).size.y-height)<0.002,"F10 height "+group)
	var furnishings := {"privacy_screen":2,"detergent_shelf":3,"office_bookcase":5,"pool_ball":14,"table_net":2,"cue_rack":2,"award_cup":9,"round_table":9,"service_fridge":3}
	for group in furnishings:
		check(get_tree().get_nodes_in_group(group).size() == furnishings[group],"F10 "+group)
	await get_tree().physics_frame
	await open_room_doors()
	for doors in level._car_doors.values():
		doors.force_open()
	await get_tree().create_timer(1.0).timeout
	await get_tree().physics_frame
	check_doorways("F10")
	# As on F09, close the cubicle leaves before sampling the cell centres.
	var stalls := [0,0,0,0]
	var sinks := [0,0,0,0]
	var mirrors := [0,0,0,0]
	for node in level.get_children():
		if not node is Node3D:
			continue
		var cell := Vector2i(floori(node.position.x/4),floori(node.position.z/4))
		var side := ["R07","R10","R51","R61"].find(level._rooms.get(cell))
		if side < 0:
			continue
		if node is Door and node.is_open():
			node.interact(player)
			stalls[side] += 1
		elif node.scene_file_path == level.SINK.resource_path:
			sinks[side] += 1
		elif node.get_child_count() > 0 and node.get_child(0).scene_file_path == level.MIRROR.resource_path:
			mirrors[side] += 1
	await get_tree().create_timer(0.6).timeout
	await get_tree().physics_frame
	check(stalls == [5,5,5,5] and sinks == [4,4,4,4] and mirrors == sinks, "F10 stalls %s sinks %s mirrors %s" % [stalls,sinks,mirrors])
	for node in level.get_children():
		if node is Door:
			check(not node.is_open(), "F10 stall closed")
	# R01 has a central aisle between the two screens, off the 4 m grid.
	var reached := reachable_cells(Vector2i(0,8), {
		Vector4i(0,1,0,0): [Vector3(4,0.9,6), Vector3(4,0.9,2)]
	})
	for point in level._rooms:
		if not reached.has(point):
			print("MISSED F10 ",point)
	check(reached.size() == 640, "F10 capsule reaches %d/640 cells" % reached.size())
	level.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame


func check_nine_preview() -> void:
	level = load("res://scenes/floors/floor_09.tscn").instantiate()
	add_child(level)
	check_sink_sizes("F09")
	var racks := {}
	for model in level.find_children("*","Node3D",true,false):
		if model.scene_file_path != level.RACK.resource_path:
			continue
		var bounds: AABB = level._world_bounds(model)
		var center := bounds.get_center()
		var room: String = level._rooms[Vector2i(center.x/4,center.z/4)]
		racks[room] = racks.get(room,0)+1
		var dims := bounds.size
		var size_m := Vector3(maxf(dims.x,dims.z),dims.y,minf(dims.x,dims.z))
		check(size_m.distance_to(Vector3(2.309,2.058,0.662)) < 0.005 and absf(bounds.position.y)<0.005,"F09 rack "+room+" "+str(size_m))
	check(racks == {"R13":1,"R18":2,"R25":2,"R28":1},"F09 rack inventory")
	player = get_tree().get_first_node_in_group("player")
	check(level.room_names.size() == 50 and level._door_frames.size() == 94 and level._car_doors.size() == 2, "F09 layout")
	check(not FloorRegistry.scene_path("F09").is_empty(), "F09 registered")
	await get_tree().physics_frame
	await get_tree().physics_frame
	for id in level.review.pads:
		var pad: Node3D = level.review.pads[id]
		var dir := -pad.global_basis.y if id in ["R11","R16"] else pad.global_basis.z.normalized()
		var eye := pad.global_position + dir*1.12
		eye.y = 1.60
		var ray := PhysicsRayQueryParameters3D.create(eye,pad.global_position,1,[player.get_rid()])
		check(pad.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == pad,"F09 readable " + id)
	await open_room_doors()
	for doors in level._car_doors.values():
		doors.force_open()
	await get_tree().create_timer(1.0).timeout
	await get_tree().physics_frame
	check_doorways("F09")
	var stalls := 0
	for door in level.get_children():
		if door is Door and door.is_open():
			door.interact(player)
			stalls += 1
	check(stalls == 10, "F09 operable stall doors")
	await get_tree().create_timer(0.6).timeout
	await get_tree().physics_frame
	check(level.furniture.fitted.size() == 50, "F09 furnished room coverage")
	var reached := reachable_cells(Vector2i(0,6))
	for cell in level._rooms:
		if not reached.has(cell):
			print("F09 missed ",cell,level._rooms[cell])
	check(reached.size() == 480, "F09 capsule reaches %d/480 cells" % reached.size())
	level.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame


func check_eight_preview() -> void:
	level = load("res://scenes/floors/floor_08.tscn").instantiate()
	add_child(level)
	check_sink_sizes("F08")
	player = get_tree().get_first_node_in_group("player")
	check(level.room_names.size() == 30 and level._door_frames.size() == 56 and level._car_doors.size() == 2, "F08 room and door counts")
	await open_room_doors()
	for doors in level._car_doors.values():
		doors.force_open()
	await get_tree().create_timer(1.0).timeout
	await get_tree().physics_frame
	await check_archive_job()
	check_doorways("F08")
	check(get_tree().get_nodes_in_group("archive_bays").size() >= 28, "F08 archive bays installed")
	var cabinets := 0
	var scaled := 0
	for item in level.get_children():
		if item.scene_file_path == level.CABINET.resource_path:
			cabinets += 1
			if not item.scale.is_equal_approx(Vector3.ONE):
				scaled += 1
	check(cabinets > 0 and scaled == 0, "F08 native size for %d filing cabinets" % cabinets)
	var reached := reachable_cells(Vector2i(1,8))
	for cell in level._rooms:
		if not reached.has(cell):
			print("F08 missed ", cell, level._rooms[cell])
	check(reached.size() == 340, "F08 capsule reaches %d/340 cells" % reached.size())
	level.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame


func reachable_cells(start: Vector2i, detours := {}) -> Dictionary:
	var space := player.get_world_3d().direct_space_state
	var query := capsule_query()
	var todo := [start]
	var seen := {}
	while not todo.is_empty():
		var cell: Vector2i = todo.pop_back()
		if seen.has(cell):
			continue
		seen[cell] = true
		for offset in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var other: Vector2i = cell + offset
			if seen.has(other) or not level._rooms.has(other):
				continue
			var origin := Vector3(cell.x * 4 + 2, 0.9, cell.y * 4 + 2)
			var target := origin + Vector3(offset.x, 0, offset.y) * 4
			var path: Array = detours.get(Vector4i(cell.x,cell.y,other.x,other.y), [])
			var clear := true
			for point in path + [target]:
				query.transform.origin = origin
				query.motion = point - origin
				if space.cast_motion(query)[0] < 1.0:
					clear = false
					break
				origin = point
			if clear:
				todo.append(other)
	return seen


func check_six_routes() -> void:
	var seen := reachable_cells(Vector2i(0, 12))
	var rooms := {}
	for room in level.PLAN.data.rooms:
		var first: Array = room.cells[0]
		if seen.has(Vector2i(first[0], first[1])):
			rooms[room.id] = true
	for point in level._rooms:
		if not seen.has(point):
			print("MISSED ", point, level._rooms[point])
	check(rooms.size() == 45 and seen.size() == level._rooms.size(), "F06 capsule reaches %d rooms and %d cells" % [rooms.size(), seen.size()])


# Drive the actual CharacterBody through Jolt at a fixed 60 Hz.
func walk(x: float, z: float) -> void:
	for frame in 200:
		await get_tree().physics_frame
		var delta := Vector3(x, player.position.y, z) - player.position
		if delta.length() < 0.045:
			player.velocity = Vector3.ZERO
			return
		player.velocity = delta.normalized() * 2.8 + Vector3.DOWN * 0.18
		player.move_and_slide()
	check(false, "blocked at %s toward %s" % [player.position, Vector2(x, z)])

func capture_six() -> void:
	await FloorTransition.go_to("F06", "FromStair")
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("player")
	player.set_physics_process(false)
	for view in [
		["return", Vector3(2.4, 0, 49.6), Vector3(2.96, 1.36, 52)],
		["north", Vector3(2, 0, 50), Vector3(19, 1.55, 50)],
		["south", Vector3(19, 0, 6), Vector3(22, 1.45, 4)],
		["relay", Vector3(18, 0, 45.9), level.get_node("Auxiliary").controls[1].global_position],
		["dispatch", Vector3(30, 0, 54), level.get_node("Auxiliary").controls[0].global_position],
		["cooling", Vector3(17, 0, 23), Vector3(18, 1.5, 20)],
		["board", Vector3(26, 0, 13.7), Vector3(26, 1.5, 12.22)],
		["entrance", Vector3(26, 0, 19), Vector3(26, 2, 16)],
		["wc", Vector3(42, 0, 47.15), Vector3(42, 1.15, 44.4)],
		["wc_side", Vector3(19.45, 0, 14), Vector3(16, 1.2, 14)],
		["wc_entry", Vector3(42, 0, 50), Vector3(42, 1.5, 48)],
		["office", Vector3(14, 0, 39), Vector3(14, 1, 36)]
	]:
		player.travel_to(Transform3D(Basis.IDENTITY, view[1]))
		await shot(view[0], view[2])
	await office_view("office_on")
	var aux := level.get_node("Auxiliary")
	aux.activate(0)
	aux.activate(1)
	for view in [
		["start_dispatch", Vector3(30, 0, 54), aux.controls[0].global_position],
		["start_relay", Vector3(18, 0, 46), aux.controls[1].global_position],
		["start_cooling", Vector3(17.5, 0, 22), Vector3(17.5, 1.55, 20)]
	]:
		player.travel_to(Transform3D(Basis.IDENTITY, view[1]))
		await shot(view[0], view[2])
	for i in [3, 4, 2]:
		aux.activate(i)
	var panel := level.get_node("TransferBoard")
	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(26, 0, 13.7)))
	await shot("board_focus", panel.keys[0].global_position)
	panel.press(0)
	panel.press(3)
	panel.press(5)
	await get_tree().create_timer(0.25).timeout
	await shot("board_solved", panel.global_position)
	await office_view("office_off")
	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(2, 0, 50)))
	await shot("north_off", Vector3(19, 1.55, 50))
	get_tree().unload_current_scene()
	for frame in 8:
		await get_tree().process_frame
	if failures == 0:
		print("REGRESSION PASS captures=", checks)
	get_tree().quit(failures)


func office_view(id: String) -> void:
	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(14, 0, 42.8)))
	await shot(id, Vector3(14, 1.94, 37))


func shot(id: String, target: Vector3) -> void:
	if capture.is_empty():
		return
	var camera := player._camera
	camera.position = Vector3.UP * Player.EYE_HEIGHT
	camera.look_at(target)
	for i in 4:
		await RenderingServer.frame_post_draw
	var image := camera.get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(capture)
	check(image.save_png(capture.path_join(id + ".png")) == OK, "capture " + id)
