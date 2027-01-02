extends RefCounted

const VENDOR := preload("res://models/blendkit/records_break/vending.glb")
const OVEN := preload("res://models/blendkit/microwave_1k.glb")
const COFFEE := preload("res://models/blendkit/coffee_maker_1k.glb")


static func fit_appliance(item: Node3D, model: PackedScene, size: Vector3) -> void:
	if model == OVEN:
		item.scale = Vector3(0.55,0.33,0.40) / size
	elif model == COFFEE:
		item.scale = Vector3(0.24,0.43,0.50) / size


static func _item(parent: Node3D, model: PackedScene, at: Vector3, yaw: float) -> Node3D:
	var item := model.instantiate() as Node3D
	parent.add_child(item)
	var bounds := AABB()
	for mesh: MeshInstance3D in item.find_children("*", "MeshInstance3D", true, false):
		var box := (item.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		bounds = box if not bounds.has_volume() else bounds.merge(box)
	item.rotation.y = yaw
	fit_appliance(item,model,bounds.size)
	var center := bounds.get_center()
	item.position = at - item.basis * Vector3(center.x, bounds.position.y, center.z)
	return item


static func vending(parent: Node3D, at: Vector3, yaw: float) -> void:
	var machine := _item(parent,VENDOR,at,yaw)
	var body := StaticBody3D.new()
	machine.add_child(body)
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.72,1.7,0.87)
	hit.shape = box
	body.add_child(hit)
	hit.global_position = parent.to_global(at + Vector3.UP*0.85)


static func appliances(parent: Node3D, top: Vector3, yaw: float, spacing := 0.53) -> void:
	var across := Vector3.RIGHT.rotated(Vector3.UP,yaw) * spacing
	_item(parent,OVEN,top-across,yaw)
	_item(parent,COFFEE,top+across,yaw)
