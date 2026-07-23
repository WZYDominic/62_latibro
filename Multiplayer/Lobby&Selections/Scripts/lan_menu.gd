extends Control

@onready var tab_container: TabContainer = $TabContainer
const HOST_TAB := 0
const JOIN_TAB := 1

# Hosting
@onready var match_name: LineEdit = %MatchName
@onready var host_button: Button = %HostButton
@onready var status_label_host: Label = %StatusLabelHost
@onready var ip_address_list: VBoxContainer = %IpAddressList

# Joining
@onready var status_label_join: Label = %StatusLabelJoin
@onready var server_list: VBoxContainer = %ServerList
@onready var ip_input: LineEdit = %IpAddress
@onready var join_ip_button: Button = %JoinIpButton
@onready var notifications: VBoxContainer = %Notifications

# Back
@onready var back_button: Button = $backButton

var map_selection_scene: String = "res://UI/map_selection.tscn"

var main_menu_scene: String = "res://UI/menu.tscn"

var discovered_ips: Array = [] 

var btn_font = preload("res://UI/Fonts/normal_text.tres")

var has_hosting_error: bool = false

var is_hosting_active: bool = false
var is_joining_active: bool = false

@export var notification_node : PackedScene = preload("res://UI/notification.tscn")

func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	join_ip_button.pressed.connect(_on_join_ip_pressed)
	back_button.pressed.connect(_on_back_pressed)
	
	# Listen to the NetworkManager
	NetworkManager.server_found.connect(_on_server_found)
	NetworkManager.player_disconnected.connect(_on_player_disconnected)
	NetworkManager.player_connected.connect(_on_player_connected)
	NetworkManager.connection_successful.connect(_on_connection_successful)
	NetworkManager.connection_failed.connect(_on_connection_failed)
	NetworkManager.server_disconnected.connect(_on_server_disconnected)
	NetworkManager.host_match_failed.connect(_on_host_failed)
	
	# start scanning once entered
	NetworkManager.start_scanning_for_lan()
	status_label_join.text = "Scanning for LAN matches..."
	
	# for local testing
	#var local_test_btn = Button.new()
	#local_test_btn.text = "Join Localhost (127.0.0.1) - Solo Test"
	#local_test_btn.theme = btn_font
	#local_test_btn.pressed.connect(func(): _on_join_pressed("127.0.0.1"))
	#server_list.add_child(local_test_btn)

#func _process(delta: float) -> void:
	## handle th ehos tbutton if no match name 
	#if match_name.text == "":
		#host_button.disabled = true
	#else:
		#host_button.disabled = false

func _on_host_pressed() -> void:
	if is_hosting_active:
		_cancel_hosting()
		return
	
	has_hosting_error = false
	if match_name.text == "":
		show_notification("Enter a valid name")
		return
	NetworkManager.host_match(match_name.text)
	if has_hosting_error:
		return
	
	is_hosting_active = true
	host_button.text = "Cancel"
	match_name.editable = false
	status_label_host.text = "Hosting... Waiting for player...\nYour Available IP Addresses: "
	_display_local_ips()
	
	# hide server list since hosting
	# server_list.hide() 
	tab_container.set_tab_disabled(JOIN_TAB, true)

func _cancel_hosting() -> void:
	is_hosting_active = false
	NetworkManager.reset_network_state()
	
	host_button.text = "Host Match"
	match_name.editable = true
	status_label_host.text = "Click on Host Match to Start Hosting"
	
	for child in ip_address_list.get_children():
		child.queue_free()
	
	tab_container.set_tab_disabled(JOIN_TAB, false)

func _display_local_ips() -> void:
	for child in ip_address_list.get_children():
		child.queue_free()
	
	for addr in IP.get_local_addresses():
		if addr.contains(":"):
			continue  # skip IPv6
		if addr.begins_with("127."):
			continue  # skip loopback
		if addr.begins_with("169.254."):
			continue  # skip link-local/APIPA — not a usable address
		if not (_is_lan_range(addr) or _is_tailscale_range(addr)):
			continue  # skip VPN/virtual adapters, anything not LAN or Tailscale
		
		var label_text := addr
		if _is_tailscale_range(addr):
			label_text += " (Tailnet IP)"
		elif _is_lan_range(addr):
			label_text += "  (LAN)"
		
		var ip_label := Label.new()
		ip_label.text = label_text
		ip_label.theme = btn_font
		
		ip_address_list.add_child(ip_label)

