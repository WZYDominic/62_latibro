extends Node

signal host_match_failed(reason: String)

var isLanMatch: bool = false
var clientPeerId: int = 0 
var matchName : String = "Orbits"
var self_id : int = 0

# --- ENet Game Connection ---
var enet_peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
const GAME_PORT: int = 9999

# For udp to get the ip address of the respective players
var udp: PacketPeerUDP = PacketPeerUDP.new()
const BROADCAST_PORT: int = 9998
# To decide whether is listening or broadcasting
var is_broadcasting: bool = false
var is_listening: bool = false
var broadcast_timer: float = 0.0

# To talk to lan menu
signal server_found(ip_address: String, room_name: String)
signal player_disconnected(id: int)
signal player_connected(id: int)
signal connection_successful
signal connection_failed
signal server_disconnected

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	# identity to prevent self-connecting
	self_id = randi()

func _process(delta: float) -> void:
	# For hosting through udp broadcasting 
	if is_broadcasting:
		broadcast_timer -= delta
		if broadcast_timer <= 0.0:
			var message = str(self_id) + " | " + matchName
			var utfMsg = message.to_utf8_buffer()
			udp.put_packet(utfMsg)
			# broadcast at 1 second interval
			broadcast_timer = 1.0
			
	# For listening through udp
	if is_listening:
		if udp.get_available_packet_count() > 0:
			var packet = udp.get_packet()
			var host_ip = udp.get_packet_ip()
			
			# getting the message out from packet
			var message = packet.get_string_from_utf8()
			var splitMsg = message.split(" | ")
			
			if splitMsg.size() == 2:
				var sender_id = splitMsg[0].to_int()
				var room_name = splitMsg[1]
				# filter if its own broadcast
				if sender_id != self_id:
					server_found.emit(host_ip, room_name)

# for hosting
func host_match(givenMatchName : String) -> void:
	isLanMatch = true
	#is_listening = false
	if givenMatchName != "":
		matchName = givenMatchName
	var error = enet_peer.create_server(GAME_PORT)
	if error != OK:
		print("Failed to host game", GAME_PORT)
		var reason := "Unknown error (code %d)" % error
		if error == ERR_ALREADY_IN_USE:
			reason = "Port %d is already in use. Another instance may already be hosting on this device." % GAME_PORT
		elif error == ERR_CANT_CREATE:
			reason = "Could not create server socket"
		host_match_failed.emit(reason)
		return
		
	multiplayer.multiplayer_peer = enet_peer
	
	# Start broadcasting so clients can find us
	udp.set_broadcast_enabled(true)
	# broadcast to all devices
	udp.set_dest_address("255.255.255.255", BROADCAST_PORT)
	is_broadcasting = true
	print("broadcasting to lan")

# for client
func start_scanning_for_lan() -> void:
	# Open the port to listen for Host broadcasts
	var error = udp.bind(BROADCAST_PORT)
	if error == OK:
		is_listening = true
		print("scanning for matches")

func join_match(ip_address: String) -> void:
	isLanMatch = true
	# close scanner
	is_listening = false
	udp.close() 
	
	var error = enet_peer.create_client(ip_address, GAME_PORT)
	if error != OK:
		print("failed to init client")
		return
	
	multiplayer.multiplayer_peer = enet_peer
	
	print("Attempting to connect to ", ip_address)

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		# broadcast stops once someone join
		is_broadcasting = false
		udp.close()
		clientPeerId = id
		print("Client joined with ID: ", id)
	player_connected.emit(id)

func _on_peer_disconnected(id: int) -> void:
	print("Player " + str(id) + " has disconnected")
	if multiplayer.is_server():
		clientPeerId = 0
	# To tell the other scenes that a player has left
	player_disconnected.emit(id)

func _on_connected_to_server() -> void:
	print("Successfully connected to Host!")
	connection_successful.emit()

func _on_connection_failed() -> void:
	print("Connection failed. Resetting network state.")
	multiplayer.multiplayer_peer = null
	connection_failed.emit()

func _on_server_disconnected() -> void:
	print("Host has lost connection")
	reset_network_state()
	server_disconnected.emit()

func reset_network_state() -> void:
	print("reseting network connections")
	# reset godot multiplayer peer
	multiplayer.multiplayer_peer = null
	# create new peer
	enet_peer = ENetMultiplayerPeer.new() 
	# close udp discovery
	is_broadcasting = false
	is_listening = false
	udp.close()
	# create new udp socket
	udp = PacketPeerUDP.new() 
	
	isLanMatch = false
	clientPeerId = 0
