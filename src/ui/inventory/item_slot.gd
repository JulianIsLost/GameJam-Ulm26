class_name ItemSlot
extends TextureButton

signal slot_selected(item: ItemData)

@onready var slot_icon: TextureRect = $SlotIcon
@onready var item_icon: TextureRect = $ItemIcon

var item_data: ItemData

func _ready() -> void:
	pressed.connect(_on_pressed)

func setup(item: ItemData, is_equipped: bool) -> void:
	item_data = item
	
	if item == null:
		item_icon.texture = item.icon
		item_icon.hide()
		tooltip_text = ""
		disabled = true
		return
	
	item_icon.texture = item.icon
	item_icon.show()
	tooltip_text = "%s\n%s" % [item.display_name, item.description]
	disabled = is_equipped

func _on_pressed() -> void:
	if item_data:
		slot_selected.emit(item_data)
