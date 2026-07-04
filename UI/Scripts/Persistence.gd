extends Node

const PATH = "user://settings.cfg"
var config = ConfigFile.new()

const REBINDABLE_ACTIONS = [
	"jump_1", "left_1", "right_1", "down_1", "dash_1", "lightAttack_1", "heavyAttack_1",
	"jump_2", "left_2", "right_2", "down_2", "dash_2", "lightAttack_2", "heavyAttack_2",
]

func _ready():
	for action in REBINDABLE_ACTIONS:
		if InputMap.has_action(action) and InputMap.action_get_events(action).size() != 0:
			config.set_value("Controls", action, InputMap.action_get_events(action)[0])
	#for action in InputMap.get_actions():
		#if InputMap.action_get_events(action).size() != 0:
			#config.set_value("Controls",action,InputMap.action_get_events(action)[0])
	
	config.set_value("Video", "fullscreen", DisplayServer.WINDOW_MODE_WINDOWED)
	config.set_value("Video", "borderless", false)
	config.set_value("Video", "vsync", DisplayServer.VSYNC_ENABLED)
	
	for i in range(3):
		config.set_value("Audio", str(i), 0.0)
	
	load_data()

func save_data():
	config.save(PATH)

func load_data():
	if config.load("user://settings.cfg") != OK:
		save_data()
		return 
	
	_purge_stale_ui_keys()
	load_control_settings()
	load_video_settings()

func load_control_settings():
	for action in REBINDABLE_ACTIONS:
		if config.has_section_key("Controls", action):
			var value = config.get_value("Controls", action)
			InputMap.action_erase_events(action)
			InputMap.action_add_event(action, value)
	#var keys = config.get_section_keys("Controls")
	#
	#for action in InputMap.get_actions():
		#if keys.has(action):
			#var value = config.get_value("Controls", action)
			#
			#InputMap.action_erase_events(action)
			#InputMap.action_add_event(action, value)

func load_video_settings():
	var screen_type = config.get_value("Video", "fullscreen")
	DisplayServer.window_set_mode(screen_type)
	
	var borderless = config.get_value("Video", "borderless")
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, borderless)
	
	var vsync_index = config.get_value("Video", "vsync")
	DisplayServer.window_set_vsync_mode(vsync_index)

func _purge_stale_ui_keys():
	var keys = config.get_section_keys("Controls")
	var changed = false
	for key in keys:
		if key.begins_with("ui_"):
			config.erase_section_key("Controls", key)
			changed = true
	if changed:
		save_data()
