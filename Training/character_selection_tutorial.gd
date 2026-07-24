extends Control

var tutorial_map_scene: String = "res://Training/tutorial_map.tscn"

var p1_fighter: PackedScene
var MGScene: String = "res://Fighters/MetalGirl/metal_girl.tscn"
var CGScene: String = "res://Fighters/CrystalGuy/crystal_guy.tscn"

@onready var MGbutton: TextureButton = %MetalGirl
@onready var CGbutton: TextureButton = %CrystalGuy
@onready var MGhighlight: ReferenceRect = %MGHighlight
@onready var CGhighlight: ReferenceRect = %CGHighlight
@onready var fight_button: Button = $VBoxContainer/Fight
@onready var back: Button = $Back

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

func _ready() -> void:
	MusicManager.play_track(preload("res://Assets/Sounds/notsmashbrosmelee.mp3"))
	
	MGhighlight.hide()
	CGhighlight.hide()
	fight_button.hide()
	
	connect_all_buttons(self)

func _on_metal_girl_pressed() -> void:
	_apply_local_selection(0)

func _on_crystal_guy_pressed() -> void:
	_apply_local_selection(1)

func _apply_local_selection(fighter_id: int) -> void:
	MGhighlight.hide()
	CGhighlight.hide()
	
	if fighter_id == 0:
		p1_fighter = load(MGScene)
		MGhighlight.show()
	elif fighter_id == 1:
		p1_fighter = load(CGScene)
		CGhighlight.show()
	
	fight_button.show()

func _on_fight_pressed() -> void:
	if not p1_fighter: return
	
	var actual_map_instance = load(tutorial_map_scene).instantiate()
	actual_map_instance.name = "TutorialMap"
	actual_map_instance.p1_incoming_fighter = p1_fighter
	
	TransitionManager.squares_to_instance(actual_map_instance)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/menu.tscn")

func connect_all_buttons(root_node: Node) -> void:
	for child in root_node.get_children():
		if child is BaseButton:
			if not child.mouse_entered.is_connected(play_hover_sound):
				child.mouse_entered.connect(play_hover_sound)
				if not child.pressed.is_connected(play_click_sound):
					child.pressed.connect(play_click_sound)
			if child.get_child_count() > 0:
				connect_all_buttons(child)

func play_hover_sound() -> void: hover.play()
func play_click_sound() -> void: click.play()
