extends CanvasLayer

const ITEM_SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory/item_slot.tscn")

@onready var window_panel: PanelContainer = $PanelContainer
@onready var item_grid: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/ItemGrid
@onready var close_button: TextureButton = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	window_panel.hide()
	close_button.pressed.connect(close_menu)
	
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
	for child in item_grid.get_children():
		child.queue_free()
	
	for item in InventoryManager.collected_items:
		var slot: ItemSlot = ITEM_SLOT_SCENE.instantiate()
		item_grid.add_child(slot)
		
		var is_equipped: bool = (InventoryManager.equipped_item == item)
		slot.setup(item, is_equipped)
		slot.slot_selected.connect(_on_item_selected)

func _on_item_selected(item: ItemData) -> void:
	InventoryManager.equip_item(item)

func _on_item_equipped(_item: ItemData) -> void:
	refresh_slots()
