extends TextureButton

@onready var settings: TabContainer = %Settings
@onready var game_title: TextureRect = %GameTitle
@onready var cursor_anchor: Marker2D = $CursorAnchor
@onready var cursor: Node2D = %TriangleCursor

signal menu_focused(button: TextureButton)

func _ready() -> void:
	pressed.connect(_on_pressed)
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func(): menu_focused.emit(self))

func _on_pressed() -> void:
	cursor.hide()
	get_parent().hide()
	game_title.hide()
	settings.show()
	
