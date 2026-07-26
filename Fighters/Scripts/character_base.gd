# Base class that all characters should extend from
# If needed, properties can be overridden in inheritors
extends CharacterBody2D
class_name CharacterBase

#region Initialisations
# Movement Stats
const SPEED: float = 170.0
const ACCELERATION: float = 5.5
const AIR_ACCELERATION: float = 5.5
const FRICTION: float = 7.0
const AIR_RESISTANCE: float = 3.0
const JUMP_VELOCITY: float = -350.0
const ATTACK_MOVEMENT_MULTIPLIER: float = 300.0
var curr_max_fall_speed: float = MAX_NORMAL_FALL_SPEED

# VFX Scenes
const JUMP_SMOKE_SCENE = preload("res://Fighters/VFX/jump_smoke.tscn")
const LAND_SMOKE_SCENE = preload("res://Fighters/VFX/land_smoke.tscn")
const DASH_SMOKE_SCENE = preload("res://Fighters/VFX/dash_smoke.tscn")
const PARRY_PARTICLE_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")
# HIT VFX is overwritten in inheritors
var HIT_VFX_SCENE = preload("res://Fighters/VFX/HitParticle.tscn")
# Killzone Vfx is overwritten in inheritors
const KILLZONE_VFX_SCENE = preload("res://Fighters/VFX/KillZoneVFX.tscn")
var killzone_vfx_anim: String = ""

# enum STATE MACHINE
enum State {
	IDLE,
	RUN,
	JUMP,
	FALL,
	DASH,
	ATTACK,
	STUN,
	WALLSLIDE,
	PARRY,
	RESPAWN
}

# Respawn iFrames
var is_invincible = false
var spawn_iframe_timer = 0.0
const DEATH_DELAY = 0.3
const RESPAWN_TIMER = 3.0

# Input Buffer
const BUFFER_TIME = 0.2
var input_buffer = {}
var buffered_actions: Array[String] = []

# Tracking States
var current_state = State.IDLE
var previous_state = State.IDLE

# Global Direction Variable
var direction = 0.0
var vertical_direction = 0.0
var velocity_weight = 0.0

# DOUBLE JUMP
const MAX_JUMPS = 2
var jumps_remain = MAX_JUMPS

# RECOVERIES
const MAX_RECOVERIES = 2
var recoveries_remain = MAX_RECOVERIES

# DASH
var dash_timer = 0.0
var DASH_TIME = 0.25
var DASH_CHAIN_DELAY = 0.15
var dash_chain_ready = false
var X_DASH_SPEED = 1.75
var Y_DASH_SPEED = 1.5
var X_DASH_DECELERATION = 0.96
var Y_DASH_DECELERATION = 0.96
const MAX_DASHES = 2
var dashes_remain = MAX_DASHES

# Ghost Trail Effect
var trail_timer = 0.0
const TRAIL_INTERVAL = 0.05
#const TRAIL_GROUND_INTERVAL = 0.08 # Seconds between Trail Spawns
#const TRAIL_AIR_INTERVAL = 0.05
const TRAIL_FADE_TIME = 0.1 # How long each Trail lasts
const TRAIL_OFFSET = 0.05 # Distance the Trail Spawns away from Character
var dash_from_ground = true
#var trail_is_on_floor = true
const TRAIL_SHADER = preload("res://Fighters/VFX/solid_color.gdshader")
# Default Trail Color, can change in Inheritors
var TRAIL_COLOR = Color(1.0,1.0,1.0,0.9)
#var TRAIL_GROUND_COLOR = Color(1.0,1.0,1.0,0.9)
#var TRAIL_AIR_COLOR = Color(1.0,1.0,1.0,0.9)

# Wall Sliding & Wall Jump
var WALL_SLIDE_ACCEL = 75.0
var WALL_FRICTION = 1300.0
var TARGET_WALL_SLIDE_SPEED = 150.0
const WALL_JUMP_VELOCITY_X = 250.0
const WALL_JUMP_VELOCITY_Y = -350.0
var wall_normal_x = 0.0

# Hitlag, applied right before Stun, scales based on Damage
var hitlag_multiplier = 0.01
var hitlag_timer = 0.0
var is_in_hitlag = false
var pending_damage : Damage = null
var pending_attacker_x : float = 0.0

# Stun Timer using Damage.stunTime
var stun_timer = 0.0

# Parry
var can_parry = false
const PARRY_STUN_TIME = 0.8
const PARRY_KNOCK_X = 75.0
const PARRY_KNOCK_Y = -300.0
const PARRY_HITLAG_TIME = 0.15
var pending_parry = false
var pending_parrier_x = 0.0

# PLATFORM DROP
const PLATFORM_LAYER = 2
var drop_hold_timer = 0.0
const DROP_HOLD_THRESHOLD = 0.1
var platform_collision_disabled: bool = false:
	set(value):
		platform_collision_disabled = value
		set_collision_mask_value(PLATFORM_LAYER, not value)
var drop_grace_timer = 0.0
const DROP_GRACE_TIME = 0.1

