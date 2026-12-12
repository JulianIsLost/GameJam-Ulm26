extends Node2D

@export var bug_id = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	InventoryManager.inventory_updated.connect(update_visibility)

func update_visibility():
	var items = InventoryManager.collected_items
	for i in items:
		if i.id == bug_id:
			visible = true
