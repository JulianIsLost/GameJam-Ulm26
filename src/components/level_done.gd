extends Node2D
@export var lvl_id = 0

signal tree_tp()


func _on_area_2d_body_entered(body: Node2D) -> void:
	LevelSuccessGlobal.levelDone(lvl_id)
	if InventoryManager.equipped_item:
		InventoryManager.add_item(InventoryManager.equipped_item)
		InventoryManager.equipped_item = null
	tree_tp.emit()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/BaumLevel.tscn")
