extends CharacterBody2D

const SPEED = 600.0
const DECELERATION = 600.0
const PARRY_PARTICLE_EFFECT = preload("res://Fighters/VFX/ParrySuccess.tscn")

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
	if not owner_character.is_local_authority():
		return
	if not launched:
		global_position = owner_character.get_node("CrystalProjectile").global_position
		return
	velocity.x = facing * current_speed
	move_and_slide()
	if is_on_wall() or is_on_floor():
		_despawn()
		#queue_free()

func _on_spawn_finished(anim_name: String) -> void:
	if anim_name != "crystalSpawn":
		return
	current_speed = SPEED
	launched = true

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
			facing *= -1
			$Sprite2D.flip_h = facing < 0
			owner_hurtbox = area
			return
	
	if owner_character.is_networked():
		target.rpc_id(target.get_multiplayer_authority(), "request_take_damage", owner_character.get_path(), damage.attack_id, global_position.x)
		owner_character.rpc("trigger_hit_vfx", target.global_position, facing)
	else:
		target.request_take_damage(owner_character.get_path(), damage.attack_id, global_position.x)
		owner_character.spawn_hit_vfx(target.global_position, facing)
	#target.take_damage(damage, global_position.x)
	_despawn()
	#queue_free()

# Killzone Queue Free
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
