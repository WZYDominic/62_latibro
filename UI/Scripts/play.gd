extends TextureButton

@onready var game_mode: VBoxContainer = %GameMode

@onready var main_menu: Control = %MainMenu

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	main_menu.hide()
	game_mode.show()
