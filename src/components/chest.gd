extends Area2D

@export var inventory_ui: CanvasLayer
var player_in_range: bool = false

func _ready() -> void:
	body_entered.connect(func(body): 
		if body.is_in_group("player"): 
			inventory_ui.toggle_menu())
	body_exited.connect(func(body):
		if body.is_in_group("player"):
			player_in_range = false
			if inventory_ui:
				inventory_ui.close_menu()
	)
