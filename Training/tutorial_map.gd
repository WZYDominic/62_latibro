extends Node2D

var p1_incoming_fighter: PackedScene

@onready var players: Node2D = %Players

@onready var _1_respawn: Marker2D = $"Respawns/1Respawn"
@onready var _2_respawn: Marker2D = $"Respawns/2Respawn"
@onready var gui: CanvasLayer = $GUI

var current_task_index: int = 0
var tasks: Array = []

var prev_state: int = -1
var prev_fast_fall: bool = false

var prev_jumps: int = 0

func _ready() -> void:
	MusicManager.play_track(preload("res://Assets/Sounds/21 Crystal Peak (Action).mp3"))
	
	TransitionManager.can_pause = true
	
	spawn_fighters()

	if is_instance_valid(gui) and gui.has_method("show_pause_button"):
		gui.show_pause_button()

func spawn_fighters() -> void:
	if not p1_incoming_fighter: return
	
	var p1 = p1_incoming_fighter.instantiate()
	p1.name = "Player1"
	p1.player_id = 1
	p1.global_position = _1_respawn.global_position
	p1.spawn_location = _1_respawn.global_position
	p1.spawn_direction = 1
	players.add_child(p1)
	
	var dummy_scene = load("res://Fighters/MetalGirl/metal_girl.tscn")
	var dummy = dummy_scene.instantiate()
	dummy.name = "Dummy"
	
	dummy.player_id = 99
	
	#for child in dummy.get_children():
		#if child is Label:
			#child.hide()
	
	dummy.get_node("DamageLabel").hide()
	
	dummy.global_position = _2_respawn.global_position
	dummy.spawn_location = _2_respawn.global_position
	dummy.spawn_direction = -1
	
	players.add_child(dummy)