# Fast Fall
var is_fast_falling = false
const MAX_NORMAL_FALL_SPEED = 500.0
const FAST_FALL_MULTIPLIER = 2.0
const MAX_FAST_FALL_SPEED = 700.0

# Cancel - Used for Cancelling out of Successful Parry or Attacks
var can_cancel = false
var cancel_frames = false

# Player ID
@export var player_id = 1
# Default moveset id for multiplayer
var local_input_id: String = "1"

# Player References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $HitBox
@onready var landSfx: AudioStreamPlayer2D = %landSfx
@onready var hurtSfx: AudioStreamPlayer2D = %hurtSfx
@onready var parrySfx: AudioStreamPlayer2D = %parrySfx
@onready var killzoneSfx: AudioStreamPlayer2D = %killzoneSfx

# ATTACKS & DAMAGE
@export var attacks : Array[Damage]
var attack_lookup = {}
var current_damage : Damage
var damage_accumulate = 0.0
var attack_facing = 1.0

# Set Spawn/Respawn
var spawn_location : Vector2
# 1 for right, -1 for left
var spawn_direction : int = 1
# For input lock timer between dying and respawning so player do not accidentally exit iFrame period
var spawn_lockout_timer = 0.0
const SPAWN_LOCKOUT_TIME = 0.4
@export var spawn_marker: Marker2D

# For Stock Trading
signal player_died(id: int)

#endregion

func _ready():
	# To setup which input map is used
	# For online use the primary "1" inputs
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		local_input_id = "1"
	else:
		local_input_id = str(player_id)
	
	# Populate Actions that should be Buffered Dyanmically from Input Map
	var action_prefixes = ["jump_", "dash_", "lightAttack_","heavyAttack_"]
	for prefix in action_prefixes:
		buffered_actions.append(prefix + str(local_input_id))
	
	# Popuplate attacks array
	for attack in attacks:
		attack_lookup[attack.attack_id] = attack
	
	# Setup Hitbox
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	
	# To ensure respawn point is set
	if spawn_location == Vector2.ZERO:
		spawn_location = global_position
	
	direction = spawn_direction
	toggle_flip_sprite()
	direction = 0.0
	
	# For Camera Tracking
	add_to_group("Players")
	
	# For Attack Animations
	animation_player.animation_finished.connect(_on_animation_finished)
	#animated_sprite.frame_changed.connect(toggle_damage_collisions)
	
	# Enter Initial State
	enter_state(State.IDLE)
	
	# obtaining spawn location
	#var marker_name = str(player_id) + "Respawn"
	#var respawn_folder = get_node_or_null("%Respawns")
	#if respawn_folder:
		#var marker = respawn_folder.get_node_or_null(marker_name)
		#if marker:
			#spawn_location = marker.global_position
			#global_position = spawn_location
		#else:
			#push_error("P" + str(player_id) + " marker not found")
	#else:
		#push_error("No respawn folder")

# MAIN LOOP
func _physics_process(delta: float) -> void:
	if not is_inside_tree():
		return
	
	# Stop the script if network has disconnected
	if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
			return
	
	# =============== Priority =================
	# Record Inputs into Buffer
	if is_local_authority(): # Check if this script owns the character
		for action in buffered_actions:
			if Input.is_action_just_pressed(action):
				input_buffer[action] = BUFFER_TIME
		
		# === Global Function Handlers, Gating which State can call them if needed ===
		# Updates Input Direction
		if current_state not in [State.DASH, State.ATTACK, State.STUN, State.PARRY]:
			update_direction()
		if current_state not in [State.DASH, State.ATTACK, State.PARRY]:
			update_vertical_direction()
		
		# Drop Through Platforms & Resets Platform-Drop Timers
		if current_state not in [State.DASH, State.ATTACK, State.STUN, State.WALLSLIDE, State.PARRY, State.RESPAWN]:
			_drop_through_platform(delta)
		else:
			platform_collision_disabled = false
			drop_hold_timer = 0.0
			drop_grace_timer = 0.0
	
	# Hitlag Freeze - Skips all processing
	if is_in_hitlag:
		_process_hitlag(delta)
		return
	
	# Tick Down Buffer Timers
	for action in input_buffer.keys():
		input_buffer[action] -= delta
		if input_buffer[action] <= 0:
			input_buffer.erase(action)
	# ==========================================
	
	# ====== Matches Current Player State ======
	match current_state:
		State.IDLE: state_idle(delta)
		State.RUN: state_run(delta)
		State.JUMP: state_jump(delta)
		State.FALL: state_fall(delta)
		State.DASH: state_dash(delta)
		State.ATTACK: state_attack(delta)
		State.STUN: state_stun(delta)
		State.WALLSLIDE: state_wallslide(delta)
		State.PARRY: state_parry(delta)
		State.RESPAWN: state_respawn(delta)
	# ==========================================
	

	# Handle X-Axis Movement with Friction, Air Resistance & Acceleration
	if current_state not in [State.DASH, State.ATTACK, State.STUN, State.PARRY, State.RESPAWN]:
		handle_x_movement(delta)
	
	# Handle Y-Axis Movement / Gravity
	if current_state not in [State.DASH, State.ATTACK, State.WALLSLIDE, State.RESPAWN]:
		handle_y_movement(delta)
	
	# Flip Sprites based on Direction
	if current_state not in [State.DASH, State.ATTACK, State.STUN, State.WALLSLIDE, State.PARRY, State.RESPAWN]:
		toggle_flip_sprite()
	
	move_and_slide()


# Changing States
func change_state(new_state):
	# RPC used to transfer the action to the other computer
	if is_local_authority():
		var attack_id = ""
		var dash_facing = 0.0
		if new_state == State.ATTACK and current_damage != null:
			attack_id = current_damage.attack_id
		if new_state == State.DASH:
			dash_facing = curr_facing_direction()
		if multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
			rpc_sync_state.rpc(new_state, attack_id, dash_facing)
	_execute_state_change(new_state)

# To receive the action transmitted
@rpc("authority", "call_remote", "reliable")
func rpc_sync_state(new_state: int, attack_id: String, dash_facing: float) -> void:
	if new_state == State.ATTACK and attack_id != "":
		current_damage = attack_lookup[attack_id]
	if new_state == State.DASH:
		direction = dash_facing
	_execute_state_change(new_state)

func _execute_state_change(new_state: int) -> void:
	#if current_state == new_state:
		#return
	exit_state(current_state)
	previous_state = current_state
	current_state = new_state
	enter_state(current_state)

# Upon Leaving States
func exit_state(state):
	match state:
		State.FALL:
			is_fast_falling = false
			curr_max_fall_speed = MAX_NORMAL_FALL_SPEED
		State.DASH:
			hurtbox.set_deferred("monitorable", true)
			hurtbox.visible = true
			dash_chain_ready = false
			trail_timer = 0.0
			dash_from_ground = true
			#trail_is_on_floor = true
			#sprite.modulate = Color(1,1,1)
		State.ATTACK:
			z_index = 0
			hitbox.set_deferred("monitoring", false)
			hitbox.visible = false
			cancel_frames = false
			can_cancel = false
		State.STUN:
			sprite.material.set_shader_parameter("modulate_tint", Color(1,1,1))
		State.PARRY:
			set_can_parry(false)
			can_cancel = false
		State.RESPAWN:
			is_invincible = false
			hurtbox.set_deferred("monitorable", true)
			hurtbox.visible = true
			sprite.material.set_shader_parameter("modulate_tint", Color(1,1,1))

# Upon Entering States
func enter_state(state):
	match state:
		State.IDLE:
			jumps_remain = MAX_JUMPS
			dashes_remain = MAX_DASHES
			recoveries_remain = MAX_RECOVERIES
			animation_player.play("idle")
		State.RUN:
			jumps_remain = MAX_JUMPS
			dashes_remain = MAX_DASHES
			recoveries_remain = MAX_RECOVERIES
			animation_player.play("run")
		State.JUMP:
			if previous_state != State.WALLSLIDE:
				velocity.y = JUMP_VELOCITY
				jumps_remain -= 1
				spawn_smoke(JUMP_SMOKE_SCENE)
			animation_player.play("jump")
		State.FALL:
			animation_player.play("fall")
		State.DASH:
			update_direction()
			toggle_flip_sprite()
			if !is_on_floor():
				hurtbox.set_deferred("monitorable", false)
				hurtbox.visible = false
				dashes_remain -= 1
				dash_from_ground = false
				#trail_is_on_floor = false
				#sprite.modulate = Color(3.0,3.0,3.0)
			else:
				spawn_smoke(DASH_SMOKE_SCENE)
			velocity.x = direction * SPEED * X_DASH_SPEED
			velocity.y = vertical_direction * SPEED * Y_DASH_SPEED
			dash_timer = DASH_TIME
			dash_chain_ready = false
			trail_timer = 0.0
			animation_player.play("dash")
		State.STUN:
			sprite.material.set_shader_parameter("modulate_tint", Color(1,0,0))
			animation_player.play("stun")
		State.ATTACK:
			attack_facing = curr_facing_direction()
			animation_player.stop()
			animation_player.play(current_damage.animation)
		State.WALLSLIDE:
			jumps_remain = MAX_JUMPS
			dashes_remain = MAX_DASHES
			recoveries_remain = MAX_RECOVERIES
			if velocity.y < 0:
				velocity.y = 0
			velocity.x = 0
			wall_normal_x = sign(get_wall_normal().x)
			toggle_flip_sprite_wall()
			animation_player.play("wallSlide")
		State.PARRY:
			velocity.x = 0
			animation_player.stop()
			animation_player.play("parry")
		State.RESPAWN:
			# Reset the physics of the character
			direction = spawn_direction
			toggle_flip_sprite()
			direction = 0.0
			vertical_direction = 0.0
			update_direction()
			update_vertical_direction()
			# Shifts character back to spawn point
			global_position = spawn_location
			damage_accumulate = 0.0
			velocity = Vector2.ZERO
			visible = true
			animation_player.play("idle")
			input_buffer.clear()
			
			set_collision_mask_value(PLATFORM_LAYER, true)
			platform_collision_disabled = false
			drop_hold_timer = 0.0
			drop_grace_timer = 0.0
			
			hitbox.set_deferred("monitoring", false)
			hitbox.visible = false
			is_invincible = true
			spawn_iframe_timer = RESPAWN_TIMER
			spawn_lockout_timer = SPAWN_LOCKOUT_TIME
			hurtbox.set_deferred("monitorable", false)
			hurtbox.visible = false

