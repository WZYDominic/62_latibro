extends CharacterBase

@export var crystal_projectile: PackedScene

func _ready():
	super._ready()
	TRAIL_AIR_COLOR = Color("#5CE1FFE6")

# MAIN LOOP
func _physics_process(delta: float) -> void:
	super._physics_process(delta)

# Handle Attack inputs, and sets current attack
func input_attack():
	# LIGHT ATTACK
	if is_buffered("lightAttack_"):
		consume_buffer("lightAttack_")
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		if is_on_floor():
			if vertical_direction > 0:
				current_damage = attack_lookup["lightDown"]
			elif direction != 0:
				current_damage = attack_lookup["lightSide"]
			else:
				current_damage = attack_lookup["lightNeutral"]
		else:
			if vertical_direction > 0:
				current_damage = attack_lookup["lightDownAir"]
			elif direction != 0:
				current_damage = attack_lookup["lightSideAir"]
			else:
				current_damage = attack_lookup["lightAir"]

		change_state(State.ATTACK)
		return true

	# HEAVY ATTACK
	if is_buffered("heavyAttack_"):
		consume_buffer("heavyAttack_")
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		if is_on_floor():
			if vertical_direction > 0:
				current_damage = attack_lookup["heavyDown"]
			elif direction != 0:
				current_damage = attack_lookup["heavySide"]
			else:
				current_damage = attack_lookup["heavyNeutral"]
			change_state(State.ATTACK)
			return true
		else:
			if vertical_direction > 0:
				current_damage = attack_lookup["heavyDownAir"]
				change_state(State.ATTACK)
				return true
			elif recoveries_remain > 0:
				recoveries_remain -= 1
				current_damage = attack_lookup["heavyAir"]
				change_state(State.ATTACK)
				return true
	
	return false

func spawn_projectile(spawn_type: String):
	if current_state != State.ATTACK:
		return
	
	var marker: Marker2D
	match spawn_type:
		"hammer":
			marker = $HammerProjectile
		"crystal":
			marker = $CrystalProjectile
			var facing = curr_facing_direction()
			var marker_offset = marker.position
			marker_offset.x = abs(marker_offset.x) * facing
			var spawn_pos = global_position + marker_offset
			_launch_crystal(spawn_pos)

func _launch_crystal(spawn_pos: Vector2) -> void:
	if crystal_projectile == null:
		push_error("crystal_projectile PackedScene not assigned")
		return
	
	var proj = crystal_projectile.instantiate()
	get_tree().current_scene.add_child(proj)
	proj.global_position = spawn_pos
	
	var dmg = current_damage
	var facing = curr_facing_direction()
	
	proj.launch(600.0, facing, dmg, hurtbox)
