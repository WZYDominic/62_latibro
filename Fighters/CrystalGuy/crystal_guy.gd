extends CharacterBase

@export var crystal_projectile: PackedScene

@export var hammer_projectile: PackedScene
var active_hammer: Node2D = null
const HAMMER_COOLDOWN = 0.25
var hammer_cooldown_timer: float = 0.0

@onready var sfx_player: AudioStreamPlayer2D = %attackSfx

func _ready():
	super._ready()
	
	TRAIL_COLOR = Color("#5CE1FFE6")
	HIT_VFX_SCENE = preload("res://Fighters/CrystalGuy/CG_HitParticle.tscn")
	killzone_vfx_anim = "crystalguy"
	
	var poly_stream = AudioStreamPolyphonic.new()
	poly_stream.polyphony = 8
	sfx_player.stream = poly_stream
	sfx_player.play()

# MAIN LOOP
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if hammer_cooldown_timer > 0:
		hammer_cooldown_timer -= delta

# Handle Attack inputs, and sets current attack
func input_attack():
	# LIGHT ATTACK
	if is_buffered("lightAttack_"):
		consume_buffer("lightAttack_")
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		if is_on_floor():
			if vertical_direction > 0:
				current_damage = attack_lookup["lightDown"]
			elif direction != 0:
				current_damage = attack_lookup["lightSide"]
			else:
				current_damage = attack_lookup["lightNeutral"]
		else:
			if vertical_direction > 0:
				if hammer_cooldown_timer > 0:
					return false
				current_damage = attack_lookup["lightDownAir"]
			elif direction != 0:
				current_damage = attack_lookup["lightSideAir"]
			else:
				current_damage = attack_lookup["lightAir"]

		change_state(State.ATTACK)
		return true

	# HEAVY ATTACK
	if is_buffered("heavyAttack_"):
		consume_buffer("heavyAttack_")
		update_direction()
		update_vertical_direction()
		toggle_flip_sprite()
		if is_on_floor():
			if vertical_direction > 0:
				current_damage = attack_lookup["heavyDown"]
			elif direction != 0:
				current_damage = attack_lookup["heavySide"]
			else:
				current_damage = attack_lookup["heavyNeutral"]
			change_state(State.ATTACK)
			return true
		else:
			if vertical_direction > 0:
				current_damage = attack_lookup["heavyDownAir"]
				change_state(State.ATTACK)
				return true
			elif recoveries_remain > 0:
				recoveries_remain -= 1
				current_damage = attack_lookup["heavyAir"]
				change_state(State.ATTACK)
				return true
	
	return false

func _on_hitbox_area_entered(area: Area2D) -> void:
	super._on_hitbox_area_entered(area)
	# Spawns Crystals if Certain Attacks Hit
	

func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "lightDownAir" and active_hammer:
		animation_player.speed_scale = 0
		return
	super._on_animation_finished(anim_name)

# AnimationPlayer calls this only when Attacks Involves Projectiles
func spawn_projectile(spawn_type: String):
	
	if current_state != State.ATTACK:
		return
	
	if not is_local_authority():
		return
	
	match spawn_type:
		"crystal":
			$CrystalProjectile.position.x = abs($CrystalProjectile.position.x) * attack_facing
			var spawn_id = "%d_%d" % [player_id, Time.get_ticks_msec()]
			if is_networked():
				rpc("spawn_crystal_networked", $CrystalProjectile.global_position, attack_facing, current_damage.attack_id, spawn_id)
			else:
				spawn_crystal_networked($CrystalProjectile.global_position, attack_facing, current_damage.attack_id, spawn_id)
			#$CrystalProjectile.position.x = abs($CrystalProjectile.position.x) * attack_facing
			#var proj = crystal_projectile.instantiate()
			#proj.facing = attack_facing
			#proj.damage = current_damage
			#proj.owner_hurtbox = hurtbox
			#proj.owner_character = self
			#get_parent().add_child(proj)
			#proj.global_position = $CrystalProjectile.global_position
		
		"hammer":
			$HammerProjectile.position.x = abs($HammerProjectile.position.x) * attack_facing
			var spawn_id = "%d_%d" % [player_id, Time.get_ticks_msec()]
			if is_networked():
				rpc("spawn_hammer_networked", $HammerProjectile.global_position, attack_facing, current_damage.attack_id, spawn_id)
			else:
				spawn_hammer_networked($HammerProjectile.global_position, attack_facing, current_damage.attack_id, spawn_id)
			#$HammerProjectile.position.x = abs($HammerProjectile.position.x) * attack_facing
			#var proj = hammer_projectile.instantiate()
			#proj.facing = attack_facing
			#proj.damage = current_damage
			#proj.owner_hurtbox = hurtbox
			#proj.owner_character = self
			#proj.hammer_returned.connect(_on_hammer_returned)
			#get_parent().add_child(proj)
			#proj.global_position = $HammerProjectile.global_position
			#active_hammer = proj

