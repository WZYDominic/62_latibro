extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect
@onready var shader_rect: ColorRect = $ShaderRect

var can_pause: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	fade_rect.hide()
	shader_rect.hide()

# fade for menu transitions
func fade_to_file(scene_path: String) -> void:
	fade_rect.show()
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# for smooth transition to the transition screen
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, 0.1)
	await tween.finished
	
	get_tree().change_scene_to_file(scene_path)
	
	# for smooth transition out of transition screen
	var tween2 = create_tween()
	tween2.tween_property(fade_rect, "modulate:a", 0.0, 0.1)
	await tween2.finished
	
	fade_rect.hide()
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

# grid square transition (for tranistion to map scene)
func squares_to_instance(scene_instance: Node) -> void:
	set_shader_progress(1.0)
	shader_rect.show()
	shader_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# settings for the shader animation
	var mat = shader_rect.material as ShaderMaterial
	# settings for type of animation
	# refer to https://github.com/cashew-olddew/Universal-Transition-Shader/tree/main
	#mat.set_shader_parameter("transition_type", 2)
	#mat.set_shader_parameter("position", Vector2(0.5, 0.5))
	#mat.set_shader_parameter("grid_size", Vector2(0.5, 50.0))
	#mat.set_shader_parameter("edges", 3)
	#mat.set_shader_parameter("shape_feather", 0.0)
	
	mat.set_shader_parameter("transition_type", 0)
	mat.set_shader_parameter("position", Vector2(0.5, 0.5))
	mat.set_shader_parameter("grid_size", Vector2(10, 10))
	mat.set_shader_parameter("progress_bias", Vector2(10.0, 10.0))
	
	# transition to the transition screen
	var tween = create_tween()
	tween.tween_method(set_shader_progress, 25, 0, 0.75)
	await tween.finished
	
	# change to the map scene
	get_tree().current_scene.queue_free()
	get_tree().root.add_child(scene_instance)
	get_tree().current_scene = scene_instance
	
	# transition out of the transition screen
	var tween2 = create_tween()
	tween2.tween_method(set_shader_progress, 0, 25, 0.75)
	await tween2.finished
	
	shader_rect.hide()
	shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_shader_progress(value: float) -> void:
	shader_rect.material.set_shader_parameter("progress", value)

func fade_to_instance(scene_instance: Node) -> void:
	fade_rect.show()
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	# for smooth transition to the transition screen
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, 0.1)
	await tween.finished
	
	get_tree().current_scene.queue_free()
	get_tree().root.add_child(scene_instance)
	get_tree().current_scene = scene_instance
	
	# for smooth transition out of transition screen
	var tween2 = create_tween()
	tween2.tween_property(fade_rect, "modulate:a", 0.0, 0.1)
	await tween2.finished
	
	fade_rect.hide()
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
