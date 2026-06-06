extends Panel


var icon = null:
	set(value):
		icon = value
		$TextureButton.texture_normal = value

signal pressed

func _ready():
	$Select.hide

func _on_texture_button_pressed() -> void:
	pass

func deselect():
	$Select.hide()
