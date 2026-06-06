#extends CharacterBody2D
#
#const SPEED = 200.0
#const JUMP_VELOCITY = -400.0
#
## enum STATE MACHINE
#enum State {
	#IDLE,
	#RUN,
	#JUMP,
	#FALL,
	#ATTACK,
	#DASH,
	#STUN
#}
#
#var current_state = State.IDLE
#var previous_state = State.IDLE
#
## Global Direction Variable from inputs
#var direction = 0.0
#
## DOUBLE JUMP
#const MAX_JUMPS = 2
#var jumps_remain = MAX_JUMPS
#
## RECOVERIES
#const MAX_RECOVERIES = 2
#var recoveries_remain = MAX_RECOVERIES
#
## DASH
#var dash_timer = 0.0
#var DASH_TIME = 0.1
#var DASH_SPEED = 2.5
#var facing_direction = 1.0
#const MAX_DASHES = 2
#var dashes_remain = MAX_DASHES
#
## STUN Timer using Damage.stunTime
#var stun_timer = 0.0
#
## PLATFORM DROP
#const PLATFORM_LAYER = 2
#const DROP_TIME = 0.2
#
## Fast Fall
#const FAST_FALL_MULTIPLIER = 3.0
#const MAX_FALL_SPEED = 1200.0
#
## DAMAGE
#var damage_accumulate = 0.0
#
#@export var player_id = 1
#@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
#@onready var hurtbox: Area2D = $HurtBox
#
#var hitboxes = {}
##@onready var hit_boxl_neutral: Area2D = $HitBoxes/HitBoxlNeutral
##@onready var hit_boxh_neutral: Area2D = $HitBoxes/HitBoxhNeutral
##@onready var hit_boxl_air: Area2D = $HitBoxes/HitBoxlAir
##@onready var hit_boxh_air: Area2D = $HitBoxes/HitBoxhAir
##@onready var hit_boxl_side: Area2D = $HitBoxes/HitBoxlSide
##@onready var hit_boxh_side: Area2D = $HitBoxes/HitBoxhSide
#
## Attacks
#@export var attacks : Array[Damage]
#var attack_lookup = {}
#var current_damage : Damage
#
#@export var spawn_location : Vector2
#
#func _ready():
	## Popuplate attacks array
	#for attack in attacks:
		#attack_lookup[attack.attack_id] = attack
	#
	## Populate hitboxes array
	#for hitbox in $HitBoxes.get_children():
		#hitboxes[hitbox.name] = hitbox
		#hitbox.area_entered.connect(_on_hitbox_area_entered)
	#
	## For Camera Tracking
	#add_to_group("Players")
	## For Attack Animations
	#animated_sprite.frame_changed.connect(toggle_damage_collisions)
	## Enter Initial State
	#enter_state(State.IDLE)
#
## MAIN LOOP
#func _physics_process(delta: float) -> void:
#
	#match current_state:
		#State.IDLE:
			#state_idle(delta)
		#State.RUN:
			#state_run(delta)
		#State.JUMP:
			#state_jump(delta)
		#State.FALL:
			#state_fall(delta)
		#State.DASH:
			#state_dash(delta)
		#State.STUN:
			#state_stun(delta)
		#State.ATTACK:
			#state_attack(delta)
#
	## Flip Sprites based on Direction
	#toggle_flip_sprite()
#
	## Drop Through Platforms
	#if Input.is_action_just_pressed("down_" + str(player_id)) and is_on_floor():
		#_drop_through_platform()
#
	#move_and_slide()
#
## Changing States
#func change_state(new_state):
	#previous_state = current_state
	#current_state = new_state
	#enter_state(current_state)
	##print("Previous State: " + str(previous_state))
	##print("Current State: " + str(current_state))
#
## Upon Entering States
#func enter_state(state):
	#match state:
		#State.IDLE:
			#jumps_remain = MAX_JUMPS
			#dashes_remain = MAX_DASHES
			#recoveries_remain = MAX_RECOVERIES
			#animated_sprite.play("idle")
		#State.RUN:
			#jumps_remain = MAX_JUMPS
			#dashes_remain = MAX_DASHES
			#recoveries_remain = MAX_RECOVERIES
			#animated_sprite.play("run")
		#State.JUMP:
			#velocity.y = JUMP_VELOCITY
			#jumps_remain -= 1
			#animated_sprite.play("jump")
		#State.FALL:
			#animated_sprite.play("fall")
		#State.DASH:
			##curr_facing_direction()
			#if previous_state == State.JUMP or previous_state == State.FALL:
				#dashes_remain -= 1
			#dash_timer = DASH_TIME
			#animated_sprite.play("dash")
		#State.STUN:
			#animated_sprite.play("stun")
		#State.ATTACK:
			##curr_facing_direction()
			#animated_sprite.play(current_damage.animation)
