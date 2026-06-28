extends CharacterBody2D

@export var speed: float = 600.0
@export var custom_gravity: float = 50.0

# var to access damage arr
var damage_resource: Damage

# to keep track of targets hit
var targets_hit: Array[Area2D] = []

var spawner: Node2D

# indicate if trap or projectile
@export var is_trap: bool = false 

var direction: float = 1.0

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hit_box: Area2D = $HitBox
@onready var collision_shape: CollisionShape2D = $HitBox/CollisionShape2D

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
	
	if is_trap:
		var angle = deg_to_rad(55.0)
		velocity.x = speed * cos(angle) * direction
		velocity.y = speed * sin(angle)
		animation_player.play("trapThrow") 
	else:
		# projectiles goes straight ahead
		velocity.x = speed * direction
		velocity.y = 0.0
		animation_player.play("throw") 

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		# make proj drop while in air due to gravity
		velocity.y += custom_gravity * delta
	else:
		# Stop moving left/right when it hits the floor
		velocity.x = move_toward(velocity.x, 0, 50.0)
		
		if is_trap:
			# reset record so trap detonation hurts
			targets_hit.clear()
			
			# plays animation, once finish remove projectile
			animation_player.play("trapLand")
			await animation_player.animation_finished
			queue_free()
			return
		else:
			# destroy projectile if on ground
			queue_free() 

	move_and_slide()

func _on_hit_box_area_entered(area: Area2D) -> void:
	
	# prevents the projectile from re-hitting the same body
	if area in targets_hit:
		return
	
	var target = area.get_parent()
	
	if target == spawner:
		return
	
	# prevent self hit
	if target.has_method("take_damage"):
		if target.can_parry and !is_trap and target.is_facing_parry_position(global_position.x):
			velocity.x = -velocity.x
			direction = -direction
			sprite_2d.flip_h = !sprite_2d.flip_h
			hit_box.scale.x = -hit_box.scale.x
			targets_hit.clear()
			spawner = target
			return
		
		if damage_resource != null:
			target.take_damage(damage_resource, global_position.x)
			targets_hit.append(area)
		
		# allows trap to pass through body and not de-spawn
		if is_trap: 
			return
		
		set_physics_process(false)
		queue_free() # Destroy the projectile
	else:
		set_physics_process(false)
		queue_free() # Destroy the projectile