# Constantly Update States
func state_idle(delta):
	# Attack Input
	if input_attack():
		return

	# Dash Input
	if input_dash_parry():
		return
	
	# Jump
	if input_jump():
		return
	#if Input.is_action_just_pressed("jump_" + str(player_id)):
		#change_state(State.JUMP)
		#return
		
	# Fall
	if !is_on_floor():
		change_state(State.FALL)
		return
		
	# Start Running
	if direction != 0:
		change_state(State.RUN)
		return

func state_run(delta):
	# Attack Input
	if input_attack():
		return

	# Dash Input
	if input_dash_parry():
		return

	# Jump
	if input_jump():
		return
	#if Input.is_action_just_pressed("jump_" + str(player_id)):
		#change_state(State.JUMP)
		#return

	# Fall
	if !is_on_floor():
		change_state(State.FALL)
		return

	# Stop Running
	if direction == 0:
		change_state(State.IDLE)
		return

func state_jump(delta):

	# Attack Input
	if input_attack():
		return

	# Dash / Parry Input
	if input_dash_parry():
		return

	# Double Jump
	if jumps_remain > 0:
		if input_jump(): return
	#if Input.is_action_just_pressed("jump_" + str(player_id)) and jumps_remain > 0:
		#change_state(State.JUMP)
		#return

	# Fast Fall
	if Input.is_action_just_pressed("down_" + str(local_input_id)):
		velocity.y = 0.0
		change_state(State.FALL)
		return

	# Wall Slide
	if is_on_wall_only():
		change_state(State.WALLSLIDE)
		return

	# Start Falling
	if velocity.y > 0:
		change_state(State.FALL)
		return

func state_fall(delta):
	# Attack Input
	if input_attack():
		return

	# Dash / Parry Input
	if input_dash_parry():
		return

	# Double Jump
	if jumps_remain > 0:
		if input_jump(): return
	#if Input.is_action_just_pressed("jump_" + str(player_id)) and jumps_remain > 0:
		#change_state(State.JUMP)
		#return

	# Fast Fall
	if Input.is_action_pressed("down_" + str(local_input_id)):
		velocity += get_gravity() * delta * (FAST_FALL_MULTIPLIER - 1)
		curr_max_fall_speed = MAX_FAST_FALL_SPEED
		if !is_fast_falling:
			is_fast_falling = true
	else:
		if is_fast_falling:
			is_fast_falling = false
			curr_max_fall_speed = MAX_NORMAL_FALL_SPEED

	# Wall Slide
	if is_on_wall_only():
		change_state(State.WALLSLIDE)
		return

	# Landed
	if is_on_floor():
		landSfx.play()
		spawn_smoke(LAND_SMOKE_SCENE)
		if direction == 0:
			change_state(State.IDLE)
		else:
			change_state(State.RUN)
		return

func state_dash(delta):
	if input_attack(): return
	
	if dash_chain_ready and is_on_floor():
		if input_dash_parry(): return
	
	if jumps_remain > 0:
		if input_jump(): return
	#if Input.is_action_just_pressed("jump_" + str(player_id)) and jumps_remain > 0:
		#change_state(State.JUMP)
		#return
	
	if Input.is_action_just_pressed("down_" + str(local_input_id)):
		velocity.y = 0.0
		change_state(State.FALL)
		return
	
	velocity.x *= pow(X_DASH_DECELERATION, delta * 60)
	velocity.y *= pow(Y_DASH_DECELERATION, delta * 60)
	
	dash_timer -= delta
	
	if dash_timer <= DASH_TIME - DASH_CHAIN_DELAY:
		dash_chain_ready = true
	
	trail_timer += delta
	if trail_timer >= TRAIL_INTERVAL and not dash_from_ground:
		trail_timer = 0.0
		spawn_trail()
	#if trail_is_on_floor:
		#if trail_timer >= TRAIL_GROUND_INTERVAL:
			#trail_timer = 0.0
			#spawn_trail()
	#else:
		#if trail_timer >= TRAIL_AIR_INTERVAL:
			#trail_timer = 0.0
			#spawn_trail()
	
	if dash_timer <= 0:
		update_direction()
		if is_on_floor():
			change_state(State.IDLE if direction == 0 else State.RUN)
		else:
			change_state(State.FALL)
		return

