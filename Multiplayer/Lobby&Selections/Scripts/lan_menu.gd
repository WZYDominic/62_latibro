extends Control

@onready var host_button: Button = %HostButton
@onready var status_label: Label = %StatusLabel
@onready var server_list: VBoxContainer = %ServerList
@onready var back_button: Button = $backButton
@onready var match_name: LineEdit = %MatchName

var map_selection_scene: String = "res://UI/map_selection.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var discovered_ips: Array = [] 

var btn_font = preload("res://UI/Fonts/normal_text.tres")

func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	back_button.pressed.connect(_on_back_pressed)
	
	# Listen to the NetworkManager
	NetworkManager.server_found.connect(_on_server_found)
	NetworkManager.player_disconnected.connect(_on_player_disconnected)
	NetworkManager.player_connected.connect(_on_player_connected)
	NetworkManager.connection_successful.connect(_on_connection_successful)
	NetworkManager.connection_failed.connect(_on_connection_failed)
	NetworkManager.server_disconnected.connect(_on_server_disconnected)
	
	# start scanning once entered
	NetworkManager.start_scanning_for_lan()
	status_label.text = "Scanning for LAN matches..."
	
	 #for local testing
	var local_test_btn = Button.new()
	local_test_btn.text = "Join Localhost (127.0.0.1) - Solo Test"
	local_test_btn.theme = btn_font
	local_test_btn.pressed.connect(func(): _on_join_pressed("127.0.0.1"))
	server_list.add_child(local_test_btn)

func _process(delta: float) -> void:
	# handle th ehos tbutton if no match name 
	if match_name.text == "":
		host_button.disabled = true
	else:
		host_button.disabled = false

func _on_host_pressed() -> void:
	NetworkManager.host_match(match_name.text)
	host_button.disabled = true
	status_label.text = "Hosting... Waiting for player."
	
	# hide server list since hosting
	server_list.hide() 

func _on_server_found(ip_address: String, room_name: String) -> void:
	# remove duplicates
	if ip_address in discovered_ips:
		return
	
	discovered_ips.append(ip_address)
	status_label.text = "Match found!"
	
	# create button for the new match
	var join_btn = Button.new()
	join_btn.text = "Join " + room_name + " (" + ip_address + ")"
	join_btn.theme = btn_font
	
	# pass ip addr to join function when clicked
	join_btn.pressed.connect(func(): _on_join_pressed(ip_address))
	
	server_list.add_child(join_btn)

func _on_join_pressed(ip_address: String) -> void:
	NetworkManager.join_match(ip_address)
	host_button.disabled = true
	status_label.text = "Connecting..."
	
	# disable the other server buttons
	for child in server_list.get_children():
		if child is Button:
			child.disabled = true

# SCENE TRANSITIONS

func _on_player_connected(id: int) -> void:
	if multiplayer.is_server():
		print("Transitioning Host to character select...")
		var map_selection_resource = load(map_selection_scene)
		var map_selection_instance = map_selection_resource.instantiate()
		if has_node("BackgroundGenerator"):
			var background = $BackgroundGenerator
			remove_child(background)
			map_selection_instance.add_child(background)
			map_selection_instance.move_child(background, 0)
		TransitionManager.fade_to_instance(map_selection_instance)

func _on_player_disconnected(id: int) -> void:
	if multiplayer.is_server():
		status_label.text = "Player has disconnected. Waiting for new player..."

func _on_connection_successful() -> void:
	print("Transitioning Client to character select...")
	var map_selection_resource = load(map_selection_scene)
	var map_selection_instance = map_selection_resource.instantiate()
	if has_node("BackgroundGenerator"):
		var background = $BackgroundGenerator
		remove_child(background)
		map_selection_instance.add_child(background)
		map_selection_instance.move_child(background, 0)
	TransitionManager.fade_to_instance(map_selection_instance)

func _on_back_pressed() -> void:
	# 1. Clean up everything network-related first
	NetworkManager.reset_network_state()
	# 2. Go back to the main menu
	get_tree().change_scene_to_file(main_menu_scene)

func _on_connection_failed() -> void:
	status_label.text = "Connection failed. Please try again."
	host_button.disabled = false
	
	# Re-enable the buttons so they can try clicking again
	for child in server_list.get_children():
		if child is Button:
			child.disabled = false

func _on_server_disconnected() -> void:
	status_label.text = "Lost connection to host"
	host_button.disabled = false
	
	for child in server_list.get_children():
		if child is Button:
			child.disabled = false
	
