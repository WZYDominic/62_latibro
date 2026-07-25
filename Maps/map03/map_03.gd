extends Node2D

var p1_incoming_fighter: PackedScene
var p2_incoming_fighter: PackedScene

@onready var players: Node2D = %Players

@onready var _1_respawn: Marker2D = $"Respawns/1Respawn"
@onready var _2_respawn: Marker2D = $"Respawns/2Respawn"

@onready var count_down: Label = $Camera2D/CountDown

@onready var gui: CanvasLayer = $GUI

@onready var countdown_sfx: AudioStreamPlayer = $AudioStreamPlayer

var players_ready_count: int = 0

func _ready() -> void:
	MusicManager.play_track(preload("res://Assets/Sounds/19 Dung Defender.mp3"))
	
	TransitionManager.can_pause = false
	count_down.hide()
	
	# If the host/client disconnect, call on the respective functions to handle
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		multiplayer.peer_disconnected.connect(_on_player_disconnected)
		multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	# Waits for both sides to load before spawning in both fighters
	if multiplayer.multiplayer_peer != null:
		if not multiplayer.is_server() and not has_node("Players"):
			await get_tree().process_frame
	
	spawn_fighter()
	
	for player in players.get_children():
		player.process_mode = Node.PROCESS_MODE_DISABLED
	
	# A delay to ensure all peers are connected properly in the required state
	await get_tree().create_timer(0.2).timeout
	
	# To check if can start the countdown for match start
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		if multiplayer.is_server():
			rpc_tell_host_ready()
		else:
			rpc_tell_host_ready.rpc_id(1)
	else:
		_run_countdown_clock()
	
	#start_match_sequence()

func spawn_fighter() -> void:
	# To obtain the network id of the host/client
	var client_id = 1
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		if multiplayer.is_server():
			var peers = multiplayer.get_peers()
			if peers.size() > 0:
				client_id = peers[0]
		else:
			client_id = multiplayer.get_unique_id()
	
	if p1_incoming_fighter:
		var p1 = p1_incoming_fighter.instantiate()
		p1.name = "Player1"
		# Passes the control authority to the player
		p1.set_multiplayer_authority(1)
		p1.player_id = 1
		p1.global_position = _1_respawn.global_position
		p1.spawn_location = _1_respawn.global_position
		p1.spawn_direction = 1
		
		# Stop network traffic until the map has established all needed connections
		var sync1 = p1.get_node_or_null("MultiplayerSynchronizer")
		if sync1: sync1.public_visibility = false
		
		players.add_child(p1)
	
	if p2_incoming_fighter:
		var p2 = p2_incoming_fighter.instantiate()
		p2.name = "Player2"
		p2.set_multiplayer_authority(client_id)
		p2.player_id = 2
		p2.global_position = _2_respawn.global_position
		p2.spawn_location = _2_respawn.global_position
		p2.spawn_direction = -1
		
		var sync2 = p2.get_node_or_null("MultiplayerSynchronizer")
		if sync2: sync2.public_visibility = false
		
		players.add_child(p2)

func start_match_sequence() -> void:
	for player in players.get_children():
		player.process_mode = Node.PROCESS_MODE_DISABLED
	if multiplayer.is_server():
		_run_countdown_clock()

# Function to check if all players joined is ready
@rpc("any_peer", "reliable")
func rpc_tell_host_ready() -> void:
	if multiplayer.is_server():
		players_ready_count += 1
		var expected_players = 2 if multiplayer.get_peers().size() > 0 else 1
		
		if players_ready_count >= expected_players:
			rpc_enable_network.rpc()
			_run_countdown_clock()

# Resume all network connections between the computers and the fighters
@rpc("call_local", "reliable")
func rpc_enable_network() -> void:
	for player in players.get_children():
		var sync = player.get_node_or_null("MultiplayerSynchronizer")
		if sync: sync.public_visibility = true

# Function to sync the countdown between the host/client
func _run_countdown_clock():
	# Small timer to wait for all the connections to be established
	await get_tree().create_timer(0.5).timeout
	
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc_play_countdown_sfx.rpc()
		rpc_update_countdown.rpc("3")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown.rpc("2")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown.rpc("1")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown.rpc("FIGHT!")
		rpc_unlock_players.rpc()
		await get_tree().create_timer(1.0).timeout
		rpc_hide_countdown.rpc()
	else:
		rpc_play_countdown_sfx()
		rpc_update_countdown("3")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown("2")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown("1")
		await get_tree().create_timer(1.0).timeout
		rpc_update_countdown("FIGHT!")
		rpc_unlock_players()
		await get_tree().create_timer(1.0).timeout
		rpc_hide_countdown()

@rpc("call_local", "reliable")
func rpc_update_countdown(text: String) -> void:
	count_down.show()
	count_down.text = text

@rpc("call_local", "reliable")
func rpc_play_countdown_sfx() -> void:
	countdown_sfx.play()

@rpc("call_local", "reliable")
func rpc_unlock_players() -> void:
	for player in players.get_children():
		player.process_mode = Node.PROCESS_MODE_INHERIT
	TransitionManager.can_pause = true
	
	if is_instance_valid(gui) and gui.has_method("show_pause_button"):
		gui.show_pause_button()

@rpc("call_local", "reliable")
func rpc_hide_countdown() -> void:
	count_down.hide()

func _on_player_disconnected(id: int) -> void:
	_handle_network_failure()

func _on_server_disconnected() -> void:
	_handle_network_failure()

func _handle_network_failure() -> void:
	get_tree().paused = false
	
	TransitionManager.can_pause = true
	
	if is_instance_valid(gui):
		gui.trigger_disconnect()