@rpc("call_local", "reliable")
func spawn_crystal_networked(spawn_pos: Vector2, facing_dir: float, attack_id: String, spawn_id: String) -> void:
	var proj = crystal_projectile.instantiate()
	proj.name = "Crystal_" + spawn_id
	proj.facing = facing_dir
	proj.damage = attack_lookup[attack_id]
	proj.owner_hurtbox = hurtbox
	proj.owner_character = self
	proj.set_multiplayer_authority(get_multiplayer_authority())
	get_parent().add_child(proj)
	proj.global_position = spawn_pos

@rpc("call_local", "reliable")
func spawn_hammer_networked(spawn_pos: Vector2, facing_dir: float, attack_id: String, spawn_id: String) -> void:
	var proj = hammer_projectile.instantiate()
	proj.name = "Hammer_" + spawn_id
	proj.facing = facing_dir
	proj.damage = attack_lookup[attack_id]
	proj.owner_hurtbox = hurtbox
	proj.owner_character = self
	proj.set_multiplayer_authority(get_multiplayer_authority())
	proj.hammer_returned.connect(_on_hammer_returned)
	get_parent().add_child(proj)
	proj.global_position = spawn_pos
	active_hammer = proj

func _on_hammer_returned() -> void:
	#print(name, " _on_hammer_returned fired | unique_id: ", multiplayer.get_unique_id())
	active_hammer = null
	hammer_cooldown_timer = HAMMER_COOLDOWN
	set_collision_mask_value(2,true)
	update_direction()
	
	if is_networked():
		rpc("_sync_hammer_returned")
	else:
		_sync_hammer_returned()
	#active_hammer = null
	#animation_player.speed_scale = 1
	#hammer_cooldown_timer = HAMMER_COOLDOWN
	#set_collision_mask_value(2,true)
#
	#update_direction()
	#if is_on_floor():
		#change_state(State.IDLE if direction == 0 else State.RUN)
	#else:
		#change_state(State.FALL)

@rpc("call_local", "reliable")
func _sync_hammer_returned() -> void:
	animation_player.speed_scale = 1
	if is_on_floor():
		change_state(State.IDLE if direction == 0 else State.RUN)
	else:
		change_state(State.FALL)

func cleanup_projectiles() -> void:
	if active_hammer != null:
		hammer_cooldown_timer = HAMMER_COOLDOWN
		set_collision_mask_value(2,true)
		active_hammer._despawn()
		#active_hammer.queue_free()
		active_hammer = null

func take_damage(damage: Damage, attacker_x: float = 0.0):
	cleanup_projectiles()
	super.take_damage(damage, attacker_x)

func play_sfx(stream: AudioStream, volume_db: float = 0.0, pitch_scale: float = 1.0, start_offset: float = 0.0) -> void:
	var playback: AudioStreamPlaybackPolyphonic = sfx_player.get_stream_playback()
	if playback == null:
		return
	playback.play_stream(stream, start_offset, volume_db, pitch_scale)
