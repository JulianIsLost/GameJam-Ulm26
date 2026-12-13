class_name ItemSlot
extends TextureButton

signal slot_selected(item: ItemData)

@onready var slot_icon: TextureRect = $SlotIcon
@onready var animated_sprite: AnimatedSprite2D = $BugIcon
@onready var highlight_icon: TextureRect = $HighlightIcon

var item_data: ItemData

func _ready() -> void:
	pressed.connect(_on_pressed)

func setup(item: ItemData, is_equipped: bool) -> void:
	item_data = item
	if item == null:
		animated_sprite.stop()
		animated_sprite.hide()
		disabled = true
		return
	
	animated_sprite.sprite_frames = item.sprite_frames
	animated_sprite.show()
	animated_sprite.play("default")
	disabled = is_equipped

func _on_pressed() -> void:
	if item_data:
		slot_selected.emit(item_data)
		
func set_highlight(isVisible : bool) -> void:
	if isVisible:
		highlight_icon.show()
	else:
		highlight_icon.hide()
	
