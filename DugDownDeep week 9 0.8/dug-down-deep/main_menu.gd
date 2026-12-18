extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.


func _on_Start_pressed() -> void:
	print("Started")
	Variables.level = 1
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_Quit_pressed() -> void:
	get_tree().quit()


func _on_level_1_button_pressed() -> void:
	Variables.level = 1
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_2_pressed() -> void:
	Variables.level = 2
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_3_pressed() -> void:
	Variables.level = 3
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_4_pressed() -> void:
	Variables.level = 4
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_5_pressed() -> void:
	Variables.level = 5
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_6_pressed() -> void:
	Variables.level = 6
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_7_pressed() -> void:
	Variables.level = 7
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_8_pressed() -> void:
	Variables.level = 8
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_9_pressed() -> void:
	Variables.level = 9
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_10_pressed() -> void:
	Variables.level = 10
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_11_pressed() -> void:
	Variables.level = 11
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_12_pressed() -> void:
	Variables.level = 12
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_13_pressed() -> void:
	Variables.level = 13
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_14_pressed() -> void:
	Variables.level = 14
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_level_15_pressed() -> void:
	Variables.level = 15
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
	print("Level 15 isn't done yet")


func _on_level_16_pressed() -> void:
	Variables.level = 16
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_17_pressed() -> void:
	Variables.level = 17
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_18_pressed() -> void:
	Variables.level = 18
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_level_19_pressed() -> void:
	Variables.level = 19
	get_tree().change_scene_to_file("res://Scenes/main.tscn")




func _on_speedrun_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		Variables.Speedrun_mode = true
		print("speedrunning")
	elif not toggled_on:
		Variables.Speedrun_mode = false
		print("Not speedrunning")


func _on_hardmode_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		Variables.Hardmode = true
		print("Hardmode")
	elif not toggled_on:
		Variables.Hardmode = false
		print("Not hardmode")