func state_attack(delta):
	if current_damage == null:
		return
	
	# Cancel out of Attacks if Attacks Hit
	if can_cancel and cancel_frames:
		if input_attack(): return true
		if input_dash_parry(): return true
		if is_on_floor() or jumps_remain > 0:
			if input_jump(): return true
	
	# Prevents Attack from Covering Opponent
	z_index = -1
	
	# canceling of heavy down air when landing
	if is_on_floor():
		if current_damage != null and current_damage.attack_id == "heavyDownAir":
			update_direction()
			change_state(State.IDLE if direction == 0 else State.RUN)
			#return
	
	var progress = animation_player.current_animation_position / animation_player.current_animation_length
	
	# if is_multiplayer_authority():
	# Y-Movement
	if current_damage.move_y:
		velocity.y = -1 * ATTACK_MOVEMENT_MULTIPLIER * current_damage.move_y.sample(progress)
	else:
		handle_y_movement(delta)
	
	# X-Movement
	if current_damage.move_x:
		if !current_damage.lock_movement:
			update_direction()
			if direction != 0: attack_facing = sign(direction)
		velocity.x = attack_facing * ATTACK_MOVEMENT_MULTIPLIER * current_damage.move_x.sample(progress)
	else:
		if !current_damage.lock_movement:
			update_direction()
		handle_x_movement(delta)

func state_stun(delta):
	stun_timer -= delta

	if stun_timer <= 0:
		if is_on_floor():
			if direction == 0:
				change_state(State.IDLE)
			else:
				change_state(State.RUN)
		else:
			change_state(State.FALL)
		return

func state_wallslide(delta):
	if velocity.y > TARGET_WALL_SLIDE_SPEED:
		velocity.y = move_toward(velocity.y, TARGET_WALL_SLIDE_SPEED, WALL_FRICTION * delta)
	else:
		velocity.y = move_toward(velocity.y, TARGET_WALL_SLIDE_SPEED, WALL_SLIDE_ACCEL * delta)
	
	if direction != 0 and sign(direction) == wall_normal_x:
		velocity.x = wall_normal_x * WALL_JUMP_VELOCITY_X
		velocity.y = WALL_JUMP_VELOCITY_Y
		change_state(State.JUMP)
		return
	
	if !is_on_wall_only():
		if is_on_floor():
			if direction == 0:
				change_state(State.IDLE)
			else:
				change_state(State.RUN)
			return
		else:
			change_state(State.FALL)
			return

func state_parry(delta):
	if can_cancel:
		if input_attack(): return
		if input_dash_parry(): return
		if is_on_floor() or jumps_remain > 0:
			if input_jump(): return true

func state_respawn(delta):
	#print("1")
	velocity = Vector2.ZERO
	# counting timer down
	spawn_iframe_timer -= delta
	# For respawn buffer
	if spawn_lockout_timer > 0:
		spawn_lockout_timer -= delta
		input_buffer.clear()
	
	# flashing effects
	if int(Time.get_ticks_msec() / 100.0) % 2 == 0:
		sprite.material.set_shader_parameter("modulate_tint", Color(4, 4, 4))
	else:
		sprite.material.set_shader_parameter("modulate_tint", Color(1, 1, 1))
	
	# waiting for buffer period to end
	if spawn_lockout_timer > 0:
		return
	
	if input_attack(): return
	if input_dash_parry(): return
	if input_jump(): return
	
	if spawn_iframe_timer <= 0 or direction != 0 or vertical_direction != 0:
		change_state(State.FALL)
		return

# Checking Jump Inputs
func input_jump():
	if is_buffered("jump_"):
		consume_buffer("jump_")
		change_state(State.JUMP)
		return true
	return false

# Checking Dash Inputs
func input_dash_parry():
	#if Input.is_action_just_pressed("dash_" + str(player_id)):
	if is_buffered("dash_"):
		update_direction()
		update_vertical_direction()
		if direction == 0 and (vertical_direction == 0 or (vertical_direction > 0 and is_on_floor())):
			consume_buffer("dash_")
			change_state(State.PARRY)
			return true
		else:
			if is_on_floor() or dashes_remain > 0:
				consume_buffer("dash_")
				change_state(State.DASH)
				return true
			return false
	return false
		#if is_on_floor():
			#change_state(State.DASH)
			#return true
		#else:
			#if dashes_remain > 0:
				#change_state(State.DASH)
				#return true

# Checking Attack Inputs in Inheritors
func input_attack(): pass

func _on_animation_finished(anim_name: String) -> void:
	if not is_local_authority():
		return
	
	if current_state == State.ATTACK or current_state == State.PARRY:
		update_direction()
		if is_on_floor():
			change_state(State.IDLE if direction == 0 else State.RUN)
		else:
			change_state(State.FALL)

