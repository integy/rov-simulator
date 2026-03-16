extends GPUParticles3D

## Underwater Bubble Particles
## Creates rising bubble effect

func _ready() -> void:
	setup_bubbles()

func setup_bubbles() -> void:
	# Emission
	emitting = true
	amount = 100
	lifetime = 8.0
	speed_scale = 0.5
	
	# Emission shape - box around player area
	var box = BoxShape3D.new()
	box.size = Vector3(40, 1, 40)
	emission_shape = EmissionShape3D
	emission_shape.emission_shape = EmissionShape3D.EMISSION_SHAPE_BOX
	emission_shape.emission_box_extents = Vector3(20, 0.5, 20)
	
	# Initial position - at bottom
	process_material = create_bubble_material()

func create_bubble_material() -> ParticleProcessMaterial:
	var mat = ParticleProcessMaterial.new()
	
	# Gravity - negative Y (rise up)
	mat.gravity = Vector3(0, 1.5, 0)
	
	# Spread
	mat.spread = 15.0
	
	# Initial velocity
	mat.initial_velocity_min = 0.5
	mat.initial_velocity_max = 1.5
	
	# Scale - start small, grow
	mat.scale_min = 0.02
	mat.scale_max = 0.08
	mat.scale_curve = create_scale_curve()
	
	# Color - transparent white/blue
	mat.albedo_color = Color(0.8, 0.9, 1.0, 0.4)
	
	# Collision - bounce off surfaces
	mat.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
	mat.collision_bounce = 0.3
	
	return mat

func create_scale_curve() -> Curve:
	var curve = Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(0.5, 1.0))
	curve.add_point(Vector2(1.0, 1.5))
	return curve
