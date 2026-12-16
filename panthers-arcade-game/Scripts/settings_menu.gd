extends Control


@onready var root : Root = get_tree().get_first_node_in_group("root")
@export var easy_preset = load("res://Z - Other files/Settings Presets/easy_settings.tres")
@export var normal_preset = load("res://Z - Other files/Settings Presets/normal_settings.tres")
@export var hard_preset = load("res://Z - Other files/Settings Presets/hard_settings.tres")
@export var impossible_preset = load("res://Z - Other files/Settings Presets/impossible_settings.tres")
@export var trivial_preset = load("res://Z - Other files/Settings Presets/trivial_settings.tres")


var new_settings : GameSettings# = load("res://Z - Other files/Settings Presets/normal_settings.tres")


var settings_descriptions : Dictionary[String, String] = {
	"PlayerSpeedMultiplier" : "Multiplies the base speed of the player by this value",
	"EnemySpeedMultiplier" : "Multiplies the base speed of the enemies by this value",
	"MiniBossEvery" : "Spawns a mini boss every this many waves; if set to zero, none will spawn",
	"FirstWaveEnemyCount" : "This many enemies will spawn in the first wave of the round",
	"MaxEnemyCount" : "The maximum number of enemies that can spawn in a single wave",
	"RewindLengthMultiplier" : "Multiplies the base length of time the player can rewind by this value",
	"SpawnPowerups" : "Determines whether powerups that increase the length of time the player can rewind will spawn",
	"SpawnHealing" : "Determines whether powerups that heal the player will spawn",
	"EasyPreset" : "A more relaxed experience; for beginners and those looking to practice",
	"NormalPreset" : "The intended experience; for a balanced playthrough",
	"HardPreset" : "A more difficult experience; for players looking to test their skills",
	"TrivialPreset" : "The easiest possible settings; \"trivial\" is accurate",
	"ImpossiblePreset" : "The hardest possible settings; good luck",
	"" : "",
}


func _physics_process(delta: float) -> void:
	update_setting_label(get_focused_node_key())
	display_preset_selection()


func get_focused_node_key() -> String:
	var focused_node := get_viewport().gui_get_focus_owner()
	for i in focused_node.get_children():
		if i is SettingsLabelHelper:
			return i.dictionary_key
	return ""


#var current_preset := ""
func display_preset_selection() -> void:
	enable_all_preset_buttons()
	if new_settings.is_equal_to(easy_preset):	
		%Easy.disabled = true
		#current_preset = "EasyPreset"
	elif new_settings.is_equal_to(normal_preset): 
		%Normal.disabled = true
		#current_preset = "NormalPreset"
	elif new_settings.is_equal_to(hard_preset):
		%Hard.disabled = true
		#current_preset = "HardPreset"
	elif new_settings.is_equal_to(trivial_preset):
		%Trivial.disabled = true
		#current_preset = "TrivialPreset"
	elif new_settings.is_equal_to(impossible_preset):
		%Impossible.disabled = true
		#current_preset = "ImpossiblePreset"


func enable_all_preset_buttons() -> void:
	%Easy.disabled = false
	%Normal.disabled = false
	%Hard.disabled = false
	%Trivial.disabled = false
	%Impossible.disabled = false


func update_setting_label(dictionary_key : String) -> void:
	%SettingsLabel.text = settings_descriptions[dictionary_key]


func _ready() -> void:
	new_settings = root.settings.duplicate(true)
	#set_sliders_to_root_settings()
	set_sliders_to_new_settings()
	$VBoxContainer/OptionPresets/Easy.grab_focus()


