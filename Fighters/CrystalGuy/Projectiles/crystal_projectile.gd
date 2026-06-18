extends CharacterBody2D

var damage: Damage
var speed: float = 0.0
var direction: float = 0.0
var owner_hurtbox: Area2D
var owner_character: Node2D
var launched: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $HitBox

func _ready() -> void:
	hitbox.area_entered.connect(_on_hitbox_area_entered)

func _physics_process(delta: float) -> void:
	if launched:
		position.x += direction * speed * delta

func launch(launch_speed: float, launch_dir: float, dmg: Damage, shooter_hurtbox: Area2D, character: Node2D) -> void:
	speed = launch_speed
	direction = launch_dir
	damage = dmg
	owner_hurtbox = shooter_hurtbox
	owner_character = character
	$Sprite2D.flip_h = launch_dir < 0
	
	animation_player.play("crystalSpawn")
	animation_player.animation_finished.connect(_on_spawn_finished)

func _on_spawn_finished(anim_name: String) -> void:
	if anim_name == "crystalSpawn":
		var current_pos = global_position
		var new_parent = owner_character.get_parent()
		owner_character.remove_child(self)
		new_parent.add_child(self)
		global_position = current_pos
		launched = true

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == owner_hurtbox:
		return
	
	var target = area.get_parent()
	if target.has_method("take_damage"):
		target.take_damage(damage, global_position.x)
	queue_free()
