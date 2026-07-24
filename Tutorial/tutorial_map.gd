extends Node2D

var p1_incoming_fighter: PackedScene

@onready var players: Node2D = %Players

@onready var _1_respawn: Marker2D = $"Respawns/1Respawn"
@onready var _2_respawn: Marker2D = $"Respawns/2Respawn"
@onready var gui: CanvasLayer = $GUI
@onready var tutorial_ui: Label = $GUI/TutorialUI

var current_task_index: int = 0
var tasks: Array = []

var prev_state: int = -1
var prev_fast_fall: bool = false

var prev_jumps: int = 0

func _ready() -> void:
	MusicManager.play_track(preload("res://Assets/Sounds/21 Crystal Peak (Action).mp3"))
	
	TransitionManager.can_pause = true
	
	spawn_fighters()
	build_task_list()
	update_ui()
	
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

func build_task_list() -> void:
	var p1 = players.get_node_or_null("Player1")
	if not p1: return
	
	var move_keys = get_input_key("left_1") + "/" + get_input_key("right_1")
	var jump_key = get_input_key("jump_1")
	var down_key = get_input_key("down_1")
	var dash_key = get_input_key("dash_1")
	var light_key = get_input_key("lightAttack_1")
	var heavy_key = get_input_key("heavyAttack_1")
	
	tasks = [
		{"name": "Move Left or Right (%s)" % move_keys, "type": "run", "target": 2, "progress": 0},
		{"name": "Jump (%s)" % jump_key, "type": "jump", "target": 2, "progress": 0},
		{"name": "Double Jump (2x %s)" % jump_key, "type": "double_jump", "target": 2, "progress": 0},
		{"name": "Fast Fall (%s while falling)" % down_key, "type": "fast_fall", "target": 2, "progress": 0},
		{"name": "Dash (Left/Right + %s)" % dash_key, "type": "dash", "target": 2, "progress": 0},
		{"name": "Parry (Neutral + %s)" % dash_key, "type": "parry", "target": 2, "progress": 0}
	]
	
	var attack_names = {
		"lightNeutral": "Neutral Light",
		"lightSide": "Side Light",
		"lightDown": "Down Light",
		"lightAir": "Neutral Air Light",
		"lightSideAir": "Side Air Light",
		"lightDownAir": "Down Air Light",
		"heavyNeutral": "Neutral Heavy",
		"heavySide": "Side Heavy",
		"heavyDown": "Down Heavy",
		"heavyAir": "Neutral Air Heavy",
		"heavyDownAir": "Down Air Heavy"
	}
	
	var available_attacks = p1.attack_lookup.keys()
	
	for attk_id in available_attacks:
		var display_name = attack_names.get(attk_id, attk_id)
		var btn_key = light_key if "light" in attk_id else heavy_key
		
		var hint = "(%s)" % btn_key
		if "Side" in attk_id: hint = "(%s + %s)" % [move_keys, btn_key]
		if "Down" in attk_id: hint = "(%s + %s)" % [down_key, btn_key]
		if "Air" in attk_id: hint = "(In Air) " + hint
		
		tasks.append({
			"name": "%s %s" % [display_name, hint],
			"type": attk_id,
			"target": 2,
			"progress": 0
		})

func _process(_delta: float) -> void:
	if current_task_index >= tasks.size():
		return
	
	var p1 = players.get_node_or_null("Player1")
	if not p1: return
	
	var task = tasks[current_task_index]
	var progress_made = false
	var state = p1.current_state
	
	if state != prev_state:
		match task["type"]:
			"run":
				if state == p1.State.RUN: progress_made = true
			"jump":
				if state == p1.State.JUMP and p1.jumps_remain == p1.MAX_JUMPS - 1: progress_made = true
			#"double_jump":
				#if state == p1.State.JUMP and p1.jumps_remain < p1.MAX_JUMPS - 1: progress_made = true
			"dash":
				if state == p1.State.DASH: progress_made = true
			"parry":
				if state == p1.State.PARRY: progress_made = true
			_:
				if state == p1.State.ATTACK and p1.current_damage:
					if p1.current_damage.attack_id == task["type"]:
						progress_made = true
	
	if task["type"] == "double_jump" and p1.jumps_remain < prev_jumps and p1.jumps_remain < p1.MAX_JUMPS -1:
		progress_made = true
	
	if p1.is_fast_falling and not prev_fast_fall and task["type"] == "fast_fall":
		progress_made = true
	
	prev_state = state
	prev_fast_fall = p1.is_fast_falling
	prev_jumps = p1.jumps_remain
	
	if progress_made:
		task["progress"] += 1
		if task["progress"] >= task["target"]:
			current_task_index += 1
		update_ui()

func update_ui() -> void:
	if current_task_index >= tasks.size():
		tutorial_ui.text = "TASKS COMPLETE!\n\nPress Pause to exit."
		return
	
	var t = tasks[current_task_index]
	var text = "TASKS (%d / %d)\n\n" % [current_task_index + 1, tasks.size()]
	
	text += "[ %d/%d ] - %s\n" % [t["progress"], t["target"], t["name"]]
	
	tutorial_ui.text = text

func get_input_key(action_name: String) -> String:
	var events = InputMap.action_get_events(action_name)
	if events.size() > 0:
		var event = events[0]
		var text = event.as_text()
		if " (" in text:
			return text.get_slice(" (", 0)
		return text
	return "Unbound"
