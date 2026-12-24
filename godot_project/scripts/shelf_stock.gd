extends RefCounted
## One opaque surface inside the existing shelf collider. Dimensions in shelf.glb space.
const COLORS := ["435866", "773f39", "405545", "b39762", "30373a", "787669"]
const PAPER := Color("ded7bc")
var surface := SurfaceTool.new()
var cube := BoxMesh.new().get_mesh_arrays()
var rng := RandomNumberGenerator.new()


func fill(shelf: Node3D, at: Vector3, technical: bool) -> void:
	rng.seed = hash(Vector3i((at * 100).round()))
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Keep the top board mostly clear and leave space inside the curved side rails.
	for row in 4:
		var y := 0.58644 + 0.344 * row
		var side := 1.0 if rng.randf() > 0.5 else -1.0
		var x := side * rng.randf_range(0.13, 0.21)
		if row == 3:
			_stack(x * 0.55, y, false)
			continue
		if row == 0 or (technical and row == 1):
			_carton(x, y, technical)
		else:
			_binders(x, y)
		_stack(-x - side * 0.04, y, not technical and row == 1)
	var stock := MeshInstance3D.new()
	stock.name = "ShelfStock"
	stock.mesh = surface.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = 0.85
	stock.material_override = finish
	stock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shelf.add_child(stock)


func _carton(x: float, y: float, parts: bool) -> void:
	var color := Color("59646a") if parts else Color("a58158")
	var h := rng.randf_range(0.15, 0.21)
	_box(x, y, 0, 0.27, h, 0.23, color)
	_box(x, y + h, 0, 0.282, 0.026, 0.242, color.lightened(0.1))
	_box(x, y + 0.04, 0.116, 0.095, 0.038, 0.003, PAPER)
	_box(x, y + h - 0.042, 0.116, 0.073, 0.018, 0.003, Color("232322"))


func _binders(x: float, y: float) -> void:
	var count := rng.randi_range(4, 5)
	for i in count:
		var center := x + (i - (count - 1) * 0.5) * 0.055
		var h := rng.randf_range(0.24, 0.29)
		_box(center, y, 0, 0.052, h, 0.22, Color(COLORS[rng.randi_range(0, 5)]))
		_box(center, y + h - 0.103, 0.111, 0.033, 0.075, 0.003, PAPER)
		_box(center, y + 0.035, 0.111, 0.014, 0.014, 0.003, Color("191918"))


func _stack(x: float, y: float, loose: bool) -> void:
	for i in rng.randi_range(2, 4):
		var cx := x + rng.randf_range(-0.008, 0.008)
		var color := Color(COLORS[rng.randi_range(0, 5)])
		var h := 0.012 if loose else rng.randf_range(0.023, 0.043)
		_box(cx, y, 0, 0.24, h, 0.19, PAPER if loose else color)
		_box(cx, y + 0.004, 0.096, 0.231, h - 0.008, 0.003, PAPER.darkened(0.12))
		y += h


func _box(x: float, bottom: float, z: float, w: float, h: float, d: float, color: Color) -> void:
	var center := Vector3(x, bottom + h * 0.5, z)
	surface.set_color(color.srgb_to_linear())
	for index in cube[Mesh.ARRAY_INDEX]:
		surface.set_normal(cube[Mesh.ARRAY_NORMAL][index])
		surface.add_vertex(center + cube[Mesh.ARRAY_VERTEX][index] * Vector3(w, h, d))
