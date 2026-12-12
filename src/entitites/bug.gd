extends Area2D

@export var radius_x: float = 40.0 # Horizontal orbit radius in pixels
@export var radius_y: float = 24.0 # Vertical orbit radius
@export var angular_speed: float = 3.0 # Radians per second

@export var item_data: ItemData
@export var isGrounded: bool

var center_position: Vector2
var angle: float = 0.0
var orbit_offset = Vector2(0,0)
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_position = position # Anchor center
	angle = randf() * TAU
	
	if item_data == null:
		item_data = create_item()
	
	find_child("Halo").self_modulate = item_data.bug_color


func create_item() -> ItemData:
	var fallback := ItemData.new()
	fallback.id = -1
	fallback.display_name = "Test Item"
	fallback.description = "Placeholder item for testing."
	
	var placeholder_icon := PlaceholderTexture2D.new()
	placeholder_icon.size = Vector2(32, 32)
	fallback.icon = placeholder_icon
	fallback.bug_hue = 0.0
	
	return fallback

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
		angle += angular_speed * delta
		var new_offset 
		if not isGrounded:
			new_offset = Vector2(
				cos(angle) * radius_x,
				sin(2.0 * angle) * radius_y
			)
		else:
			new_offset = Vector2(
				cos(angle) * radius_x,
				0.0
			)

		if new_offset.x < orbit_offset.x:
			find_child("AnimatedSprite2D").flip_h = true
		else:
			find_child("AnimatedSprite2D").flip_h = false

		orbit_offset = new_offset

		position = center_position + orbit_offset
	

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		InventoryManager.add_item(item_data)
		InventoryManager.equip_item(item_data)
		print(InventoryManager.equipped_item)
		queue_free()
