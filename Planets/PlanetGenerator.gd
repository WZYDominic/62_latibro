extends Control

const PIXELS_SIZE = 230.0
const PLANET_SCALE = 1.95

const PLANET_SCENES = {
	"Terran Wet": preload("res://Planets/Rivers/Rivers.tscn"),
	"Terran Dry": preload("res://Planets/DryTerran/DryTerran.tscn"),
	"Islands": preload("res://Planets/LandMasses/LandMasses.tscn"),
	"No atmosphere": preload("res://Planets/NoAtmosphere/NoAtmosphere.tscn"),
	"Gas giant 1": preload("res://Planets/GasPlanet/GasPlanet.tscn"),
	"Gas giant 2": preload("res://Planets/GasPlanetLayers/GasPlanetLayers.tscn"),
	"Ice World": preload("res://Planets/IceWorld/IceWorld.tscn"),
	"Lava World": preload("res://Planets/LavaWorld/LavaWorld.tscn"),
	#"Asteroid": preload("res://Planets/Asteroids/Asteroid.tscn"),
	"Black Hole": preload("res://Planets/BlackHole/BlackHole.tscn"),
	#"Galaxy": preload("res://Planets/Galaxy/Galaxy.tscn"),
	#"Star": preload("res://Planets/Star/Star.tscn")
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	generate_new_planet()
	show()
	
func generate_new_planet():
	# Clear Previous Planets
	for child in get_children():
		child.queue_free()
	
	# Randomise
	var keys = PLANET_SCENES.keys()
	var planet_type = keys[randi() % keys.size()]
	var PlanetScene = PLANET_SCENES[planet_type]
	
	var planet = PlanetScene.instantiate()
	add_child(planet)
	
	# Set Properties
	var random_seed = randi()
	if planet.has_method("set_seed"):
		planet.set_seed(random_seed)
	
	if planet.has_method("set_pixels"):
		planet.set_pixels(PIXELS_SIZE)
	
	# Scale
	planet.scale = Vector2(PLANET_SCALE, PLANET_SCALE)
	
	# Fix Offsetting
	planet.pivot_offset = Vector2.ZERO
	var viewport_half = get_viewport_rect().size / 2
	var pixels_half = PIXELS_SIZE / 2
	planet.position = viewport_half - (Vector2(pixels_half, pixels_half) * PLANET_SCALE)
	
	
	
