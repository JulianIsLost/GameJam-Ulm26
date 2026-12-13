extends Node2D


func _ready() -> void:
	for bug in get_children():
		bug.set_collision_mask_value(9, false)
		bug.find_child("Halo").visible = false
		if bug.find_child("AudioStreamPlayer2D"):
			bug.find_child("AudioStreamPlayer2D").stop()
			bug.find_child("AudioStreamPlayer2D").autoplay = false
		var bug_valid = false
		for item in InventoryManager.collected_items:
			if bug.item_data.id == item.id:
				bug_valid = true
		

		bug.visible = bug_valid
		#bug.visible = true