# DAMAGE & KNOCKBACK
func take_damage(damage : Damage, attacker_x: float = 0.0):
	#print("[take_damage] ENTER on ", name, " | my_id=", multiplayer.get_unique_id(), " | amount=", damage.amount, " | frame=", Engine.get_physics_frames())
	hurtSfx.play()

	# Handle Taking Damage
	if (damage_accumulate + damage.amount) <= 200:
		damage_accumulate += damage.amount
	else:
		damage_accumulate = 200

	stun_timer = damage.stunTime

	change_state(State.STUN)

	#sprite.modulate = Color(1,0,0)
	#sprite.material.set_shader_parameter("modulate_tint", Color(1,0,0))

	var push_direction = sign(global_position.x - attacker_x)

	if push_direction == 0:
		push_direction = 1.0

	# Bounds 200 to a range of 0 to 1
	var damage_ratio = clamp(damage_accumulate / 200.0, 0.0, 1.0)
	# Adjust point of skew change
	var exponential_curve = pow(damage_ratio, 2.5)
	# Scale Overall Knockback
	var knockback_multiplier = 1.0 + (exponential_curve * 10.0 * damage.knock_scaling)

	velocity.x = push_direction * damage.knock_x * knockback_multiplier
	velocity.y = damage.knock_y * knockback_multiplier

	#var base_knock_x = damage.knock_x
	#var base_knock_y = damage.knock_y
	
	#velocity.x = push_direction * base_knock_x * knockback_multiplier
	#velocity.y = base_knock_y * knockback_multiplier
	
	#hitbox.get_node("CollisionPolygon2D").set_deferred("disabled", true)
	#for hitbox in hitboxes.values():
		#var collision = hitbox.get_node("CollisionShape2D")
		#collision.set_deferred("disabled", true)

# Hitbox Signal
func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == hurtbox or current_state != State.ATTACK or current_damage == null:
		return
	
	# Hitlag carries out first, then take_damage and get_parried is called in physics process
	var target = area.get_parent()
	
	# Check for Parry Successful and apply Hitlag, return if parried
	if target.can_parry and target.current_state == State.PARRY:
		# Successful Parry in the right direction
		if target.is_facing_parry_position(global_position.x):
			# Particle Effects
			var effect = PARRY_PARTICLE_EFFECT.instantiate()
			get_tree().current_scene.add_child(effect)
			effect.global_position = target.global_position - Vector2(0,31.5)
			effect.burst()
			target.play_parry_sfx()
			# Apply Hitlag
			_apply_hitlag(PARRY_HITLAG_TIME, target)
			# Handle Successful Parry
			sprite.material.set_shader_parameter("modulate_tint", Color(15,15,15))
			pending_parry = true
			pending_parrier_x = target.global_position.x
			# Parrier can Cancel into other Inputs
			target.can_cancel = true
			# Return if Successful Parry
			return

	# Apply Hit if Unsuccessful Parry or Didnt Parry
	spawn_hit_vfx(target.global_position, attack_facing)
	_apply_hitlag(hitlag_multiplier * current_damage.amount, target)
	target.sprite.material.set_shader_parameter("modulate_tint", Color(15,15,15))
	target.pending_damage = current_damage
	target.pending_attacker_x = global_position.x
	can_cancel = true

# Called by projectile scenes for syncing projectiles
@rpc("any_peer", "call_local", "reliable")
func request_take_damage(attacker_path: NodePath, attack_id: String, attacker_x: float) -> void:
	#print("[request_take_damage] target=", name, " my_id=", multiplayer.get_unique_id(), " node_authority=", get_multiplayer_authority(), " sender=", multiplayer.get_remote_sender_id(), " is_local_authority=", is_local_authority())
	if not is_local_authority():
		return
	var attacker = get_node_or_null(attacker_path)
	if attacker == null or not attacker.attack_lookup.has(attack_id):
		push_error("request_take_damage: unknown attack_id " + attack_id)
		return
	#print("[request_take_damage] APPLYING damage from", attacker.name)
	print(attack_id)
	take_damage(attacker.attack_lookup[attack_id], attacker_x)

# Called in AnimationPlayer
func set_cancel_frames(value: bool) -> void:
	cancel_frames = value

# Called in AnimationPlayer
func set_can_parry(value: bool) -> void:
	can_parry = value
	if can_parry:
		hurtbox.get_child(0).debug_color = Color("#FFE6006B")
		sprite.material.set_shader_parameter("modulate_tint", Color(3,3,3))
	else:
		hurtbox.get_child(0).debug_color = Color("00a52a6b")
		sprite.material.set_shader_parameter("modulate_tint", Color(1,1,1))

func get_parried(parrier_x: float):
	var push_direction = sign(global_position.x - parrier_x)
	if push_direction == 0:
		push_direction = 1.0
	
	velocity.x = push_direction * PARRY_KNOCK_X
	velocity.y = PARRY_KNOCK_Y
	stun_timer = PARRY_STUN_TIME
	
	change_state(State.STUN)

@rpc("any_peer", "call_local", "reliable")
func grant_parry_cancel() -> void:
	if not is_local_authority():
		return
	can_cancel = true

# Called by Projectiles to sync the Particle Effects
@rpc("call_local", "reliable")
func _spawn_parry_particles(pos: Vector2) -> void:
	var effect = PARRY_PARTICLE_EFFECT.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = pos
	effect.burst()

