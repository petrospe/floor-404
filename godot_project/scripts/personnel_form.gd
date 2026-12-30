extends StoryReader

const OPTIONS := [["A","B","C"],["01","02"],["412","421","417","402"]]
const FIELDS := ["INTERVIEW ROOM","WITNESS SEAT","EMPLOYEE ID"]
var review
var values: Array[Label] = []
var status: Label


func _build(_title: String, _body: String) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0,0,0,0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := ColorRect.new()
	panel.color = Color("0d2421")
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -315
	panel.offset_right = 315
	panel.offset_top = -210
	panel.offset_bottom = 210
	add_child(panel)
	_line(panel,"09    /    PERSONNEL VERIFICATION",36,26,26)
	_line(panel,"R49    •    Certify the witness",36,65,17)
	for i in 3:
		var y := 110+i*58
		_line(panel,FIELDS[i],36,y+6,21)
		_button(panel,"<",330,y,52,_step.bind(i,-1))
		var field := _line(panel,"",390,y+5,23)
		field.size.x = 135
		field.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		values.append(field)
		_button(panel,">",534,y,52,_step.bind(i,1))
		_render(i)
	status = _line(panel,"",36,292,19)
	_button(panel,"CONFIRM",36,344,230,_confirm)
	_button(panel,"ESC   /   CLOSE",390,344,196,_close)


func _line(panel: Control, text: String, x: int, y: int, size: int) -> Label:
	var line := Label.new()
	line.text = text
	line.position = Vector2(x,y)
	line.modulate = Color("acf5d5")
	line.add_theme_font_size_override("font_size",size)
	panel.add_child(line)
	return line


func _button(panel: Control, caption: String, x: int, y: int, width: int, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.position = Vector2(x,y)
	button.size = Vector2(width,44)
	button.add_theme_font_size_override("font_size",20)
	panel.add_child(button)
	button.pressed.connect(action)


func _render(i: int) -> void:
	var index: int = review.choices[i]
	values[i].text = "--" if index == -1 else OPTIONS[i][index]


func _step(i: int, direction: int) -> void:
	var index: int = review.choices[i]
	if index == -1 and direction < 0:
		index = 0
	review.choices[i] = posmod(index+direction,OPTIONS[i].size())
	_render(i)
	status.text = ""


func _confirm() -> void:
	var result: String = review.submit()
	if GameState.has_flag("f09_verified"):
		tree_exited.connect(review.read.bind("R49"), CONNECT_ONE_SHOT)
		_close()
	else:
		status.modulate = Color("ffbf89")
		status.text = result
