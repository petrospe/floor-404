class_name StoryReadable
extends StaticBody3D
## One terminal, paper, or wall line. Local +Z is the face the player reads.
## Scale stays positive so Label3D is not mirrored.

# crt.glb has curved glass. Embed the back in the tube and keep the
# reading surface just beyond the glass crown, inside the bezel.
const CRT_SIZE := Vector3(0.38, 0.284, 0.016)
const CRT_CENTER := Vector3(0.0, 0.281, 0.266)

@export var entry_id: String = ""
@export var kind: String = "sheet"
@export var world_text: String = ""
@export var plate_size: Vector3 = Vector3.ZERO
@export var hum: bool = false
## Technical logs. Ordinary screens and paper stay centered.
var terminal_layout: bool = false

var _plate: Vector3 = Vector3.ZERO


func _ready() -> void:
	add_to_group(&"story_readable")
	if name == "StaticBody3D":
		name = entry_id if entry_id != "" else "StoryReadable"
	_plate = plate_size if plate_size != Vector3.ZERO else _default_plate()
	_build_plate()
	_build_label()
	# Keep the interaction ray target clear of the furniture collider.
	if kind == "screen":
		var inset := 0.03 if _plate == CRT_SIZE else 0.053 if entry_id == "f04_server_log" else 0.0
		for visual in get_children():
			if visual is VisualInstance3D:
				visual.position.z -= inset
	if hum:
		_build_hum()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(_plate.x, _plate.y, maxf(_plate.z, 0.03))
	shape.shape = box
	if entry_id == "f04_up_panel_sticky":
		# The wall collider extends 40 mm beyond the plaster.
		shape.position.z = 0.04
	add_child(shape)


func interact(_interactor: Node = null) -> void:
	StoryReader.open(entry_id)


func _default_plate() -> Vector3:
	match kind:
		"screen":
			return Vector3(0.42, 0.26, 0.016)
		"sticky":
			return Vector3(0.16, 0.12, 0.008)
		"wall":
			return Vector3(1.4, 0.28, 0.02)
		_:
			return Vector3(0.22, 0.18, 0.008)


func _build_plate() -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = _plate
	mesh.mesh = box
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.material_override = _plate_material()
	add_child(mesh)


func _plate_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.roughness = 0.82
	match kind:
		"screen":
			# Flat black glass. The phosphor text is the only thing on the tube.
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.albedo_color = Color(0.012, 0.014, 0.013)
		"sticky":
			material.albedo_color = Color(0.93, 0.84, 0.46)
		"wall":
			material.albedo_color = Color(0.8, 0.77, 0.7)
		_:
			material.albedo_color = Color(0.9, 0.88, 0.8)
	return material


func _build_label() -> void:
	var label := Label3D.new()
	label.name = "FaceText"
	label.text = world_text if world_text != "" else str(StoryCatalog.entry(entry_id).get("body", ""))
	label.font_size = 42 if kind == "screen" or kind == "wall" else 28
	label.outline_size = 0
	label.modulate = _ink()
	label.rotation = Vector3.ZERO
	label.scale = Vector3.ONE
	if terminal_layout:
		_layout_terminal(label)
	else:
		var pixel := _pixel_size()
		if kind == "sheet" or kind == "sticky" or kind == "screen" or kind == "wall":
			pixel = _fit_block(label.text, label.font_size, pixel)
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.pixel_size = pixel
		label.position = Vector3(0.0, 0.0, _plate.z * 0.5 + 0.001)
		# width is in pixels. Keep a margin so glyphs stay off the paper edge.
		label.width = _plate.x * 0.84 / pixel
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	if not terminal_layout:
		_seat_label(label)


func _layout_terminal(label: Label3D) -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Courier New", "Lucida Console"])
	label.font = font
	label.font_size = 26
	label.line_spacing = 4
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var margin_x := _plate.x * 0.07
	var margin_y := _plate.y * 0.08
	var inner_x := _plate.x - margin_x * 2.0
	var inner_y := _plate.y - margin_y * 2.0
	var pixel := _fit_terminal(label.text, font, label.font_size, label.line_spacing, 0.00092, inner_x, inner_y)
	label.pixel_size = pixel
	label.width = inner_x / pixel
	# Top-left of the text sits inside the glass, with an even margin.
	label.position = Vector3(-_plate.x * 0.5 + margin_x, _plate.y * 0.5 - margin_y, _plate.z * 0.5 + 0.001)


func _fit_terminal(text: String, font: Font, font_size: int, spacing: int, pixel: float, inner_x: float, inner_y: float) -> float:
	var lines := text.count("\n")
	for _step in 10:
		var measured := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var height := measured.y + float(lines * spacing)
		if measured.x * pixel <= inner_x and height * pixel <= inner_y:
			return pixel
		pixel *= 0.9
	return pixel


## Shrink from the glyph mesh so the ink stays inside the sheet. A font estimate can stop short.
func _seat_label(label: Label3D) -> void:
	var bounds := label.get_aabb()
	if bounds.size.x <= 0.001 or bounds.size.y <= 0.001:
		return
	var limit_x := _plate.x * 0.84
	var limit_y := _plate.y * 0.80
	var fit := minf(limit_x / bounds.size.x, limit_y / bounds.size.y)
	if fit < 1.0:
		# Wrap width in meters stays put, so the line breaks do not change.
		label.pixel_size *= fit
		label.width = limit_x / label.pixel_size
	label.position.x -= bounds.get_center().x
	label.position.y -= bounds.get_center().y


func _fit_block(text: String, font_size: int, pixel: float) -> float:
	var font := ThemeDB.fallback_font
	var inner_x := _plate.x * 0.84
	var inner_y := _plate.y * 0.78
	for _step in 8:
		var measured := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, inner_x / pixel, font_size)
		if measured.x * pixel <= inner_x * 1.02 and measured.y * pixel <= inner_y:
			return pixel
		pixel *= 0.88
	return pixel


func _pixel_size() -> float:
	match kind:
		"screen":
			return 0.00115
		"wall":
			return 0.0031
		"sticky":
			return 0.00072
		_:
			return 0.00062


func _ink() -> Color:
	if kind == "screen":
		return Color(0.62, 0.93, 0.7)
	return Color(0.14, 0.11, 0.08)


func _build_hum() -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = _hum_stream()
	player.volume_db = -23.0
	player.max_distance = 2.6
	player.unit_size = 1.4
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.autoplay = true
	add_child(player)


static var _hum: AudioStreamWAV


static func _hum_stream() -> AudioStreamWAV:
	if _hum != null:
		return _hum
	var mix := 22050
	var count := mix
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2003
	for i in count:
		var time := float(i) / float(mix)
		var tone := sin(time * TAU * 90.0) * 0.22
		tone += sin(time * TAU * 180.0) * 0.06
		tone += (rng.randf() * 2.0 - 1.0) * 0.025
		bytes.encode_s16(i * 2, int(clampf(tone, -1.0, 1.0) * 8000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = count
	stream.data = bytes
	_hum = stream
	return stream
