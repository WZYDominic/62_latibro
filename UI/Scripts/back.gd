extends Button

@onready var main_menu: Control = %MainMenu
@onready var settings: TabContainer = %Settings
@onready var game_title: TextureRect = %GameTitle

@onready var options: TextureButton = %Options
@onready var cursor: Node2D = %TriangleCursor

func _on_pressed() -> void:
	settings.hide()
	main_menu.show()
	game_title.show()
	options.grab_focus()
	cursor.show()
	
