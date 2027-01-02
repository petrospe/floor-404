extends RefCounted
## Canonical plan edges identify doors across scene reloads.
const LIMIT := 10
const PANEL_ROOMS := ["panel_down", "panel_up", "down_panel", "up_panel"]
var floor_id: String
var restricted: Array
var entrances: Array[Door] = []
var ordinary := {}


func _init(id: String, rooms: Array = PANEL_ROOMS) -> void:
	restricted = rooms
	floor_id = id


func register(frame: Node3D, edge: String, here: String, there: String, step: Vector2i) -> void:
	var door := frame.get_node("Door") as Door
	if here not in restricted and there not in restricted:
		ordinary[edge] = door
		door.door_state_changed.connect(_opened.bind(edge))
		return
	entrances.append(door)
	var outward := Vector3(step.x, 0, step.y)
	if there in restricted:
		outward = -outward
	var front := door.global_basis.z.dot(outward) > 0
	var icon := Sprite3D.new()
	icon.name = "NoEntry"
	icon.texture = preload("res://models/no_entry_f07.png")
	icon.pixel_size = 0.135 / icon.texture.get_width()
	icon.position = Vector3(0.6, 1.43, 0.003 if front else -0.053)
	icon.rotation.y = 0.0 if front else PI
	icon.double_sided = false
	door.add_child(icon)
	door.locked = not _granted()
	icon.visible = door.locked


func _granted() -> bool:
	if GameState.opened_doors[floor_id].size() >= LIMIT:
		return true
	if floor_id == "F10":
		return false
	return GameState.is_panel_complete(
		floor_id + "_DOWN_PANEL") or GameState.is_panel_complete(floor_id + "_UP_PANEL")


func _opened(open: bool, edge: String) -> void:
	if not open or _granted():
		return
	var visited: Array = GameState.opened_doors[floor_id]
	if visited.has(edge):
		return
	visited.append(edge)
	if (floor_id != "F10" or GameState.session_started) and not SaveManager.write_save():
		visited.pop_back()
		return
	if visited.size() == LIMIT:
		for door in entrances:
			door.unlock()
			door.get_node("NoEntry").hide()
