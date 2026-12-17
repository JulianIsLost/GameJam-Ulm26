class_name IceSkateAbility
extends BugAbility

@export var speed_multiplier: float = 2.8
@export var acceleration_multiplier: float = 0.04
@export var air_strafe_multiplier: float = 0.05

func on_equip(player: Player):
	player.is_sliding = true
	player.speed_multiplier = speed_multiplier
	player.acceleration_multiplier = acceleration_multiplier
	player.air_strafe_multiplier = air_strafe_multiplier

func on_unequip(player: Player):
	player.is_sliding = false
	player.reset_stat_multipliers()
