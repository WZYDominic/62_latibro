extends CanvasLayer

# Grab the PauseMenu unique scene instance node
@onready var pause_menu: Control = %PauseMenu
@onready var player_1_damage: RichTextLabel = $VBoxContainer/Player1Damage
@onready var player_2_damage: RichTextLabel = $VBoxContainer2/Player2Damage

# for stocks and end game screen
@export var max_stocks: int = 3
var p1_stocks: int = 3
var p2_stocks: int = 3
@export var depleted_icon: Texture2D 
@onready var end_game_screen = $EndGameScreen
@onready var p1_stock_container: HBoxContainer = $VBoxContainer/P1Stocks
@onready var p2_stock_container: HBoxContainer = $VBoxContainer2/P2Stocks

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

@onready var pause_button: Button = $PauseButton

func _ready() -> void:
	connect_all_buttons(self)
	pause_menu.hide()
	pause_button.hide()
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("Players")
	for player in players:
		player.player_died.connect(_on_fighter_died)

func show_pause_button() -> void:
	pause_button.show()

func _process(delta: float) -> void:
	# 1. Listen for pause keyboard inputs
	if Input.is_action_just_pressed("pause") and TransitionManager.can_pause:
		toggle_pause()
		
	# 2. Continually update the player HUD values
	update_hud()

# Call function to pause/unpause the game for host/client
func toggle_pause() -> void:
	if not TransitionManager.can_pause:
		return
	
	if multiplayer.multiplayer_peer!= null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_toggle_pause.rpc()
	else:
		rpc_toggle_pause()

# Pause/unpause the game for all host/client
@rpc("any_peer", "call_local", "reliable")
func rpc_toggle_pause() -> void:
	var is_paused = get_tree().paused
	get_tree().paused = !is_paused
	if is_paused:
		pause_menu.hide()
		pause_button.show()
		p1_stock_container.show()
		p2_stock_container.show()
		player_1_damage.show()
		player_2_damage.show()
	else:
		pause_menu.show()
		pause_button.hide()
		p1_stock_container.hide()
		p2_stock_container.hide()
		player_1_damage.hide()
		player_2_damage.hide()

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
	if TransitionManager.can_pause:
		toggle_pause()

# To sync the stock count and death of the player
func _on_fighter_died(dead_player_id: int) -> void:
	var is_online = multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer
	#if multiplayer.is_server():
		#rpc_sync_stocks.rpc(dead_player_id)
	if is_online:
		if multiplayer.is_server():
			rpc_sync_stocks.rpc(dead_player_id)
	else:
		rpc_sync_stocks(dead_player_id)

@rpc("authority", "call_local", "reliable")
func rpc_sync_stocks(dead_player_id: int) -> void:
	if dead_player_id == 1:
		p1_stocks -= 1
		update_stock_ui(p1_stock_container, p1_stocks)
		if p1_stocks <= 0:
			trigger_game_over(2)
	elif dead_player_id == 2:
		p2_stocks -= 1
		update_stock_ui(p2_stock_container, p2_stocks)
		if p2_stocks <= 0:
			trigger_game_over(1) # Player 1 Wins!

func update_stock_ui(container: HBoxContainer, stocks_left: int):
	# This grabs all the TextureRects in the Hbox (Index 0, 1, 2)
	var icons = container.get_children()
	if stocks_left >= 0 and stocks_left < icons.size():
		var icon_to_cross_out = icons[stocks_left]
		icon_to_cross_out.texture = depleted_icon

func trigger_game_over(winner_id: int) -> void:
	get_tree().paused = true # Freeze the game behind the menu
	pause_button.hide()
	end_game_screen.declare_winner(winner_id)

# Handling of disconnect
func trigger_disconnect() -> void:
	get_tree().paused = false #true
	if pause_menu: pause_menu.hide()
	pause_button.hide()
	if end_game_screen:
		end_game_screen.show()
		end_game_screen.declare_disconnect()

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
	if is_inside_tree():
		click.play()
