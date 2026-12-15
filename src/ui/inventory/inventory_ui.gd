extends Node2D

@onready var window_panel: PanelContainer = $PanelContainer
@onready var row_container: VBoxContainer = $PanelContainer/TextureRect/MarginContainer/VBoxContainer
@onready var name_label  = $NameLabel

var time_elapsed = 0
var fade_tween: Tween
var slots: Array[ItemSlot] = []

var islooping: bool = false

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
	
func _process(delta: float) -> void:
	time_elapsed += delta/2
	var selected_bug
	
	if InventoryManager.collected_items.size() != 0:
		selected_bug = int(time_elapsed) % InventoryManager.collected_items.size()
		if(slots[selected_bug].animated_sprite.visible):
			for bugSlot in slots:
				bugSlot.set_highlight(false)
			slots[selected_bug].set_highlight(true)
			set_nameLabel(selected_bug)

func toggle_menu() -> void:
	if window_panel.visible:
		close_menu()
	else:
		open_menu()

func open_menu(duration: float = 0.3) -> void:
	refresh_slots()
	
	if fade_tween:
		fade_tween.kill()
		
	window_panel.visible = true
	fade_tween = create_tween()
	fade_tween.tween_property(window_panel, "modulate:a", 1.0, duration)
	time_elapsed = 0
	islooping = true
	name_label.show()

func close_menu(duration: float = 0.3) -> void:
	islooping = false
	name_label.hide()
	if fade_tween:
		fade_tween.kill()
	
	fade_tween = create_tween()
	fade_tween.tween_property(window_panel, "modulate:a", 0.0, duration)
	# Hide the node only after it reaches 0 opacity so buttons aren't clickable while invisible
	fade_tween.tween_callback(window_panel.hide)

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
		
func set_nameLabel(index :int):
	var name = slots[index].item_data.display_name
	name_label.text = name
	
