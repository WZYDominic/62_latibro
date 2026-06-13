extends Camera2D

# Sets Default Values ; Can be fine tuned in Inspector
@export var maxZoom = 5.0
@export var minZoom = 1.0

# For Camera Shake Effect
var shake_strength = 0.0
var shake_duration = 0.0
const SHAKE_DECAY = 10.0

func _ready() -> void:
	add_to_group("MainCamera")

func _process(delta: float) -> void:
	_refresh_camera(delta)

func _refresh_camera(delta: float):
	global_position = _calculate_position()
	offset = _calculate_shake_offset(delta)
	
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

func _calculate_shake_offset(delta: float) -> Vector2:
	if shake_duration <= 0:
		shake_strength = 0.0
		return Vector2.ZERO
	
	shake_duration -= delta
	shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)
	
	return Vector2(
		randf_range(-1,1),
		randf_range(-1,1)
	) * shake_strength

func shake(strength: float, duration: float):
	shake_strength = max(shake_strength, strength)
	shake_duration = max(shake_duration, duration)
