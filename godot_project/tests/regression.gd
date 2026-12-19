extends Node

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
	check_registry()
	var music := Atmosphere.get_node("MusicBed")
	GameState.begin_session()
	await travel("F03", "ContinueSpawn")
	await travel("F05", "FromF04")
	await floor_five()
	await solve_panel()
	await travel("F04", "FromF05", "F05_DOWN")
	check(GameState.complete_panel("F04_UP_PANEL"), "activate return car")
	await travel("F05", "FromF04", "F04_UP")
	check(not level.get_node("S5Card").visible and level.get_node("StairDoor/Door").is_open(), "card absent and door open on revisit")
	check(GameState.continue_floor() == "F05" and GameState.is_panel_complete("F05_DOWN_PANEL"), "progress survives round trip")
	get_tree().unload_current_scene()
	for frame in 6:
		await get_tree().process_frame
	check(Atmosphere.active_floor == "" and is_instance_valid(music) and Atmosphere.get_node("MusicBed") == music, "release floor audio and retain music")
	print("REGRESSION ", "PASS" if failures == 0 else "FAIL", " checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)

func check_registry() -> void:
	var valid := true
	for id in FloorRegistry._elevators:
		var e := FloorRegistry.elevator(id)
		valid = valid and FloorRegistry.has_floor(e.source) and FloorRegistry.has_floor(e.destination) and FloorRegistry.elevator_id_for_panel(e.panel) == id
	check(valid and FloorRegistry.has_floor("F05") and FloorRegistry.scene_path("F06").is_empty(), "registry routes and panel mappings")
	var counts := {}
	for id in StoryCatalog.ENTRIES:
		var floor_id: String = StoryCatalog.entry(id).floor
		counts[floor_id] = counts.get(floor_id, 0) + 1
	check(counts == {"F03":22, "F04":19, "F05":3}, "44 unique catalog keys by floor")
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
	check(level.scene_file_path == FloorRegistry.scene_path(id) and (old == null or old.get_ref() == null), id + " replaces previous scene")
	check(Atmosphere.active_floor == id and GameState.current_floor == id, id + " audio and current floor")
	check(not player.is_input_suspended() and FloorTransition.pending_marker.is_empty() and player.position.distance_to(level.find_child(marker, true, false).global_position) < 0.15, id + " arrival " + marker)
	check(level.find_child("ContinueSpawn", true, false) != null, id + " ContinueSpawn")
	for route in FloorRegistry._elevators.values():
		if route.destination == id and FloorRegistry.scene_path(route.source) != "":
			check(level.find_child(route.arrival, true, false) != null, id + " " + route.arrival)

func floor_five() -> void:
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

func stairs(door: Node) -> void:
	door.interact(player)
	check(door.is_open() and reload_flag("f05_stair_unlocked"), "stair unlock saved")


	player.travel_to(Transform3D(Basis.IDENTITY, Vector3(2, 0.02, 50.3)))
	await get_tree().create_timer(0.9).timeout
	player.set_physics_process(false)
	await shot("01_entrance", Vector3(1.7, 1.24, 53.8))
	await walk(2, 53.14)
	await walk(0.94, 53.14)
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
	var seal := level.get_node("Floor6Door")
	var before := GameState.to_dictionary().duplicate(true)
	var digest := FileAccess.get_sha256(SaveManager.SAVE_PATH)
	seal.interact(player)
	await get_tree().process_frame
	check(not FloorTransition.arriving and before == GameState.to_dictionary() and digest == FileAccess.get_sha256(SaveManager.SAVE_PATH) and player.test_move(player.global_transform, Vector3.FORWARD * 1.6), "upper door blocks movement without progression")
	await walk(2.96, 57.65)
	await walk(0.94, 57.65)
	await walk(0.94, 53.14)
	await walk(2, 53.14)
	await walk(2, 50.5)
	check(player.is_on_floor() and absf(player.position.y) < 0.08, "back to vestibule")
	player.set_physics_process(true)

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
