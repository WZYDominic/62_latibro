extends Area2D

enum KillzoneSide {TOP, BOTTOM, LEFT, RIGHT}
@export var side: KillzoneSide = KillzoneSide.BOTTOM

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die(side)
	elif body.has_method("_despawn"):
		body._despawn()
