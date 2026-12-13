extends Node2D

@export var lvl_id = -1
@export var aktive = true

signal level_tp(lvl_id)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if aktive:
		level_tp.emit(lvl_id)
		get_tree().call_deferred("change_scene_to_file","res://scenes/levels/level_"+str(lvl_id)+".tscn")
