extends Control

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

var character_select_scene: String = "res://UI/character_selection.tscn"

var multi_character_select_scene: String = "res://Multiplayer/Lobby&Selections/character_selection_multi.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var passed_background: Texture2D

#var chosen_map_scene: PackedScene

@onready var carousel: CarouselContainer = $CarouselContainer
@onready var waiting_label: Label = %WaitingLabel
@onready var left_button: Button = %LeftButton
@onready var right_button: Button = %RightButton
@onready var back_button: Button = %BackButton

var map_names: Array[String] = ["Forest", "Clouds", "Space", "Practice Arena"]
var current_map_index: int = 0
@onready var map_name: Label = $MapName

func _ready() -> void:
	MusicManager.play_track(preload("res://Assets/Sounds/notsmashbrosmelee.mp3"))
	
	connect_all_buttons(self)
	update_map_label()
	#apply_blur()
	
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	if multiplayer.multiplayer_peer != null and multiplayer.get_peers().size() > 0:
		if multiplayer.is_server():
			_setup_as_host()
		else:
			_setup_as_client()
	else:
		_setup_as_host()

# scene setup for host
func _setup_as_host() -> void:
	waiting_label.hide()
	carousel.show()
	map_name.show()
	left_button.show()
	right_button.show()
	back_button.show()

# scene setup for client
func _setup_as_client() -> void:
	waiting_label.show()
	left_button.hide()
	right_button.hide()
	back_button.hide()
	var map_container = $CarouselContainer/Control
	if map_container:
		for child in map_container.get_children():
			if child is BaseButton:
				child.disabled = true

func _on_server_disconnected() -> void:
	carousel.hide()
	map_name.hide()
	
	waiting_label.text = "Host has disconnected"
	waiting_label.show()
	
	back_button.show()

func _on_back_button_pressed() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if NetworkManager.has_method("reset_network_state"):
		NetworkManager.reset_network_state()
	
	TransitionManager.fade_to_file(main_menu_scene)

func _on_left_button_pressed() -> void:
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		rpc_rotate_left.rpc()
	else:
		carousel._left()
		current_map_index = (current_map_index - 1 + map_names.size()) % map_names.size()
		#current_map_index = max(0, current_map_index - 1)
		update_map_label()

@rpc("call_local", "reliable")
func rpc_rotate_left() -> void:
	carousel._left()
	current_map_index = (current_map_index - 1 + map_names.size()) % map_names.size()
	#current_map_index = max(0, current_map_index - 1)
	update_map_label()

func _on_right_button_pressed() -> void:
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		rpc_rotate_right.rpc()
	else:
		carousel._right()
		current_map_index = (current_map_index + 1) % map_names.size()
		#current_map_index = min(map_names.size() - 1, current_map_index + 1)
		update_map_label()

@rpc("call_local", "reliable")
func rpc_rotate_right() -> void:
	carousel._right()
	current_map_index = (current_map_index + 1) % map_names.size()
	#current_map_index = min(map_names.size() - 1, current_map_index + 1)
	update_map_label()

func _on_space_map_pressed() -> void:
	#var space_texture = $CarouselContainer/Control/SpaceMap.texture_normal
	#map_selected("res://Maps/map01/map_01.tscn", space_texture, "Space")
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_load_map.rpc(0)
	else:
		rpc_load_map(0)

func _on_clouds_pressed() -> void:
	#var clouds_texture = $CarouselContainer/Control/CloudsMap.texture_normal
	#map_selected("res://Maps/map02/map_02.tscn", clouds_texture, "Clouds")
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_load_map.rpc(1)
	else:
		rpc_load_map(1)

func _on_practice_map_pressed() -> void:
	#var prac_texture = $CarouselContainer/Control/PracticeMap.texture_normal
	#map_selected("res://Maps/practiceMap/test_scene.tscn", prac_texture, "Practice Arena")
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_load_map.rpc(2)
	else:
		rpc_load_map(2)

func _on_forest_map_pressed() -> void:
	#var for_texture = $CarouselContainer/Control/ForestMap.texture_normal
	#map_selected("res://Maps/map03/map_03.tscn", for_texture, "Forest")
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_load_map.rpc(3)
	else:
		rpc_load_map(3)

@rpc("call_local", "reliable")
func rpc_load_map(map_id: int) -> void:
	var target_map_path: String = ""
	var target_texture: Texture2D
	var target_name: String = ""
	
	match map_id:
		0:
			target_map_path = "res://Maps/map01/map_01.tscn"
			target_texture = $CarouselContainer/Control/SpaceMap.texture_normal
			target_name = "Space"
		1:
			target_map_path = "res://Maps/map02/map_02.tscn"
			target_texture = $CarouselContainer/Control/CloudsMap.texture_normal
			target_name = "Clouds"
		2:
			target_map_path = "res://Maps/practiceMap/test_scene.tscn"
			target_texture = $CarouselContainer/Control/PracticeMap.texture_normal
			target_name = "Training Arena"
		3:
			target_map_path = "res://Maps/map03/map_03.tscn"
			target_texture = $CarouselContainer/Control/ForestMap.texture_normal
			target_name = "Forest"
	
	_execute_map_transition(target_map_path, target_texture, target_name)

func _execute_map_transition(map_path: String, thumb_texture: Texture2D, map_name: String) -> void:
	var character_select_resource = null
	var char_select_instance = null
	if multiplayer.multiplayer_peer != null and multiplayer.multiplayer_peer is not OfflineMultiplayerPeer and multiplayer.get_peers().size() > 0:
		character_select_resource = load(multi_character_select_scene)
		char_select_instance = character_select_resource.instantiate()
	else:
		character_select_resource = load(character_select_scene)
		char_select_instance = character_select_resource.instantiate()
	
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
	
