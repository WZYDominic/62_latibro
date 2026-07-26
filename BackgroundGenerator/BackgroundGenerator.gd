extends Control

@onready var background : ColorRect = $CanvasLayer/Background
@onready var starstuff : ColorRect = $StarStuff
@onready var nebulae : ColorRect = $Nebulae
@onready var particles : GPUParticles2D = $StarParticles
@onready var starcontainer : Node2D = $StarContainer
@onready var planetcontainer : Node2D = $PlanetContainer
@onready var planet_scene : PackedScene = preload("res://BackgroundGenerator/Planet.tscn")
@onready var big_star_scene : PackedScene = preload("res://BackgroundGenerator/BigStar.tscn")

var should_tile : bool = false
var reduce_background : bool = false
var mirror_size : Vector2i = Vector2(200,200)

@export var colorscheme: GradientTexture2D
var planet_objects : Array = []
var star_objects : Array = []

#func _ready() -> void:
	#OS.low_processor_usage_mode_sleep_usec = 10000
	

# ================== CUSTOM CHANGES ======================
var global_scheme : GradientTexture2D = preload("res://BackgroundGenerator/Colorscheme.tres")
var color_palettes: Array[PackedColorArray] = [
	# NYX-8
	PackedColorArray([
		Color(0.00392157, 0.0352941, 0.0588235, 1),
		Color(0.0313726, 0.0784314, 0.117647, 1),
		Color(0.0588235, 0.164706, 0.247059, 1),
		Color(0.12549, 0.223529, 0.309804, 1),
		Color(0.305882, 0.286275, 0.372549, 1),
		Color(0.505882, 0.384314, 0.443137, 1),
		Color(0.6, 0.458824, 0.466667, 1),
		Color(0.764706, 0.639216, 0.541176, 1),
		Color(0.964706, 0.839216, 0.741176, 1)
	]),
	# Ammo-8
	PackedColorArray([
		Color(0, 0.0392157, 0.0117647, 1),
		Color(0.0156863, 0.0470588, 0.0235294, 1),
		Color(0.0666667, 0.137255, 0.0941176, 1),
		Color(0.117647, 0.227451, 0.160784, 1),
		Color(0.188235, 0.364706, 0.258824, 1),
		Color(0.301961, 0.501961, 0.380392, 1),
		Color(0.537255, 0.635294, 0.341176, 1),
		Color(0.745098, 0.862745, 0.498039, 1),
		Color(0.933333, 1, 0.8, 1)
	]),
	# Winter Wonderland
	PackedColorArray([
		Color(0.0666667, 0.0941176, 0.215686, 1),
		Color(0.12549, 0.156863, 0.305882, 1),
		Color(0.172549, 0.290196, 0.470588, 1),
		Color(0.219608, 0.458824, 0.631373, 1),
		Color(0.545098, 0.792157, 0.866667, 1),
		Color(0.45098, 0.552941, 0.615686, 1),
		Color(0.654902, 0.737255, 0.788235, 1),
		Color(0.839216, 0.882353, 0.913725, 1),
		Color(1, 1, 1, 1)
	]),
	# Borkfest
	PackedColorArray([
		Color(0.0901961, 0.0901961, 0.0666667, 1),
		Color(0.12549, 0.133333, 0.0823529, 1),
		Color(0.227451, 0.156863, 0.00784314, 1),
		Color(0.588235, 0.235294, 0.235294, 1),
		Color(0.792157, 0.352941, 0.180392, 1),
		Color(1, 0.470588, 0.192157, 1),
		Color(0.952941, 0.6, 0.286275, 1),
		Color(0.921569, 0.760784, 0.458824, 1),
		Color(0.87451, 0.843137, 0.521569, 1)
	]),
	# Submerged Chimera
	#PackedColorArray([
		#Color(0.0196078, 0.00784314, 0.0980392, 1),
		#Color(0.0705882, 0.0588235, 0.156863, 1),
		#Color(0.180392, 0.117647, 0.360784, 1),
		#Color(0.427451, 0.258824, 0.6, 1),
		#Color(0.52549, 0.137255, 0.682353, 1),
		#Color(0.870588, 0.223529, 0.913725, 1),
		#Color(0.968627, 0.572549, 0.894118, 1),
		#Color(1, 0.823529, 0.870588, 1),
		#Color(0.968627, 0.980392, 0.917647, 1)
	#]),
	# DreamScape-8
	#PackedColorArray([
		#Color(0.129412, 0.0980392, 0.129412, 1),
		#Color(0.329412, 0.2, 0.266667, 1),
		#Color(0.545098, 0.25098, 0.286275, 1),
		#Color(0.682353, 0.415686, 0.278431, 1),
		#Color(0.792157, 0.627451, 0.352941, 1),
		#Color(0.317647, 0.321569, 0.384314, 1),
		#Color(0.388235, 0.470588, 0.490196, 1),
		#Color(0.556863, 0.627451, 0.568627, 1),
		#Color(0.788235, 0.8, 0.631373, 1)
	#]),
	# Coffee
	PackedColorArray([
		Color(0, 0, 0, 1),
		Color(0, 0, 0, 1),
		Color(0.0392157, 0.0392157, 0.0392157, 1),
		Color(0.0980392, 0.0980392, 0.0980392, 1),
		Color(0.32549, 0.243137, 0.176471, 1),
		Color(0.635294, 0.439216, 0.207843, 1),
		Color(0.721569, 0.545098, 0.290196, 1),
		Color(0.866667, 0.792157, 0.490196, 1),
		Color(0.984314, 0.976471, 0.937255, 1)
	]),
	# Funcky Future-8
	#PackedColorArray([
		#Color(0.0705882, 0.0313726, 0.14902, 1),
		#Color(0.168627, 0.0588235, 0.329412, 1),
		#Color(0.670588, 0.121569, 0.396078, 1),
		#Color(1, 0.309804, 0.411765, 1),
		#Color(1, 0.505882, 0.258824, 1),
		#Color(1, 0.854902, 0.270588, 1),
		#Color(0.2, 0.407843, 0.862745, 1),
		#Color(0.286275, 0.905882, 0.92549, 1),
		#Color(1, 0.968627, 0.972549, 1)
	#]),
	# Pollen-8
	#PackedColorArray([
		#Color(0.180392, 0.141176, 0.164706, 1),
		#Color(0.45098, 0.27451, 0.298039, 1),
		#Color(0.670588, 0.337255, 0.458824, 1),
		#Color(0.933333, 0.415686, 0.486275, 1),
		#Color(1, 0.654902, 0.647059, 1),
		#Color(0.203922, 0.67451, 0.729412, 1),
		#Color(0.447059, 0.862745, 0.733333, 1),
		#Color(1, 0.878431, 0.494118, 1),
		#Color(1, 0.905882, 0.839216, 1)
	#]),
	# Rust Gold-8
	PackedColorArray([
		Color(0.0313726, 0.0784314, 0.117647, 1),
		Color(0.12549, 0.12549, 0.12549, 1),
		Color(0.223529, 0.223529, 0.223529, 1),
		Color(0.447059, 0.34902, 0.337255, 1),
		Color(0.733333, 0.498039, 0.341176, 1),
		Color(0.2, 0.109804, 0.0901961, 1),
		Color(0.337255, 0.196078, 0.14902, 1),
		Color(0.67451, 0.419608, 0.14902, 1),
		Color(0.964706, 0.803922, 0.14902, 1)
	]),
	# SLSO-8
	PackedColorArray([
		Color(0, 0.0901961, 0.168627, 1),
		Color(0.0509804, 0.168627, 0.270588, 1),
		Color(0.12549, 0.235294, 0.337255, 1),
		Color(0.329412, 0.305882, 0.407843, 1),
		Color(0.552941, 0.411765, 0.478431, 1),
		Color(0.815686, 0.505882, 0.34902, 1),
		Color(1, 0.666667, 0.368627, 1),
		Color(1, 0.831373, 0.639216, 1),
		Color(1, 0.92549, 0.839216, 1)
	]),
	# Goosebumps Gold
	#PackedColorArray([
		#Color(0, 0.00784314, 0.0156863, 1),
		#Color(0.129412, 0.0980392, 0.109804, 1),
		#Color(0.215686, 0.137255, 0.396078, 1),
		#Color(0.25098, 0.294118, 0.466667, 1),
		#Color(0.352941, 0.521569, 0.643137, 1),
		#Color(0.580392, 0.0784314, 0.203922, 1),
		#Color(0.784314, 0.129412, 0.0313726, 1),
		#Color(0.890196, 0.364706, 0.0313726, 1),
		#Color(0.819608, 0.623529, 0.133333, 1)
	#]),
	# OIL-6
	PackedColorArray([
		Color(0.0228, 0.0228, 0.04, 1),
		Color(0.0666667, 0.0666667, 0.121569, 1),
		Color(0.113725, 0.113725, 0.2, 1),
		Color(0.152941, 0.152941, 0.266667, 1),
		Color(0.286275, 0.301961, 0.494118, 1),
		Color(0.545098, 0.427451, 0.611765, 1),
		Color(0.776471, 0.623529, 0.647059, 1),
		Color(0.94902, 0.827451, 0.670588, 1),
		Color(0.984314, 0.960784, 0.937255, 1)
	])
]

