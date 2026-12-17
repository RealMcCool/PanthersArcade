extends Control

#var button_grabbed := 0

func _ready() -> void:
	$VBoxContainer/PlayButton.grab_focus()
	%VersionLabel.text = "Version " + ProjectSettings.get_setting_with_override("application/config/version")
	#button_grabbed = 0


func _on_play_button_pressed() -> void:
	ButtonSounds.play()
	#get_tree().get_first_node_in_group("root").switch_scene("res://Scenes/instruction_screen.tscn")
	get_tree().get_first_node_in_group("root").switch_scene("res://Scenes/settings_menu.tscn")


func _on_quit_button_pressed() -> void:
	ButtonSounds.play()
	get_tree().quit()


#func _physics_process(delta: float) -> void:
	#if Input.is_action_just_pressed("down") or Input.is_action_just_pressed("up"):
		#button_grabbed+=1
		#if button_grabbed>1:
			#button_grabbed = 0
		#if button_grabbed == 1:
			#$VBoxContainer/QuitButton.grab_focus()
		#else:
			#$VBoxContainer/PlayButton.grab_focus()
	#if Input.is_action_just_pressed("rewind"):
		#if button_grabbed == 1:
			#$VBoxContainer/QuitButton.pressed.emit()
		#else:
			#$VBoxContainer/PlayButton.pressed.emit()
