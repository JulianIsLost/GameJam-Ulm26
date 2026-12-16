extends CharacterBody2D

signal took_damage
signal mud_splattered(amount: float)
signal player_position(x_position, y_position)

@onready var animated_sprite = $AnimatedSprite2D
@onready var net_hitbox = $Area2DNet/CollisionShape2D

# Base movement constants
const base_speed = 300.0
const base_jump_velocity = -565.0
const base_air_strafe_speed = 10
const base_acceleration = 10
const water_max_speed = 60

const stall_fall_speed: float = 35.0
const stall_duration: float = 0.16
const ground_nudge_speed: float = 160.0
const nudge_friction: float = 900.0

const coyote_duration: float = 0.12
const jump_buffer_duration: float = 0.12
const jump_cut_multiplier: float = 0.5

# Active movement constants (modified by bugs)
var speed = base_speed
var jump_velocity = base_jump_velocity
var air_strafe_speed = base_air_strafe_speed
var acceleration = base_acceleration
var gravity_multiplier = 1
var is_sliding: bool = false

# Environment & action flags
enum State { IDLE, WALK, AIR }
var current_state: State = State.IDLE
var current_level_id: int
var current_bug_id: int
var in_water: bool = false
var is_catching: bool = false

var can_air_stall: bool = true
var stall_timer:float = 0.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

func _ready() -> void:
	InventoryManager.item_equipped.connect(_on_item_equipped)
	InventoryManager.item_unequipped.connect(_on_item_unequipped)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	
	if get_tree().get_first_node_in_group("level") != null:
		current_level_id = int(str(get_tree().get_first_node_in_group("level").name)[-1])
	
	if InventoryManager.equipped_item:
		_on_item_equipped(InventoryManager.equipped_item)
	animated_sprite.play("idle")

# ==============================================================================
# MAIN LOOP
# ==============================================================================

func _physics_process(delta: float) -> void:
	var input_dir = Input.get_axis("move_left", "move_right")
	
	_update_jump_timers(delta)
	_handle_inputs()
	_update_move_state(input_dir)
	_apply_movement(delta, input_dir)
	_apply_environment_caps()
	
	move_and_slide()
	
	_check_out_of_bounds()
	_update_visuals(input_dir)
	player_position.emit(position.x, position.y, input_dir, delta)

# ==============================================================================
# MOVEMENT & STATE MACHINE
# ==============================================================================

func _update_move_state(input_dir: float) -> void:
	if not _is_grounded():
		current_state = State.AIR
	elif abs(input_dir) > 0.0 or (is_sliding and abs(velocity.x) > 0):
		current_state = State.WALK
		_reset_stall()
	else:
		current_state = State.IDLE
		_reset_stall()

func _apply_movement(delta: float, input_dir: int) -> void:
	_apply_gravity(delta)
	
	if is_catching and current_state != State.AIR and not is_sliding:
		velocity.x = move_toward(velocity.x, 0.0, nudge_friction * delta)
		return
	
	match current_state:
		State.IDLE:
			if not is_sliding:
				velocity.x = 0
		State.WALK:
			velocity.x = velocity.x + (input_dir * speed - velocity.x) * acceleration * delta
		State.AIR:
			velocity.x = velocity.x * (1 - delta * air_strafe_speed) + input_dir * speed * delta * air_strafe_speed

func _apply_environment_caps() -> void:
	if in_water:
		velocity.y = minf(velocity.y, water_max_speed)
		velocity.x = clampf(velocity.x, -water_max_speed, water_max_speed)

func _apply_gravity(delta: float) -> void:
	if not _is_grounded():
		var is_falling := (gravity_multiplier > 0 and velocity.y > 0.0) or (gravity_multiplier < 0 and velocity.y < 0.0)
		
		if stall_timer > 0.0 and is_falling:
			stall_timer -= delta
			if gravity_multiplier > 0:
				velocity.y = min(velocity.y, stall_fall_speed)
			else:
				velocity.y = max(velocity.y, -stall_fall_speed)
		else:
			stall_timer = max(0.0, stall_timer - delta)
			velocity += get_gravity() * gravity_multiplier * delta

func _reset_stall() -> void:
	stall_timer = 0.0
	can_air_stall = true

func _is_grounded() -> bool:
	return (gravity_multiplier > 0 and is_on_floor()) or (gravity_multiplier < 0 and is_on_ceiling())

# ==============================================================================
# ACTIONS & INPUTS
# ==============================================================================

