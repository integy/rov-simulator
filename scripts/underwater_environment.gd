extends Node3D

## Underwater Environment Controller
## Handles underwater visual effects: fog, caustics, particles

@export_group("Environment")
@export var water_color: Color = Color(0.02, 0.15, 0.3, 1.0)
@export var fog_density: float = 0.05
@export var max_visibility: float = 50.0

@export_group("Caustics")
@export var caustic_intensity: float = 0.3
@export var caustic_speed: float = 0.5

@onready var environment: WorldEnvironment = $WorldEnvironment
@onready var caustic_light: DirectionalLight3D = $CausticLight

var time: float = 0.0

func _ready() -> void:
	setup_environment()

func _process(delta: float) -> void:
	time += delta
	update_caustics(delta)

func setup_environment() -> void:
	if environment:
		var env = environment.environment
		if env:
			# Set background color
			env.background_mode = Environment.BG_COLOR
			env.background_color = water_color
			
			# Enable fog for underwater effect
			env.fog_enabled = true
			env.fog_light_color = water_color
			env.fog_density = fog_density
			env.fog_depth_begin = 0.0
			env.fog_depth_end = max_visibility
			
			# Underwater glow
			env.glow_enabled = true
			env.glow_intensity = 0.5
			env.glow_bloom = 0.1

func update_caustics(delta: float) -> void:
	if caustic_light:
		# Animate caustic light intensity
		var caustic = sin(time * caustic_speed) * 0.5 + 0.5
		caustic_light.light_energy = caustic * caustic_intensity
		
		# Slight position wobble
		caustic_light.rotation_degrees.x = sin(time * 0.3) * 5.0
		caustic_light.rotation_degrees.z = cos(time * 0.4) * 5.0

func set_depth(_depth: float) -> void:
	# Adjust effects based on depth
	if environment:
		var env = environment.environment
		if env:
			# Deeper = darker, more fog
			var depth_factor = clamp(_depth / 100.0, 0.0, 1.0)
			env.fog_density = fog_density * (1.0 + depth_factor)
			env.glow_intensity = 0.5 * (1.0 - depth_factor * 0.8)
