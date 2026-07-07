extends CharacterBase

# Projectiles
@onready var projectile_spawn: Marker2D = $ProjectileSpawn
@export var projectile_scene: PackedScene

const LIGHTSIDEAIRMAX = 2
var lightSideAirCount: int = LIGHTSIDEAIRMAX

func _ready():
	super._ready()
	TRAIL_AIR_COLOR = Color("#CB5CFFE6")

# MAIN LOOP
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	if is_on_floor():
		lightSideAirCount = LIGHTSIDEAIRMAX

# Handle Attack inputs, and sets current attack
func input_attack():
	# LIGHT ATTACK
	#if Input.is_action_just_pressed("lightAttack_" + str(player_id)):
	if is_buffered("lightAttack_"):
		consume_buffer("lightAttack_")
		update_direction()
		toggle_flip_sprite()
		if is_on_floor():
			if vertical_direction > 0.2:
				current_damage = attack_lookup["lightDown"]
			else:
				if direction != 0:
					current_damage = attack_lookup["lightSide"]
				else:
					current_damage = attack_lookup["lightNeutral"]
		else:
			if vertical_direction > 0.2:
				current_damage = attack_lookup["lightDownAir"]
			else:
				if direction != 0:
					#if lightSideAirCount > 0:
						#lightSideAirCount -= 1
					current_damage = attack_lookup["lightSideAir"]
					#else:
						#current_damage = attack_lookup["lightAir"]
				else:
					current_damage = attack_lookup["lightAir"]
		change_state(State.ATTACK)
		return true

	# HEAVY ATTACK
	#if Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
	if is_buffered("heavyAttack_"):
		consume_buffer("heavyAttack_")
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		
		if is_on_floor():
			if vertical_direction > 0.2: 
				current_damage = attack_lookup["heavyDown"]
			else:
				if direction != 0:
					current_damage = attack_lookup["heavySide"]
				else:
					current_damage = attack_lookup["heavyNeutral"]
			
		else:
			if vertical_direction > 0.2:
				current_damage = attack_lookup["heavyDownAir"]
			else:
				if recoveries_remain > 0:
					recoveries_remain -= 1
					current_damage = attack_lookup["heavyAir"]
				else:
					return false
		change_state(State.ATTACK)
		return true

	return false

func state_attack(delta):
	if current_damage != null and current_damage.attack_id == "heavyDownAir":
		if jumps_remain > 0 and input_jump():
			return
	super.state_attack(delta)

func toggle_flip_sprite():
	# Prevents flipping sprites in any of the Attacks
	#if current_state == State.ATTACK:
		#return

	if direction > 0:
		sprite.flip_h = false
		hitbox.scale.x = 1
		#proj spawn
		if projectile_spawn:
			projectile_spawn.position.x = abs(projectile_spawn.position.x)

	elif direction < 0:
		sprite.flip_h = true
		hitbox.scale.x = -1
		#proj spawn
		if projectile_spawn:
			projectile_spawn.position.x = -abs(projectile_spawn.position.x)

#func update_direction():
	#direction = Input.get_axis(
		#"left_" + str(player_id),
		#"right_" + str(player_id)
	#)

# projectile spawn func
func spawn_projectile(spawn_trap: bool):

	if projectile_scene:
		var proj = projectile_scene.instantiate()
		
		if sprite.flip_h:
			projectile_spawn.position.x = -abs(projectile_spawn.position.x)
			proj.direction = -1.0
		else:
			projectile_spawn.position.x = abs(projectile_spawn.position.x)
			proj.direction = 1.0
		
		proj.global_position = projectile_spawn.global_position
		
		if spawn_trap:
			proj.damage_resource = attack_lookup["heavyAir"]
			proj.is_trap = true
		else:
			proj.damage_resource = attack_lookup["heavyNeutral"]
			proj.is_trap = false
		
		get_parent().add_child(proj)
		
		proj.spawner = self
		#proj.add_collision_exception_with(hurtbox)

func throw_trap():
	spawn_projectile(true)

func throw_normal():
	spawn_projectile(false)

func _on_hitbox_area_entered(area: Area2D) -> void:
	super._on_hitbox_area_entered(area)
	
	if current_state == State.ATTACK and current_damage and current_damage.attack_id == "lightDownAir":
		if can_cancel:
			if jumps_remain != MAX_JUMPS:
				jumps_remain += 1
			if lightSideAirCount != LIGHTSIDEAIRMAX:
				lightSideAirCount += 1
			velocity.y = JUMP_VELOCITY * 1.1
			can_cancel = false
