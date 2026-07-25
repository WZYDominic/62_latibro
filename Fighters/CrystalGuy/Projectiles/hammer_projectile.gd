extends CharacterBody2D

signal hammer_returned

const THROW_SPEED = 600.0
const RETURN_SPEED = 1300.0
const PICKUP_RANGE = 5.0
const INITIAL_PULL_SPEED: float = 300.0
const PULL_ACCELERATION = 1900.0
const PARRY_PARTICLE_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")
const MOMENTUM = 150.0

enum Phase {OUTGOING, RETURNING, STUCK, ADJUSTING}

var damage: Damage
var facing: float = 1.0
var owner_hurtbox: Area2D
var owner_character: Node2D
var phase: Phase = Phase.OUTGOING
var spawn_position: Vector2
var pull_speed: float = 0.0

@onready var hitbox: Area2D = $Area2D

var travel_t: float = 0.0
var tween: Tween

var is_on_flat_floor: bool = true

func _ready() -> void:
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	scale.x = facing
	await get_tree().process_frame
	spawn_position = global_position
	if owner_character.is_local_authority():
		_start_outgoing_tween()

func _physics_process(delta: float) -> void:
	if not owner_character.is_local_authority():
		return
	match phase:
		Phase.OUTGOING: _phase_outgoing()
		Phase.RETURNING: _phase_returning(delta)
		Phase.STUCK: _phase_stuck(delta)
		Phase.ADJUSTING: _phase_adjusting(delta)

func _start_outgoing_tween() -> void:
	travel_t = 1.0
	tween = create_tween()
	tween.tween_property(self, "travel_t", 0.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_enter_returning)

func _start_returning_tween() -> void:
	travel_t = 0.3
	tween = create_tween()
	tween.tween_property(self, "travel_t", 1.0, 0.1). set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)

func _phase_outgoing() -> void:
	velocity = Vector2(facing, 1.0) * THROW_SPEED * travel_t
	move_and_slide()
	if is_on_floor():
		tween.kill()
		_enter_stuck()
	elif is_on_wall():
		tween.kill()
		_enter_returning()

func _phase_returning(delta) -> void:
	var spawn = owner_character.get_node("HammerProjectile").global_position
	var to_spawn = spawn - global_position
	
	global_position = global_position.move_toward(spawn, RETURN_SPEED * travel_t * delta)
	
	if global_position == spawn:
	#if to_spawn.length() <= PICKUP_RANGE:
		hammer_returned.emit()
		_despawn()
		#queue_free()

func _phase_stuck(delta) -> void:
	var spawn = owner_character.get_node("HammerProjectile").global_position
	var to_hammer = global_position - spawn
	var offset = owner_character.global_position - spawn
	
	pull_speed += PULL_ACCELERATION * delta
	owner_character.global_position = (owner_character.global_position).move_toward(global_position + offset, pull_speed * delta)
	
	if owner_character.global_position == global_position + offset:
		_enter_adjusting()
	
	#if to_hammer.length() <= PICKUP_RANGE:
		#print('1')
		#if floor(owner_character.global_position.y) != floor(global_position.y + 21.0):
			#owner_character.set_collision_mask_value(2,true)
			#owner_character.global_position.y = move_toward(owner_character.global_position.y, global_position.y + 21.0, pull_speed * delta)
			#print('2')
			#return
		##if floor(owner_character.global_position.y) == floor(global_position.y + 20.0):
			##owner_character.global_position = global_position + Vector2(0, 20.0)
			##hammer_returned.emit()
			##queue_free()
			##print('3')
			##return
		#print('3')
		#owner_character.velocity.x = sign(global_position.x - owner_character.global_position.x) * MOMENTUM
		#hammer_returned.emit()
		#queue_free()
		#return
		#
	#pull_speed += PULL_ACCELERATION * delta
	#owner_character.global_position = (owner_character.global_position).move_toward(global_position + offset, pull_speed * delta)

func _phase_adjusting(delta) -> void:
	#print("character: " + str(floor(owner_character.global_position)))
	#print("projectile: " + str(floor(global_position + Vector2(0,21.0))))
	
	if not owner_character.is_on_floor() and not owner_character.is_on_wall():
		#print('1')
		
		if not is_on_flat_floor:
			#print('2')
			owner_character.global_position.x = move_toward(owner_character.global_position.x, global_position.x + 5.0 * facing, pull_speed * delta)
			return
		
		if floor(owner_character.global_position.y) != floor(global_position.y + 21.0):
			#print('3')
			owner_character.global_position.y = move_toward(owner_character.global_position.y, global_position.y + 21.0, pull_speed * delta)
			return
		elif floor(owner_character.global_position.x) != floor(global_position.x):
			#print('4')
			owner_character.global_position.x = move_toward(owner_character.global_position.x, global_position.x, pull_speed * delta)
			return
		else:
			#print('5')
			is_on_flat_floor = false
			return
	
	#print('6')
	owner_character.velocity.x = facing * MOMENTUM
	hammer_returned.emit()
	_despawn()
	#queue_free()
	return

func _enter_returning() -> void:
	velocity = Vector2.ZERO
	phase = Phase.RETURNING
	_start_returning_tween()

func _enter_stuck() -> void:
	phase = Phase.STUCK
	velocity = Vector2.ZERO
	pull_speed = INITIAL_PULL_SPEED
	owner_character.set_collision_mask_value(2,false)

func _enter_adjusting() -> void:
	owner_character.set_collision_mask_value(2,true)
	phase = Phase.ADJUSTING
	is_on_flat_floor = true

func _on_hitbox_area_entered(area: Area2D) -> void:
	if not owner_character.is_local_authority():
		return
	
	if area == owner_hurtbox:
		return
	
	var target = area.get_parent()
	
	if target.can_parry and target.current_state == target.State.PARRY:
		if target.is_facing_parry_position(global_position.x):
			# Particle Effect
			var effect_pos = target.global_position - Vector2(0, 31.5)
			if owner_character.is_networked():
				owner_character.rpc("_spawn_parry_particles", effect_pos)
				target.rpc_id(target.get_multiplayer_authority(), "grant_parry_cancel")
				target.rpc("play_parry_sfx")
			else:
				owner_character._spawn_parry_particles(effect_pos)
				target.grant_parry_cancel()
				target.play_parry_sfx()
			#var effect = PARRY_PARTICLE_EFFECT.instantiate()
			#get_tree().current_scene.add_child(effect)
			#effect.global_position = target.global_position - Vector2(0,31.5)
			#effect.burst()
			# Handle Parry
			owner_character.set_collision_mask_value(2, true)
			_enter_returning()
			return
	
	if owner_character.is_networked():
		target.rpc_id(target.get_multiplayer_authority(), "request_take_damage", owner_character.get_path(), damage.attack_id, global_position.x)
		owner_character.rpc("trigger_hit_vfx", target.global_position, facing)
	else:
		target.request_take_damage(owner_character.get_path(), damage.attack_id, global_position.x)
		owner_character.spawn_hit_vfx(target.global_position, facing)
	#target.take_damage(damage, global_position.x)
	

func _despawn() -> void:
	if not owner_character.is_local_authority():
		return
	if owner_character.is_networked():
		rpc("_do_despawn")
	else:
		_do_despawn()

@rpc("call_local", "reliable")
func _do_despawn() -> void:
	queue_free()
