extends CanvasLayer

# Grab the PauseMenu unique scene instance node
@onready var pause_menu: Control = %PauseMenu

@onready var click: AudioStreamPlayer2D = %Click
@onready var hover: AudioStreamPlayer2D = %Hover

@onready var pause_button: Button = $PauseButton

func _ready() -> void:
	connect_all_buttons(self)
	pause_menu.hide()
	pause_button.hide()

func show_pause_button() -> void:
	pause_button.show()

func _process(delta: float) -> void:
	# Listen for pause keyboard inputs
	if Input.is_action_just_pressed("pause") and TransitionManager.can_pause:
		toggle_pause()

# Call function to pause/unpause the game for host/client
func toggle_pause() -> void:
	if not TransitionManager.can_pause:
		return
	
	var is_paused = get_tree().paused
	get_tree().paused = !is_paused
	
	if is_paused:
		pause_menu.hide()
		pause_button.show()
	else:
		pause_menu.show()
		pause_button.hide()

func _on_pause_button_pressed() -> void:
	if TransitionManager.can_pause:
		toggle_pause()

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
