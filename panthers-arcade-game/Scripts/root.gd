class_name Root extends Node


var score := 0
@export var easy_preset = load("res://Z - Other files/Settings Presets/easy_settings.tres")
@export var normal_preset = load("res://Z - Other files/Settings Presets/normal_settings.tres")
@export var hard_preset = load("res://Z - Other files/Settings Presets/hard_settings.tres")
@export var impossible_preset = load("res://Z - Other files/Settings Presets/impossible_settings.tres")
@export var trivial_preset = load("res://Z - Other files/Settings Presets/trivial_settings.tres")


func switch_scene(new_scene: String) -> void:
	for i in $ActiveScene.get_children():
		i.queue_free()
	var new_scene_loaded : PackedScene = load(new_scene)
	var new_scene_node : Node = new_scene_loaded.instantiate()
	$ActiveScene.add_child(new_scene_node)


var settings : GameSettings


func _ready() -> void:
	settings = normal_preset.duplicate(true)


func set_settings() -> void:
	Enemy.WAVE_INITIAL_ENEMY_COUNT = settings.first_wave_enemy_count
	Enemy.WAVE_MAX_ENEMY_COUNT = settings.max_enemy_count
	Enemy.WAVE_MINI_BOSS_EVERY = settings.mini_boss_every
	Enemy.speed_multiplier = settings.enemy_speed_multiplier


#region Save and Load

#save_score() is called when the player dies and the game is over
#load_scores() is called in the _ready() function

@export_global_dir var save_data_path := "user://save_data.tres"
@export var save_data : SaveData


func save_score(player_name : String) -> void:
	if settings.is_equal_to(easy_preset):
		if save_data.high_score_list_easy.get_or_add(player_name,0) <= score:
			save_data.high_score_list_easy[player_name] = score
	elif settings.is_equal_to(normal_preset):
		if save_data.high_score_list.get_or_add(player_name,0) <= score:
			save_data.high_score_list[player_name] = score
	elif settings.is_equal_to(hard_preset):
		if save_data.high_score_list_hard.get_or_add(player_name,0) <= score:
			save_data.high_score_list_hard[player_name] = score
	elif settings.is_equal_to(trivial_preset):
		if save_data.high_score_list_trivial.get_or_add(player_name,0) <= score:
			save_data.high_score_list_trivial[player_name] = score
	elif settings.is_equal_to(impossible_preset):
		if save_data.high_score_list_impossible.get_or_add(player_name,0) <= score:
			save_data.high_score_list_impossible[player_name] = score
	ResourceSaver.save(save_data, save_data_path)


func get_correct_high_score_list() -> Dictionary[String, int]:
	if settings.is_equal_to(easy_preset):
		return save_data.high_score_list_easy
	elif settings.is_equal_to(normal_preset):
		return save_data.high_score_list
	elif settings.is_equal_to(hard_preset):
		return save_data.high_score_list_hard
	elif settings.is_equal_to(trivial_preset):
		return save_data.high_score_list_trivial
	elif settings.is_equal_to(impossible_preset):
		return save_data.high_score_list_impossible
	return {"N/A" : 0}


"""
enable_all_preset_buttons()
	if settings.is_equal_to(easy_preset):	
		%Easy.disabled = true
		#current_preset = "EasyPreset"
	elif settings.is_equal_to(normal_preset): 
		%Normal.disabled = true
		#current_preset = "NormalPreset"
	elif settings.is_equal_to(hard_preset):
		%Hard.disabled = true
		#current_preset = "HardPreset"
	elif settings.is_equal_to(trivial_preset):
		%Trivial.disabled = true
		#current_preset = "TrivialPreset"
	elif settings.is_equal_to(impossible_preset):
		%Impossible.disabled = true
		#current_preset = "ImpossiblePreset"
"""


func load_scores() -> void:
	save_data = ResourceLoader.load(save_data_path)
	if save_data == null:
		save_data = load("res://Z - Other files/default_save_data.tres")
#endregion
