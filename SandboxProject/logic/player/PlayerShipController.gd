extends Node
class_name PlayerShipController

# PlayerShipController.gd
# Reads human inputs and writes to the player's Blackboard,
# replacing the LimboAI behavior tree for the player entity.

var player_entity_id: int = -1
var _bb: Blackboard  # Direct reference to the player's Blackboard

# Firing state
var _fire_cooldown_port: float = 0.0
var _fire_cooldown_starboard: float = 0.0

# Special ability
var _special_active: bool = false
var _special_timer: float = 0.0

func setup(entity_id: int, blackboard: Blackboard) -> void:
	player_entity_id = entity_id
	_bb = blackboard
	_bb.set_var(&"is_player", true)
	_bb.set_var(&"current_activity", &"player_controlled")
	print("PlayerShipController: Controlling entity #", entity_id)

func _process(delta: float) -> void:
	if not _bb:
		return
	if _bb.get_var(&"is_dead", false):
		return

	_handle_movement(delta)
	_handle_firing(delta)
	_handle_special(delta)
	_update_camera()

# ─── Movement ─────────────────────────────────────────────

func _handle_movement(delta: float) -> void:
	var pos: Vector3 = _bb.get_var(&"position", Vector3.ZERO)
	var vel: Vector3 = _bb.get_var(&"velocity", Vector3.ZERO)
	var forward: Vector3 = _bb.get_var(&"forward_dir", Vector3.FORWARD)
	var current_yaw: float = _bb.get_var(&"yaw", 0.0)

	var max_speed: float = _bb.get_var(&"max_speed", 12.0)
	var accel: float = _bb.get_var(&"acceleration", 5.0)
	var decel: float = _bb.get_var(&"deceleration", 7.0)
	var turn_rate: float = _bb.get_var(&"turn_rate", 1.5)

	# Steering (A/D)
	var steer_input = 0.0
	if Input.is_key_pressed(KEY_A):
		steer_input += 1.0
	if Input.is_key_pressed(KEY_D):
		steer_input -= 1.0

	current_yaw += steer_input * turn_rate * delta
	_bb.set_var(&"yaw", current_yaw)

	# Recalculate forward direction from yaw
	forward = Vector3(sin(current_yaw), 0.0, cos(current_yaw))
	_bb.set_var(&"forward_dir", forward)

	# Throttle (W/S)
	var speed = vel.length()
	if Input.is_key_pressed(KEY_W):
		speed = minf(speed + accel * delta, max_speed)
	elif Input.is_key_pressed(KEY_S):
		speed = maxf(speed - decel * delta, 0.0)
	else:
		# Natural drag
		speed = maxf(speed - decel * 0.3 * delta, 0.0)

	vel = forward * speed
	pos += vel * delta

	_bb.set_var(&"velocity", vel)
	_bb.set_var(&"position", pos)

# ─── Firing ───────────────────────────────────────────────

func _handle_firing(delta: float) -> void:
	_fire_cooldown_port = maxf(_fire_cooldown_port - delta, 0.0)
	_fire_cooldown_starboard = maxf(_fire_cooldown_starboard - delta, 0.0)
	_bb.set_var(&"cooldown_port_current", _fire_cooldown_port)
	_bb.set_var(&"cooldown_starboard_current", _fire_cooldown_starboard)

func _unhandled_input(event: InputEvent) -> void:
	if not _bb or _bb.get_var(&"is_dead", false):
		return

	if event is InputEventMouseButton and event.pressed:
		var mb = event as InputEventMouseButton

		# Left click = fire towards mouse
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_fire_towards_mouse()

		# Space = broadside (both sides)
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event as InputEventKey
		if key.keycode == KEY_SPACE:
			_fire_broadside()
		elif key.keycode == KEY_Q:
			_activate_special()

func _fire_towards_mouse() -> void:
	var pos: Vector3 = _bb.get_var(&"position", Vector3.ZERO)
	var forward: Vector3 = _bb.get_var(&"forward_dir", Vector3.FORWARD)

	# Determine which side the mouse cursor is on
	var mouse_world = _get_mouse_world_pos()
	if mouse_world == Vector3.ZERO:
		return

	var to_target = (mouse_world - pos).normalized()
	var cross_y = forward.cross(to_target).y

	if cross_y < 0:
		_fire_side(&"port", to_target)
	else:
		_fire_side(&"starboard", to_target)

func _fire_broadside() -> void:
	var forward: Vector3 = _bb.get_var(&"forward_dir", Vector3.FORWARD)
	var port_dir = Vector3(forward.z, 0, -forward.x)  # Left perpendicular
	var starboard_dir = Vector3(-forward.z, 0, forward.x)  # Right perpendicular

	_fire_side(&"port", port_dir)
	_fire_side(&"starboard", starboard_dir)