# HELPERS
func is_buffered(action_prefix: String) -> bool:
	var action = action_prefix + str(local_input_id)
	return input_buffer.has(action) and input_buffer[action] > 0

func consume_buffer(action_prefix: String):
	input_buffer.erase(action_prefix + str(local_input_id)) 

func _drop_through_platform(delta: float) -> void:
	if not is_local_authority():
		return
	
	var down_pressed = Input.is_action_pressed("down_" + str(local_input_id))
	
	if down_pressed:
		drop_hold_timer += delta
		drop_grace_timer = 0.0
		if drop_hold_timer >= DROP_HOLD_THRESHOLD and not platform_collision_disabled:
			# set_collision_mask_value(PLATFORM_LAYER, false)
			platform_collision_disabled = true
			position.y += 5.0
	else:
		if platform_collision_disabled:
			drop_grace_timer += delta
			if drop_grace_timer >= DROP_GRACE_TIME:
				# set_collision_mask_value(PLATFORM_LAYER, true)
				platform_collision_disabled = false
				drop_hold_timer = 0.0
				drop_grace_timer = 0.0
		else:
			drop_hold_timer = 0.0
			drop_grace_timer = 0.0
	#set_collision_mask_value(PLATFORM_LAYER, false)
	#await get_tree().create_timer(DROP_TIME).timeout
	#if !is_fast_falling:
		#set_collision_mask_value(PLATFORM_LAYER, true)

func toggle_flip_sprite():
	if direction > 0:
		sprite.flip_h = false
		hurtbox.scale.x = 1
		hitbox.scale.x = 1
	elif direction < 0:
		sprite.flip_h = true
		hurtbox.scale.x = -1
		hitbox.scale.x = -1

func toggle_flip_sprite_wall():
	if wall_normal_x > 0:
		sprite.flip_h = true
		hurtbox.scale.x = -1
		hitbox.scale.x = -1
	elif wall_normal_x < 0:
		sprite.flip_h = false
		hurtbox.scale.x = 1
		hitbox.scale.x = 1

func update_direction():
	if not is_local_authority(): return
	
	direction = Input.get_axis(
		"left_" + str(local_input_id),
		"right_" + str(local_input_id)
	)

func update_vertical_direction():
	vertical_direction = Input.get_axis(
		"jump_" + str(local_input_id),
		"down_" + str(local_input_id)
	)

func handle_x_movement(delta):
	if is_on_floor():
		velocity_weight = delta * (ACCELERATION if direction else FRICTION)
	else:
		velocity_weight = delta * (AIR_ACCELERATION if direction else AIR_RESISTANCE)
	velocity.x = lerp(velocity.x, direction * SPEED, velocity_weight)

func handle_y_movement(delta):
	velocity += get_gravity() * delta
	velocity.y = min(velocity.y, curr_max_fall_speed)

func curr_facing_direction() -> int:
	var dir_sign = sign(direction)
	return dir_sign if dir_sign != 0 else (-1 if sprite.flip_h else 1)
	#if sprite.flip_h:
		#direction = -1
	#else:
		#direction = 1

func is_facing_parry_position(pos_x: float) -> bool:
	var facing_dir = -1 if sprite.flip_h else 1
	var direction_to_pos = sign(pos_x - global_position.x)
	if direction_to_pos == 0:
		return true
	return facing_dir == direction_to_pos

@rpc("call_local", "reliable")
func play_parry_sfx() -> void:
	parrySfx.play()

func spawn_hit_vfx(pos: Vector2, facing: float = 1.0) -> void:
	var effect = HIT_VFX_SCENE.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = pos - Vector2(0, 19.0)
	effect.rotation = PI - effect.rotation if facing == 1.0 else effect.rotation
	effect.burst()

@rpc("any_peer", "call_local", "reliable")
func trigger_hit_vfx(pos: Vector2, facing: float = 1.0) -> void:
	spawn_hit_vfx(pos, facing)

func spawn_smoke(scene: PackedScene) -> void:
	var smoke = scene.instantiate()
	smoke.global_position = global_position
	smoke.scale.x = curr_facing_direction()
	get_tree().current_scene.add_child(smoke)

func spawn_trail():
	var trail = Sprite2D.new()
	trail.texture = sprite.texture
	trail.hframes = sprite.hframes
	trail.vframes = sprite.vframes
	trail.frame = sprite.frame
	trail.centered = sprite.centered
	trail.offset = sprite.offset
	trail.scale = sprite.scale
	trail.flip_h = sprite.flip_h
	trail.z_index = -1
	
	var trail_material = ShaderMaterial.new()
	trail_material.shader = TRAIL_SHADER
	
	trail_material.set_shader_parameter("set_color", TRAIL_COLOR)
	#if trail_is_on_floor:
		#trail_material.set_shader_parameter("set_color", TRAIL_GROUND_COLOR)
	#else:
		#trail_material.set_shader_parameter("set_color", TRAIL_AIR_COLOR)
	trail.material = trail_material

	var offset = -velocity * TRAIL_OFFSET
	trail.global_position = global_position + offset

	get_tree().root.add_child(trail)

	var tween = trail.create_tween().set_parallel(true)
	tween.tween_property(trail_material, "shader_parameter/set_color:a", 0.0, TRAIL_FADE_TIME)
	tween.tween_property(trail, "scale", trail.scale * 0.9, TRAIL_FADE_TIME)
	await tween.finished
	trail.queue_free()

