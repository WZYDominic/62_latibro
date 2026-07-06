extends TextureButton

signal menu_focused(button: TextureButton)

func _ready() -> void:
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func(): menu_focused.emit(self))
	
const GAME_SCENE_PATH = "res://Multiplayer/Lobby&Selections/lan_menu.tscn"

#
func _on_pressed() -> void:
	var char_select_resource = load(GAME_SCENE_PATH)
	var next_scene = char_select_resource.instantiate()
	
	var canvas_layer = owner.get_node("CanvasLayer")
	var background = canvas_layer.get_node("BackgroundGenerator")
	
	canvas_layer.remove_child(background)
	
	next_scene.add_child(background)
	
	next_scene.move_child(background, 0)
	
	TransitionManager.fade_to_instance(next_scene)
	
