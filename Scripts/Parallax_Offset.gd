extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var cam = get_viewport().get_camera_2d()
	if !cam:
		push_error("No Camera Found for Parallax Offset Calculation")
		return
		
	var viewport_half = get_viewport_rect().size / 2
	
	for child in get_children():
		if child is Parallax2D:
			child.scroll_offset = viewport_half * (Vector2.ONE - child.scroll_scale)
