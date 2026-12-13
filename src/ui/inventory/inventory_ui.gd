extends CanvasLayer

@onready var window_panel: PanelContainer = $PanelContainer
@onready var row_container: VBoxContainer = $PanelContainer/TextureRect/MarginContainer/VBoxContainer

var slots: Array[ItemSlot] = []

func _ready() -> void:
	window_panel.hide()
	
	for row in row_container.get_children():
		for child in row.get_children():
			if child is ItemSlot:
				slots.append(child)
				child.slot_selected.connect(_on_item_selected)
	
	InventoryManager.inventory_updated.connect(refresh_slots)
	InventoryManager.item_equipped.connect(_on_item_equipped)
	refresh_slots()

func toggle_menu() -> void:
	if window_panel.visible:
		close_menu()
	else:
		open_menu()

func open_menu() -> void:
	refresh_slots()
	window_panel.show()

func close_menu() -> void:
	window_panel.hide()

func refresh_slots() -> void:
	var items: Array[ItemData] = InventoryManager.collected_items
	
	for i in slots.size():
		if i < items.size():
			var item: ItemData = items[i]
			var is_equipped: bool = (InventoryManager.equipped_item == item)
			slots[i].setup(item, is_equipped)
		else:
			slots[i].setup(null, false)

func _on_item_selected(item: ItemData) -> void:
	if item != null:
		InventoryManager.equip_item(item)

func _on_item_equipped(_item: ItemData) -> void:
	refresh_slots()
