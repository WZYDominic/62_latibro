extends AnimatableBody2D

@onready var trigger_zone: Area2D = $TriggerZone

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var og_pos: Vector2
var is_triggered: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	og_pos = position
	
	trigger_zone.body_entered.connect(_on_trigger_zone_body_entered)

func _on_trigger_zone_body_entered(body: Node2D) -> void:
	if is_triggered:
		return
	if "player_id" in body:
		start_fall_sequence()

func start_fall_sequence() -> void:
	is_triggered = true
	
	var flash_tween = create_tween().set_loops(10)
	# last argument is for the flash speed duration
	flash_tween.tween_property(self, "modulate", Color(3,3,3,1), 0.2)
	flash_tween.tween_property(self, "modulate", Color.WHITE, 0.25)
	
	# time for log to drop
	await get_tree().create_timer(3).timeout
	
	flash_tween.kill()
	modulate = Color.WHITE
	
	var drop_tween = create_tween()
	var target_pos = Vector2(global_position.x, global_position.y + 1500)
	drop_tween.tween_property(self, "global_position", target_pos, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	
	await get_tree().create_timer(15.0).timeout
	
	collision_shape.set_deferred("disabled", true)
	global_position = og_pos
	
	await get_tree().physics_frame
	
	collision_shape.set_deferred("disabled", false)
	is_triggered = false
