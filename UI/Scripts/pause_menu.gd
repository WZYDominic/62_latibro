extends Control

const MAIN_MENU_PATH = "res://UI/menu.tscn"
@onready var map_01: Node2D = $"../.."

func _on_resume_pressed() -> void:
	#get_tree().paused = false
	#hide()
	var gui = owner
	if gui and gui.has_method("toggle_pause"):
		gui.toggle_pause()
	else:
		get_tree().paused = false
		hide()

func _on_exit_pressed() -> void:
	get_tree().paused = false
	
	multiplayer.multiplayer_peer = null
	
	if NetworkManager.has_method("reset_network_state"):
		NetworkManager.reset_network_state()
	
	TransitionManager.fade_to_file(MAIN_MENU_PATH)
