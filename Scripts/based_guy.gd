extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -350.0
const FPS = 7.0

var attack_type: String
var current_attack: bool
@export var player_id = 1

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_area_light: Area2D = $DamageAreaLight

func _ready():
	current_attack = false
	# for camera tracking
	add_to_group("Players")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump_" + str(player_id)) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left_" + str(player_id), "right_" + str(player_id))
	
	toggle_flip_sprite(direction)
	
	
	if !current_attack:
		if Input.is_action_just_pressed("lightAttack_" + str(player_id)) or Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
			current_attack = true
			if Input.is_action_just_pressed("lightAttack_" + str(player_id)):
				attack_type = "Attack1"
			elif Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
				attack_type = "Attack2"
			attack_animation()
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
	movement_animation(direction)

func attack_animation():
	if current_attack:
		animated_sprite.play(attack_type)
		toggle_damage_collisions()

func toggle_damage_collisions():
	if attack_type == "Attack1":
		var damage_zone_collision = damage_area_light.get_node("CollisionShape2D")
		var wait_time: float
		wait_time = 5.0 / FPS
		damage_zone_collision.disabled = false
		await get_tree().create_timer(wait_time).timeout
		damage_zone_collision.disabled = true

#func movement_animation(direction):
#	# play animation
#	if is_on_floor() and !current_attack:
#		if Input.is_action_just_pressed("jump_1"):
#			animated_sprite.play("Jump")
#		else:
#			if direction == 0:
#				animated_sprite.play("Idle")
#			else:
#				animated_sprite.play("Run")
#	elif !is_on_floor() and !current_attack:
#		animated_sprite.play("Fall")
func movement_animation(direction):
	if current_attack:
		return
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("Idle")
		else:
			animated_sprite.play("Run")
	else:
		if velocity.y < 0:
			animated_sprite.play("Jump")
		elif velocity.y > 0:
			animated_sprite.play("Fall")


func toggle_flip_sprite(direction):
	# change sprite direction
	if direction > 0:
		animated_sprite.flip_h = false
		damage_area_light.scale.x = 1
	elif direction < 0:
		animated_sprite.flip_h = true
		damage_area_light.scale.x = -1

func _on_animated_sprite_2d_animation_finished() -> void:
	current_attack = false
