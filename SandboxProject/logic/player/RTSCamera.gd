extends Camera3D
class_name RTSCamera

# === Movement ===
@export var pan_speed: float = 30.0
@export var pan_acceleration: float = 8.0
@export var edge_scroll_margin: int = 20
@export var edge_scroll_enabled: bool = true

# === Zoom ===
@export var zoom_speed: float = 5.0
@export var zoom_min: float = 10.0
@export var zoom_max: float = 120.0
@export var zoom_smoothing: float = 6.0

# === Rotation ===
@export var rotation_speed: float = 0.005

# === Internal State ===
var _target_position: Vector3 = Vector3.ZERO
var _target_zoom: float = 40.0
var _current_velocity: Vector3 = Vector3.ZERO
var _is_rotating: bool = false
var _rotation_start_mouse: Vector2 = Vector2.ZERO

func _ready() -> void:
	# Start looking down at 60 degrees
	rotation_degrees = Vector3(-60, 0, 0)
	position = Vector3(0, _target_zoom, 0)
	_target_position = position
	_target_position.y = 0.0

func _process(delta: float) -> void:
	_handle_keyboard_pan(delta)
	_handle_edge_scroll(delta)
	_apply_movement(delta)
	_apply_zoom(delta)

func _unhandled_input(event: InputEvent) -> void:
	# Zoom with scroll wheel
	if event is InputEventMouseButton:
		var mb = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_zoom = max(_target_zoom - zoom_speed, zoom_min)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_zoom = min(_target_zoom + zoom_speed, zoom_max)
		# Middle mouse for rotation
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_is_rotating = mb.pressed
			_rotation_start_mouse = mb.position
			
	# Rotation drag
	if event is InputEventMouseMotion and _is_rotating:
		var mm = event as InputEventMouseMotion
		rotate_y(-mm.relative.x * rotation_speed)

func _handle_keyboard_pan(_delta: float) -> void:
	var direction = Vector3.ZERO
	
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		direction -= transform.basis.z
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		direction += transform.basis.z
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		direction -= transform.basis.x
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		direction += transform.basis.x
		
	# Flatten to horizontal plane
	direction.y = 0.0
	if direction.length_squared() > 0:
		direction = direction.normalized()
		
	_target_position += direction * pan_speed * _delta

func _handle_edge_scroll(_delta: float) -> void:
	if not edge_scroll_enabled:
		return
		
	var viewport = get_viewport()
	if not viewport:
		return
		
	var mouse_pos = viewport.get_mouse_position()
	var screen_size = viewport.get_visible_rect().size
	var direction = Vector3.ZERO
	
	if mouse_pos.x < edge_scroll_margin:
		direction -= transform.basis.x
	elif mouse_pos.x > screen_size.x - edge_scroll_margin:
		direction += transform.basis.x
		
	if mouse_pos.y < edge_scroll_margin:
		direction -= transform.basis.z
	elif mouse_pos.y > screen_size.y - edge_scroll_margin:
		direction += transform.basis.z
		
	direction.y = 0.0
	if direction.length_squared() > 0:
		direction = direction.normalized()
		
	_target_position += direction * pan_speed * 0.7 * _delta

func _apply_movement(delta: float) -> void:
	var target = Vector3(_target_position.x, position.y, _target_position.z)
	position = position.lerp(target, pan_acceleration * delta)

func _apply_zoom(delta: float) -> void:
	# Smooth zoom by interpolating the Y position
	var target_y = _target_zoom
	position.y = lerpf(position.y, target_y, zoom_smoothing * delta)
