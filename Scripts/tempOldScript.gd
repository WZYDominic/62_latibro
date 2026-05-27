extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -350.0
const FPS = 7.0

# Double Jump
var jump_count = 0

# Dashing
var DASH_SPEED = 2.5
var is_dashing = false
var DASH_TIME = 0.2
# to keep track direction player is facing
var dash_direction = 1.0

# Main stage for world is Layer 1 
# Platform Elements are Layer 2
# Characters are on Layer 3
# Hitboxes for attacks are on Layer 4
const PLATFORM_LAYER = 2
const DROP_TIME = 0.2

var attack_type: String
var current_attack: bool
var damage_accumulate = 0.0
var is_hurt: bool = false

@export var player_id = 1

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_boxl_neutral: Area2D = $HitBoxes/HitBoxlNeutral
@onready var hit_boxh_neutral: Area2D = $HitBoxes/HitBoxhNeutral
@onready var hit_boxl_air: Area2D = $HitBoxes/HitBoxlAir
@onready var hit_boxh_air: Area2D = $HitBoxes/HitBoxhAir
@onready var hit_boxl_side: Area2D = $HitBoxes/HitBoxlSide
@onready var hit_boxh_side: Area2D = $HitBoxes/HitBoxhSide


@export var damage_types : Array[Damage]
var current_damage : Damage

@export var spawn_location : Vector2

func _ready():
	current_attack = false
	# for camera tracking
	add_to_group("Players")
	
	#for attacking animation
	animated_sprite.frame_changed.connect(toggle_damage_collisions)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# lock variable to prevent other action during heavy attacks
	var is_heavy_attacking = current_attack and (attack_type == "heavyNeutral" or attack_type == "heavySide")
	var direction := 0.0
	
	if !is_hurt:
		# Handle jump.
		if !is_heavy_attacking:
			if Input.is_action_just_pressed("jump_" + str(player_id)) and jump_count == 1:
				velocity.y = JUMP_VELOCITY
				jump_count = 2
			if Input.is_action_just_pressed("jump_" + str(player_id)) and is_on_floor():
				velocity.y = JUMP_VELOCITY
				jump_count = 1
			if !Input.is_action_just_pressed("jump_" + str(player_id)) and is_on_floor():
				jump_count = 0
		
			# Drop throguh Platforms
			if Input.is_action_just_pressed("down_" + str(player_id)) and is_on_floor() and !current_attack:
				_drop_through_platform()

			# Get the input direction and handle the movement/deceleration.
			direction = Input.get_axis("left_" + str(player_id), "right_" + str(player_id))
			
			if !current_attack:
				toggle_flip_sprite(direction)
				# Handle Dashing
				if Input.is_action_just_pressed("dash_" + str(player_id)):
					if !is_dashing: # and direction:
						# start_dash()
						if direction != 0:
							dash_direction = direction
						else:
							if animated_sprite.flip_h:
								dash_direction = -1.0
							else:
								dash_direction = 1.0
						start_dash()
			
		if !current_attack:
			if Input.is_action_just_pressed("lightAttack_" + str(player_id)) or Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
				current_attack = true
				# --- LIGHT ATTACKS ---
				if Input.is_action_just_pressed("lightAttack_" + str(player_id)):
					if !is_on_floor():
						attack_type = "lightAir"
					elif direction != 0:
						attack_type = "lightSide"
					else:
						attack_type = "lightNeutral"
				# --- HEAVY ATTACKS ---
				elif Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
					if !is_on_floor():
						attack_type = "heavyAir"
					elif direction != 0:
						attack_type = "heavySide"
					else:
						attack_type = "heavyNeutral"
				attack_animation()

	if !is_hurt:
		if current_attack and attack_type == "heavySide":
			var facing_dir = -1.0 if animated_sprite.flip_h else 1.0
			velocity.x = facing_dir * SPEED * 0.75
		elif is_dashing:
			velocity.x = dash_direction * SPEED * DASH_SPEED
		elif direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	else:
		# Knockback Friction: Let them fly! Slowly reduce their speed while stunned
		if is_on_floor():
			# Sliding on the ground
			velocity.x = move_toward(velocity.x, 0, 5.0) 
		else:
			# Air resistance
			velocity.x = move_toward(velocity.x, 0, 2.0)

	move_and_slide()
	movement_animation(direction)

func _drop_through_platform():
	# temporarily remove platform layer from collision mask
	set_collision_mask_value(PLATFORM_LAYER, false)
	await get_tree().create_timer(DROP_TIME).timeout
	set_collision_mask_value(PLATFORM_LAYER, true)

func start_dash():
	is_dashing = true
	await get_tree().create_timer(DASH_TIME).timeout
	stop_dash()

func stop_dash():
	is_dashing = false

func attack_animation():
	if current_attack:
		animated_sprite.play(attack_type)
		toggle_damage_collisions()

