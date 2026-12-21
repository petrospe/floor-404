extends SceneTree

func _initialize() -> void:
	var out := OS.get_cmdline_user_args()[0]
	var notices := FileAccess.open(out.path_join("Godot-Licenses.txt"), FileAccess.WRITE)
	notices.store_line(Engine.get_license_text())
	var licenses := Engine.get_license_info()
	for part in Engine.get_copyright_info():
		notices.store_line(part.name)
		for section in part.parts:
			notices.store_line("\n".join(section.copyright))
			notices.store_line(section.license)
	for key in licenses:
		notices.store_line(key)
		notices.store_line(licenses[key])
	notices.close()
	var image := Image.new()
	if image.load_svg_from_string(FileAccess.get_file_as_string("res://icon.svg")) != OK:
		quit(1)
		return
	var sizes := [16, 24, 32, 48, 64, 128, 256]
	var icon := FileAccess.open(out.path_join("Floor404.ico"), FileAccess.WRITE)
	icon.store_16(0)
	icon.store_16(1)
	icon.store_16(sizes.size())
	var data := PackedByteArray()
	for size in sizes:
		var frame := image.duplicate() as Image
		frame.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var png := frame.save_png_to_buffer()
		icon.store_8(size % 256)
		icon.store_8(size % 256)
		icon.store_16(0)
		icon.store_16(1)
		icon.store_16(32)
		icon.store_32(png.size())
		icon.store_32(6 + 16 * sizes.size() + data.size())
		data.append_array(png)
	icon.store_buffer(data)
	icon.close()
	quit()
