extends StaticBody3D
## S5 card on the facilities hook. It stays until the flag is actually saved.

const BEEP := preload("res://scripts/feedback_beep.gd")

var _shown := true


func _ready() -> void:
	add_to_group(&"f05_access_card")
	_build()
	if GameState.has_flag("f05_stair_key"):
		_hide()


func interact(_interactor: Node = null) -> void:
	if not _shown or GameState.has_flag("f05_stair_key"):
		return
	if not GameState.set_flag("f05_stair_key"):
		return
	_hide()
	BEEP.play(self)


func _hide() -> void:
	_shown = false
	visible = false
	collision_layer = 0
	collision_mask = 0


func _build() -> void:
	var card := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.086, 0.128, 0.006)
	card.mesh = box
	var face := StandardMaterial3D.new()
	face.albedo_color = Color(0.93, 0.91, 0.84)
	face.roughness = 0.55
	card.set_surface_override_material(0, face)
	add_child(card)
	var stripe := MeshInstance3D.new()
	var band := BoxMesh.new()
	band.size = Vector3(0.088, 0.018, 0.007)
	stripe.mesh = band
	stripe.position = Vector3(0.0, 0.028, 0.0)
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color(0.12, 0.22, 0.38)
	ink.roughness = 0.4
	stripe.set_surface_override_material(0, ink)
	add_child(stripe)
	var label := Label3D.new()
	label.text = "S5"
	label.font_size = 64
	label.pixel_size = 0.00115
	label.position = Vector3(0.0, -0.018, 0.004)
	label.modulate = Color(0.08, 0.1, 0.14)
	label.outline_size = 0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	var shape := CollisionShape3D.new()
	var body := BoxShape3D.new()
	body.size = Vector3(0.1, 0.15, 0.03)
	shape.shape = body
	add_child(shape)
