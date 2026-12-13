extends Node2D

signal tree_tp()



func _on_area_2d_body_entered(body: Node2D) -> void:
	tree_tp.emit()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/BaumLevel.tscn")
