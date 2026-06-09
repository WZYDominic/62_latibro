extends Control

var character_select_scene: String = "res://UI/character_selection.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var passed_background: Texture2D

#var chosen_map_scene: PackedScene

@onready var carousel: CarouselContainer = $CarouselContainer

func map_selected(map_path: String, thumb_texture: Texture2D, map_name: String) -> void:
	var character_select_resource = load(character_select_scene)
	var char_select_instance = character_select_resource.instantiate()
	
	char_select_instance.chosen_map_scene = load(map_path)
	char_select_instance.passed_background = passed_background
	char_select_instance.passed_map_thumbnail = thumb_texture
	char_select_instance.passed_map_name = map_name
	
	TransitionManager.fade_to_instance(char_select_instance)
	
	#get_tree().root.add_child(char_select_instance)
	#
	#get_tree().current_scene = char_select_instance
	#self.queue_free()

func _on_back_button_pressed() -> void:
	TransitionManager.fade_to_file(main_menu_scene)


func _on_left_button_pressed() -> void:
	carousel._left()


func _on_right_button_pressed() -> void:
	carousel._right()


func _on_space_map_pressed() -> void:
	var space_texture = $CarouselContainer/Control/SpaceMap.texture_normal
	map_selected("res://Maps/map01/map_01.tscn", space_texture, "Space")


func _on_practice_map_pressed() -> void:
	var prac_texture = $CarouselContainer/Control/PracticeMap.texture_normal
	map_selected("res://Maps/practiceMap/test_scene.tscn", prac_texture, "Practice Arena")