func toggle_damage_collisions():
	if !current_attack:
		return
	if attack_type == "lightNeutral":
		var damage_zone_collision = hit_boxl_neutral.get_node("CollisionShape2D")
		if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			damage_zone_collision.disabled = false 
			switch_to_light()
		else:
			damage_zone_collision.disabled = true
	elif attack_type == "heavyNeutral":
		var damage_zone_collision = hit_boxh_neutral.get_node("CollisionShape2D")
		if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			damage_zone_collision.disabled = false 
			switch_to_heavy()
		else:
			damage_zone_collision.disabled = true
	elif attack_type == "lightAir":
		var damage_zone_collision = hit_boxl_air.get_node("CollisionShape2D")
		if animated_sprite.frame == 3 or animated_sprite.frame == 4:
			damage_zone_collision.disabled = false 
			switch_to_lAir()
		else:
			damage_zone_collision.disabled = true
	elif attack_type == "heavyAir":
		var damage_zone_collision = hit_boxh_air.get_node("CollisionShape2D")
		if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			damage_zone_collision.disabled = false 
			switch_to_hAir()
		else:
			damage_zone_collision.disabled = true
	elif attack_type == "lightSide":
		var damage_zone_collision = hit_boxl_side.get_node("CollisionShape2D")
		if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			damage_zone_collision.disabled = false 
			switch_to_lSide()
		else:
			damage_zone_collision.disabled = true
	elif attack_type == "heavySide":
		var damage_zone_collision = hit_boxh_side.get_node("CollisionShape2D")
		if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			damage_zone_collision.disabled = false 
			switch_to_hSide()
		else:
			damage_zone_collision.disabled = true

func movement_animation(direction):
	if current_attack:
		return
	if is_hurt:
		animated_sprite.play("Idle")
	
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
		hit_boxl_neutral.scale.x = 1
		hit_boxh_neutral.scale.x = 1
		hit_boxl_air.scale.x = 1
		hit_boxh_air.scale.x = 1
		hit_boxl_side.scale.x = 1
		hit_boxh_side.scale.x = 1
	elif direction < 0:
		animated_sprite.flip_h = true
		hit_boxl_neutral.scale.x = -1
		hit_boxh_neutral.scale.x = -1
		hit_boxl_air.scale.x = -1
		hit_boxh_air.scale.x = -1
		hit_boxl_side.scale.x = -1
		hit_boxh_side.scale.x = -1

func _on_animated_sprite_2d_animation_finished() -> void:
	current_attack = false

func _on_hit_boxl_neutral_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func _on_hit_boxh_neutral_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func _on_hit_boxl_air_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func _on_hit_boxh_air_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func _on_hit_boxl_side_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func _on_hit_boxh_side_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(current_damage, global_position.x)

func take_damage(damage : Damage, attacker_x: float = 0.0):
	prints(damage.amount)
	prints(damage.type)
	if (damage_accumulate + damage.amount) <= 200:
		damage_accumulate += damage.amount
	else:
		damage_accumulate = 200
	is_hurt = true
	animated_sprite.modulate = Color(1,0,0)
	
	# for knockback
	if "heavy" in damage.type.to_lower(): #damage.type == "heavyAir" or damage.type == "heavy":
		# 1. Figure out which way to fly (away from attacker)
		var push_direction = sign(global_position.x - attacker_x)
		if push_direction == 0: 
			push_direction = 1.0 # Failsafe
		#Scale the damage (0.0 at 0 damage, 1.0 at 200 damage)
		var damage_ratio = clamp(damage_accumulate / 200.0, 0.0, 1.0)
		#Create the EXPONENTIAL multiplier! 
		# increase number to make knockback lower until damage >150
		var exponential_curve = pow(damage_ratio, 10.0) 
		# multiply by 3.0 to set the max limit. 
		# 0 dmg = 1.0x scale. 125 dmg = ~1.7x scale. 200 dmg = 4.0x scale!
		var knockback_multiplier = 1.0 + (exponential_curve * 5.0)
		# 4. Apply the physical force! 
		var base_knock_x = damage.knock_x
		var base_knock_y = damage.knock_y

		velocity.x = push_direction * base_knock_x * knockback_multiplier
		velocity.y = base_knock_y * knockback_multiplier
	
	hit_boxl_neutral.get_node("CollisionShape2D").set_deferred("disabled", true)
	hit_boxh_neutral.get_node("CollisionShape2D").set_deferred("disabled", true)
	hit_boxl_air.get_node("CollisionShape2D").set_deferred("disabled", true)
	hit_boxh_air.get_node("CollisionShape2D").set_deferred("disabled", true)
	hit_boxl_side.get_node("CollisionShape2D").set_deferred("disabled", true)
	hit_boxh_side.get_node("CollisionShape2D").set_deferred("disabled", true)
	
	await get_tree().create_timer(damage.stunTime).timeout
	is_hurt = false
	animated_sprite.modulate = Color(1,1,1)

func switch_to_light():
	current_damage = damage_types[0]
func switch_to_heavy():
	current_damage = damage_types[1]
func switch_to_lAir():
	current_damage = damage_types[2]
func switch_to_hAir():
	current_damage = damage_types[3]
func switch_to_lSide():
	current_damage = damage_types[4]
func switch_to_hSide():
	current_damage = damage_types[5]
func respawn():
	self.global_position = spawn_location
	damage_accumulate = 0.0
	velocity.x = 0
	velocity.y = 0