func _ready() -> void:
	get_random_background()
	show()

func get_random_background():
	randomize()
	
	var random_index = randi() % color_palettes.size()
	var palette = color_palettes[random_index]
	
	var background_color = palette[0]
	var gradient_colors = palette.slice(1,8)
	
	set_background_color(background_color)
	global_scheme.gradient.colors = gradient_colors
	
	toggle_reduce_background()
	
	generate_new()
# =========================================================

func set_mirror_size(new : Vector2) -> void:
	mirror_size = new

func toggle_tile() -> void:
	should_tile = !should_tile
	starstuff.material.set_shader_parameter("should_tile", should_tile)
	nebulae.material.set_shader_parameter("should_tile", should_tile)
	
	_make_new_planets()
	_make_new_stars()

func toggle_reduce_background() -> void:
	reduce_background = !reduce_background
	starstuff.material.set_shader_parameter("reduce_background", reduce_background)
	nebulae.material.set_shader_parameter("reduce_background", reduce_background)

func generate_new() -> void:
	starstuff.material.set_shader_parameter("seed", randf_range(1.0, 10.0))
	starstuff.material.set_shader_parameter("pixels", max(size.x, size.y))
	
	var aspect : Vector2 = Vector2(1,1)
	if size.x > size.y:
		aspect = Vector2(size.x / size.y, 1.0)
	else:
		aspect = Vector2(1.0, size.y / size.x)
	
	starstuff.material.set_shader_parameter("uv_correct", aspect)
	nebulae.material.set_shader_parameter("seed", randf_range(1.0, 10.0))
	nebulae.material.set_shader_parameter("pixels", max(size.x, size.y))
	nebulae.material.set_shader_parameter("uv_correct", aspect)
	
	particles.restart()
	particles.speed_scale = 1.0
	particles.amount = 1
	particles.position = size * 0.5
	particles.process_material.set_shader_parameter("emission_box_extents", Vector3(size.x * 0.5, size.y*0.5,1.0))
	
	var p_amount : int = max(size.x,size.y)
	particles.amount = (p_amount)
	
	$PauseParticles.start()
	_make_new_planets()
	_make_new_stars()