#
## Constantly Update States
#func state_idle(delta):
	## Attack Input
	#if input_attack():
		#return
#
	## Dash Input
	#if input_dash():
		#return
	#
	## Jump
	#if Input.is_action_just_pressed("jump_" + str(player_id)):
		#change_state(State.JUMP)
		#return
		#
	## Walked Off Ledge
	#if !is_on_floor():
		#change_state(State.FALL)
		#return
#
	#velocity.x = 0
#
	#update_direction()
#
	## Start Running
	#if direction != 0:
		#change_state(State.RUN)
		#return
#
#func state_run(delta):
	## Attack Input
	#if input_attack():
		#return
#
	## Dash Input
	#if input_dash():
		#return
#
	## Jump
	#if Input.is_action_just_pressed("jump_" + str(player_id)):
		#change_state(State.JUMP)
		#return
#
	## Walked Off Ledge
	#if !is_on_floor():
		#change_state(State.FALL)
		#return
#
	#update_direction()
#
	## Stop Running
	#if direction == 0:
		#change_state(State.IDLE)
		#return
#
	#velocity.x = direction * SPEED
#
#func state_jump(delta):
#
	## Attack Input
	#if input_attack():
		#return
#
	## Dash Input
	#if input_dash():
		#return
#
	## Double Jump
	#if Input.is_action_just_pressed("jump_" + str(player_id)) and jumps_remain > 0:
		#change_state(State.JUMP)
		#return
#
	## Fast Fall
	#if Input.is_action_just_pressed("down_" + str(player_id)):
		#velocity.y = 0.0
		#change_state(State.FALL)
		#return
#
	## Gravity
	#velocity += get_gravity() * delta
#
	#update_direction()
#
	#velocity.x = direction * SPEED
#
	## Start Falling
	#if velocity.y > 0:
		#change_state(State.FALL)
		#return
#
#func state_fall(delta):
	## Attack Input
	#if input_attack():
		#return
#
	## Dash Input
	#if input_dash():
		#return
	#
	## Run off Ledge
	#if jumps_remain == MAX_JUMPS:
		#jumps_remain = MAX_JUMPS - 1
#
	## Double Jump
	#if Input.is_action_just_pressed("jump_" + str(player_id)) and jumps_remain > 0:
		#change_state(State.JUMP)
		#return
	#
	## Fast Fall
	#if Input.is_action_pressed("down_" + str(player_id)):
		#velocity += get_gravity() * delta * FAST_FALL_MULTIPLIER
		#velocity.y = min(velocity.y, MAX_FALL_SPEED)
	#else:
		#velocity += get_gravity() * delta
#
	#update_direction()
#
	#if direction != 0:
		#velocity.x = direction * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, 2.0)
#
	## Landed
	#if is_on_floor():
#
		#if direction == 0:
			#change_state(State.IDLE)
		#else:
			#change_state(State.RUN)
#
		#return
#
#func state_dash(delta):
	#velocity.x = direction * SPEED * DASH_SPEED
#
	#dash_timer -= delta
#
	#if dash_timer <= 0:
		#if is_on_floor():
			#if direction == 0:
				#change_state(State.IDLE)
			#else:
				#change_state(State.RUN)
		#else:
			#change_state(State.FALL)
		#return
#
#func state_stun(delta):
#
	#velocity += get_gravity() * delta
#
	#if is_on_floor():
		#velocity.x = move_toward(velocity.x, 0, 5.0)
	#else:
		#velocity.x = move_toward(velocity.x, 0, 2.0)
#
	#stun_timer -= delta
#
	#if stun_timer <= 0:
		#animated_sprite.modulate = Color(1,1,1)
		#if is_on_floor():
			#if direction == 0:
				#change_state(State.IDLE)
			#else:
				#change_state(State.RUN)
		#else:
			#change_state(State.FALL)
		#return
#
#func state_attack(delta):
	#
	#if current_damage.gravity_enabled:
		#velocity += get_gravity() * delta
	#else:
		#velocity.y = current_damage.move_y
		#
	#if !current_damage.lock_direction:
		#update_direction()
	#velocity.x = direction * SPEED * current_damage.move_x
