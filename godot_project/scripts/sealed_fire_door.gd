extends StaticBody3D
## The Floor 6 door. It beeps. It never changes the floor and never writes the save.

const BEEP := preload("res://scripts/feedback_beep.gd")


func interact(_interactor: Node = null) -> void:
	BEEP.play(self)
