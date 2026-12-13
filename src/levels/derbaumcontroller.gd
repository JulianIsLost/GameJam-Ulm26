extends Node2D

@export var branches :Array [Node2D]


func _ready() -> void:
	levelDone(LevelSuccessGlobal.max_lvl)

func aktivateBranch(lvl_id):
	branches[lvl_id].visible = true
	branches[lvl_id].get_child(0).aktive = true

func levelDone(lvl_id: int):
	for i in range(0,lvl_id):
		aktivateBranch(i)
