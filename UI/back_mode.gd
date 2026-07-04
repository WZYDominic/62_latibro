extends Button

@onready var main_menu: Control = %MainMenu
@onready var game_mode: VBoxContainer = %GameMode

@onready var play: TextureButton = %Play
@onready var cursor: Node2D = %TriangleCursor

func _on_pressed() -> void:
	game_mode.hide()
	main_menu.show()
	play.grab_focus()
	cursor.show()
