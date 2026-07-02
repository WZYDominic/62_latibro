extends Button

@onready var main_menu: VBoxContainer = %MainMenu
@onready var settings: TabContainer = %Settings
@onready var game_title: TextureRect = %GameTitle


func _on_pressed() -> void:
	main_menu.show()
	settings.hide()
	game_title.show()
