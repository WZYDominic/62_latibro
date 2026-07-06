extends Control

@onready var winner_text: Label = $VBoxContainer/WinnerText
@onready var exit_button: Button = $VBoxContainer/ExitButton

@export var main_menu_scene: String = "res://UI/menu.tscn"

func _ready() -> void:
	exit_button.pressed.connect(_on_exit_pressed)

func declare_winner(winning_player_id: int):
	self.show()
	winner_text.text = "PLAYER " + str(winning_player_id) + " WINS"

func declare_disconnect() -> void:
	self.show()
	winner_text.text = "OPPONENT DISCONNECTED"

func _on_exit_pressed():
	get_tree().paused = false
	
	if NetworkManager.has_method("reset_network_state"):
		NetworkManager.reset_network_state()
	
	get_tree().change_scene_to_file(main_menu_scene)
