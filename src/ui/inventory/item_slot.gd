class_name ItemSlot
extends TextureButton

signal slot_selected(bug: BugData)

@onready var slot_icon: TextureRect = $SlotIcon
@onready var animated_sprite: AnimatedSprite2D = $BugIcon
@onready var highlight_icon: TextureRect = $HighlightIcon

var bug_data: BugData

func _ready() -> void:
	pressed.connect(_on_pressed)

func setup(bug: BugData, is_equipped: bool) -> void:
	bug_data = bug
	if bug == null:
		animated_sprite.stop()
		animated_sprite.hide()
		disabled = true
		return
	
	animated_sprite.sprite_frames = bug.icon
	animated_sprite.show()
	animated_sprite.play("default")
	disabled = is_equipped

func _on_pressed() -> void:
	if bug_data:
		slot_selected.emit(bug_data)
		
func set_highlight(isVisible : bool) -> void:
	if isVisible:
		highlight_icon.show()
	else:
		highlight_icon.hide()
	
