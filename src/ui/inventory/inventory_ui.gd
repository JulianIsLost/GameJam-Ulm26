extends CanvasLayer

const ITEM_SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory/item_slot.tscn")
const MAX_SLOTS: int = 8
const GRID_COLUMNS: int = 2


@onready var window_panel: PanelContainer = $PanelContainer
@onready var item_grid: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/ItemGrid
@onready var close_button: TextureButton = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	item_grid.columns = GRID_COLUMNS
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
		
	var items: Array = InventoryManager.collected_items
		
	for i in range (MAX_SLOTS):
		var slot: ItemSlot = ITEM_SLOT_SCENE.instantiate()
		item_grid.add_child(slot)
	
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
