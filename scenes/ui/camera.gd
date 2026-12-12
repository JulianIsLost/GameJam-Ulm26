extends Node2D

@export var camera_speed = 5

func _init() -> void:
	pass
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_tree().get_nodes_in_group("player")[0]
	player.player_position.connect(move_camera)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func move_camera(x_position, y_position, delta):
	var lerped = Vector2(position.x,position.y).lerp(Vector2(x_position,y_position),delta * camera_speed)
	var t = Transform2D(0,lerped)
	transform = t