#
## Handle Dashing Input
#func input_dash():
#
	#if Input.is_action_just_pressed("dash_" + str(player_id)):
		#if is_on_floor():
			#change_state(State.DASH)
			#return true
		#else:
			#if dashes_remain > 0:
				#change_state(State.DASH)
				#return true
#
	#return false
#
## Handle Attack inputs, and sets current attack
#func input_attack():
	## LIGHT ATTACK
	#if Input.is_action_just_pressed("lightAttack_" + str(player_id)):
#
		#if is_on_floor():
			#if direction != 0:
				#current_damage = attack_lookup["lightSide"]
			#else:
				#current_damage = attack_lookup["lightNeutral"]
		#else:
			#current_damage = attack_lookup["lightAir"]
#
		#change_state(State.ATTACK)
		#return true
#
	## HEAVY ATTACK
	#if Input.is_action_just_pressed("heavyAttack_" + str(player_id)):
#
		#if is_on_floor():
			#if direction != 0:
				#current_damage = attack_lookup["heavySide"]
			#else:
				#current_damage = attack_lookup["heavyNeutral"]
			#change_state(State.ATTACK)
			#return true
		#else:
			#if recoveries_remain > 0:
				#recoveries_remain -= 1
				#current_damage = attack_lookup["heavyAir"]
				#change_state(State.ATTACK)
				#return true
#
	#return false
#
## Control what happens after any of the animations finish / Frame Data
#func _on_animated_sprite_2d_animation_finished() -> void:
	## After Attack Animations End
	#if current_state == State.ATTACK:
		#if is_on_floor():
			#if direction == 0:
				#change_state(State.IDLE)
			#else:
				#change_state(State.RUN)
		#else:
			#change_state(State.FALL)
#
## HITBOXES
#func toggle_damage_collisions():
	#if current_state != State.ATTACK:
		#return
		#
	#var hitbox = hitboxes[current_damage.hitbox_name]
	#
	#var collision = hitbox.get_node("CollisionShape2D")
	#
	#var active = (
		#animated_sprite.frame >= current_damage.active_start
		#and
		#animated_sprite.frame <= current_damage.active_end
	#)
	#
	#collision.disabled = !active
	#
	##if attack_type == "lightNeutral":
		##var collision = hit_boxl_neutral.get_node("CollisionShape2D")
		##if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			##collision.disabled = false
			##switch_to_light()
		##else:
			##collision.disabled = true
##
	##elif attack_type == "heavyNeutral":
		##var collision = hit_boxh_neutral.get_node("CollisionShape2D")
		##if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			##collision.disabled = false
			##switch_to_heavy()
		##else:
			##collision.disabled = true
##
	##elif attack_type == "lightAir":
		##var collision = hit_boxl_air.get_node("CollisionShape2D")
		##if animated_sprite.frame == 3 or animated_sprite.frame == 4:
			##collision.disabled = false
			##switch_to_lAir()
		##else:
			##collision.disabled = true
##
	##elif attack_type == "heavyAir":
		##var collision = hit_boxh_air.get_node("CollisionShape2D")
		##if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			##collision.disabled = false
			##switch_to_hAir()
		##else:
			##collision.disabled = true
	##
	##elif attack_type == "lightSide":
		##var damage_zone_collision = hit_boxl_side.get_node("CollisionShape2D")
		##if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			##damage_zone_collision.disabled = false 
			##switch_to_lSide()
		##else:
			##damage_zone_collision.disabled = true
			##
	##elif attack_type == "heavySide":
		##var damage_zone_collision = hit_boxh_side.get_node("CollisionShape2D")
		##if animated_sprite.frame == 2 or animated_sprite.frame == 3:
			##damage_zone_collision.disabled = false 
			##switch_to_hSide()
		##else:
			##damage_zone_collision.disabled = true
#
## DAMAGE & KNOCKBACK
#func take_damage(damage : Damage, attacker_x: float = 0.0):
	##prints(damage.amount)
	##prints(damage.attack_id)
#
	#if (damage_accumulate + damage.amount) <= 200:
		#damage_accumulate += damage.amount
	#else:
		#damage_accumulate = 200
#
	#stun_timer = damage.stunTime
#
	#change_state(State.STUN)
#
	#animated_sprite.modulate = Color(1,0,0)
#
	#var push_direction = sign(global_position.x - attacker_x)
#
	#if push_direction == 0:
		#push_direction = 1.0
