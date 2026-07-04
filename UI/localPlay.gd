extends TextureButton

signal menu_focused(button: TextureButton)

func _ready() -> void:
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func(): menu_focused.emit(self))

func _on_pressed() -> void:
	print('local mode')
	
	
