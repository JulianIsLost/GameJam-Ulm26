extends CharacterBody2D

var base_speed = 300.0
var base_jump_velocity = -550.0
var base_air_strafe_speed = 10
var base_accelleration = 10
var direction = null

var speed = base_speed
var jump_velocity = base_jump_velocity
var air_strafe_speed = base_air_strafe_speed
var accelleration = base_accelleration
var do_slide = false
var in_water = false

@onready var animated_sprite = $AnimatedSprite2D
var is_catching = false

signal player_position(x_position, y_position)
signal took_damage
signal mud_splattered(amount: float)

var is_mudded = false

func _ready() -> void:
	InventoryManager.item_equipped.connect(updateGravity)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play("idle")
	animated_sprite.flip_h = true
	
func _on_animation_finished() -> void:
	if animated_sprite.animation == "catch":
		is_catching = false
		get_child(4).get_child(0).disabled = true
		animated_sprite.offset.x = 8.0

func _physics_process(delta: float) -> void:
	if (in_water):
		if (velocity.y > 60):
			velocity.y = 60
		if (velocity.abs().x > 60):
			velocity.x = velocity.x/velocity.abs().x * 60
		
	#------------------ BUG SETTINGS
	var current_bug_id = null
	if InventoryManager.equipped_item:
		current_bug_id = InventoryManager.equipped_item.id
	
		var mat := animated_sprite.material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("lighter_new", InventoryManager.equipped_item.bug_color.lightened(0.2))
			mat.set_shader_parameter("darker_new", InventoryManager.equipped_item.bug_color.darkened(0.2))
	else:
		var mat := animated_sprite.material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("lighter_new", Color(0.804, 0.29, 0.243, 1.0))
			mat.set_shader_parameter("darker_new", Color(0.663, 0.18, 0.137, 1.0))
		
	if current_bug_id == 1:
		do_slide = true
		accelleration = 0.3
		speed = 900
		air_strafe_speed = 0.3
	else:
		speed = base_speed
		jump_velocity = base_jump_velocity
		air_strafe_speed = base_air_strafe_speed
		accelleration = base_accelleration
		do_slide = false
	
	if current_bug_id == 0:
		set_collision_mask_value(8, false)
	else:
		set_collision_mask_value(8, true)
		
	if current_bug_id == 4:
		set_collision_mask_value(7, true)
	else:
		set_collision_mask_value(7, false)
	
	if Input.is_action_just_pressed("jump") and is_on_ceiling():
		velocity.y = -jump_velocity
		
	if current_bug_id == 5 and not is_mudded:
		await get_tree().timer(0.5).timeout
		is_mudded = true
		mud_splattered.emit(0.6)
	
	if current_bug_id != 5 and is_mudded:
		is_mudded = false
		var lvl_id = int(str(get_tree().get_first_node_in_group("level").name)[-1])
		if lvl_id == 5:
			print(get_tree())
			print(get_tree().root.get_children()[-1].get_children()[-1].get_children()[0])
			var rect = get_tree().root.get_children()[-1].get_children()[-1].get_children()[0]
			rect.clear_mud()
	#------------------ END BUG SETTINGS

	if not is_on_floor():
		if current_bug_id == 2:
			velocity -= get_gravity() * delta
		else:
			velocity += get_gravity() * delta

	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
			
	if Input.is_action_just_pressed("interact") and not is_catching:
		start_catch()

	if position.y > 1500 or position.y < -2000:
		on_damage()

	var input_dir = Input.get_axis("move_left", "move_right")
	if direction != input_dir and not do_slide and is_on_floor():
		velocity.x = 0
	direction = input_dir
	
	if direction != 0.0 and is_on_floor():
		velocity.x = velocity.x + (direction * speed - velocity.x) * accelleration * delta
	elif direction != 0.0 and not is_on_floor():
		velocity.x = velocity.x * (1 - delta * air_strafe_speed) + direction * speed * delta * air_strafe_speed
	else:
		if is_on_floor() and not do_slide:
			velocity.x = 0.0
		elif not do_slide:
			velocity.x = move_toward(velocity.x, 0.0, delta * 500)
	
	move_and_slide()
	update_animations()
	
	player_position.emit(position.x, position.y, direction, delta)

func update_animations() -> void:
	# Always allow sprite flipping based on movement direction
	if direction != 0.0:
		animated_sprite.flip_h = direction > 0

	# Priority 1: Catching
	if is_catching:
		# Offset 8px forward depending on facing direction (flip_h = true faces right in your setup)
		animated_sprite.offset.x = 8.0 if animated_sprite.flip_h else -8.0
		
		if animated_sprite.animation != "catch":
			animated_sprite.play("catch")
		return
	else:
		# Reset offset back to center for all other animations
		animated_sprite.offset.x = 0.0

	# Priority 2: Airborne (Jumping / Falling)
	if not is_on_floor():
		if animated_sprite.animation != "jump":
			animated_sprite.play("jump")
		return

	# Priority 3: Ground Movement
	if abs(velocity.x) > 10.0:
		if animated_sprite.animation != "walk":
			animated_sprite.play("walk")
	else:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")
	
func updateGravity(item : ItemData):
	if item.id == 2:
			position.y -= 2

func on_hazard(body: Node2D) -> void:
	on_damage()

func on_damage():
	took_damage.emit()
	InventoryManager.equipped_item = null
	await get_tree().create_timer(0.2).timeout
	get_tree().call_deferred("change_scene_to_file","res://scenes/levels/"+str(get_parent().name)+".tscn")

func _input(event):
	if get_tree().get_first_node_in_group("level"):
		if event.is_action_pressed("ui_cancel") and not get_tree().get_first_node_in_group("level").name == "level_0":
			if InventoryManager.equipped_item:
				InventoryManager.add_item(InventoryManager.equipped_item)
				InventoryManager.equipped_item = null
				get_tree().call_deferred("change_scene_to_file","res://scenes/levels/BaumLevel.tscn")


func on_water(body: Node2D) -> void:
	in_water= true
	
func start_catch() -> void:
	is_catching = true
	get_child(4).get_child(0).disabled = false
	animated_sprite.stop()
	animated_sprite.play("catch")

func on_water_exit(body: Node2D) -> void:
	in_water = false
