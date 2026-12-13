extends Node2D

@export var branches :Array [Node2D]


func _ready() -> void:
	levelDone(LevelSuccessGlobal.max_lvl)
	print(LevelSuccessGlobal.max_lvl)

func aktivateBranch(lvl_id):
	print("level id ", lvl_id)
	branches[lvl_id].visible = true
	branches[lvl_id].get_child(0).aktive = true

func levelDone(lvl_id: int):
	if lvl_id >= 6:
		lvl_id = 5
	for i in range(0,lvl_id):
		aktivateBranch(i)
