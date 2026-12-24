extends RefCounted
## Bake coloured parts into one shared surface per prop.

var surface := SurfaceTool.new()


static func install(host: Node3D) -> void:
	var builder := new()
	var phone := preload("res://models/blendkit/ip_phone_1k.glb")
	var calls := preload("res://scripts/reception_calls.gd").new()
	calls.name = "ReceptionCalls"
	var rack := builder._rack()
	for x in [29.6,32.0,34.4]:
		var unit := phone.instantiate() as Node3D
		unit.name = "IPPhone"
		unit.position = Vector3(x - 0.55, 0.78, 12.37)
		host.add_child(unit, true)
		calls.phones.append(unit)
	host.add_child(calls)
	for x in [29.2,34.8]:
		_place(host, rack, "Leaflets", Vector3(x,1.16,11.44))


static func _place(host: Node3D, model: Mesh, title: String, at: Vector3) -> void:
	var prop := MeshInstance3D.new()
	prop.name = title
	prop.mesh = model
	prop.position = at
	host.add_child(prop)


func _part(at: Vector3, size: Vector3, color: String, tilt := 0.0) -> void:
	var box := BoxMesh.new()
	box.size = size
	var arrays := box.get_mesh_arrays()
	var basis := Basis(Vector3.RIGHT, tilt)
	for i in arrays[Mesh.ARRAY_INDEX]:
		surface.set_color(Color(color))
		surface.set_normal(basis * arrays[Mesh.ARRAY_NORMAL][i])
		surface.add_vertex(at + basis * arrays[Mesh.ARRAY_VERTEX][i])


func _finish() -> Mesh:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.57
	surface.set_material(material)
	surface.index()
	return surface.commit()


func _rack() -> Mesh:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_part(Vector3(0,0.008,0), Vector3(0.30,0.016,0.18), "393e43")
	for tier in 2:
		var z := -0.042 + tier*0.081
		var h := 0.11 + tier*0.073
		_part(Vector3(0,h,z+0.028), Vector3(0.27,h*2,0.008), "606870")
		_part(Vector3(0,h,z), Vector3(0.25,h*2-0.01,0.05), "ede8d9")
		_part(Vector3(0,h*2-0.042,z-0.026), Vector3(0.25,0.052,0.003), "557681" if tier == 0 else "ac7349")
		for i in 3:
			_part(Vector3(-0.025,h*2-0.085-i*0.012,z-0.026), Vector3(0.158-i*0.024,0.004,0.003), "736e61")
		_part(Vector3(0,0.049,z-0.032), Vector3(0.27,0.075,0.008), "495159")
	return _finish()
