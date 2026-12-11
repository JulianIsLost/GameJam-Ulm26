extends CharacterBody2D


@export var speed = 300.0
@export var jump_velocity = -400.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
		
	var direction = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * speed
	else:
		velocity.x = 0
	
	move_and_slide()
