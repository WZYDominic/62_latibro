extends CharacterBase

@export var crystal_projectile: PackedScene
@export var hammer_projectile: PackedScene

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

# AnimationPlayer calls this only when Attacks Involves Projectiles
func spawn_projectile(spawn_type: String):
	match spawn_type:
		"crystal":
			var base_offset = $CrystalProjectile.position
			base_offset.x = abs(base_offset.x) * curr_facing_direction()
			
			var offsets = [
				#Vector2(-20,-15),
				Vector2(0,0),
				#Vector2(-20,15),
			]
			
			for offset in offsets:
				offset.x *= curr_facing_direction()
				var proj = crystal_projectile.instantiate()
				proj.facing = curr_facing_direction()
				proj.damage = current_damage
				proj.owner_hurtbox = hurtbox
				proj.owner_character = self
				add_child(proj)
				proj.global_position = global_position + base_offset + offset
		
		"hammer":
			pass