func _is_lan_range(addr: String) -> bool:
	return addr.begins_with("192.168.") or addr.begins_with("10.") or _is_172_private(addr)

func _is_172_private(addr: String) -> bool:
	if not addr.begins_with("172."):
		return false
	var parts = addr.split(".")
	if parts.size() < 2:
		return false
	var second_octet = int(parts[1])
	return second_octet >= 16 and second_octet <= 31

func _is_tailscale_range(addr: String) -> bool:
	# Tailscale CGNAT range is 100.64.0.0/10, i.e. second octet 64-127
	if not addr.begins_with("100."):
		return false
	var parts = addr.split(".")
	if parts.size() < 2:
		return false
	var second_octet = int(parts[1])
	return second_octet >= 64 and second_octet <= 127

func _on_join_ip_pressed() -> void:
	if is_joining_active:
		_cancel_joining()
		return
	
	var ip_text := ip_input.text.strip_edges()
	if not _is_valid_ip(ip_text):
		show_notification("Enter a valid IP address")
		return
	_on_join_pressed(ip_text)

func _cancel_joining() -> void:
	is_joining_active = false
	NetworkManager.reset_network_state()
	
	join_ip_button.text = "Connect"
	ip_input.editable = true
	status_label_join.text = "Scanning for LAN matches..."
	
	for child in server_list.get_children():
		if child is Button:
			child.disabled = false
	
	tab_container.set_tab_disabled(HOST_TAB, false)

func _is_valid_ip(ip: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})$")
	var result := regex.search(ip)
	if result == null:
		return false
	for i in range(1, 5):
		var octet := int(result.get_string(i))
		if octet < 0 or octet > 255:
			return false
	return true

func _on_server_found(ip_address: String, room_name: String) -> void:
	# remove duplicates
	if ip_address in discovered_ips:
		return
	
	discovered_ips.append(ip_address)
	status_label_join.text = "Match found!"
	
	# create button for the new match
	var join_btn = Button.new()
	join_btn.text = "Join " + room_name + " (" + ip_address + ")"
	join_btn.theme = btn_font
	
	# pass ip addr to join function when clicked
	join_btn.pressed.connect(func(): _on_join_pressed(ip_address))
	
	server_list.add_child(join_btn)

func _on_join_pressed(ip_address: String) -> void:
	NetworkManager.join_match(ip_address)
	
	is_joining_active = true
	join_ip_button.text = "Cancel"
	ip_input.editable = false
	status_label_join.text = "Connecting..."
	
	# disable the other server buttons
	for child in server_list.get_children():
		if child is Button:
			child.disabled = true
	
	tab_container.set_tab_disabled(HOST_TAB, true)
	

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
		status_label_host.text = "Player has disconnected. Waiting for new player..."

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
	is_joining_active = false
	join_ip_button.text = "Connect"
	status_label_join.text = "Connection failed. Please try again."
	ip_input.editable = true
	
	for child in ip_address_list.get_children():
		child.queue_free()
	
	# Re-enable the buttons so they can try clicking again
	for child in server_list.get_children():
		if child is Button:
			child.disabled = false
	
	tab_container.set_tab_disabled(HOST_TAB, false)

func _on_server_disconnected() -> void:
	is_joining_active = false
	join_ip_button.text = "Connect"
	status_label_join.text = "Lost connection to host. Please try again."
	ip_input.editable = true
	
	for child in server_list.get_children():
		if child is Button:
			child.disabled = false
	
	tab_container.set_tab_disabled(HOST_TAB, false)

func _on_host_failed(reason: String) -> void:
	show_notification("Hosting Failed: " + reason)
	has_hosting_error = true

func show_notification(message = "Item"):
	var notification : Label = notification_node.instantiate()
	notification.text = message
	notifications.add_child(notification)
	
	var tween : Tween = notification.create_tween()
	tween.tween_interval(2.5)
	tween.tween_callback(notification.queue_free)
