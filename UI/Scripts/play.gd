extends TextureButton

@onready var game_mode: VBoxContainer = %GameMode

@onready var main_menu: Control = %MainMenu


#const GAME_SCENE_PATH = "res://UI/map_selection.tscn"

func _on_pressed() -> void:
	main_menu.hide()
	game_mode.show()
	#var char_select_resource = load(GAME_SCENE_PATH)
	#var next_scene = char_select_resource.instantiate()
	#
	#var canvas_layer = owner.get_node("CanvasLayer")
	#var background = canvas_layer.get_node("BackgroundGenerator")
	#
	#canvas_layer.remove_child(background)
	#
	#next_scene.add_child(background)
	#
	#next_scene.move_child(background, 0)
	#
	#TransitionManager.fade_to_instance(next_scene)
	
