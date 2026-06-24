extends CharacterBody2D

signal hammer_returned

const THROW_SPEED = 1000.0
const RETURN_SPEED = 1000.0
const PICKUP_RANGE = 10.0
const INITIAL_PULL_SPEED: float = 300.0
var pull_speed: float = 0.0
const PULL_ACCELERATION = 1900.0
const PARRY_PARTICLE_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")

enum Phase {OUTGOING, RETURNING, STUCK}

var damage: Damage
var facing: float = 1.0
var owner_hurtbox: Area2D
var owner_character: Node2D
var phase: Phase = Phase.OUTGOING
var spawn_position: Vector2

@onready var hitbox: Area2D = $Area2D

var travel_t: float = 0.0
var tween: Tween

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
		Phase.RETURNING: _phase_returning()
		Phase.STUCK: _phase_stuck()

func _start_outgoing_tween() -> void:
	travel_t = 0.5
	tween = create_tween()
	tween.tween_property(self, "travel_t", 1.0, 0.2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_enter_returning)

func _start_returning_tween() -> void:
	travel_t = 0.0
	tween = create_tween()
	tween.tween_property(self, "travel_t", 1.0, 0.15). set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)

func _phase_outgoing() -> void:
	var throw_dir = Vector2(facing, 1.0).normalized()
	velocity = throw_dir * THROW_SPEED * travel_t
	move_and_slide()
	if is_on_floor() or is_on_wall():
		tween.kill()
		_enter_stuck()

func _phase_returning() -> void:
	var spawn = owner_character.get_node("HammerProjectile").global_position
	var to_spawn = spawn - global_position
	velocity = to_spawn.normalized() * RETURN_SPEED * travel_t
	move_and_slide()
	if to_spawn.length() <= PICKUP_RANGE or to_spawn.dot(velocity) < 0:
		hammer_returned.emit()
		queue_free()

func _phase_stuck() -> void:
	var spawn = owner_character.get_node("HammerProjectile").global_position
	var to_hammer = global_position - spawn
	var threshold = global_position - owner_character.global_position
	if threshold.length() <= PICKUP_RANGE or threshold.dot(owner_character.velocity) < 0:
		owner_character.set_collision_mask_value(2,true)
		hammer_returned.emit()
		queue_free()
		return
	pull_speed += PULL_ACCELERATION * get_physics_process_delta_time()
	owner_character.velocity = to_hammer.normalized() * pull_speed
	owner_character.move_and_slide()

func _enter_returning() -> void:
	phase = Phase.RETURNING
	_start_returning_tween()

func _enter_stuck() -> void:
	phase = Phase.STUCK
	velocity = Vector2.ZERO
	pull_speed = INITIAL_PULL_SPEED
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
	_enter_returning()
