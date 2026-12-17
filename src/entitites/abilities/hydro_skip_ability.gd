class_name HydroSkipAbility
extends BugAbility

@export var water_jump_multiplier: float = 1.35

func on_equip(player: Player) -> void:
	player.set_collision_mask_value(7, true)

func on_unequip(player: Player) -> void:
	player.set_collision_mask_value(7, false)
	player.jump_multiplier = 1.0

func on_physics_tick(player: Player, _delta: float) -> void:
	if _is_on_water(player):
		player.jump_multiplier = water_jump_multiplier
	elif player._is_grounded():
		player.jump_multiplier = 1.0

func _is_on_water(player: Player) -> bool:
	for i in player.get_slide_collision_count():
		var collision := player.get_slide_collision(i)
		var collider := collision.get_collider()
		
		if collider is TileMapLayer:
			var tile_map := collider as TileMapLayer
			# Get the exact tile coordinates at the collision point (nudged slightly into the floor)
			var hit_pos := collision.get_position() - collision.get_normal() * 2.0
			var cell := tile_map.local_to_map(tile_map.to_local(hit_pos))
			var tile_data := tile_map.get_cell_tile_data(cell)
			if tile_data and tile_map.tile_set:
				for layer_idx in tile_map.tile_set.get_physics_layers_count():
					if (tile_map.tile_set.get_physics_layer_collision_layer(layer_idx) & (1 << 6)) != 0:
						if tile_data.get_collision_polygons_count(layer_idx) > 0:
							return true
		elif collider is CollisionObject2D and collider.get_collision_layer_value(7):
			return true
	return false
