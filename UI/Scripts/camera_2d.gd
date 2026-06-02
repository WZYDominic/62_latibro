extends Camera2D

# Sets Default Values ; Can be fine tuned in Inspector
@export var maxZoom = 5.0
@export var minZoom = 1.0

func _process(_delta: float) -> void:
	_refresh_camera()

func _refresh_camera():
	global_position = _calculate_position()
	
	zoom = _calculate_zoom()

func _calculate_position():
	var players = get_tree().get_nodes_in_group("Players")
	var sumPosition = Vector2(0,0)
	
	for player in players:
		sumPosition += player.global_position
		
	
	return sumPosition / players.size()

# Change Zoom Speed
func _calculate_zoom():
	var maxDistance = _get_max_player_distance()
	
	#Higher number -> Zooms out slower; Lower number -> Zooms out faster
	var zoomLevel = clamp(maxZoom - (maxDistance / 300), minZoom, maxZoom)
	
	return Vector2(zoomLevel, zoomLevel)

func _get_max_player_distance():
	var maxDistance = 0.0
	var players = get_tree().get_nodes_in_group("Players")
	
	for player in players:
		for controlPlayer in players:
			var distance = player.global_position.distance_to(controlPlayer.global_position)
			
			if distance > maxDistance:
				maxDistance = distance
	return maxDistance
