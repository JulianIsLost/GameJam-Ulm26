extends Node2D


func _ready() -> void:
	for bug in get_children():
		bug.set_collision_mask_value(9, false)
		bug.find_child("Halo").visible = false
		print(InventoryManager.collected_items)
		var bug_valid = false
		for item in InventoryManager.collected_items:
			if bug.item_data.id == item.id:
				bug_valid = true
		
		bug.visible = bug_valid