func _fire_side(side: StringName, direction: Vector3) -> void:
	var weapon: WeaponData
	var ammo_key: StringName
	var cooldown_ref: float

	if side == &"port":
		weapon = _bb.get_var(&"equipped_weapon_port", null)
		ammo_key = &"ammo_count_port"
		cooldown_ref = _fire_cooldown_port
	else:
		weapon = _bb.get_var(&"equipped_weapon_starboard", null)
		ammo_key = &"ammo_count_starboard"
		cooldown_ref = _fire_cooldown_starboard

	if not weapon:
		return
	if cooldown_ref > 0.0:
		return

	var ammo: int = _bb.get_var(ammo_key, 0)
	if ammo <= 0:
		print("PlayerShipController: No ammo on ", side, " side!")
		return

	var pos: Vector3 = _bb.get_var(&"position", Vector3.ZERO)
	CombatManager.fire_projectile(player_entity_id, pos, direction, weapon)

	_bb.set_var(ammo_key, ammo - 1)
	if side == &"port":
		_fire_cooldown_port = weapon.fire_rate
		_bb.set_var(&"cooldown_port_max", weapon.fire_rate)
	else:
		_fire_cooldown_starboard = weapon.fire_rate
		_bb.set_var(&"cooldown_starboard_max", weapon.fire_rate)

	EventBus.player_fired_weapon.emit(side, weapon)

# ─── Special Ability ──────────────────────────────────────

func _activate_special() -> void:
	var special_type: StringName = _bb.get_var(&"special_type", &"none")
	if special_type == &"none":
		return

	var cd: float = _bb.get_var(&"special_cooldown_current", 0.0)
	if cd > 0.0:
		print("PlayerShipController: Special on cooldown (", snapped(cd, 0.1), "s)")
		return

	var effect = _bb.get_var(&"special_effect_value", 0.0)
	var duration = _bb.get_var(&"special_duration", 0.0)
	var cd_max = _bb.get_var(&"special_cooldown_max", 30.0)

	match special_type:
		&"repair":
			_special_active = true
			_special_timer = duration
			print("PlayerShipController: REPAIR active for ", duration, "s (+", effect, " HP/s)")
		&"ram":
			_bb.set_var(&"ram_active", true)
			print("PlayerShipController: RAM mode active!")
		&"smoke_screen":
			_bb.set_var(&"smoke_active", true)
			_special_active = true
			_special_timer = duration
			print("PlayerShipController: SMOKE SCREEN deployed!")
		&"grape_shot":
			# Next shot deals extra crew damage
			_bb.set_var(&"grape_shot_loaded", true)
			print("PlayerShipController: GRAPE SHOT loaded!")

	_bb.set_var(&"special_cooldown_current", cd_max)
	EventBus.player_special_activated.emit(special_type)

func _handle_special(delta: float) -> void:
	# Tick cooldown
	var cd: float = _bb.get_var(&"special_cooldown_current", 0.0)
	if cd > 0.0:
		_bb.set_var(&"special_cooldown_current", maxf(cd - delta, 0.0))

	# Tick active effects
	if _special_active:
		_special_timer -= delta
		var special_type: StringName = _bb.get_var(&"special_type", &"none")

		if special_type == &"repair":
			var hp = _bb.get_var(&"current_health", 0.0)
			var max_hp = _bb.get_var(&"max_health", 500.0)
			var repair_rate = _bb.get_var(&"special_effect_value", 10.0)
			_bb.set_var(&"current_health", minf(hp + repair_rate * delta, max_hp))

		if _special_timer <= 0.0:
			_special_active = false
			_bb.set_var(&"smoke_active", false)
			_bb.set_var(&"ram_active", false)

# ─── Helpers ──────────────────────────────────────────────

func _get_mouse_world_pos() -> Vector3:
	var camera = get_viewport().get_camera_3d()
	if not camera:
		return Vector3.ZERO
	var mouse_pos = get_viewport().get_mouse_position()
	var from = camera.project_ray_origin(mouse_pos)
	var dir = camera.project_ray_normal(mouse_pos)
	# Intersect with Y=0 plane (sea level)
	if dir.y != 0:
		var t = -from.y / dir.y
		if t > 0:
			return from + dir * t
	return Vector3.ZERO

func _update_camera() -> void:
	# Push our position to the CombatCamera every frame (if it exists)
	if CameraManager and CameraManager.combat_camera:
		var pos = _bb.get_var(&"position", Vector3.ZERO)
		CameraManager.combat_camera.follow_target_position = pos
