extends Button

const GAME_SCENE_PATH = "res://Maps/Map01/map_01.tscn"

func _on_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE_PATH)
