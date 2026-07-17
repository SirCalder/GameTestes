extends Node
# Autoload: WorldGenerator.gd
# Handles the math for procedural generation across the entire game.

var elevation_noise: FastNoiseLite
var moisture_noise: FastNoiseLite

# Water level threshold (-1.0 to 1.0)
const WATER_LEVEL = 0.0

func _ready() -> void:
	_init_noise()
	print("WorldGenerator: Procedural Noise initialized.")

func _init_noise() -> void:
	elevation_noise = FastNoiseLite.new()
	elevation_noise.seed = 1337 # Em um jogo final, isso seria randômico
	elevation_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	elevation_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	elevation_noise.fractal_octaves = 4
	elevation_noise.frequency = 0.005 # Define o tamanho dos continentes
	
	moisture_noise = FastNoiseLite.new()
	moisture_noise.seed = 7331
	moisture_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	moisture_noise.frequency = 0.005

# Usado tanto pela IA Headless (Boids) quanto pelo ChunkManager (Visual)
func get_elevation(x: float, z: float) -> float:
	return elevation_noise.get_noise_2d(x, z)

func is_water(x: float, z: float) -> bool:
	return get_elevation(x, z) <= WATER_LEVEL

# Usado para regras de economia e comércio
func get_biome_type(x: float, z: float) -> StringName:
	var e = get_elevation(x, z)
	if e <= -0.5:
		return &"DeepOcean"
	elif e <= WATER_LEVEL:
		return &"ShallowWater"
	elif e <= 0.2:
		return &"Beach"
	elif e <= 0.6:
		return &"Plains"
	else:
		return &"Mountains"
