extends CharacterBody2D

enum State { PATROL, FLEE }

@export_group("Movement")
@export var patrol_speed = 150

@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var detection_zone: Area2D = $DetectionZone

var current_state: State = State.PATROL
var direction: float = 1.0 # 1.0 = right, -1.0 = left

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	match current_state:
		State.PATROL:
			_process_patrol()
		State.FLEE:
			_process_flee()

	move_and_slide()

func _process_patrol() -> void:
	if is_on_floor() and (wall_ray.is_colliding() or not ledge_ray.is_colliding()):
		_set_direction(-direction)
		
	velocity.x = direction * patrol_speed
	
func _process_flee() -> void:
	pass

func _set_direction(new_dir: float) -> void:
	direction = new_dir
	_update_raycast_directions()

func _update_raycast_directions() -> void:
	wall_ray.target_position.x = abs(wall_ray.target_position.x) * direction
	ledge_ray.position.x = abs(ledge_ray.position.x) * direction