func _update_jump_timers(delta: float) -> void:
	if _is_grounded():
		coyote_timer = coyote_duration
	else:
		coyote_timer = max(0.0, coyote_timer - delta)
		
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_duration
	else:
		jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

func _handle_inputs() -> void:
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity if gravity_multiplier > 0 else -jump_velocity
		coyote_timer = 0
		jump_buffer_timer = 0
	
	if Input.is_action_just_released("jump"):
		if gravity_multiplier > 0 and velocity.y < 0.0:
			velocity.y *= jump_cut_multiplier
		elif gravity_multiplier < 0 and velocity.y > 0.0:
			velocity.y *= jump_cut_multiplier

	if Input.is_action_just_pressed("interact") and not is_catching:
		_start_catch()

func _start_catch() -> void:
	if current_state == State.AIR:
		if can_air_stall:
			can_air_stall = false
			stall_timer = stall_duration
	else:
		var facing = 1 if animated_sprite.flip_h else -1
		velocity.x += facing * ground_nudge_speed
	
	net_hitbox.disabled = false
	is_catching = true
	animated_sprite.play("catch")

func _on_animation_finished() -> void:
	match animated_sprite.animation:
		"catch":
			net_hitbox.disabled = true
			is_catching = false
			current_state = State.IDLE

func _input(event):
	if get_tree().get_first_node_in_group("level"):
		if event.is_action_pressed("ui_cancel") and not get_tree().get_first_node_in_group("level").name == "level_0":
			if InventoryManager.equipped_item:
				#InventoryManager.add_item(InventoryManager.equipped_item)
				InventoryManager.unequip_item()
			get_tree().call_deferred("change_scene_to_file","res://scenes/levels/BaumLevel.tscn")

# ==============================================================================
# VISUALS & ANIMATION
# ==============================================================================

func _update_visuals(input_dir: int) ->void:
	if input_dir != 0.0:
		animated_sprite.flip_h = input_dir > 0
		
	if is_catching:
		animated_sprite.offset.x = 8.0 if animated_sprite.flip_h else -8.0
		if animated_sprite.animation != "catch":
			animated_sprite.play("catch")
		return
		
	animated_sprite.offset.x = 0.0
	
	var target_anim := "idle"
	match current_state:
		State.AIR:
			target_anim = "jump"
		State.WALK:
			target_anim = "walk"
		State.IDLE:
			target_anim = "idle"

	if animated_sprite.animation != target_anim:
		animated_sprite.play(target_anim)

# ==============================================================================
# BUG ABILITIES & SHADERS (Event-Driven)
# ==============================================================================

func _on_item_equipped(item : ItemData) -> void:
	if item:
		var mat := animated_sprite.material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("lighter_new", InventoryManager.equipped_item.bug_color.lightened(0.2))
			mat.set_shader_parameter("darker_new", InventoryManager.equipped_item.bug_color.darkened(0.2))

		match item.id:
			0:
				set_collision_mask_value(8, false)
			1:
				is_sliding = true
				speed = 900
				acceleration = 0.3
				air_strafe_speed = 0.3
			2:
				gravity_multiplier = -1
			3:
				pass
			4:
				set_collision_mask_value(7, true)
			5:
				mud_splattered.emit(0.6)
	
func _on_item_unequipped(item : ItemData) -> void:
	var mat := animated_sprite.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("lighter_new", Color(0.804, 0.29, 0.243, 1.0))
		mat.set_shader_parameter("darker_new", Color(0.663, 0.18, 0.137, 1.0))
	
	if not item:
		return
	
	match item.id:
		0:
			set_collision_mask_value(8, true)
		1:
			is_sliding = false
			speed = base_speed
			air_strafe_speed = base_air_strafe_speed
			acceleration = base_acceleration
		2:
			gravity_multiplier = 1
		3: 
			pass
		4:
			set_collision_mask_value(7, false)
		5:
			pass

# ==============================================================================
# HAZARDS & ENVIRONMENT SIGNALS
# ==============================================================================

func _on_damage_taken(body: Node2D):
	took_damage.emit()
	InventoryManager.unequip_item()
	await get_tree().create_timer(0.2).timeout
	get_tree().call_deferred("change_scene_to_file","res://scenes/levels/"+str(get_parent().name)+".tscn")

func _check_out_of_bounds() -> void:
	if position.y > 1500 or position.y < -2000:
		_on_damage_taken(null)

func _on_water_enter(body: Node2D) -> void:
	in_water = true

func _on_water_exit(body: Node2D) -> void:
	in_water = false
