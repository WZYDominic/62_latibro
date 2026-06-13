extends Control

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

var character_select_scene: String = "res://UI/character_selection.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var passed_background: Texture2D

#var chosen_map_scene: PackedScene

@onready var carousel: CarouselContainer = $CarouselContainer

var map_names: Array[String] = ["Forest", "Clouds", "Space", "Practice Arena"]
var current_map_index: int = 0
@onready var map_name: Label = $MapName

func _ready() -> void:
	connect_all_buttons(self)
	update_map_label()
	#apply_blur()

func map_selected(map_path: String, thumb_texture: Texture2D, map_name: String) -> void:
	var character_select_resource = load(character_select_scene)
	var char_select_instance = character_select_resource.instantiate()
	
	char_select_instance.chosen_map_scene = load(map_path)
	char_select_instance.passed_background = passed_background
	char_select_instance.passed_map_thumbnail = thumb_texture
	char_select_instance.passed_map_name = map_name
	
	if has_node("BackgroundGenerator"):
		var background = $BackgroundGenerator
		remove_child(background)
		char_select_instance.add_child(background)
		char_select_instance.move_child(background, 0)
	
	TransitionManager.fade_to_instance(char_select_instance)
	
	#get_tree().root.add_child(char_select_instance)
	#
	#get_tree().current_scene = char_select_instance
	#self.queue_free()

func _on_back_button_pressed() -> void:
	TransitionManager.fade_to_file(main_menu_scene)

func _on_left_button_pressed() -> void:
	carousel._left()
	current_map_index = (current_map_index - 1 + map_names.size()) % map_names.size()
	update_map_label()

func _on_right_button_pressed() -> void:
	carousel._right()
	current_map_index = (current_map_index + 1) % map_names.size()
	update_map_label()

func _on_space_map_pressed() -> void:
	var space_texture = $CarouselContainer/Control/SpaceMap.texture_normal
	map_selected("res://Maps/map01/map_01.tscn", space_texture, "Space")

func _on_clouds_pressed() -> void:
	var clouds_texture = $CarouselContainer/Control/CloudsMap.texture_normal
	map_selected("res://Maps/map02/map_02.tscn", clouds_texture, "Clouds")

func _on_practice_map_pressed() -> void:
	var prac_texture = $CarouselContainer/Control/PracticeMap.texture_normal
	map_selected("res://Maps/practiceMap/test_scene.tscn", prac_texture, "Practice Arena")

func _on_forest_map_pressed() -> void:
	var for_texture = $CarouselContainer/Control/ForestMap.texture_normal
	map_selected("res://Maps/map03/map_03.tscn", for_texture, "Forest")

func connect_all_buttons(root_node: Node) -> void:
	for child in root_node.get_children():
		if child is BaseButton:
			if not child.mouse_entered.is_connected(play_hover_sound):
				child.mouse_entered.connect(play_hover_sound)
			if not child.pressed.is_connected(play_click_sound):
				child.pressed.connect(play_click_sound)
		if child.get_child_count() > 0:
			connect_all_buttons(child)

func play_hover_sound() -> void:
	hover.play()

func play_click_sound() -> void:
	click.play()

func update_map_label() -> void:
	map_name.text = map_names[current_map_index]
	
