class_name ItemSlot
extends TextureButton

signal slot_selected(item: ItemData)

@onready var item_icon: TextureRect = $ItemIcon
@onready var equipped_badge: Control = $EquippedBadge

var item_data: ItemData

func _ready() -> void:
	pressed.connect(_on_pressed)

func setup(item: ItemData, is_equipped: bool) -> void:
	item_data = item
	item_icon.texture = item.icon
	tooltip_text = "%s\n%s" % [item.display_name, item.description]
	equipped_badge.visible = is_equipped
	disabled = is_equipped

func _on_pressed() -> void:
	if item_data:
		slot_selected.emit(item_data)
