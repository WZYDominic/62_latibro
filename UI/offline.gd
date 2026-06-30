extends Button
const GAME_SCENE_PATH = "res://UI/map_selection.tscn"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	var char_select_resource = load(GAME_SCENE_PATH)
	var next_scene = char_select_resource.instantiate()
	
	var canvas_layer = owner.get_node("CanvasLayer")
	var background = canvas_layer.get_node("BackgroundGenerator")
	
	canvas_layer.remove_child(background)
	
	next_scene.add_child(background)
	
	next_scene.move_child(background, 0)
	
	TransitionManager.fade_to_instance(next_scene)