#
	## Bounds 200 to a range of 0 to 1
	#var damage_ratio = clamp(damage_accumulate / 200.0, 0.0, 1.0)
	## Adjust point of skew change
	#var exponential_curve = pow(damage_ratio, 2.5)
	## Scale Overall Knockback
	#var knockback_multiplier = 1.0 + (exponential_curve * 10.0)
#
	#var base_knock_x = damage.knock_x
	#var base_knock_y = damage.knock_y
#
	#velocity.x = push_direction * base_knock_x * knockback_multiplier
	#velocity.y = base_knock_y * knockback_multiplier
	#
	#for hitbox in hitboxes.values():
		#var collision = hitbox.get_node("CollisionShape2D")
		#collision.set_deferred("disabled", true)
	##hit_boxl_neutral.get_node("CollisionShape2D").set_deferred("disabled", true)
	##hit_boxh_neutral.get_node("CollisionShape2D").set_deferred("disabled", true)
	##hit_boxl_air.get_node("CollisionShape2D").set_deferred("disabled", true)
	##hit_boxh_air.get_node("CollisionShape2D").set_deferred("disabled", true)
	##hit_boxl_side.get_node("CollisionShape2D").set_deferred("disabled", true)
	##hit_boxh_side.get_node("CollisionShape2D").set_deferred("disabled", true)
#
## HITBOX SIGNALS
#func _on_hitbox_area_entered(area: Area2D) -> void:
	#
	#if area == hurtbox:
		#return
	#if current_state != State.ATTACK:
		#return
	#if current_damage == null:
		#return
	#
	#var target = area.get_parent()
	#if target.has_method("take_damage"):
		#target.take_damage(current_damage, global_position.x)
	#
	#print(current_damage.attack_id)
	#print(current_damage.amount)
	#
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
#
##func _on_hit_boxl_neutral_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
##
##
##func _on_hit_boxh_neutral_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
##
##
##func _on_hit_boxl_air_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
##
##
##func _on_hit_boxh_air_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
##
##
##func _on_hit_boxl_side_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
##
##
##func _on_hit_boxh_side_body_entered(body: Node2D) -> void:
	##if body == self:
		##return
	##if body.has_method("take_damage"):
		##body.take_damage(current_damage, global_position.x)
#
## HELPERS
#func _drop_through_platform():
	#set_collision_mask_value(PLATFORM_LAYER, false)
	#await get_tree().create_timer(DROP_TIME).timeout
	#set_collision_mask_value(PLATFORM_LAYER, true)
#
#func toggle_flip_sprite():
	## Prevents flipping sprites in any of the Attacks
	#if current_state == State.ATTACK:
		#return
#
	#if direction > 0:
		#animated_sprite.flip_h = false
		#for hitbox in hitboxes.values():
			#hitbox.scale.x = 1
		##hit_boxl_neutral.scale.x = 1
		##hit_boxh_neutral.scale.x = 1
		##hit_boxl_air.scale.x = 1
		##hit_boxh_air.scale.x = 1
		##hit_boxl_side.scale.x = 1
		##hit_boxh_side.scale.x = 1
	#elif direction < 0:
		#animated_sprite.flip_h = true
		#for hitbox in hitboxes.values():
			#hitbox.scale.x = -1
		##hit_boxl_neutral.scale.x = -1
		##hit_boxh_neutral.scale.x = -1
		##hit_boxl_air.scale.x = -1
		##hit_boxh_air.scale.x = -1
		##hit_boxl_side.scale.x = -1
		##hit_boxh_side.scale.x = -1
#
#func update_direction():
	#direction = Input.get_axis(
		#"left_" + str(player_id),
		#"right_" + str(player_id)
	#)
#
#func curr_facing_direction():
	#if direction != 0:
		#facing_direction = direction
	#else:
		#if animated_sprite.flip_h:
			#facing_direction = -1
		#else:
			#facing_direction = 1
#
##func switch_to_light():
	##current_damage = damage_types[0]
##func switch_to_heavy():
	##current_damage = damage_types[1]
##func switch_to_lAir():
	##current_damage = damage_types[2]
##func switch_to_hAir():
	##current_damage = damage_types[3]
##func switch_to_lSide():
	##current_damage = damage_types[4]
##func switch_to_hSide():
	##current_damage = damage_types[5]
#
#func respawn():
	#global_position = spawn_location
	#animated_sprite.modulate = Color(1,1,1)
	#damage_accumulate = 0.0
	#velocity = Vector2.ZERO
	#change_state(State.IDLE)