func _apply_hitlag(duration: float, target) -> void:
	is_in_hitlag = true
	hitlag_timer = duration
	animation_player.speed_scale = 0
	
	target.is_in_hitlag = true
	target.hitlag_timer = duration
	target.animation_player.speed_scale = 0

func _trigger_camera_shake(strength: float, duration: float):
	var camera = get_tree().current_scene.get_node_or_null("Camera2D")
	if camera:
		camera.shake(strength, duration)

func die(killzone_side: int = -1):
	# Camera Shake Effect
	_trigger_camera_shake(4.5, 0.5)
	
	# Killzone VFX
	if killzone_side != -1:
		spawn_killzone_vfx(killzone_side)
		killzoneSfx.play()
	
	# Handle Die
	input_buffer.clear()
	velocity = Vector2.ZERO
	hitbox.monitoring = false
	hitbox.visible = false
	hurtbox.set_deferred("monitorable", false)
	hurtbox.visible = false
	set_physics_process(false)
	visible = false
	
	player_died.emit(player_id)
	
	await get_tree().create_timer(DEATH_DELAY).timeout
	
	set_physics_process(true)
	change_state(State.RESPAWN)

func spawn_killzone_vfx(side: int) -> void:
	var vfx = KILLZONE_VFX_SCENE.instantiate()
	vfx.global_position = _get_screen_edge_position(side, global_position)
	match side:
		0: vfx.rotation = PI # TOP
		1: vfx.rotation = 0.0 # BOTTOM
		2: vfx.rotation = PI / 2 # LEFT
		3: vfx.rotation = -PI / 2 # RIGHT
	get_tree().current_scene.add_child(vfx)
	vfx.play(killzone_vfx_anim)

func _get_screen_edge_position(side: int, character_pos: Vector2) -> Vector2:
	var camera = get_tree().current_scene.get_node_or_null("Camera2D")
	if camera == null:
		return character_pos
	
	var viewport_size = get_viewport().get_visible_rect().size
	var cam_center = camera.get_screen_center_position()
	var half_size = (viewport_size / camera.zoom) / 2.0
	
	var top = cam_center.y - half_size.y
	var bottom = cam_center.y + half_size.y
	var left = cam_center.x - half_size.x
	var right = cam_center.x + half_size.x
	
	match side:
		0: return Vector2(character_pos.x, top)     # TOP
		1: return Vector2(character_pos.x, bottom)  # BOTTOM
		2: return Vector2(left, character_pos.y)    # LEFT
		3: return Vector2(right, character_pos.y)   # RIGHT
	
	return character_pos

#func respawn():
	## Handle Respawn
	#global_position = spawn_location
	##sprite.modulate = Color(1,1,1)
	#sprite.material.set_shader_parameter("modulate_tint", Color(1,1,1))
	#damage_accumulate = 0.0
	#velocity = Vector2.ZERO
	#visible = true
	#set_collision_mask_value(PLATFORM_LAYER, true)
	#platform_collision_disabled = false
	#drop_hold_timer = 0.0
	#drop_grace_timer = 0.0
	#hitbox.monitoring = false
	#hitbox.visible = false
	#hurtbox.set_deferred("monitorable", true)
	#hurtbox.visible = true
	#
	#input_buffer.clear()
	
	#set_physics_process(true)
	#change_state(State.RESPAWN)
	#
	#is_invincible = true
	#spawn_iframe_timer = RESPAWN_TIMER
	#hurtbox.set_deferred("monitorable", false)
	#
	#change_state(State.IDLE)
	#set_physics_process(true)
	

#func respawn():
	#input_buffer.clear()
	#change_state(State.IDLE)
	#player_died.emit(player_id)
	#global_position = spawn_location
	#sprite.modulate = Color(1,1,1)
	#damage_accumulate = 0.0
	#velocity = Vector2.ZERO
	#hitbox.monitoring = false
	#hitbox.visible = false

func _process_hitlag(delta: float) -> void:
	hitlag_timer -= delta
	if hitlag_timer <= 0:
		is_in_hitlag = false
		animation_player.speed_scale = 1
		if pending_damage: # Applies Damage using stored data after hitlag ends
			var dmg = pending_damage
			var attacker = pending_attacker_x
			pending_damage = null
			_trigger_camera_shake(dmg.amount * 0.4, 0.3)
			take_damage(dmg, attacker)
		elif pending_parry:
			pending_parry = false
			var parrier_x = pending_parrier_x
			_trigger_camera_shake(3.0, 0.3)
			get_parried(parrier_x)

func is_local_authority() -> bool:
	if not multiplayer.has_multiplayer_peer() or multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return true
	return is_multiplayer_authority()

func is_networked() -> bool:
	return multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer
