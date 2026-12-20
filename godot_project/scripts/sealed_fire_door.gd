extends StaticBody3D
## Solid fire door on either side of the S5 scene boundary.

var return_to_five := false

const BEEP := preload("res://scripts/feedback_beep.gd")


func interact(_interactor: Node = null) -> void:
	if return_to_five:
		FloorTransition.go_to("F05", "FromF06Stair")
	elif GameState.has_flag("f05_stair_unlocked"):
		FloorTransition.go_to("F06", "FromStair")
	else:
		BEEP.play(self)
