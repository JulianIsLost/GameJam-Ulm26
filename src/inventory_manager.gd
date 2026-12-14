extends Node

signal inventory_updated
signal item_equipped(item: ItemData)
signal item_unequipped(item: ItemData)

var collected_items: Array[ItemData] = []
var equipped_item: ItemData = null

func add_item(item: ItemData) -> void:
	if not collected_items.has(item):
		collected_items.append(item)
		inventory_updated.emit()

func find_item(item: ItemData):
	equipped_item = item
	item_equipped.emit(item)

func unequip_item() -> void:
	var temp = equipped_item
	equipped_item = null
	item_unequipped.emit(temp)
