extends Camera3D
class_name CombatCamera

# Third-person orbital camera for close-up combat action

# === Follow Target ===
var follow_target_position: Vector3 = Vector3.ZERO
var follow_target_node: Node3D = null # Optional: if tracking a real node

# === Orbit ===
@export var orbit_distance: float = 15.0
@export var orbit_min_distance: float = 5.0
@export var orbit_max_distance: float = 40.0
@export var orbit_sensitivity: float = 0.005
@export var orbit_smoothing: float = 6.0
@export var zoom_speed: float = 2.0

var _orbit_yaw: float = 0.0       # Horizontal angle
var _orbit_pitch: float = -0.5    # Vertical angle (radians, negative = looking down)
var _pitch_min: float = -1.2      # ~-70 degrees
var _pitch_max: float = -0.15     # ~-8 degrees
var _target_distance: float = 15.0

# === Camera Shake ===
var _shake_intensity: float = 0.0
var _shake_decay: float = 5.0
var _shake_offset: Vector3 = Vector3.ZERO

# === Orbital Dragging ===
var _is_orbiting: bool = false

func _ready() -> void:
	_target_distance = orbit_distance
	# Listen for combat events to trigger shake
	if EventBus.has_signal("combat_impact"):
		EventBus.connect("combat_impact", _on_combat_impact)

func _process(delta: float) -> void:
	_update_target_position()
	_apply_orbit(delta)
	_apply_shake(delta)

func _unhandled_input(event: InputEvent) -> void:
	# Right mouse button to orbit
	if event is InputEventMouseButton:
		var mb = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_orbiting = mb.pressed
		# Zoom
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_distance = max(_target_distance - zoom_speed, orbit_min_distance)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_distance = min(_target_distance + zoom_speed, orbit_max_distance)
			
	# Orbit rotation
	if event is InputEventMouseMotion and _is_orbiting:
		var mm = event as InputEventMouseMotion
		_orbit_yaw -= mm.relative.x * orbit_sensitivity
		_orbit_pitch = clamp(
			_orbit_pitch - mm.relative.y * orbit_sensitivity,
			_pitch_min,
			_pitch_max
		)

func _update_target_position() -> void:
	# If we have a real scene node to track, use its position
	if follow_target_node and is_instance_valid(follow_target_node):
		follow_target_position = follow_target_node.global_position
	# Otherwise, follow_target_position is set externally
	# (e.g., from CameraManager reading a headless entity's Blackboard position)

func _apply_orbit(delta: float) -> void:
	# Smoothly interpolate distance
	orbit_distance = lerpf(orbit_distance, _target_distance, orbit_smoothing * delta)
	
	# Calculate desired camera position on a sphere around the target
	var offset = Vector3.ZERO
	offset.x = cos(_orbit_pitch) * sin(_orbit_yaw) * orbit_distance
	offset.y = -sin(_orbit_pitch) * orbit_distance
	offset.z = cos(_orbit_pitch) * cos(_orbit_yaw) * orbit_distance
	
	var desired_pos = follow_target_position + offset
	
	# Smooth follow
	global_position = global_position.lerp(desired_pos, orbit_smoothing * delta)
	
	# Always look at target
	look_at(follow_target_position, Vector3.UP)

func _apply_shake(delta: float) -> void:
	if _shake_intensity > 0.01:
		_shake_offset = Vector3(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * _shake_intensity
		global_position += _shake_offset
		_shake_intensity = lerpf(_shake_intensity, 0.0, _shake_decay * delta)
	else:
		_shake_intensity = 0.0

# === Public API ===

func trigger_shake(intensity: float = 0.5) -> void:
	_shake_intensity = intensity

func set_follow_target(pos: Vector3) -> void:
	follow_target_position = pos
	follow_target_node = null

func set_follow_node(node: Node3D) -> void:
	follow_target_node = node

func _on_combat_impact() -> void:
	trigger_shake(0.3)
