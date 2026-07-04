extends Button

@onready var main_menu: Control = %MainMenu
@onready var game_mode: Control = %GameMode
@onready var game_title: TextureRect = %GameTitle

@onready var play: TextureButton = %Play
@onready var cursor: Node2D = %TriangleCursor

signal menu_focused(button: Button)

func _ready() -> void:
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func(): menu_focused.emit(self))

func _on_pressed() -> void:
	game_mode.hide()
	main_menu.show()
	play.grab_focus()
	cursor.show()
	game_title.show()
