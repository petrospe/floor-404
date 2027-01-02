extends RefCounted

const PLAN := preload("res://scripts/room_furnishing_plan.gd").ROOMS
const STOCK := preload("res://scripts/shelf_stock.gd")
const YAW := {"s":0.0, "e":-PI/2, "n":PI, "w":PI/2}
const MODELS := {
	"chair": preload("res://models/blendkit/office_chair.glb"),
	"fold": preload("res://models/blendkit/folding_chair.glb"),
	"plant": preload("res://models/blendkit/plant.glb"),
	"cooler": preload("res://models/blendkit/cooler.glb"),
	"waste": preload("res://models/blendkit/pedal_bin.glb"),
	"bin": preload("res://models/blendkit/paper_bin.glb"),
	"copier": preload("res://models/blendkit/copier.glb"),
	"shelf": preload("res://models/blendkit/shelf.glb"),
	"table": preload("res://models/blendkit/conference.glb"),
	"books": preload("res://models/blendkit/books.glb"),
	"pens": preload("res://models/blendkit/pencil_cup.glb"),
	"phone": preload("res://models/blendkit/ip_phone_1k.glb"),
}


static func install(level: Node3D, floor_id: String) -> void:
	var root := Node3D.new()
	root.name = "RoomFurnishings"
	level.add_child(root)
	var bounds := {}
	for row in PLAN.get(floor_id, []):
		var bay := Node3D.new()
		root.add_child(bay)
		bay.position = Vector3(row[0],0,row[1])
		bay.rotation.y = YAW[row[2]]
		var cursor := 0.0
		for token in row[3].split(" "):
			var kind := str(token)
			var key := kind
			if kind == "parts":
				key = "shelf"
			elif kind in ["notes","sort"]:
				key = "table"
			var model := _place(bay,key,Vector3.ZERO,bounds)
			var box: AABB = bounds[key]
			var center := Vector3(cursor+box.size.x/2,box.size.y/2,0.25+box.size.z/2)
			model.position += center - Vector3.UP*center.y
			cursor += box.size.x + 0.18
			var body := StaticBody3D.new()
			model.add_child(body)
			body.position = box.get_center()
			var shape := CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			shape.shape.size = box.size
			body.add_child(shape)
			if key == "shelf":
				STOCK.new().fill(model,bay.global_position+center,kind=="parts")
			elif key == "table":
				var top := Vector3(center.x,box.size.y,center.z)
				_place(bay,"pens",top+Vector3(0.52,0,-0.23),bounds)
				_place(bay,"books",top+Vector3(-0.56,0,0.13),bounds)
				_place(bay,"books",top+Vector3(-0.56,bounds.books.size.y,0.13),bounds)
				_place(bay,"phone" if kind=="notes" else "books",top+Vector3(0.5,0,0.15),bounds)
		bay.position -= bay.basis.x*(cursor-0.18)/2


# Keep the authored scale and orient the whole group after local placement.
static func _place(parent: Node3D,key: String,at: Vector3,bounds: Dictionary) -> Node3D:
	var model := MODELS[key].instantiate() as Node3D
	parent.add_child(model)
	if not bounds.has(key):
		var box := AABB()
		for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			var part := (model.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
			box = box.merge(part) if box.has_volume() else part
		bounds[key] = box
	var size_box: AABB = bounds[key]
	model.position = at - size_box.get_center() + Vector3.UP*size_box.size.y/2
	return model
