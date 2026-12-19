extends Node3D
## Origin on the wall, local +Z towards the reader.

func _ready() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.27, 0.28, 0.29)
	metal.metallic = 0.55
	metal.roughness = 0.38
	# Embed the rear of the channel in the plaster, including recessed headers.
	_part("Channel", Vector3(0, 0.222, 0.045), Vector3(0.94, 0.094, 0.17), metal)
	_part("Lip", Vector3(0, 0.177, 0.114), Vector3(0.91, 0.018, 0.035), metal)

	var acrylic := StandardMaterial3D.new()
	acrylic.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	acrylic.albedo_color = Color(0.22, 0.16, 0.14, 0.26)
	acrylic.roughness = 0.16
	_part("Acrylic", Vector3(0, 0, 0.085), Vector3(0.84, 0.38, 0.012), acrylic)

	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.85, 0.015, 0.005)
	red.emission_enabled = true
	red.emission = Color(1, 0.035, 0.01)
	red.emission_energy_multiplier = 1.8
	for x in [-0.42, 0.42]:
		_part("Edge", Vector3(x, -0.008, 0.085), Vector3(0.005, 0.36, 0.014), red)
	_part("Base", Vector3(0, -0.19, 0.085), Vector3(0.845, 0.006, 0.014), red)
	_part("LED", Vector3(0, 0.172, 0.085), Vector3(0.82, 0.008, 0.021), red)

	var letters := Label3D.new()
	letters.text = "EXIT"
	letters.position = Vector3(0, -0.005, 0.093)
	letters.font_size = 150
	letters.pixel_size = 0.00195
	letters.scale.y = 1.32
	letters.outline_size = 5
	letters.modulate = Color(1.7, 0.045, 0.018)
	letters.outline_modulate = letters.modulate
	letters.double_sided = false
	add_child(letters)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 0.12, 0.27)
	glow.light_color = Color(1, 0.085, 0.035)
	glow.light_energy = 0.44
	glow.omni_range = 1.35
	add_child(glow)


func _part(id: String, at: Vector3, size: Vector3, finish: Material) -> void:
	var part := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	part.name = id
	part.mesh = box
	part.material_override = finish
	part.position = at
	add_child(part, true)
