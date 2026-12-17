extends Node

var max_lvl = 1

func levelDone(lvl_id: int):
	if lvl_id >= max_lvl:
		max_lvl = lvl_id +1
	
