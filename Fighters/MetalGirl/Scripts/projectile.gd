extends CharacterBody2D

@export var speed: float = 800.0
@export var custom_gravity: float = 50.0

# var to access damage arr
var damage_resource: Damage

# to keep track of targets hit
var targets_hit: Array[Area2D] = []

var spawner: Node2D

# projectile type: normal, trap, knife
@export var proj_type: String = "normal" 
var is_planted: bool = false

var direction: float = 1.0

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hit_box: Area2D = $HitBox
@onready var collision_shape: CollisionShape2D = $HitBox/CollisionShape2D

@onready var tp_zone: Area2D = $TPZone
@onready var tp_shape: CollisionShape2D = $TPZone/CollisionShape2D
@onready var tp_image: MeshInstance2D = $TPZone/Sprite2D

var PARRY_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")

func _ready() -> void:
	hit_box.area_entered.connect(_on_hit_box_area_entered)
	
	# make projectile collidable in air
	collision_shape.set_deferred("disabled", false)
	
	if direction < 0: 
		sprite_2d.flip_h = true
		hit_box.scale.x = -1
	else: 
		sprite_2d.flip_h = false
		hit_box.scale.x = 1
	
	if proj_type == "trap":
		var angle = deg_to_rad(55.0)
		velocity.x = speed * cos(angle) * direction
		velocity.y = speed * sin(angle)
		animation_player.play("trapThrow") 
	elif proj_type == "knife":
		tp_zone.hide()
		velocity.x = 0.0
		velocity.y = speed
		animation_player.play("teleport")
	else:
		# projectiles goes straight ahead
		velocity.x = speed * direction
		velocity.y = 0.0
		animation_player.play("throw") 
	
	await get_tree().physics_frame
	if is_inside_tree():
		_check_initial_killzone()

func _check_initial_killzone() -> void:
	for area in hit_box.get_overlapping_areas():
		if "Killzone" in area.name or area.is_in_group("Killzone"):
			queue_free()
			return

func _physics_process(delta: float) -> void:
	for area in hit_box.get_overlapping_areas():
		if "Killzone" in area.name or area.is_in_group("Killzone"):
			#set_physics_process(false)
			queue_free()
			return
	
	if not is_on_floor() and not is_on_wall():
		# make proj drop while in air due to gravity
		velocity.y += custom_gravity * delta
	else:
		# Stop moving left/right when it hits the floor
		velocity.x = move_toward(velocity.x, 0, 50.0)
		
		if proj_type == "trap":
			# reset record so trap detonation hurts
			targets_hit.clear()
			
			# plays animation, once finish remove projectile
			animation_player.play("trapLand")
			await animation_player.animation_finished
			queue_free()
			return
		elif proj_type == "knife":
			velocity = Vector2.ZERO
			if not is_planted:
				is_planted = true
				tp_zone.show()
				tp_image.show()
		else:
			# destroy projectile if on ground
			queue_free() 

	move_and_slide()

func _on_hit_box_area_entered(area: Area2D) -> void:
	if "Killzone" in area.name or area.is_in_group("Killzone"):
		set_physics_process(false)
		queue_free()
		return
	
	# prevents the projectile from re-hitting the same body
	if area in targets_hit:
		return
	
	var target = area.get_parent()
	if target == spawner:
		return
	
	if not is_local_authority():
		return
	
	if target.has_method("take_damage") or target.has_method("request_take_damage"):
		if target.get("can_parry") != null and target.can_parry and proj_type == "normal" and target.is_facing_parry_position(global_position.x):
			if is_networked():
				rpc("_sync_parry", target.get_path())
				target.rpc_id(target.get_multiplayer_authority(), "grant_parry_cancel")
			else:
				_sync_parry(target.get_path())
				target.grant_parry_cancel()
			return
		
		if damage_resource != null:
			if target.has_method("request_take_damage"):
				if is_networked():
					target.rpc_id(target.get_multiplayer_authority(), "request_take_damage", spawner.get_path(), damage_resource.attack_id, global_position.x)
					spawner.rpc("trigger_hit_vfx", target.global_position, direction)
				else:
					target.request_take_damage(spawner.get_path(), damage_resource.attack_id, global_position.x)
					spawner.spawn_hit_vfx(target.global_position, direction)
			else:
				target.take_damage(damage_resource, global_position.x)
		
		if is_networked():
			rpc("_sync_hit", area.get_path())
		else:
			_sync_hit(area.get_path())
	else:
		if is_networked():
			rpc("_sync_destroy")
		else:
			_sync_destroy()

@rpc("call_local", "reliable")
func _sync_parry(target_path: NodePath) -> void:
	var target = get_node_or_null(target_path)
	if target:
		# parry effect
		if PARRY_EFFECT:
			var effect = PARRY_EFFECT.instantiate()
			get_tree().current_scene.add_child(effect)
			effect.global_position = target.global_position - Vector2(0, 31.5)
			if effect.has_method("burst"): effect.burst()
		if target.has_method("play_parry_sfx"):
			target.play_parry_sfx()
		
		if damage_resource != null:
			damage_resource = damage_resource.duplicate()
			var unique_parry_id = "parry_reflected_" + name #str(get_instance_id())
			damage_resource.attack_id = unique_parry_id
			
			if "attack_lookup" in target:
				target.attack_lookup[unique_parry_id] = damage_resource
		
		spawner = target
		set_multiplayer_authority(target.get_multiplayer_authority())
	
	velocity.x = -velocity.x
	direction = -direction
	sprite_2d.flip_h = !sprite_2d.flip_h
	hit_box.scale.x = -hit_box.scale.x
	targets_hit.clear()

@rpc("call_local", "reliable")
func _sync_hit(area_path: NodePath) -> void:
	var area = get_node_or_null(area_path)
	if area:
		targets_hit.append(area)
	
	if proj_type == "trap" or proj_type == "knife":
		return
	
	set_physics_process(false)
	queue_free()

@rpc("call_local", "reliable")
func _sync_destroy() -> void:
	set_physics_process(false)
	queue_free()

	## prevent self hit
	#if target.has_method("take_damage"):
		#if target.can_parry and proj_type == "normal" and target.is_facing_parry_position(global_position.x):
			#velocity.x = -velocity.x
			#direction = -direction
			#sprite_2d.flip_h = !sprite_2d.flip_h
			#hit_box.scale.x = -hit_box.scale.x
			#targets_hit.clear()
			#spawner = target
			#return
		#
		#if damage_resource != null:
			#target.take_damage(damage_resource, global_position.x)
			#targets_hit.append(area)
		#
		## allows trap to pass through body and not de-spawn
		#if proj_type == "trap" or proj_type == "knife":
			#return
		#
		#set_physics_process(false)
		#queue_free() # Destroy the projectile
	#else:
		#set_physics_process(false)
		#queue_free() # Destroy the projectile

func is_player_in_zone(player: CharacterBody2D) -> bool:
	if not is_planted:
		return false
	
	var distance = global_position.distance_to(player.global_position)
	
	if distance <= tp_shape.shape.radius:
		return true
	else:
		return false

func is_local_authority() -> bool:
	if not multiplayer.has_multiplayer_peer() or multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return true
	return is_multiplayer_authority()

func is_networked() -> bool:
	return multiplayer.multiplayer_peer != null and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer
