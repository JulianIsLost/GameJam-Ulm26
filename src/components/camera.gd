extends Node2D

var camera_speed_x = 1
var camera_speed_y = 100
var x_offset = 192
var y_offset = 128

var new_x
var dmg_color = Color(1.0, 0.0, 0.0, 0.596)
var wonky_mode = false
var total_time = 0

func _init() -> void:
	pass
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_tree().get_nodes_in_group("player")[0]
	print(position.x)
	transform = Transform2D(0, Vector2(player.position.x + x_offset, player.position.y - y_offset))
	print(position.x)
	player.player_position.connect(move_camera)
	player.took_damage.connect(on_damage)
	
	InventoryManager.item_equipped.connect(new_bug)
	
	print(get_tree().get_first_node_in_group("level"))
	if get_tree().get_first_node_in_group("level") and get_tree().get_first_node_in_group("level").name != "level_0":
		show_text()
	else:
		hide_text()
	
func _process(delta):
	if wonky_mode:
		total_time += delta
		rotation = sin(total_time) / 1.5
		print(rotation)
		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(find_child("Camera2D"), "zoom", Vector2(0.7, 0.7), 2.0)
	else:
		rotation = 0
		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(find_child("Camera2D"), "zoom", Vector2(1.0, 1.0), 0.5)


func move_camera(x_position, y_position, direction, delta):
	if x_position == null:
		x_position = position.x
	if y_position == null:
		y_position = position.y

	var new_y = y_position - y_offset
	var t
	
	if direction == -1:
		new_x = x_position - x_offset 
	elif direction == 1 or new_x == null:
		new_x = x_position + x_offset
	
	var lerp_x = position.x + (new_x - position.x) * delta * camera_speed_x
	#var lerp_y = position.y + (new_y - position.y) * delta * camera_speed_y
	
	t = Transform2D(0,Vector2(lerp_x, new_y))
	transform = t

func on_damage():
	find_child("ColorRect").color = dmg_color
	await get_tree().create_timer(0.5).timeout
	find_child("ColorRect").color = Color(1.0, 1.0, 1.0, 0.0)


func show_text():
	find_child("TextEdit").visible = true
	print("show")

func hide_text():
	print("hidde")
	find_child("TextEdit").visible = false
	
func new_bug(an_item):
	print(an_item)
	if an_item.id == 3:
		wonky_mode = true
