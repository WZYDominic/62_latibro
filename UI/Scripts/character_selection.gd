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
@onready var p1MGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p1/p1MetalGirl/Highlight
@onready var p1CGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p1/p1CrystalGuy/Highlight
@onready var p2MGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p2/p2MetalGirl/Highlight
@onready var p2CGhighlight: ReferenceRect = $VBoxContainer/HBoxContainer/p2/p2CrystalGuy/Highlight



@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

@onready var blur_overlay: ColorRect = %BlurOverlay

@onready var fight_button: Button = $VBoxContainer/Fight

func _ready() -> void:
	if passed_map_thumbnail:
		map_preview.texture = passed_background
	
	if passed_map_thumbnail:
		map_preview.texture = passed_map_thumbnail
	if passed_map_name != "":
		map_name_label.text = passed_map_name
	
	p1MGhighlight.hide()
	p1CGhighlight.hide()
	p2MGhighlight.hide()
	p2CGhighlight.hide()
	
	fight_button.hide()
	
	connect_all_buttons(self)
	#apply_blur()

func check_fight_ready() -> void:
	if p1_fighter != null and p2_fighter != null:
		fight_button.show()
	else:
		fight_button.hide()

# P1 Selections
func _on_p_1_metal_girl_pressed() -> void:
	if p1MGhighlight.visible:
		p1_fighter = null
		p1MGhighlight.hide()
	else:
		p1_fighter = load("res://Fighters/MetalGirl/metal_girl.tscn")
		p1MGhighlight.show()
		p1CGhighlight.hide()
	check_fight_ready()

func _on_p_1_crystal_guy_pressed() -> void:
	if p1CGhighlight.visible:
		p1_fighter = null
		p1CGhighlight.hide()
	else:
		p1_fighter = load("res://Fighters/CrystalGuy/crystal_guy.tscn")
		p1MGhighlight.hide()
		p1CGhighlight.show()
	check_fight_ready()

# P2 Selections
func _on_p_2_metal_girl_pressed() -> void:
	if p2MGhighlight.visible:
		p2_fighter = null
		p2MGhighlight.hide()
	else:
		p2_fighter = load("res://Fighters/MetalGirl/metal_girl.tscn")
		p2MGhighlight.show()
		p2CGhighlight.hide()
	check_fight_ready()

func _on_p_2_crystal_guy_pressed() -> void:
	if p2CGhighlight.visible:
		p2_fighter = null
		p2CGhighlight.hide()
	else:
		p2_fighter = load("res://Fighters/CrystalGuy/crystal_guy.tscn")
		p2MGhighlight.hide()
		p2CGhighlight.show()
	check_fight_ready()

# entering game
func _on_fight_pressed() -> void:
	if match_start == true:
		return
	
	if not p1_fighter or not p2_fighter or not chosen_map_scene:
		push_warning("Cannot start. Missing fighter/map.")
		return
	
	var actual_map_instance = chosen_map_scene.instantiate()
	
	actual_map_instance.p1_incoming_fighter = p1_fighter
	actual_map_instance.p2_incoming_fighter = p2_fighter
	
	TransitionManager.squares_to_instance(actual_map_instance)
	
	#get_tree().root.add_child(actual_map_instance)
	#
	#get_tree().current_scene = actual_map_instance
	#
	#self.queue_free()

func _on_back_pressed() -> void:
	#TransitionManager.fade_to_file(map_select_scene)
	var map_scene = load(map_select_scene)
	var map_scene_instance = map_scene.instantiate()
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
