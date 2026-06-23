extends CharacterBody2D

const SPEED = 600.0
const DECELERATION = 600.0

var current_speed: float = 0.0

var damage: Damage
var facing: float = 0.0
var owner_hurtbox: Area2D
var owner_character: Node2D
var launched: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $HitBox

func _ready() -> void:
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	$Sprite2D.flip_h = facing < 0
	animation_player.play("crystalSpawn")
	animation_player.animation_finished.connect(_on_spawn_finished)
	

func _physics_process(delta: float) -> void:
	if not launched:
		return
	#current_speed = move_toward(current_speed, 0.0, DECELERATION * delta)
	velocity.x = facing * current_speed
	move_and_slide()
	if is_on_wall() or is_on_floor() or velocity.x == 0.0:
		queue_free()

func _on_spawn_finished(anim_name: String) -> void:
	if anim_name != "crystalSpawn":
		return
	var current_pos = global_position
	var new_parent = owner_character.get_parent()
	owner_character.remove_child(self)
	new_parent.add_child(self)
	global_position = current_pos
	current_speed = SPEED
	launched = true

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == owner_hurtbox:
		return
	
	var target = area.get_parent()
	if target.has_method("take_damage"):
		target.take_damage(damage, global_position.x)
	queue_free()
