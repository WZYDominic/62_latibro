extends CharacterBody2D

signal hammer_returned_air
signal hammer_returned_ground

const THROW_SPEED = 300.0
const RETURN_SPEED = 1000.0
const MAX_DISTANCE = 130.0
const PICKUP_RANGE = 30.0

enum Phase {OUTGOING, RETURNING, STUCK}

var damage: Damage
var facing: float = 1.0
var owner_hurtbox: Area2D
var owner_character: Node2D
var phase: Phase = Phase.OUTGOING
var spawn_position: Vector2

@onready var hitbox: Area2D = $Area2D

func _ready() -> void:
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	$Sprite2D.flip_h = facing < 0
	$Area2D.scale.x = facing
	velocity = Vector2(facing * THROW_SPEED, THROW_SPEED)
	await get_tree().process_frame
	spawn_position = global_position

func _physics_process(delta: float) -> void:
	match phase:
		Phase.OUTGOING: _phase_outgoing()
		Phase.RETURNING: _phase_returning()
		Phase.STUCK: _phase_stuck()

func _phase_outgoing() -> void:
	move_and_slide()
	if is_on_floor() or is_on_wall():
		_enter_stuck()
		return
	if global_position.distance_to(spawn_position) >= MAX_DISTANCE:
		_enter_returning()

func _phase_returning() -> void:
	var to_spawn = spawn_position - global_position
	velocity = to_spawn.normalized() * RETURN_SPEED
	move_and_slide()
	if to_spawn.length() <= PICKUP_RANGE:
		hammer_returned_air.emit()
		queue_free()

func _phase_stuck() -> void:
	var to_hammer = global_position - spawn_position
	var threshold = global_position - owner_character.global_position
	if threshold.length() <= PICKUP_RANGE:
		hammer_returned_ground.emit()
		queue_free()
		return
	owner_character.velocity = to_hammer.normalized() * RETURN_SPEED
	owner_character.move_and_slide()

func _enter_returning() -> void:
	phase = Phase.RETURNING

func _enter_stuck() -> void:
	phase = Phase.STUCK
	velocity = Vector2.ZERO

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == owner_hurtbox:
		return
	var target = area.get_parent()
	if target.has_method("take_damage"):
		target.take_damage(damage, global_position.x)
	_enter_returning()