func _make_new_stars() -> void:
	for s : Sprite2D in star_objects:
		s.queue_free()
	star_objects = []
	
	var star_amount : int = int(max(size.x, size.y) / 20)
	star_amount = max(star_amount, 1)
	for i : int in randi()%star_amount:
		_place_big_star()
	
func _make_new_planets() -> void:
	for p : Sprite2D in planet_objects:
		p.queue_free()
	planet_objects = []

	var planet_amount : int = randi_range(5,10) if size.x > 1500 else randi_range(2,5)#int(size.x * size.y) / 8000
	for i : int in randi()%planet_amount:
		_place_planet()

func _set_new_colors(new_scheme : GradientTexture2D, new_background : Color) -> void:
	colorscheme = new_scheme

	starstuff.material.set_shader_parameter("colorscheme", colorscheme)
	nebulae.material.set_shader_parameter("colorscheme", colorscheme)
	nebulae.material.set_shader_parameter("background_color", new_background)
	
	particles.process_material.set_shader_parameter("colorscheme", colorscheme)
	for p : Sprite2D in planet_objects:
		p.material.set_shader_parameter("colorscheme", colorscheme)
	for s : Sprite2D in star_objects:
		s.material.set_shader_parameter("colorscheme", colorscheme)

func _place_planet() -> void:
	var min_size : int = min(size.x, size.y)
	var _scale : Vector2 = Vector2(1,1)*(randf_range(0.2, 0.7)*randf_range(0.5, 1.0)*min_size*0.005)
	
	var pos : Vector2 = Vector2()
	if (should_tile):
		var offs : float = _scale.x * 100.0 * 0.5
		pos = Vector2(int(randf_range(offs, size.x - offs)), int(randf_range(offs, size.y - offs)))
	else:
		pos = Vector2(int(randf_range(0, size.x)), int(randf_range(0, size.y)))
	
	var planet : Sprite2D = planet_scene.instantiate()
	planet.scale = _scale
	planet.position = pos
	planetcontainer.add_child(planet)
	planet_objects.append(planet)

func _place_big_star() -> void:
	var pos : Vector2 = Vector2()
	if (should_tile):
		var offs : float = 10.0
		pos = Vector2(int(randf_range(offs, size.x - offs)), int(randf_range(offs, size.y - offs)))
	else:
		pos = Vector2(int(randf_range(0, size.x)), int(randf_range(0, size.y)))
	
	var star : Sprite2D = big_star_scene.instantiate()
	star.position = pos
	starcontainer.add_child(star)
	star_objects.append(star)

func _on_PauseParticles_timeout() -> void:
	particles.speed_scale = 0.0
	particles.emitting = false

func set_background_color(c : Color) -> void:
	background.color = c
	nebulae.material.set_shader_parameter("background_color", c)

func toggle_dust() -> void:
	starstuff.visible = !starstuff.visible

func toggle_stars() -> void:
	starcontainer.visible = !starcontainer.visible
	particles.visible = !particles.visible

func toggle_nebulae() -> void:
	$Nebulae.visible = !$Nebulae.visible

func toggle_planets() -> void:
	planetcontainer.visible = !planetcontainer.visible

func toggle_transparancy() -> void:
	$CanvasLayer/Background.visible = !$CanvasLayer/Background.visible
