extends CanvasLayer

# Grab the PauseMenu unique scene instance node
@onready var pause_menu: Control = %PauseMenu
@onready var player_1_damage: RichTextLabel = $Player1Damage
@onready var player_2_damage: RichTextLabel = $Player2Damage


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
		var damage_ratio = clamp(player.damage_accumulate / 200.0, 0.0, 1.0)
		var color_shading = lerp(1.0, 0.2, damage_ratio)
		var dynamic_color = Color(1.0, color_shading, color_shading)
		var hex_color = dynamic_color.to_html(false)
		
		var formatted_text = "P" + str(player.player_id) + ": [color=#" + hex_color + "]" + str(player.damage_accumulate) + "%[/color]"
		
		if player.player_id == 1:
			player_1_damage.text = formatted_text
		elif player.player_id == 2:
			player_2_damage.text = formatted_text


func _on_pause_button_pressed() -> void:
	toggle_pause()
