extends Control

var map_select_scene: String = "res://UI/map_selection.tscn"
var match_start: bool = false

var chosen_map_scene: PackedScene
var passed_background: Texture2D
var passed_map_thumbnail: Texture2D  
var passed_map_name: String = ""

@onready var map_preview: TextureRect = $SelectedMap/VBoxContainer/MapPreview
@onready var map_name_label: Label = $SelectedMap/VBoxContainer/MapNameLabel

var p1_fighter: PackedScene
var p2_fighter: PackedScene

var MGScene: String = "res://Fighters/MetalGirl/metal_girl.tscn"
var CGScene: String = "res://Fighters/CrystalGuy/crystal_guy.tscn"

#@onready var p1MGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p1/p1MetalGirl/Highlight
#@onready var p1CGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p1/p1CrystalGuy/Highlight
#@onready var p2MGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p2/p2MetalGirl/Highlight
#@onready var p2CGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p2/p2CrystalGuy/Highlight
@onready var MGbutton: TextureButton = %MetalGirl
@onready var CGbutton: TextureButton = %CrystalGuy
@onready var MGhighlight: ReferenceRect = %MGHighlight
@onready var CGhighlight: ReferenceRect = %CGHighlight
@onready var player_label: Label = %PlayerLabel


@onready var opponent_label: Label = %OpponentLabel
@onready var opponent_preview: TextureRect = %OpponentPreview

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

@onready var blur_overlay: ColorRect = %BlurOverlay

@onready var fight_button: Button = $VBoxContainer/Fight

@onready var back: Button = $Back


func _ready() -> void:
	if passed_map_thumbnail:
		map_preview.texture = passed_background
		map_preview.texture = passed_map_thumbnail
	if passed_map_name != "":
		map_name_label.text = passed_map_name
	
	MGhighlight.hide()
	CGhighlight.hide()
	fight_button.hide()
	
	connect_all_buttons(self)
	
	if multiplayer.multiplayer_peer != null and multiplayer.get_peers().size() > 0:
		if multiplayer.is_server():
			_setup_as_host()
		else:
			_setup_as_client()
	else:
		_setup_as_host()

func _setup_as_host() -> void:
	player_label.text = "Player 1"
	opponent_label.text = "Player 2"
	fight_button.hide()

func _setup_as_client() -> void:
	player_label.text = "Player 2"
	opponent_label.text = "Player 1"
	fight_button.hide()
	back.hide()

func check_fight_ready() -> void:
	if multiplayer.is_server():
		if p1_fighter != null and p2_fighter != null:
			fight_button.show()
		else:
			fight_button.hide()
	else:
		fight_button.hide()

# Character selection
# selection id:
# -1 to deselect
# 0 for metal girl
# 1 for crystal guy
func _on_metal_girl_pressed() -> void:
	var is_deselecting = MGhighlight.visible
	var selection_id = -1 if is_deselecting else 0
	
	_apply_local_selection(selection_id)
	rpc_sync_opponent.rpc(selection_id)

func _on_crystal_guy_pressed() -> void:
	var is_deselecting = CGhighlight.visible
	var selection_id = -1 if is_deselecting else 1
	
	_apply_local_selection(selection_id)
	rpc_sync_opponent.rpc(selection_id)

func _apply_local_selection(fighter_id: int) -> void:
	MGhighlight.hide()
	CGhighlight.hide()
	
	var fighter_scene: PackedScene = null
	
	if fighter_id == 0: # metal girl
		fighter_scene = load(MGScene)
		MGhighlight.show()
	elif fighter_id == 1: # metal girl
		fighter_scene = load(CGScene)
		CGhighlight.show()
	
	if multiplayer.is_server():
		p1_fighter = fighter_scene
	else:
		p2_fighter = fighter_scene
	
	check_fight_ready()

@rpc("any_peer", "call_remote", "reliable")
func rpc_sync_opponent(fighter_id: int) -> void:
	var fighter_scene: PackedScene = null
	var portrait_texture: Texture2D = null
	
	if fighter_id == 0:
		fighter_scene = load(MGScene)
		portrait_texture = MGbutton.texture_normal
	elif fighter_id == 1:
		fighter_scene = load(CGScene)
		portrait_texture = CGbutton.texture_normal
	
	if multiplayer.is_server():
		p2_fighter = fighter_scene
	else:
		p1_fighter = fighter_scene
	
	opponent_preview.texture = portrait_texture
	
	check_fight_ready()

# entering game
func _on_fight_pressed() -> void:
	if multiplayer.is_server():
		rpc_server_fight.rpc()
	
@rpc("call_local", "reliable")
func rpc_server_fight() -> void:
	if match_start == true:
		return
	
	if not p1_fighter or not p2_fighter or not chosen_map_scene:
		push_warning("Cannot start. Missing fighter/map.")
		return
	
	match_start = true
	
	var actual_map_instance = chosen_map_scene.instantiate()
	actual_map_instance.name = "BattleMap"
	actual_map_instance.p1_incoming_fighter = p1_fighter
	actual_map_instance.p2_incoming_fighter = p2_fighter
	
	TransitionManager.squares_to_instance(actual_map_instance)
	
	#if match_start == true:
		#return
	#
	#if not p1_fighter or not p2_fighter or not chosen_map_scene:
		#push_warning("Cannot start. Missing fighter/map.")
		#return
	#
	#var actual_map_instance = chosen_map_scene.instantiate()
	#
	#actual_map_instance.p1_incoming_fighter = p1_fighter
	#actual_map_instance.p2_incoming_fighter = p2_fighter
	#
	#TransitionManager.squares_to_instance(actual_map_instance)
	
	#get_tree().root.add_child(actual_map_instance)
	#
	#get_tree().current_scene = actual_map_instance
	#
	#self.queue_free()

func _on_back_pressed() -> void:
	if multiplayer.is_server():
		rpc_go_back.rpc()
	#TransitionManager.fade_to_file(map_select_scene)
	#var map_scene = load(map_select_scene)
	#var map_scene_instance = map_scene.instantiate()
	#if has_node("BackgroundGenerator"):
		#var background = $BackgroundGenerator
		#remove_child(background)
		#map_scene_instance.add_child(background)
		#map_scene_instance.move_child(background, 0)
	#TransitionManager.fade_to_instance(map_scene_instance)

@rpc("call_local", "reliable")
func rpc_go_back() -> void:
	var map_scane = load(map_select_scene)
	var map_scene_instance = map_scane.instantiate()
	if has_node("BackgroundGenerator"):
		var background = $BackgroundGenerator
		remove_child(background)
		map_scene_instance.add_child(background)
		map_scene_instance.move_child(background, 0)
	TransitionManager.fade_to_instance(map_scene_instance)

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

#func apply_blur() -> void:
	#blur_overlay.show()
	#blur_overlay.modulate.a = 1.0
