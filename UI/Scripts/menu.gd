extends Node2D

@onready var game_title: TextureRect = %GameTitle
@onready var play: TextureButton = %Play
@onready var options: TextureButton = %Options
@onready var quit: TextureButton = %Quit

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

var game_title_final_pos: Vector2
var game_title_final_scale: Vector2

var play_final_pos: Vector2
var play_final_scale: Vector2
var options_final_pos: Vector2
var options_final_scale: Vector2
var quit_final_pos: Vector2
var quit_final_scale: Vector2

func _ready() -> void:
	handle_main_menu_animation()
	
	connect_all_buttons(self)
	

func handle_main_menu_animation():
	# Get Screen Center
	var screen_center: Vector2 = get_viewport().get_visible_rect().size / 2.0
	
	# Save Final States of UI
	game_title_final_pos = game_title.global_position
	game_title_final_scale = game_title.scale
	game_title.global_position = screen_center
	game_title.scale = Vector2.ZERO
	
	play_final_pos = play.global_position
	play_final_scale = play.scale
	play.global_position = screen_center
	play.scale = Vector2.ZERO
	
	options_final_pos = options.global_position
	options_final_scale = options.scale
	options.global_position = screen_center
	options.scale = Vector2.ZERO
	
	quit_final_pos = quit.global_position
	quit_final_scale = quit.scale
	quit.global_position = screen_center
	quit.scale = Vector2.ZERO
	
	# Disable Buttons Until Animation Over
	play.disabled = true
	options.disabled = true
	quit.disabled = true
	
	# Handle Animation Tweens
	await get_tree().create_timer(0.35).timeout
	
	var game_title_tween := create_tween()
	game_title_tween.set_parallel(true)
	game_title_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	game_title_tween.tween_property(game_title, "global_position", game_title_final_pos, 0.6)
	game_title_tween.tween_property(game_title, "scale", game_title_final_scale, 0.6)
	
	await get_tree().create_timer(0.5).timeout
	
	# PLAY
	var play_tween := create_tween()
	play_tween.set_parallel(true)
	play_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	play_tween.tween_property(play, "global_position", play_final_pos, 0.2)
	play_tween.tween_property(play, "scale", play_final_scale, 0.2)
	
	await get_tree().create_timer(0.05).timeout
	
	# OPTIONS
	var options_tween := create_tween()
	options_tween.set_parallel(true)
	options_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	options_tween.tween_property(options, "global_position", options_final_pos, 0.2)
	options_tween.tween_property(options, "scale", options_final_scale, 0.2)
	
	await get_tree().create_timer(0.05).timeout
	
	# QUIT
	var quit_tween := create_tween()
	quit_tween.set_parallel(true)
	quit_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	quit_tween.tween_property(quit, "global_position", quit_final_pos, 0.2)
	quit_tween.tween_property(quit, "scale", quit_final_scale, 0.2)
	
	await quit_tween.finished
	play.disabled = false
	options.disabled = false
	quit.disabled = false
	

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
