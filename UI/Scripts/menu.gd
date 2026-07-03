extends Node2D

@onready var game_title: TextureRect = %GameTitle

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

var game_title_final_pos: Vector2
var game_title_final_scale: Vector2

func _ready() -> void:
	handle_ui_animation()
	
	connect_all_buttons(self)
	

func handle_ui_animation():
	# Handle Game Title Animation Tween
	game_title_final_pos = game_title.position
	game_title_final_scale = game_title.scale
	
	var screen_center: Vector2 = get_viewport().get_visible_rect().size / 2.0
	
	game_title.position = screen_center
	game_title.scale = Vector2.ZERO
	
	await get_tree().create_timer(0.5).timeout
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(game_title, "position", game_title_final_pos, 0.8)
	tween.tween_property(game_title, "scale", game_title_final_scale, 0.8)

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
