extends CanvasLayer

@onready var window_panel: PanelContainer = $PanelContainer
@onready var close_button: TextureButton = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/CloseButton
@onready var item_slot: ItemSlot = $PanelContainer/TextureRect/MarginContainer/VBoxContainer/HBoxContainer/ItemSlot1

func _ready() -> void:
	window_panel.hide()
	
	InventoryManager.inventory_updated.connect(refresh_slots)
	InventoryManager.item_equipped.connect(_on_item_equipped)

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
	var items: Array = InventoryManager.collected_items
	
	for i in items:
		var bug: Sprite2D = items[i]
		find.add_child(slot)
	
		if i < items.size():
			var item: ItemData = items[i]
			var is_equipped: bool = (InventoryManager.equipped_item == item)
			slot.setup(item, is_equipped)
			slot.slot_selected.connect(_on_item_selected)
			
		else:
			slot.setup(null, false)
	

func _on_item_selected(item: ItemData) -> void:
	if item != null:
		InventoryManager.equip_item(item)

func _on_item_equipped(_item: ItemData) -> void:
	refresh_slots()
