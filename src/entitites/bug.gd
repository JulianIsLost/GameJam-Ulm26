extends Area2D

@export_group("Orbit Path")
@export var radius_x: float = 40.0 # Horizontal orbit radius in pixels
@export var radius_y: float = 24.0 # Vertical orbit radius
@export var angular_speed: float = 3.0 # Radians per second

var center_position: Vector2
var angle: float = 0.0
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_position = position # Anchor center
	angle = randf() * TAU

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	angle += angular_speed * delta

	var orbit_offset := Vector2(
		cos(angle) * radius_x,
		sin(2.0 * angle) * radius_y
	)

	position = center_position + orbit_offset
