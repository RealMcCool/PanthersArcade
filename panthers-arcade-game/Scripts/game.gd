class_name Game extends Node2D

@onready var root : Root = get_tree().get_first_node_in_group("root")
@onready var ui := $UI
@onready var player : Player = $Player
@onready var background := $Background
@onready var score_multiplier_timer := $ScoreMultiplierTimer # remove?
@onready var background_music := $Sounds/BackgroundMusic
@onready var enemy_death := $Sounds/EnemyDeath
@onready var player_death_sound := $Sounds/PlayerDeath
@onready var wave_completion_sound := $Sounds/WaveCompletion

var min_score_multiplier := 1.0
var score_multiplier_increment := 0.2
var max_score_multiplier := 2.0
var score_multiplier := min_score_multiplier
var is_game_over := false

var boss_number := 0


 # INFO: Variable for the lives the player has remaining, with an accompanying set function which updates the UI
var lives := 5:
	set(value):
		lives = value
		ui.lives = lives
@export var default_lives := 5


 # INFO: Variable for score
var score := 0:
	set(value):
		score = value
		ui.score = score
		root.score = score


 # INFO: Function run only once when the game starts running
func _ready() -> void:
	root.set_settings()
	#player.speed *= root.settings.player_speed_multiplier
	lives = default_lives
	score = 0
	root.load_scores()
	# Spawn wave 1
	Enemy._current_wave = 1
	var melee_scene = load("res://Scenes/melee_enemy.tscn")
	for i in Enemy.WAVE_INITIAL_ENEMY_COUNT:
		var enemy = melee_scene.instantiate()
		enemy.position = Vector2(randf_range(Enemy.WAVE_SPAWN_X_MIN, Enemy.WAVE_SPAWN_X_MAX), -80.0)
		_connect_enemy_signals(enemy)
		$Enemies.add_child(enemy)



#region Enemies
func _connect_enemy_signals(enemy: Enemy) -> void:
	enemy.enemy_killed.connect(_on_enemy_killed)
	enemy.tree_exited.connect(_on_enemy_removed)


func _spawn_wave() -> void:
	var canvas_transform = get_canvas_transform()
	var screen_top_y = -canvas_transform.origin.y
	var spawn_y = screen_top_y + Enemy.WAVE_SPAWN_Y_OFFSET

	var enemy_count = mini(Enemy.WAVE_INITIAL_ENEMY_COUNT + Enemy._current_wave - 1, Enemy.WAVE_MAX_ENEMY_COUNT)

	var melee_scene = load("res://Scenes/melee_enemy.tscn")
	var ranged_scene = load("res://Scenes/ranged_enemy.tscn")
	var gravity_tower_scene = load("res://Scenes/gravity_tower.tscn")
	
	
	var enemy_array : Array[PackedScene] = []
	var max_gravity_towers := 2
	
	for i in enemy_count:
		var enemy_scene: PackedScene
		
		if Enemy._current_wave <= 2:
			enemy_scene = melee_scene
		else:
			enemy_scene = melee_scene if randf() > 0.5 else ranged_scene
		enemy_array.append(enemy_scene)
		
	var mini_boss_every = Enemy.WAVE_MINI_BOSS_EVERY
	if mini_boss_every == 0:
		mini_boss_every = 5
		
		
		@warning_ignore("integer_division")
		var hypothetical_bosses_fought = (Enemy._current_wave-1) / mini_boss_every
		if (Enemy._current_wave - 1) % mini_boss_every == 0:
			if (hypothetical_bosses_fought) % 3 == 0:
				if root.settings.spawn_healing:
					var healing_pickup_scene = load("res://Scenes/healing_pickup.tscn")
					var powerup_var = healing_pickup_scene.instantiate()
					powerup_var.global_position = $Marker2D.global_position
					call_deferred("add_child", powerup_var)
			else:
				if root.settings.spawn_powerups:
					var powerup_scene = load("res://Scenes/powerup.tscn")
					var powerup_var = powerup_scene.instantiate()
					powerup_var.global_position = $Marker2D.global_position
					call_deferred("add_child", powerup_var)
	
	
	@warning_ignore("integer_division")
	var num_bosses_fought = (Enemy._current_wave-1) / mini_boss_every
	if Enemy._current_wave == mini_boss_every+1:
		max_gravity_towers = 0
		enemy_array[0] = gravity_tower_scene
	elif num_bosses_fought < 1:
		max_gravity_towers = 0
	elif num_bosses_fought > 0 and num_bosses_fought < 2:
		max_gravity_towers = 1
	else:
		max_gravity_towers = 2
	for i in max_gravity_towers:
		if i < enemy_array.size():
			enemy_array[i] = gravity_tower_scene if randf() < 0.5 else enemy_array[i]
		
		
	
	for i in enemy_array:
		var enemy = i.instantiate()
		var spawn_x = randf_range(Enemy.WAVE_SPAWN_X_MIN, Enemy.WAVE_SPAWN_X_MAX)
		enemy.position = Vector2(spawn_x, spawn_y + randf_range(-30.0, 30.0))
		_connect_enemy_signals(enemy)
		$Enemies.call_deferred("add_child", enemy)

	if Enemy.WAVE_MINI_BOSS_EVERY != 0 and Enemy._current_wave % Enemy.WAVE_MINI_BOSS_EVERY == 0:
		var boss_scene = load("res://Scenes/mini_boss.tscn")
		var boss = boss_scene.instantiate()
		boss.position = Vector2((Enemy.WAVE_SPAWN_X_MIN + Enemy.WAVE_SPAWN_X_MAX) / 2.0, spawn_y - 50.0)
		_connect_enemy_signals(boss)
		$Enemies.call_deferred("add_child", boss)
	
	
	player.start_invincibility(true)


func _on_enemy_killed(score_value) -> void:
	score = score + score_value*score_multiplier
	score_multiplier = snappedf(score_multiplier + score_multiplier_increment, score_multiplier_increment)
	score_multiplier = minf(score_multiplier, max_score_multiplier)
	score_multiplier_timer.start()
	ui.color_multiplier_bar()
	enemy_death.play()


func _on_score_multiplier_timer_timeout() -> void:
	score_multiplier = min_score_multiplier
	pass # Replace with function body.


func _on_enemy_removed() -> void:
	if is_game_over or !is_inside_tree():
		return
	if get_tree().get_node_count_in_group("enemies") > 0:
		return
	#for e in get_tree().get_nodes_in_group("enemies"):
		#if e is Enemy and e.is_inside_tree():
			#return
	Enemy._current_wave += 1
	wave_completion_sound.play()
	_spawn_wave()


func pause_enemies(pause:=true) -> void:
	for i in get_tree().get_nodes_in_group("pausable"):
		i.pause(pause)
	score_multiplier_timer.paused = pause
#endregion


func game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	for i in get_tree().get_nodes_in_group("enemies"):
		i.set_physics_process(false)
		if i.attack_sound:
			i.attack_sound.stop()
		if i.attack_sound_2:
			i.attack_sound_2.stop()
		i.queue_free()
	for i in get_tree().get_nodes_in_group("enemy_attack"):
		i.queue_free()
	player.set_physics_process(false)
	background_music.stop()
	player_death_sound.play()
	player.get_node("AnimatedSprite2D").play("death")
	await player.get_node("AnimatedSprite2D").animation_finished
	
	$UI/ColorRect.hide()
	
	root.switch_scene("res://Scenes/high_score_game_over_screen.tscn")


func _on_background_music_finished() -> void:
	background_music.play()
