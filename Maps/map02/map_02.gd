extends Node2D

var p1_incoming_fighter: PackedScene
var p2_incoming_fighter: PackedScene

@onready var players: Node2D = %Players

@onready var _1_respawn: Marker2D = $"Respawns/1Respawn"
@onready var _2_respawn: Marker2D = $"Respawns/2Respawn"

@onready var count_down: Label = $Camera2D/CountDown

func _ready() -> void:
	TransitionManager.can_pause = false
	count_down.hide()
	spawn_fighter()
	start_match_sequence()

func spawn_fighter() -> void:
	if p1_incoming_fighter:
		var p1 = p1_incoming_fighter.instantiate()
		p1.player_id = 1
		p1.global_position = _1_respawn.global_position
		p1.spawn_location = _1_respawn.global_position
		p1.spawn_direction = 1
		players.add_child(p1)
	
	if p2_incoming_fighter:
		var p2 = p2_incoming_fighter.instantiate()
		p2.player_id = 2
		p2.global_position = _2_respawn.global_position
		p2.spawn_location = _2_respawn.global_position
		p2.spawn_direction = -1
		players.add_child(p2)

func start_match_sequence() -> void:
	count_down.show()
	
	# stops inputs to the characters
	for player in players.get_children():
		player.process_mode = Node.PROCESS_MODE_DISABLED
	
	# countdown 3 sec
	for i in range(3, 0, -1):
		count_down.text = str(i)
		await get_tree().create_timer(1.0).timeout
	
	count_down.text = "FIGHT!"
	
	for player in players.get_children():
		player.process_mode = Node.PROCESS_MODE_INHERIT
	
	await get_tree().create_timer(1.0).timeout
	count_down.hide()
	
	TransitionManager.can_pause = true
