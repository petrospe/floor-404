class_name Floor05Story
extends RefCounted
## Three route clues and five optional records.

const READABLE := preload("res://scripts/story/story_readable.gd")


static func install(level: Node3D) -> void:
	if level.get_node_or_null(^"StoryEntries") != null:
		return
	var host := Node3D.new()
	host.name = "StoryEntries"
	level.add_child(host)
	# Beige wall immediately east of the up-car jamb. The sheet's back sits on that face.
	_plate(host, "f05_car_tag", "wall", Vector3(0.56, 0.62, 0.012), Vector3(24.39, 1.50, 51.890), PI)
	# Flat on the night desk. The reader sits north of it.
	_plate(host, "f05_facilities_log", "sheet", Vector3(0.28, 0.36, 0.006), Vector3(1.32, 0.822, 28.69), PI, -PI * 0.5)
	# Vestibule wall, west of the stair door, readable before the door opens.
	_plate(host, "f05_stair_plate", "wall", Vector3(0.46, 0.24, 0.016), Vector3(0.22, 1.46, 50.45), PI * 0.5)
	# Keep the carbon slip between the books and the pencil cup.
	_plate(host, "f05_carbon", "sheet", Vector3(0.23, 0.26, 0.006), Vector3(25.35, 0.822, 4.93), 0.0, -PI * 0.5)
	_plate(host, "f05_yellow_copy", "sticky", Vector3(0.31, 0.38, 0.006), Vector3(27.84, 0.822, 42.35), -PI * 0.5, -PI * 0.5)
	_plate(host, "f05_collection", "sheet", Vector3(0.32, 0.29, 0.006), Vector3(25.8, 0.822, 47.05), PI, -PI * 0.5)
	for id in ["f05_reprint", "f05_callback"]:
		var crt := level.get_node("CorporateCRT" if id == "f05_reprint" else "MeetingCRT") as Node3D
		Floor04Story._on_glass(crt, id, StoryCatalog.entry(id).body, true, true)
	var prompt := StoryPrompt.new()
	prompt.name = "ReadPrompt"
	level.add_child(prompt)


static func _plate(host: Node3D, entry_id: String, kind: String, plate: Vector3, at: Vector3, yaw: float, pitch: float = 0.0) -> void:
	var node := READABLE.new()
	node.entry_id = entry_id
	node.kind = kind
	node.plate_size = plate
	node.name = entry_id
	node.world_text = str(StoryCatalog.entry(entry_id).get("body", ""))
	node.position = at
	node.rotation = Vector3(pitch, yaw, 0.0)
	host.add_child(node)
