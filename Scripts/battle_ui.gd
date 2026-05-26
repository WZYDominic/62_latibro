extends CanvasLayer

# Grab the PauseMenu unique scene instance node
@onready var pause_menu: Control = %PauseMenu
@onready var p1_damage_label: Label = %Player1Damage
@onready var p2_damage_label: Label = %Player2Damage

func _ready() -> void:
	pause_menu.hide()

func _process(delta: float) -> void:
	# 1. Listen for pause keyboard inputs
	if Input.is_action_just_pressed("pause"):
		toggle_pause()
		
	# 2. Continually update the player HUD values
	update_hud()

func toggle_pause() -> void:
	var is_paused = get_tree().paused
	get_tree().paused = !is_paused
	if is_paused:
		pause_menu.hide()
	else:
		pause_menu.show()

func update_hud() -> void:
	var players = get_tree().get_nodes_in_group("Players")
	for player in players:
		if player.player_id == 1:
			p1_damage_label.text = "P1: " + str(player.damage_accumulate) + "%"
		elif player.player_id == 2:
			p2_damage_label.text = "P2: " + str(player.damage_accumulate) + "%"



func _on_pause_button_pressed() -> void:
	toggle_pause()
