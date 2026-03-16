extends CharacterBody3D

## ROV (Remotely Operated Vehicle) Controller
## Features underwater physics: buoyancy, drag, thruster forces

# Movement parameters
@export_group("Thrusters")
@export var forward_thrust: float = 15.0
@export var vertical_thrust: float = 12.0
@export var rotation_speed: float = 2.0

# Underwater physics
@export_group("Underwater Physics")
@export var buoyancy: float = 9.8  # Upward force to counteract gravity
@export var water_density: float = 1025.0  # kg/m³ (seawater)
@export var drag_coefficient: float = 0.5
@export var linear_drag: float = 2.0
@export var angular_drag: float = 3.0

# Mass
@export_group("Properties")
@export var mass: float = 50.0  # kg

# References
@export_group("References")
@export var headlight: OmniLight3D
@export var cockpit_camera: Camera3D
@export var external_camera: Camera3D

# State
var current_camera: Camera3D
var is_headlight_on: bool = true
var depth: float = 0.0
var pressure: float = 1.0  # atm

func _ready() -> void:
	# Set mass
	mass = mass
	
	# Initialize cameras
	current_camera = external_camera
	external_camera.current = true
	
	# Initialize headlight
	if headlight:
		headlight.light_energy = 2.0

func _physics_process(delta: float) -> void:
	# Get input
	var input_dir := get_input_direction()
	
	# Calculate thrust forces
	var thrust := Vector3.ZERO
	
	# Forward/backward (Z axis)
	thrust.z = -input_dir.y * forward_thrust
	
	# Left/right (X axis)
	thrust.x = input_dir.x * forward_thrust
	
	# Up/down (Y axis)
	thrust.y = input_dir.z * vertical_thrust
	
	# Apply thrust in local space
	thrust = global_transform.basis * thrust
	
	# Calculate forces
	var forces := Vector3.ZERO
	
	# 1. Thrust
	forces += thrust
	
	# 2. Buoyancy (counteracts gravity)
	forces.y += buoyancy * mass
	
	# 3. Gravity (reduced underwater)
	forces.y -= mass * 4.9  # ~half of surface gravity
	
	# 4. Drag (water resistance)
	var velocity_squared = velocity.length_squared()
	if velocity_squared > 0.001:
		var drag_magnitude = drag_coefficient * water_density * velocity_squared * linear_drag * 0.001
		var drag = -velocity.normalized() * drag_magnitude
		forces += drag
	
	# Apply forces (F = ma, a = F/m)
	var acceleration = forces / mass
	
	# Apply angular damping
	velocity = velocity * (1.0 - angular_drag * delta)
	
	# Update velocity
	velocity += acceleration * delta
	
	# Apply rotation from input
	rotate_y(-input_dir.x * rotation_speed * delta)
	
	# Move
	move_and_slide()
	
	# Update depth (Y position, negative is deeper)
	depth = -global_position.y
	
	# Calculate pressure (approximately 1 atm per 10m)
	pressure = 1.0 + (depth / 10.0)

func get_input_direction() -> Vector3:
	var input := Vector3.ZERO
	
	# Forward/backward
	if Input.is_action_pressed("move_forward"):
		input.z -= 1.0
	if Input.is_action_pressed("move_backward"):
		input.z += 1.0
	
	# Left/right
	if Input.is_action_pressed("move_left"):
		input.x -= 1.0
	if Input.is_action_pressed("move_right"):
		input.x += 1.0
	
	# Up/down
	if Input.is_action_pressed("move_up"):
		input.y += 1.0
	if Input.is_action_pressed("move_down"):
		input.y -= 1.0
	
	return input

func _input(event: InputEvent) -> void:
	# Toggle headlight
	if event.is_action_pressed("toggle_light"):
		is_headlight_on = !is_headlight_on
		if headlight:
			headlight.light_energy = 2.0 if is_headlight_on else 0.0
	
	# Toggle camera
	if event.is_action_pressed("toggle_camera"):
		switch_camera()

func switch_camera() -> void:
	if current_camera == cockpit_camera:
		current_camera = external_camera
		external_camera.current = true
		cockpit_camera.current = false
	else:
		current_camera = cockpit_camera
		cockpit_camera.current = true
		external_camera.current = false

func get_telemetry() -> Dictionary:
	return {
		"depth": depth,
		"pressure": pressure,
		"velocity": velocity.length(),
		"heading": rad_to_deg(rotation.y),
		"headlight_on": is_headlight_on,
		"x": global_position.x,
		"y": global_position.y,
		"z": global_position.z
	}
