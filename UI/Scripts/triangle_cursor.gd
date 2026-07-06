extends Node2D

var tween: Tween
var twitch_tween: Tween
var pop_tween: Tween

var idle_timer: Timer

func _ready() -> void:
	idle_timer = Timer.new()
	idle_timer.wait_time = randf_range(1.5, 2.5)
	idle_timer.one_shot = true
	idle_timer.timeout.connect(_on_idle_timeout)
	add_child(idle_timer)
	idle_timer.start()

func _on_idle_timeout() -> void:
	var busy := (tween and tween.is_running()) or (pop_tween and pop_tween.is_running())
	if not busy:
		_play_twitch()
	idle_timer.wait_time = randf_range(1.5, 2.5)
	idle_timer.start()

func _play_twitch() -> void:
	if twitch_tween:
		twitch_tween.kill()
	
	var wobble := deg_to_rad(randf_range(5.0, 8.0)) * (1 if randi() % 2 == 0 else -1)
	
	twitch_tween = create_tween()
	twitch_tween.set_parallel(true)
	twitch_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	
	# scale pulse
	twitch_tween.tween_property(self, "scale", scale * 1.15, 0.06)
	twitch_tween.chain().tween_property(self, "scale", scale * 0.95, 0.05)
	twitch_tween.chain().tween_property(self, "scale", scale, 0.08)
	
	# rotation wobble, layered on top
	twitch_tween.tween_property(self, "rotation", rotation + wobble, 0.06)
	twitch_tween.chain().tween_property(self, "rotation", rotation - wobble * 0.5, 0.05)
	twitch_tween.chain().tween_property(self, "rotation", rotation, 0.08)

func move_to(target: Transform2D, duration := 0.12) -> void:
	if tween:
		tween.kill()
	if twitch_tween:
		twitch_tween.kill()
	if pop_tween:
		pop_tween.kill()
	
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
		pop_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop_tween.tween_property(self, "scale", target.get_scale(), 0.2)
