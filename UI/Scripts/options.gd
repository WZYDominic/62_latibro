extends TextureButton

@onready var settings: TabContainer = %Settings
@onready var game_title: TextureRect = %GameTitle

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	settings.show()
	get_parent().hide()
	game_title.hide()
