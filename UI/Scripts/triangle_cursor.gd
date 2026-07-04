extends Node2D

var tween: Tween

func move_to(target: Transform2D, duration := 0.12) -> void:
	if tween:
		tween.kill()
	
	var start_rotation := rotation
	var end_rotation := target.get_rotation()
	
	var is_entrance := scale <= Vector2(0.001,0.001)
	
	if is_entrance:
		tween = create_tween().set_parallel(true)
		tween.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		tween.tween_property(self, "global_position", target.origin, 0.1)
		tween.tween_method(func(r): rotation = r, start_rotation, start_rotation + wrapf(end_rotation - start_rotation, -PI, PI), 0.1)
		#tween.tween_property(self, "rotation", target.get_rotation(), 0.1)
		tween.tween_property(self, "scale", target.get_scale(), 0.1)
	
	else:
		tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "global_position", target.origin, duration)
		tween.tween_method(func(r): rotation = r, start_rotation, start_rotation + wrapf(end_rotation - start_rotation, -PI, PI), duration)
		#tween.tween_property(self, "rotation", target.get_rotation(), duration)
		
		scale = target.get_scale() * 1.3
		var pop_tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop_tween.tween_property(self, "scale", target.get_scale(), 0.2)
