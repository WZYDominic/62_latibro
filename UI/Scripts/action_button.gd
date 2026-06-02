extends Button

@export var action: String = "jump_1"
var is_listening = false

func _ready(): 
	set_process_unhandled_input(false)
	display_key()

func display_key():
	text = InputMap.action_get_events(action)[0].as_text()

func remap_action_to(event):
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)
	
	Persistence.config.set_value("Controls", action, event)
	Persistence.save_data()
	
	text = event.as_text()

func _input(event):
		
	if !is_listening:
		return
		
	# Keyboard
	if event is InputEventKey :
		if event.pressed:
			remap_action_to(event)
			stop_listening()
			get_viewport().set_input_as_handled()
			
	# Mouse
	elif event is InputEventMouseButton :
		if event.pressed and !button_pressed:
			remap_action_to(event)
			stop_listening()
			get_viewport().set_input_as_handled()

func stop_listening():
	is_listening = false
	release_focus()

func _on_pressed() -> void:
	is_listening = true
	text = "Press Any Key"

#func _unhandled_input(event):
	## Keyboard
	#if event is InputEventKey :
		#remap_action_to(event)
		#set_process_unhandled_input(false)
		#release_focus()
	## Mouse
	#elif event is InputEventMouseButton :
		#remap_action_to(event)
		#set_process_unhandled_input(false)
		#release_focus()
