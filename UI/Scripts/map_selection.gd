extends Control

var character_select_scene: String = "res://UI/character_selection.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var chosen_map_scene: PackedScene

func _on_space_map_but_pressed() -> void:
	map_selected("res://Maps/map01/map_01.tscn")
	

func _on_prac_map_but_pressed() -> void:
	map_selected("res://Maps/practiceMap/test_scene.tscn")
	

func map_selected(map_path: String) -> void:
	var character_select_resource = load(character_select_scene)
	var char_select_instance = character_select_resource.instantiate()
	
	char_select_instance.chosen_map_scene = load(map_path)
	
	get_tree().root.add_child(char_select_instance)
	
	get_tree().current_scene = char_select_instance
	self.queue_free()

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(main_menu_scene)
