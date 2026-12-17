class_name Player
extends CharacterBody2D

signal took_damage
signal mud_splattered(amount: float)
signal player_position(x_position, y_position)

@onready var animated_sprite = $AnimatedSprite2D
@onready var net_hitbox = $Area2DNet/CollisionShape2D

# Base movement constants
const BASE_SPEED: float = 300.0
const BASE_JUMP_VELOCITY: float = -565.0
const BASE_AIR_STRAFE_SPEED: float = 10.0
const BASE_ACCELERATION: float = 10.0
const WATER_MAX_SPEED: float = 60.0

const STALL_FALL_SPEED: float = 35.0
const STALL_DURATION: float = 0.16
const GROUND_NUDGE_SPEED: float = 160.0
const NUDGE_FRICTION: float = 900.0

const COYOTE_DURATION: float = 0.12
const JUMP_BUFFER_DURATION: float = 0.12
const JUMP_CUT_MULTIPLIER: float = 0.5

# Stat multipliers (modified by BugAbilities)
var speed_multiplier: float = 1.0
var jump_multiplier: float = 1.0
var air_strafe_multiplier: float = 1.0
var acceleration_multiplier: float = 1.0
var gravity_multiplier: int = 1
var is_sliding: bool = false

# Environment & action flags
enum State { IDLE, WALK, AIR }
var current_state: State = State.IDLE
var current_level_id: int
var current_bug_id: int
var in_water: bool = false
var is_catching: bool = false

var can_air_stall: bool = true
var stall_timer: float = 0.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

var passive_bug: BugData
var active_bug: BugData

func _ready() -> void:
	InventoryManager.loadout_changed.connect(_on_loadout_changed)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	
	if get_tree().get_first_node_in_group("level") != null:
		current_level_id = int(str(get_tree().get_first_node_in_group("level").name)[-1])
	
	animated_sprite.play("idle")
	
	# Apply whatever bugs are already equipped when the level loads
	_on_loadout_changed(InventoryManager.passive_bug, InventoryManager.active_bug)

# ==============================================================================
# MAIN LOOP
# ==============================================================================

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("move_left", "move_right")
	
	_update_jump_timers(delta)
	_handle_inputs()
	_update_move_state(input_dir)
	_apply_movement(delta, input_dir)
	_apply_environment_caps()
	
	if passive_bug and passive_bug.ability:
		passive_bug.ability.on_physics_tick(self, delta)
	if active_bug and active_bug.ability:
		active_bug.ability.on_physics_tick(self, delta)
		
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
	elif abs(input_dir) > 0.0 or (is_sliding and abs(velocity.x) > 0.0):
		current_state = State.WALK
		_reset_stall()
	else:
		current_state = State.IDLE
		_reset_stall()

func _apply_movement(delta: float, input_dir: float) -> void:
	_apply_gravity(delta)
	
	var current_speed := BASE_SPEED * speed_multiplier
	var current_acceleration := BASE_ACCELERATION * acceleration_multiplier
	var current_air_strafe := BASE_AIR_STRAFE_SPEED * air_strafe_multiplier
	
	if is_catching and current_state != State.AIR and not is_sliding:
		velocity.x = move_toward(velocity.x, 0.0, NUDGE_FRICTION * delta)
		return
	
	match current_state:
		State.IDLE:
			if not is_sliding:
				velocity.x = 0.0
		State.WALK:
			velocity.x = velocity.x + (input_dir * current_speed - velocity.x) * current_acceleration * delta
		State.AIR:
			velocity.x = velocity.x * (1.0 - delta * current_air_strafe) + input_dir * current_speed * delta * current_air_strafe

func _apply_environment_caps() -> void:
	if in_water and not get_collision_mask_value(7):
		velocity.y = minf(velocity.y, WATER_MAX_SPEED)
		velocity.x = clampf(velocity.x, -WATER_MAX_SPEED, WATER_MAX_SPEED)

func _apply_gravity(delta: float) -> void:
	if not _is_grounded():
		var is_falling := (gravity_multiplier > 0 and velocity.y > 0.0) or (gravity_multiplier < 0 and velocity.y < 0.0)
		
		if stall_timer > 0.0 and is_falling:
			stall_timer -= delta
			if gravity_multiplier > 0:
				velocity.y = min(velocity.y, STALL_FALL_SPEED)
			else:
				velocity.y = max(velocity.y, -STALL_FALL_SPEED)
		else:
			stall_timer = max(0.0, stall_timer - delta)
			velocity += get_gravity() * gravity_multiplier * delta

