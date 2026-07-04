extends TextureButton

@onready var game_mode: VBoxContainer = %GameMode
@onready var main_menu: Control = %MainMenu
@onready var cursor_anchor: Marker2D = $CursorAnchor
@onready var cursor: Node2D = %TriangleCursor

signal menu_focused(button: TextureButton)

func _ready() -> void:
	pressed.connect(_on_pressed)
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func(): menu_focused.emit(self))

func _on_pressed() -> void:
	cursor.hide()
	main_menu.hide()
	game_mode.show()
