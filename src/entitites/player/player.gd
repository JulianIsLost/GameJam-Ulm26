extends CharacterBody2D

@export_group("Movement")
@export var speed = 300.0
@export var jump_velocity = -550.0

signal player_position(x_position, y_position)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		
	var direction = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * speed
	else:
		if is_on_floor():
			velocity.x = 0.0
		else:
			# raise multiplicative of delta to make stop faster
			velocity.x = move_toward(velocity.x, 0.0, delta * 500)
	
	move_and_slide()
	
	player_position.emit(position.x, position.y, delta)
