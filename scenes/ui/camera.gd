extends Node2D

var camera_speed = 5
var x_offset = 200
var y_offset = 150

var new_x

func _init() -> void:
	pass
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_tree().get_nodes_in_group("player")[0]
	player.player_position.connect(move_camera)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func move_camera(x_position, y_position, direction, delta):
	if x_position == null:
		x_position = position.x
	if y_position == null:
		y_position = position.y
		
	var new_y = y_position - y_offset
	var lerped
	var t
	
	if direction == -1:
		new_x = x_position - x_offset 
	elif direction == 1 or new_x == null:
		new_x = x_position + x_offset
	
	lerped = Vector2(position.x,position.y).lerp(Vector2(new_x,new_y),delta * camera_speed)
	t = Transform2D(0,lerped)
	transform = t
