extends Area2D

@export var radius_x: float = 40.0 # Horizontal orbit radius in pixels
@export var radius_y: float = 24.0 # Vertical orbit radius
@export var angular_speed: float = 3.0 # Radians per second

@export var item_data: ItemData
@export var isGrounded: bool
@export var swap_axes: bool = false
@export var max_distance = 1
@export var speed = 1.0

var center_position: Vector2
var angle: float = 0.0
var orbit_offset = Vector2(0,0)

var old_x = 0
var old_y = 0

var flap_sound: AudioStreamPlayer2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_position = position # Anchor center
	area_entered.connect(_on_area_entered)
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
	
		if swap_axes:
			var temp = orbit_offset.x
			orbit_offset.x = orbit_offset.y
			orbit_offset.y = temp

		angle += angular_speed * delta * speed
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

		orbit_offset = new_offset * max_distance
		
		if swap_axes:
			var temp = orbit_offset.x
			orbit_offset.x = orbit_offset.y
			orbit_offset.y = temp
		position = center_position + orbit_offset
		
		if not swap_axes:
			if position.x < old_x:
				find_child("AnimatedSprite2D").flip_h = true
			else:
				find_child("AnimatedSprite2D").flip_h = false
		else:
			if position.y > old_y:
				find_child("AnimatedSprite2D").flip_h = true
			else:
				find_child("AnimatedSprite2D").flip_h = false
		old_x = position.x
		old_y = position.y

func _on_area_entered(body: Node2D) -> void:
	if body.is_in_group("playerNet"):
		InventoryManager.find_item(item_data)
		
		$CollisionShape2D.set_deferred("disabled", true)
	
		# Snap immediately to pure white
		var mat := sprite.material as ShaderMaterial
		mat.set_shader_parameter("flash_amount", 1.0)
		
		var tween := create_tween().set_parallel(true)
		# Fade the white flash back out over 0.15s (or leave at 1.0 to disappear as a white spark)
		tween.tween_method(
			func(val: float): mat.set_shader_parameter("flash_amount", val),
			1.0, 0.0, 0.6
		)
		# Pop scale up, then shrink to zero
		tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.08).set_ease(Tween.EASE_OUT)
		tween.chain().tween_property(self, "scale", Vector2.ZERO, 0.2).set_ease(Tween.EASE_IN)
		
		await tween.finished
		queue_free()
