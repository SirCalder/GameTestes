extends Node3D
class_name ThirdPersonCamera

# ThirdPersonCamera.gd
# An external camera rig that follows a target smoothly.
# Must live in the scene ROOT — never as child of a physics body.

@export var follow_target: Node3D = null

var camera: Camera3D
var spring_arm: SpringArm3D

# Settings
const FOLLOW_SPEED:   float = 14.0   # How fast the rig catches up to player
const YAW_SPEED:      float = 1.0    # Mouse yaw multiplier
const PITCH_SPEED:    float = 1.0    # Mouse pitch multiplier
const PITCH_MIN:      float = -0.7   # Look down limit (radians)
const PITCH_MAX:      float = 0.55   # Look up limit (radians)
const CAM_DISTANCE:   float = 4.5    # Spring arm length
const CAM_HEIGHT:     float = 1.3    # Pivot height above target feet
const SHOULDER_X:     float = 0.5    # Right shoulder offset

# Internal
var _yaw:   float = 0.0
var _pitch: float = -0.18            # Slight downward default
var _pitch_node: Node3D              # Separate node for pitch so yaw & pitch don't fight

func _ready() -> void:
	set_process_input(true)

	# ── Pitch node (child) ────────────────────────────────────
	_pitch_node = Node3D.new()
	_pitch_node.name = "PitchNode"
	add_child(_pitch_node)

	# ── SpringArm on the pitch node ───────────────────────────
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm"
	spring_arm.spring_length = CAM_DISTANCE
	spring_arm.margin = 0.25
	var col_shape = SphereShape3D.new()
	col_shape.radius = 0.25
	spring_arm.shape = col_shape
	# Offset to right shoulder so player body doesn't fully block the view
	spring_arm.position.x = SHOULDER_X
	_pitch_node.add_child(spring_arm)

	# ── Camera at the end of the spring arm ──────────────────
	camera = Camera3D.new()
	camera.name = "Camera"
	# FOV boost for action feel
	camera.fov = 72.0
	spring_arm.add_child(camera)
	# SpringArm extends in -Z of its parent, camera looks forward (+Z of the arm's end)
	# In Godot SpringArm3D, children are placed at the tip. Camera needs to face forward.

func _physics_process(delta: float) -> void:
	if not is_instance_valid(follow_target): return

	# ── Smoothly follow target position ──────────────────────
	var target_pos = follow_target.global_position + Vector3(0, CAM_HEIGHT, 0)
	global_position = global_position.lerp(target_pos, delta * FOLLOW_SPEED)

	# ── Apply yaw (Y rotation on THIS node) ──────────────────
	rotation.y = _yaw

	# ── Apply pitch (X rotation on pitch child) ───────────────
	_pitch_node.rotation.x = _pitch

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		_yaw  -= event.relative.x * 0.0022
		_pitch -= event.relative.y * 0.0022
		_pitch = clamp(_pitch, PITCH_MIN, PITCH_MAX)

func rotate_on_mouse(mouse_relative: Vector2) -> void:
	_yaw  -= mouse_relative.x * 0.0022
	_pitch -= mouse_relative.y * 0.0022
	_pitch = clamp(_pitch, PITCH_MIN, PITCH_MAX)

func get_aim_direction() -> Vector3:
	# Returns the true world-space forward the camera is looking at
	if is_instance_valid(camera):
		return -camera.global_transform.basis.z
	return Vector3.FORWARD
