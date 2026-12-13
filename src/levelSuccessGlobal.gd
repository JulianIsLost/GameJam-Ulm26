extends Node

@export var branches : Array



var max_lvl = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func aktivateBranch(lvl_id):
	print("level id ", lvl_id)
	branches[lvl_id].visible = true
	branches[lvl_id].get_child(0).aktive = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func levelDone(lvl_id: int):
	if lvl_id > max_lvl:
		max_lvl = lvl_id
		
		for i in range(1,max_lvl + 1):
			aktivateBranch(i)
