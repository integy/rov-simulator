extends Control

## ROV Telemetry UI
## Displays depth, pressure, velocity, and other sensor data

@onready var depth_label: Label = $Panel/VBoxContainer/DepthValue
@onready var pressure_label: Label = $Panel/VBoxContainer/PressureValue
@onready var velocity_label: Label = $Panel/VBoxContainer/VelocityValue
@onready var heading_label: Label = $Panel/VBoxContainer/HeadingValue
@onready var position_label: Label = $Panel/VBoxContainer/PositionValue
@onready var headlight_label: Label = $Panel/VBoxContainer/HeadlightValue

var rov: Node3D

func _ready() -> void:
	# Find ROV in scene
	await get_tree().create_timer(0.5).timeout
	rov = get_tree().get_first_node_in_group("rov")

func _process(_delta: float) -> void:
	if rov and rov.has_method("get_telemetry"):
		var telemetry = rov.get_telemetry()
		update_display(telemetry)

func update_display(data: Dictionary) -> void:
	if depth_label:
		var depth_m = data.get("depth", 0.0)
		depth_label.text = "%.1f m" % depth_m
	
	if pressure_label:
		var pres = data.get("pressure", 1.0)
		pressure_label.text = "%.2f atm" % pres
	
	if velocity_label:
		var vel = data.get("velocity", 0.0)
		velocity_label.text = "%.1f m/s" % vel
	
	if heading_label:
		var head = data.get("heading", 0.0)
		# Normalize to 0-360
		head = fmod(head + 360.0, 360.0)
		heading_label.text = "%.0f°" % head
	
	if position_label:
		var x = data.get("x", 0.0)
		var y = data.get("y", 0.0)
		var z = data.get("z", 0.0)
		position_label.text = "(%.1f, %.1f, %.1f)" % [x, y, z]
	
	if headlight_label:
		var on = data.get("headlight_on", true)
		headlight_label.text = "ON" if on else "OFF"
		headlight_label.modulate = Color.GREEN if on else Color.RED
