extends Node2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	animated_sprite.animation_finished.connect(queue_free)

func play(anim_name: String) -> void:
	animated_sprite.play(anim_name)
