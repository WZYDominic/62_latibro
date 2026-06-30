extends Button

@onready var main_menu: VBoxContainer = %MainMenu
@onready var game_mode: VBoxContainer = %GameMode


func _on_pressed() -> void:
	game_mode.hide()
	main_menu.show()