func _reset_stall() -> void:
	stall_timer = 0.0
	can_air_stall = true

func _is_grounded() -> bool:
	return (gravity_multiplier > 0 and is_on_floor()) or (gravity_multiplier < 0 and is_on_ceiling())

func reset_stat_multipliers() -> void:
	speed_multiplier = 1.0
	jump_multiplier = 1.0
	air_strafe_multiplier = 1.0
	acceleration_multiplier = 1.0
	gravity_multiplier = 1
	is_sliding = false

# ==============================================================================
# ACTIONS & INPUTS
# ==============================================================================

func _update_jump_timers(delta: float) -> void:
	if _is_grounded():
		coyote_timer = COYOTE_DURATION
	else:
		coyote_timer = max(0.0, coyote_timer - delta)
		
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_DURATION
	else:
		jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

func _handle_inputs() -> void:
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		var effective_jump := BASE_JUMP_VELOCITY * jump_multiplier
		velocity.y = effective_jump if gravity_multiplier > 0 else -effective_jump
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
	
	if Input.is_action_just_released("jump"):
		if gravity_multiplier > 0 and velocity.y < 0.0:
			velocity.y *= JUMP_CUT_MULTIPLIER
		elif gravity_multiplier < 0 and velocity.y > 0.0:
			velocity.y *= JUMP_CUT_MULTIPLIER

	if Input.is_action_just_pressed("catch") and not is_catching:
		_start_catch()
		
	if Input.is_action_just_pressed("use_ability") and active_bug and active_bug.ability:
		active_bug.ability.on_activate(self)

func _start_catch() -> void:
	if current_state == State.AIR:
		if can_air_stall:
			can_air_stall = false
			stall_timer = STALL_DURATION
	else:
		var facing := 1 if animated_sprite.flip_h else -1
		velocity.x += facing * GROUND_NUDGE_SPEED
	
	net_hitbox.disabled = false
	is_catching = true
	animated_sprite.play("catch")

func _on_animation_finished() -> void:
	match animated_sprite.animation:
		"catch":
			net_hitbox.disabled = true
			is_catching = false
			current_state = State.IDLE

func _input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("level"):
		if event.is_action_pressed("ui_cancel") and not get_tree().get_first_node_in_group("level").name == "level_0":
			get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/BaumLevel.tscn")

# ==============================================================================
# VISUALS & ANIMATION
# ==============================================================================

func _update_visuals(input_dir: float) -> void:
	if input_dir != 0.0:
		animated_sprite.flip_h = input_dir > 0
		$Area2DNet.scale.x = -1.0 if animated_sprite.flip_h else 1.0
		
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

func _on_loadout_changed(new_passive: BugData, new_active: BugData) -> void:
	# 1. Clean up old abilities
	if passive_bug and passive_bug.ability:
		passive_bug.ability.on_unequip(self)
	if active_bug and active_bug.ability:
		active_bug.ability.on_unequip(self)
		
	reset_stat_multipliers()
	
	# 2. Assign new bugs
	passive_bug = new_passive
	active_bug = new_active
	
	# 3. Equip new abilities & update dress shader
	var mat := animated_sprite.material as ShaderMaterial
	if passive_bug:
		if mat:
			mat.set_shader_parameter("lighter_new", passive_bug.bug_color.lightened(0.2))
			mat.set_shader_parameter("darker_new", passive_bug.bug_color.darkened(0.2))
		if passive_bug.ability:
			passive_bug.ability.on_equip(self)
	elif mat:
		mat.set_shader_parameter("lighter_new", Color(0.804, 0.29, 0.243, 1.0))
		mat.set_shader_parameter("darker_new", Color(0.663, 0.18, 0.137, 1.0))
		
	if active_bug and active_bug.ability:
		active_bug.ability.on_equip(self)

# ==============================================================================
# HAZARDS & ENVIRONMENT SIGNALS
# ==============================================================================

func _on_damage_taken(_body: Node2D) -> void:
	took_damage.emit()
	await get_tree().create_timer(0.2).timeout
	get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/" + str(get_parent().name) + ".tscn")

func _check_out_of_bounds() -> void:
	if position.y > 1500 or position.y < -2000:
		_on_damage_taken(null)

func _on_water_enter(_body: Node2D) -> void:
	in_water = true

func _on_water_exit(_body: Node2D) -> void:
	in_water = false
