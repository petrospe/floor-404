extends Door
## Floor 5 stair. The card flag opens it once. It never locks again.
## The upper seal never travels and never writes the save.

const BEEP := preload("res://scripts/feedback_beep.gd")

@export var upper_seal: bool = false


func _ready() -> void:
	if upper_seal:
		locked = true
		starts_open = false
	elif GameState.has_flag("f05_stair_unlocked"):
		locked = false
		starts_open = true
	else:
		locked = true
		starts_open = false
	super._ready()


func can_interact(_interactor: Node = null) -> bool:
	return interaction_enabled and is_inside_tree()


func _on_interact(_interactor: Node = null) -> void:
	if upper_seal:
		BEEP.play(self)
		return
	if GameState.has_flag("f05_stair_unlocked"):
		_set_open(not is_open())
		return
	if GameState.has_flag("f05_stair_key") and GameState.set_flag("f05_stair_unlocked"):
		locked = false
		_set_open(true)
		return
	BEEP.play(self)
