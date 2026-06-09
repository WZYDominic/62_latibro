extends Button

const GAME_SCENE_PATH = "res://UI/map_selection.tscn"

func _on_pressed() -> void:
	TransitionManager.fade_to_file(GAME_SCENE_PATH)
