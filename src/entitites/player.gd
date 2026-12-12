extends CharacterBody2D

@export_group("Movement")
var base_speed = 300.0
var base_jump_velocity = -550.0
var base_air_strafe_speed = 10
var base_accelleration = 10
var direction = null
var base_do_slide = false

var speed = base_speed
var jump_velocity = base_jump_velocity
var air_strafe_speed = base_air_strafe_speed
var accelleration = base_accelleration
var do_slide = base_do_slide

signal player_position(x_position, y_position)
signal took_damage

func _physics_process(delta: float) -> void:
	#------------------ BUG SETTINGS
	
	var current_bug_id = null
	if InventoryManager.equipped_item:
		current_bug_id = InventoryManager.equipped_item.id
	
	if current_bug_id:
		if current_bug_id == 1:
			do_slide = true
			accelleration = 0.5
			speed = 600
			air_strafe_speed = 0.5
		else:
			do_slide = base_do_slide
			accelleration = base_accelleration
			speed = base_speed
			air_strafe_speed = base_air_strafe_speed
	
	
	else:
		speed = base_speed
		jump_velocity = base_jump_velocity
		air_strafe_speed = base_air_strafe_speed
		accelleration = base_accelleration
		do_slide = base_do_slide
		
	if Input.is_action_just_pressed("jump") and is_on_ceiling():
		velocity.y = - jump_velocity
	#------------------ END BUG SETTINGS
	
	
	
	if not is_on_floor():
		if current_bug_id == 2:
			velocity -= get_gravity() * delta
		else:
			velocity += get_gravity() * delta
		#-------------------EXTRA BUG SETTING


	if (Input.is_action_pressed("jump") and is_on_floor()):
			velocity.y = jump_velocity
		
	#-------------------EXTRA BUG SETTING
	
	if position.y > 1500:
		on_damage()
		
	if position.y < -2000:
		on_damage()

	if direction != Input.get_axis("move_left", "move_right") and not do_slide and is_on_floor():
		velocity.x = 0
	direction = Input.get_axis("move_left", "move_right")
	
	if direction != 0.0 and is_on_floor():
		velocity.x = velocity.x + (direction * speed - velocity.x) * accelleration * delta
	elif direction != 0.0 and not is_on_floor():
		velocity.x = velocity.x * (1 - delta * air_strafe_speed) + direction * speed * delta * air_strafe_speed
	else:
		if is_on_floor() and not do_slide:
			velocity.x = 0.0
		elif not do_slide:
			# raise multiplicative of delta to make stop faster
			velocity.x = move_toward(velocity.x, 0.0, delta * 500)
	
	move_and_slide()
	
	player_position.emit(position.x, position.y, direction, delta)
	
func updateGravity(item : ItemData):
	print("step one")
	if item.id == 2:
			position.y -= 2
			print("step three")

func _ready():
	InventoryManager.item_equipped.connect(updateGravity)

func on_hazard(body: Node2D) -> void:
	on_damage()

func on_damage():
	took_damage.emit()
	InventoryManager.equipped_item = null
	await get_tree().create_timer(0.2).timeout
	get_tree().call_deferred("change_scene_to_file","res://scenes/levels/"+str(get_parent().name)+".tscn")

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().call_deferred("change_scene_to_file","res://scenes/levels/BaumLevel.tscn")
