extends PhysicsCharacter
class_name PlayerFighter

# Player controller for the Physics Combat MVP (V4 - Camera Fix)
# Camera is EXTERNAL to the RigidBody so physics never jitter it.

var punch_cooldown: float = 0.1
var mouse_sensitivity: float = 0.0022

# Combo & Dash
var combo_step: int = 0
var combo_window: float = 0.0
var dash_cooldown: float = 0.0
var is_dashing: bool = false

# Camera (set by PhysicsTestScene after spawn)
var cam_rig: Node3D = null   # External camera rig injected by the scene

# Body smoothing
var _body_target_angle: float = 0.0

func _ready() -> void:
	rpg_agility = 3.0
	rpg_strength = 2.0
	rpg_endurance = 2.0
	load_character_model("res://assets/Pirate_Male.gltf", "res://prop/Sword.obj")
	apply_stats()

func _physics_process(delta: float) -> void:
	if is_dead: return

	if punch_cooldown > 0.0:
		punch_cooldown -= delta
	
	if dash_cooldown > 0.0:
		dash_cooldown -= delta
		
	if combo_window > 0.0:
		combo_window -= delta
		if combo_window <= 0.0:
			combo_step = 0 # Reset combo if we took too long

	# ── Movement relative to camera ────────────────────────────────────
	var input_dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): input_dir.z += 1.0
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): input_dir.x += 1.0

	if input_dir.length_squared() > 0.0 and cam_rig:
		input_dir = input_dir.normalized()
		var move_dir = (cam_rig.global_transform.basis * input_dir)
		move_dir.y = 0.0
		move_towards(move_dir)
		_body_target_angle = atan2(-move_dir.x, -move_dir.z)

	# Smooth body rotation (visual only — physics rotation is locked)
	rotation.y = lerp_angle(rotation.y, _body_target_angle, delta * 9.0)
	
	# Locomotion Animations
	if anim_player and not is_dashing and punch_cooldown <= 0.0:
		var h_vel = Vector2(linear_velocity.x, linear_velocity.z).length()
		# Only override if we're not playing a priority animation like RecieveHit or SwordSlash
		var priority_anims = ["RecieveHit", "SwordSlash", "Death", "Roll"]
		if not anim_player.current_animation in priority_anims or not anim_player.is_playing():
			if h_vel > 1.5:
				if anim_player.current_animation != "Run":
					anim_player.play("Run", 0.2)
			else:
				if anim_player.current_animation != "Idle":
					anim_player.play("Idle", 0.2)

func _unhandled_input(event: InputEvent) -> void:
	if is_dead: return

	# Mouse look — delegated to external cam_rig
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if cam_rig:
			cam_rig.rotate_on_mouse(event.relative)

	var is_attack = false
	var is_grab = false
	
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT: is_attack = true
		elif mb.button_index == MOUSE_BUTTON_RIGHT: is_grab = true
		
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_J: is_attack = true
		elif event.keycode == KEY_K: is_grab = true

	if is_attack and punch_cooldown <= 0.0:
		var fwd = _get_aim_dir()
		_snap_rotation_to_aim(fwd)
		sword_swing(combo_step) # Use combo
		
		punch_cooldown = 0.35
		combo_window = 0.7 # Have 0.7s to click again to chain combo
		
		combo_step += 1
		if combo_step > 1:
			combo_step = 0 # 2-hit combo resets

	elif is_grab:
		var fwd = _get_aim_dir()
		_snap_rotation_to_aim(fwd)
		if is_instance_valid(grabbed_object):
			throw(fwd)
		else:
			grab(fwd)

	# ── DASH / DODGE (I-FRAMES) ──
	if event.is_action_pressed("ui_accept") and dash_cooldown <= 0.0 and not is_dashing:
		_perform_dash()

func _perform_dash() -> void:
	var dash_dir = -global_transform.basis.z.normalized()
	# Dash in the direction of movement if pressing keys
	var input_dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): input_dir.z += 1.0
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
	
	if input_dir.length_squared() > 0.0 and cam_rig:
		var move_dir = (cam_rig.global_transform.basis * input_dir.normalized())
		move_dir.y = 0.0
		dash_dir = move_dir.normalized()
		_snap_rotation_to_aim(dash_dir)
		
	is_dashing = true
	dash_cooldown = 0.8
	
	# I-FRAMES ON
	is_invincible = true
	
	if anim_player and anim_player.has_animation("Roll"):
		anim_player.play("Roll", 0.1)
		anim_player.speed_scale = 1.2
	
	# Massive impulse
	apply_central_impulse(dash_dir * base_move_force * 3.5)
	
	# Animation cancel (allow swinging instantly after dash starts)
	punch_cooldown = 0.0
	
	# Wait for Dash duration
	await get_tree().create_timer(0.35).timeout
	
	# I-FRAMES OFF
	is_dashing = false
	is_invincible = false
	if anim_player:
		anim_player.speed_scale = 1.0

func _snap_rotation_to_aim(fwd: Vector3) -> void:
	if fwd.length_squared() > 0.0:
		var target_yaw = atan2(-fwd.x, -fwd.z)
		rotation.y = target_yaw
		_body_target_angle = target_yaw

func _get_aim_dir() -> Vector3:
	# Calculate current movement input direction
	var input_dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): input_dir.z += 1.0
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
	
	if input_dir.length_squared() > 0.0 and cam_rig:
		# If the player is moving, aim in the direction of movement
		var move_dir = (cam_rig.global_transform.basis * input_dir.normalized())
		move_dir.y = 0
		return move_dir.normalized()
	
	# If standing still, just attack in the direction the character is currently facing
	var base_fwd = -global_transform.basis.z
	base_fwd.y = 0
	return base_fwd.normalized() if base_fwd.length_squared() > 0.0 else Vector3.FORWARD
