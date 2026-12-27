extends StaticBody3D
## A double-sided bay. One collision and one instanced draw per bay.
const PAPER := ["b8ab88", "c6bc9f", "938a72", "a7aaa0", "999680"]
var parts := []


func _piece(at: Vector3, size: Vector3, tint: Color) -> void:
	parts.append([Transform3D(Basis.from_scale(size), at), tint])


func build(seed_value: int, notice_box := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var steel := Color("465354")
	for x in [-1.17, 0.0, 1.17]:
		for z in [-0.39, 0.39]:
			_piece(Vector3(x,1.08,z), Vector3(0.045,2.16,0.045), steel)
	for row in 6:
		var y := 0.12 + row * 0.4
		_piece(Vector3(0,y,0), Vector3(2.4,0.04,0.84), steel)
		if row == 5:
			break
		for side in [-1,1]:
			for slot in 6:
				if notice_box and row == 3 and slot == 5:
					if side == -1:
						_piece(Vector3(0.95,y+0.16,0),Vector3(0.36,0.28,0.56),Color("947450"))
						_piece(Vector3(0.95,y+0.32,0),Vector3(0.38,0.04,0.58),Color("b89b72"))
					continue
				if rng.randf() < 0.16:
					continue
				var x := (slot - 2.5) * 0.38 + rng.randf_range(-0.012,0.012)
				var z: float = side * rng.randf_range(0.185,0.21)
				var c := Color(PAPER[rng.randi_range(0,4)])
				_piece(Vector3(x,y+0.16,z), Vector3(0.33,0.28,0.35), c)
				_piece(Vector3(x,y+0.32,z), Vector3(0.345,0.04,0.365), c.lightened(0.09))
				_piece(Vector3(x,y+0.20,z+side*0.176), Vector3(0.16,0.074,0.004), Color("e7e1cb"))
				_piece(Vector3(x,y+0.105,z+side*0.176), Vector3(0.095,0.024,0.004), Color("322f29"))
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = BoxMesh.new()
	batch.instance_count = parts.size()
	for i in parts.size():
		batch.set_instance_transform(i, parts[i][0])
		batch.set_instance_color(i, parts[i][1])
	parts.clear()
	var model := MultiMeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	model.material_override = mat
	model.multimesh = batch
	add_child(model)
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4,2.16,0.84)
	hit.shape = box
	hit.position.y = 1.08
	add_child(hit)
