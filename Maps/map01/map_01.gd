extends Node2D

var p1_incoming_fighter: PackedScene
var p2_incoming_fighter: PackedScene

@onready var players: Node2D = %Players

@onready var _1_respawn: Marker2D = $"Respawns/1Respawn"
@onready var _2_respawn: Marker2D = $"Respawns/2Respawn"

func _ready() -> void:
	spawn_fighter()

func spawn_fighter() -> void:
	if p1_incoming_fighter:
		var p1 = p1_incoming_fighter.instantiate()
		p1.player_id = 1
		p1.global_position = _1_respawn.global_position
		p1.spawn_location = _1_respawn.global_position
		players.add_child(p1)
	
	if p2_incoming_fighter:
		var p2 = p2_incoming_fighter.instantiate()
		p2.player_id = 2
		p2.global_position = _2_respawn.global_position
		p2.spawn_location = _2_respawn.global_position
		players.add_child(p2)
