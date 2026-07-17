extends PhysicsCharacter
class_name EnemyFighter

func _init() -> void:
	super()
	add_to_group("hittable")

# AI Enemy for the Physics Combat MVP (V3)
# Has proper states: IDLE → PATROL → CHASE → STRAFE → ATTACK → STAGGER

enum State { IDLE, PATROL, CHASE, STRAFE, ATTACK, STAGGER }

var target: Node3D = null
var current_state: State = State.IDLE

var _state_timer: float = 0.0
var punch_cooldown: float = 0.0
var _strafe_dir: float = 1.0       # 1 = clockwise, -1 = counter
var _strafe_timer: float = 0.0
var _patrol_target: Vector3 = Vector3.ZERO
var _stagger_duration: float = 0.0

# Configurable per-enemy personality
var chase_range: float = 12.0    # Distance to start chasing
var attack_range: float = 2.2    # Distance to start swinging
var strafe_chance: float = 0.5   # Probability to strafe before attacking
var is_pacifist: bool = true     # Disable attacks for testing

func _ready() -> void:
	load_character_model("res://assets/Zombie_Male.gltf", "res://prop/Axe_small.obj")
	_pick_patrol_target()
	_change_state(State.PATROL)

func _change_state(new_state: State) -> void:
	current_state = new_state
	match new_state:
		State.IDLE:    _state_timer = randf_range(1.0, 3.0)
		State.PATROL:  _state_timer = randf_range(3.0, 7.0); _pick_patrol_target()
		State.CHASE:   _state_timer = randf_range(4.0, 8.0)
		State.STRAFE:
			_state_timer = randf_range(0.8, 1.8)
			_strafe_dir = 1.0 if randf() > 0.5 else -1.0
			_strafe_timer = _state_timer
		State.ATTACK:  _state_timer = 0.6
		State.STAGGER: _state_timer = _stagger_duration

func _pick_patrol_target() -> void:
	# Random point on the arena floor
	_patrol_target = Vector3(randf_range(-7.0, 7.0), global_position.y, randf_range(-7.0, 7.0))

func _physics_process(delta: float) -> void:
	if is_dead: return

	if punch_cooldown > 0.0: punch_cooldown -= delta
	_state_timer -= delta

	# ── Find player lazily ──────────────────────────────────
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player")
		
	# ── Locomotion Animations ───────────────────────────────
	if anim_player and current_state != State.ATTACK and current_state != State.STAGGER:
		var h_vel = Vector2(linear_velocity.x, linear_velocity.z).length()
		# Only override if we're not playing a priority animation
		var priority_anims = ["RecieveHit", "SwordSlash", "Death", "Punch"]
		if not anim_player.current_animation in priority_anims or not anim_player.is_playing():
			if h_vel > 0.5: # Enemies move slower when patrolling
				if current_state == State.CHASE and h_vel > 1.5:
					if anim_player.current_animation != "Run":
						anim_player.play("Run", 0.2)
				else:
					if anim_player.current_animation != "Walk":
						anim_player.play("Walk", 0.2)
			else:
				if anim_player.current_animation != "Idle":
					anim_player.play("Idle", 0.2)

	var dist_to_player := INF
	if is_instance_valid(target) and not target.is_dead:
		dist_to_player = global_position.distance_to(target.global_position)
	else:
		target = null

	# ── State Machine ───────────────────────────────────────
	match current_state:
		State.IDLE:
			if _state_timer <= 0.0:
				_change_state(State.PATROL)
			if dist_to_player < chase_range:
				_change_state(State.CHASE)

		State.PATROL:
			_move_to(_patrol_target)
			if global_position.distance_to(_patrol_target) < 1.5 or _state_timer <= 0.0:
				_change_state(State.IDLE)
			if dist_to_player < chase_range:
				_change_state(State.CHASE)

		State.CHASE:
			if dist_to_player < attack_range:
				if is_pacifist:
					_change_state(State.STRAFE) # Just circle around instead of attacking
				else:
					if randf() < strafe_chance:
						_change_state(State.STRAFE)
					else:
						_change_state(State.ATTACK)
			elif _state_timer <= 0.0 and dist_to_player > chase_range * 1.5:
				_change_state(State.PATROL)
			elif is_instance_valid(target):
				_move_to(target.global_position)

		State.STRAFE:
			# Circle around the player while closing in
			if is_instance_valid(target):
				var to_target = target.global_position - global_position
				var right = to_target.cross(Vector3.UP).normalized()
				var strafe_vec = right * _strafe_dir + to_target.normalized() * 0.3
				move_towards(strafe_vec)
				# Face target while strafing
				var angle = atan2(-to_target.x, -to_target.z)
				rotation.y = lerp_angle(rotation.y, angle, 0.15)
			
			if _state_timer <= 0.0:
				if is_pacifist:
					_change_state(State.PATROL) # Stop circling eventually
				else:
					_change_state(State.ATTACK)
			if dist_to_player > attack_range * 2.5:
				_change_state(State.CHASE)

		State.ATTACK:
			if _state_timer <= 0.0:
				if punch_cooldown <= 0.0 and dist_to_player < attack_range * 1.5:
					_do_punch()
				_change_state(State.CHASE)

		State.STAGGER:
			# Can't do anything while staggered
			if _state_timer <= 0.0:
				_change_state(State.CHASE)

func _move_to(target_pos: Vector3) -> void:
	var dir = target_pos - global_position
	dir.y = 0
	if dir.length_squared() > 0.5:
		move_towards(dir)
		var angle = atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, angle, 0.12)

func _do_punch() -> void:
	# Face player before punching
	if is_instance_valid(target):
		var to_target = (target.global_position - global_position).normalized()
		var target_yaw = atan2(-to_target.x, -to_target.z)
		rotation.y = target_yaw
		
	sword_swing(0)

	# Visual punch telegraph: scale pulse
	var original_scale = scale
	scale = original_scale * 1.2
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(self): scale = original_scale
	)
	punch_cooldown = 1.5 / (1.0 + (rpg_agility * 0.08))

# Override take_damage so getting hit can trigger stagger
func _on_hit_received(amount: float) -> void:
	# Big hits stagger the enemy
	if amount > 15.0 and current_state != State.STAGGER:
		_stagger_duration = clamp(amount / 30.0, 0.3, 1.2)
		_change_state(State.STAGGER)
