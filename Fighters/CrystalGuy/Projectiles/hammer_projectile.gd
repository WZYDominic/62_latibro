extends CharacterBody2D

signal hammer_returned

const THROW_SPEED = 600.0
const RETURN_SPEED = 1300.0
const PICKUP_RANGE = 5.0
const INITIAL_PULL_SPEED: float = 300.0
const PULL_ACCELERATION = 1900.0
const PARRY_PARTICLE_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")
const MOMENTUM = 150.0

enum Phase {OUTGOING, RETURNING, STUCK}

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

var entered_threshold: bool = false

func _ready() -> void:
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	$Sprite2D.flip_h = facing < 0
	$Area2D.scale.x = facing
	velocity = Vector2(facing * THROW_SPEED, THROW_SPEED)
	await get_tree().process_frame
	spawn_position = global_position
	_start_outgoing_tween()

func _physics_process(delta: float) -> void:
	match phase:
		Phase.OUTGOING: _phase_outgoing()
		Phase.RETURNING: _phase_returning(delta)
		Phase.STUCK: _phase_stuck(delta)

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
	
	if to_spawn.length() <= PICKUP_RANGE:
		hammer_returned.emit()
		queue_free()

func _phase_stuck(delta) -> void:
	var spawn = owner_character.get_node("HammerProjectile").global_position
	var to_hammer = global_position - spawn
	var offset = owner_character.global_position - spawn
	
	if to_hammer.length() <= PICKUP_RANGE:
		entered_threshold = true
	
	if entered_threshold:
		if to_hammer.length() >= PICKUP_RANGE:
			owner_character.global_position = global_position
			hammer_returned.emit()
			queue_free()
			return
		if not (owner_character.is_on_floor() or owner_character.is_on_wall()):
			owner_character.set_collision_mask_value(2,true)
			owner_character.velocity.y = pull_speed
			owner_character.move_and_slide()
			return
		owner_character.velocity.x = sign(global_position.x - owner_character.global_position.x) * MOMENTUM
		hammer_returned.emit()
		queue_free()
		return
		
	pull_speed += PULL_ACCELERATION * delta
	owner_character.global_position = (owner_character.global_position).move_toward(global_position + offset, pull_speed * delta)

func _enter_returning() -> void:
	velocity = Vector2.ZERO
	phase = Phase.RETURNING
	_start_returning_tween()

func _enter_stuck() -> void:
	phase = Phase.STUCK
	velocity = Vector2.ZERO
	pull_speed = INITIAL_PULL_SPEED
	entered_threshold = false
	owner_character.set_collision_mask_value(2,false)

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == owner_hurtbox:
		return
	
	var target = area.get_parent()
	
	if target.can_parry and target.current_state == target.State.PARRY:
		if target.is_facing_parry_position(global_position.x):
			# Particle Effect
			var effect = PARRY_PARTICLE_EFFECT.instantiate()
			get_tree().current_scene.add_child(effect)
			effect.global_position = target.global_position - Vector2(0,31.5)
			effect.burst()
			# Handle Parry
			owner_character.set_collision_mask_value(2, true)
			_enter_returning()
			return
	
	target.take_damage(damage, global_position.x)
