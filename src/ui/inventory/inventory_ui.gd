extends Node2D

@onready var window_panel: PanelContainer = $PanelContainer
@onready var row_container: VBoxContainer = $PanelContainer/TextureRect/MarginContainer/VBoxContainer
@onready var name_label  = $NameLabelOld 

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
	InventoryManager.loadout_changed.connect(_on_item_equipped)
	refresh_slots()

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
	islooping = true
	name_label.show()
	
	slot_loop(0)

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
	var bugs: Array[BugData] = InventoryManager.collected_items
	
	for i in slots.size():
		if i < bugs.size():
			var bug: BugData = bugs[i]
			var is_equipped: bool = (InventoryManager.passive_bug == bug) or (InventoryManager.active_bug == bug)
			slots[i].setup(bug, is_equipped)
		else:
			slots[i].setup(null, false)

func _on_item_selected(bug: BugData) -> void:
	if bug != null:
		InventoryManager.equip_bug(bug)

func _on_item_equipped(_bug: BugData) -> void:
	refresh_slots()

func slot_loop(loopPos : int):
	if (loopPos >= slots.size()):
		loopPos = 0
	if(islooping):
		for slot in range(loopPos, slots.size()):
			if(slots[slot].animated_sprite.visible):
				for bugSlot in slots:
					bugSlot.set_highlight(false)
				slots[slot].set_highlight(true)
				set_nameLabel(slot)
				await get_tree().create_timer(3.0).timeout
		##slot_loop(loopPos + 1)
		
func set_nameLabel(index :int):
	var name = slots[index].bug_data.bug_name
	name_label.text = name
	
