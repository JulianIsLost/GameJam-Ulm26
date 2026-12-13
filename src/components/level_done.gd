extends Node2D
var lvl_id = -1

signal tree_tp()
func _ready() -> void:
	lvl_id = int(str(get_tree().get_first_node_in_group("level").name)[-1])

func _on_area_2d_body_entered(body: Node2D) -> void:
	LevelSuccessGlobal.levelDone(lvl_id)
	if InventoryManager.equipped_item:
		InventoryManager.add_item(InventoryManager.equipped_item)
		InventoryManager.equipped_item = null
	tree_tp.emit()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/BaumLevel.tscn")