func set_sliders_to_settings_preset(settings_preset : GameSettings) -> void:
	%PlayerSpeedMultiplier.value_changed.emit(settings_preset.player_speed_multiplier)
	%EnemySpeedMultiplier.value_changed.emit(settings_preset.enemy_speed_multiplier)
	%MiniBossEvery.value_changed.emit(settings_preset.mini_boss_every)
	%FirstWaveEnemyCount.value_changed.emit(settings_preset.first_wave_enemy_count)
	%MaxEnemyCount.value_changed.emit(settings_preset.max_enemy_count)
	%RewindLengthMultiplier.value_changed.emit(settings_preset.rewind_length_multiplier)
	%SpawnPowerups.toggled.emit(settings_preset.spawn_powerups)
	%SpawnHealing.toggled.emit(settings_preset.spawn_healing)
	%PlayerSpeedMultiplier.value = settings_preset.player_speed_multiplier
	%EnemySpeedMultiplier.value = settings_preset.enemy_speed_multiplier
	%MiniBossEvery.value = settings_preset.mini_boss_every
	%FirstWaveEnemyCount.value = settings_preset.first_wave_enemy_count
	%MaxEnemyCount.value = settings_preset.max_enemy_count
	%RewindLengthMultiplier.value = settings_preset.rewind_length_multiplier
	%SpawnPowerups.button_pressed = settings_preset.spawn_powerups
	%SpawnHealing.button_pressed = settings_preset.spawn_healing



func set_sliders_to_root_settings() -> void:
	#%PlayerSpeedMultiplier.value = root.settings.player_speed_multiplier
	#%EnemySpeedMultiplier.value = root.settings.enemy_speed_multiplier
	#%MiniBossEvery.value = root.settings.mini_boss_every
	#%FirstWaveEnemyCount.value = root.settings.first_wave_enemy_count
	#%MaxEnemyCount.value = root.settings.max_enemy_count
	#%SpawnPowerups.button_pressed = root.settings.spawn_powerups
	#%SpawnHealing.button_pressed = root.settings.spawn_healing
	set_sliders_to_settings_preset(root.settings)


func set_sliders_to_new_settings() -> void:
	#%PlayerSpeedMultiplier.value = new_settings.player_speed_multiplier
	#%EnemySpeedMultiplier.value = new_settings.enemy_speed_multiplier
	#%MiniBossEvery.value = new_settings.mini_boss_every
	#%FirstWaveEnemyCount.value = new_settings.first_wave_enemy_count
	#%MaxEnemyCount.value = new_settings.max_enemy_count
	#%SpawnPowerups.button_pressed = new_settings.spawn_powerups
	#%SpawnHealing.button_pressed = new_settings.spawn_healing
	set_sliders_to_settings_preset(new_settings)


#NEXT: FINISH MENU BY MAKING IT SWITCH BETWEEN MENUS (no new logic needed to make sure settings change)

func load_new_settings() -> void:
	root.settings = new_settings


func _on_play_button_pressed() -> void:
	ButtonSounds.play()
	load_new_settings()
	get_tree().get_first_node_in_group("root").switch_scene("res://Scenes/instruction_screen.tscn")


func _on_quit_button_pressed() -> void:
	ButtonSounds.play()
	get_tree().get_first_node_in_group("root").switch_scene("res://Scenes/title_screen.tscn")


#region Control UI Signals
func _on_player_speed_multiplier_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox/Label.text = str(value)+"x"
	new_settings.player_speed_multiplier = value


func _on_enemy_speed_multiplier_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox2/Label.text = str(value)+"x"
	new_settings.enemy_speed_multiplier = value


func _on_mini_boss_every_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox3/Label.text = str(int(value))
	new_settings.mini_boss_every = value


func _on_first_wave_enemy_count_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox4/Label.text = str(int(value))
	new_settings.first_wave_enemy_count = value


func _on_max_enemy_count_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox5/Label.text = str(int(value))
	new_settings.max_enemy_count = value


func _on_rewind_length_multiplier_value_changed(value: float) -> void:
	$VBoxContainer/OptionBox6/Label.text = str(value)+"x"
	new_settings.rewind_length_multiplier = value


func _on_spawn_powerups_toggled(toggled_on: bool) -> void:
	new_settings.spawn_powerups = toggled_on


func _on_spawn_healing_toggled(toggled_on: bool) -> void:
	new_settings.spawn_healing = toggled_on
#endregion


#region Settings Preset Buttons
func _on_easy_pressed() -> void:
	set_sliders_to_settings_preset(easy_preset)


func _on_normal_pressed() -> void:
	set_sliders_to_settings_preset(normal_preset)


func _on_hard_pressed() -> void:
	set_sliders_to_settings_preset(hard_preset)
#endregion


func _on_trivial_pressed() -> void:
	set_sliders_to_settings_preset(trivial_preset)


func _on_impossible_pressed() -> void:
	set_sliders_to_settings_preset(impossible_preset)
