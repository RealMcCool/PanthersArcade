class_name GameSettings extends Resource

@export_range(1,20,1) var first_wave_enemy_count := 2 # Number of enemies that spawn in the first wave
@export_range(1,25,1) var max_enemy_count := 7 # Number of maximum enemies per wave
@export_range(0,10,1) var mini_boss_every := 5 # Number of waves between mini boss spawns; if 0, should never spawn bosses

#@export var enemy_types := # I don't know what type of variable this should be saved as; but can select from ranged, normal, gravity
@export_range(0.5,2.0,0.1) var player_speed_multiplier := 1.0 # Mutiplies the player's base speed by this number (range: 0.5, 2?)
@export_range(0.5,2.0,0.1) var enemy_speed_multiplier := 1.0 # Multiplies the enemies' speeds by this number

@export_range(0.5,2.0,0.1) var rewind_length_multiplier := 1.0 # Increment for how much the player's rewind bar increases upon collecting a powerup
#rewind_length_increment = max_max_rewind_length/8, line 53 of player script

@export var spawn_healing := true # Determines whether or not healing will spawn
@export var spawn_powerups := true # Determines whether or not powerups will spawn


func is_equal_to(other: GameSettings) -> bool:
	if first_wave_enemy_count != other.first_wave_enemy_count:
		return false
	if max_enemy_count != other.max_enemy_count:
		return false
	if mini_boss_every != other.mini_boss_every:
		return false
	if player_speed_multiplier != other.player_speed_multiplier:
		return false
	if enemy_speed_multiplier != other.enemy_speed_multiplier:
		return false
	if rewind_length_multiplier != other.rewind_length_multiplier:
		return false
	if spawn_healing != other.spawn_healing:
		return false
	if spawn_powerups != other.spawn_powerups:
		return false
	return true
