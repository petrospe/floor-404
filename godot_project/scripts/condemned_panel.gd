extends StaticBody3D
## Looks like the up-car cabinet. It never opens the wire puzzle and never saves.

const BEEP := preload("res://scripts/feedback_beep.gd")

var panel_id := "F05_UP_PANEL"


func _ready() -> void:
	add_to_group(&"f05_condemned_panel")


func interact(_interactor: Node = null) -> void:
	BEEP.play(self)
