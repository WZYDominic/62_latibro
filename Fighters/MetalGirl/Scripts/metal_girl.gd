extends CharacterBase

# Projectiles
@onready var projectile_spawn: Marker2D = $ProjectileSpawn
@export var projectile_scene: PackedScene

const LIGHTSIDEAIRMAX = 2
var lightSideAirCount: int = LIGHTSIDEAIRMAX

var active_knife: Node2D = null
var is_teleporting: bool = false

func _ready():
	super._ready()
	TRAIL_COLOR = Color("#CB5CFFE6")
	HIT_VFX_SCENE = preload("res://Fighters/MetalGirl/MG_HitParticle.tscn")
	killzone_vfx_anim = "metalgirl"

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
		
		if vertical_direction > 0.2:
			if is_instance_valid(active_knife) and active_knife.is_player_in_zone(self):
				is_teleporting = true
				update_direction()
				toggle_flip_sprite()
				current_damage = attack_lookup["heavyDownAir"]
				change_state(State.ATTACK)
				return true
			else:
				is_teleporting = false
				update_direction()
				toggle_flip_sprite()
				current_damage = attack_lookup["heavyDown"]
				change_state(State.ATTACK)
				return true
		
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		
		if is_on_floor():
			if direction != 0:
				current_damage = attack_lookup["heavySide"]
			else:
				current_damage = attack_lookup["heavyNeutral"]
		else:
			if recoveries_remain > 0:
				recoveries_remain -= 1
				current_damage = attack_lookup["heavyAir"]
			else:
				return false
		change_state(State.ATTACK)
		return true

	return false

func die(killzone_side: int = -1):
	cleanup_projectiles()
	super.die(killzone_side)

func state_attack(delta):
	if current_damage != null and current_damage.attack_id == "heavyDownAir":
		if jumps_remain > 0 and input_jump():
			return
	
	if "is_teleporting" in self and self.is_teleporting and is_on_floor() and current_damage != null and current_damage.attack_id == "heavyDownAir":
		if can_cancel and cancel_frames:
			if input_attack() or input_jump():
				return true
		
		z_index = -1
		var progress = 0.0
		if animation_player.current_animation_length > 0:
			progress = animation_player.current_animation_position / animation_player.current_animation_length
		if current_damage.move_y:
			velocity.y = -1 * ATTACK_MOVEMENT_MULTIPLIER * current_damage.move_y.sample(progress)
		else:
			handle_y_movement(delta)
		
		if current_damage.move_x:
			if !current_damage.lock_movement:
				update_direction()
				if direction != 0: attack_facing = sign(direction)
			velocity.x = attack_facing * ATTACK_MOVEMENT_MULTIPLIER * current_damage.move_x.sample(progress)
		else:
			if !current_damage.lock_movement:
				update_direction()
			handle_x_movement(delta)
		return
	
	super.state_attack(delta)

func toggle_flip_sprite():
	if direction > 0:
		sprite.flip_h = false
		hitbox.scale.x = 1
		hurtbox.scale.x = 1
		#proj spawn
		if projectile_spawn:
			projectile_spawn.position.x = abs(projectile_spawn.position.x)

	elif direction < 0:
		sprite.flip_h = true
		hitbox.scale.x = -1
		hurtbox.scale.x = -1
		#proj spawn
		if projectile_spawn:
			projectile_spawn.position.x = -abs(projectile_spawn.position.x)

#func update_direction():
	#direction = Input.get_axis(
		#"left_" + str(player_id),
		#"right_" + str(player_id)
	#)

# projectile spawn func
func spawn_projectile(p_type: String):
	if current_state != State.ATTACK:
		return
	
	if not is_local_authority():
		return
	
	var peer_id = multiplayer.get_unique_id() if is_networked() else 1
	var spawn_id = "%d_%d" % [peer_id, Time.get_ticks_msec()]
	
	var proj_dir = -1.0 if sprite.flip_h else 1.0
	var spawn_pos = projectile_spawn.global_position
	
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		rpc("spawn_projectile_networked", spawn_pos, proj_dir, p_type, spawn_id)
	else:
		spawn_projectile_networked(spawn_pos, proj_dir, p_type, spawn_id)

@rpc("call_local", "reliable")
func spawn_projectile_networked(spawn_pos: Vector2, proj_dir: float, p_type: String, spawn_id: String) -> void:
	if projectile_scene:
		if p_type == "knife" and is_instance_valid(active_knife):
			active_knife.queue_free()
		
		var proj = projectile_scene.instantiate()
		proj.name = "MetalProj_" + spawn_id
		
		proj.direction = proj_dir
		proj.global_position = spawn_pos
		proj.proj_type = p_type
		
		if p_type == "trap":
			proj.damage_resource = attack_lookup["heavyAir"]
		elif p_type == "knife":
			proj.damage_resource = attack_lookup["heavyDown"]
		else:
			proj.damage_resource = attack_lookup["heavyNeutral"]
		
		proj.set_multiplayer_authority(get_multiplayer_authority())
		
		get_parent().add_child(proj)
		
		proj.spawner = self
		
		if p_type == "knife":
			active_knife = proj
			proj.tree_exited.connect(func(): if active_knife == proj: active_knife = null)
		
		#if sprite.flip_h:
			#projectile_spawn.position.x = -abs(projectile_spawn.position.x)
			#proj.direction = -1.0
		#else:
			#projectile_spawn.position.x = abs(projectile_spawn.position.x)
			#proj.direction = 1.0
		#
		#proj.global_position = projectile_spawn.global_position
		#proj.proj_type = p_type
		#

		#
		#get_parent().add_child(proj)
		#proj.spawner = self
		#
		#if p_type == "knife":
			#active_knife = proj
			#proj.tree_exited.connect(func(): if active_knife == proj: active_knife = null)

func throw_trap():
	spawn_projectile("trap")

func throw_normal():
	spawn_projectile("normal")

func throw_knife():
	if is_teleporting:
		execute_teleport()
		is_teleporting = false
	else:
		spawn_projectile("knife")

func execute_teleport():
	if is_instance_valid(active_knife):
		input_buffer.clear()
		velocity = Vector2.ZERO
		global_position = active_knife.global_position
		active_knife.queue_free()
		active_knife = null

func cleanup_projectiles() -> void:
	is_teleporting = false
	if is_instance_valid(active_knife):
		active_knife.queue_free()
		active_knife = null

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

@rpc("authority", "call_remote", "reliable")
func rpc_sync_is_teleporting(val: bool) -> void:
	is_teleporting = val

func change_state(new_state):
	if is_local_authority():
		if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
			rpc_sync_is_teleporting.rpc(is_teleporting)
	super.change_state(new_state)

func exit_state(state):
	super.exit_state(state)
	
	if state == State.ATTACK:
		if hurtbox:
			hurtbox.visible = true
			hurtbox.set_deferred("monitorable", true)
		
		var col_shape = get_node_or_null("CollisionShape2D")
		if col_shape:
			col_shape.visible = true
			col_shape.set_deferred("disabled", false)
