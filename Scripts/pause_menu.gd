extends Control

const MAIN_MENU_PATH = "res://Scenes/UI/menu.tscn"
@onready var map_01: Node2D = $"../.."

func _on_resume_pressed() -> void:
	map_01.pauseMenu()


func _on_exit_pressed() -> void:
	map_01.pauseMenu()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
