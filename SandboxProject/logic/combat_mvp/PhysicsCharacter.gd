extends RigidBody3D
class_name PhysicsCharacter

# Base class for the Physics Combat MVP
# Represents a character built entirely on RigidBody3D mechanics.

# RPG Stats (translates to Physics)
var rpg_strength: float = 1.0     # Affects mass and punch impulse
var rpg_agility: float = 1.0      # Affects movement speed and torque
var rpg_endurance: float = 1.0    # Affects friction and linear_damp

var is_dead: bool = false
var is_invincible: bool = false
var health: float = 100.0

# Base Physics Multipliers
var base_mass: float = 60.0
var base_punch_impulse: float = 800.0
var base_move_force: float = 2000.0
var base_friction: float = 1.0

# Components
var hurtbox: Hurtbox
var weapon_hitbox: WeaponHitbox

# Visuals
var character_model: Node3D
var anim_player: AnimationPlayer
var melee_hitbox: Area3D        # Dedicated Area3D for melee detection
var grabbed_object: Node3D = null
var grab_joint: Generic6DOFJoint3D = null

func _init() -> void:
	add_to_group("hittable")
	# RigidBody Configuration
	axis_lock_angular_x = true # Prevent falling over (João-Bobo)
	axis_lock_angular_z = true
	contact_monitor = true
	max_contacts_reported = 4
	
	# Setup Collision (Capsule)
	var collision = CollisionShape3D.new()
	var cap = CapsuleShape3D.new()
	cap.radius = 0.5
	cap.height = 2.0
	collision.shape = cap
	add_child(collision)
	
	# ── Components ─────────────────────────────────────────
	hurtbox = Hurtbox.new()
	hurtbox.name = "Hurtbox"
	add_child(hurtbox)
	hurtbox.setup(self)

	# We will attach the hitbox directly to the character in front of them
	weapon_hitbox = WeaponHitbox.new()
	weapon_hitbox.name = "WeaponHitbox"
	add_child(weapon_hitbox)
	# Position in front of the character where the sword would hit
	weapon_hitbox.position = Vector3(0, 1.0, -1.0) 
	weapon_hitbox.setup(self, 1.2)
	weapon_hitbox.rpg_strength = rpg_strength

func load_character_model(path: String, weapon_path: String = "") -> void:
	if character_model:
		character_model.queue_free()
		
	var scene = load(path)
	if scene:
		character_model = scene.instantiate()
		character_model.position.y = -1.0
		# Rotate character 180 degrees because Quaternius models face +Z instead of -Z (Godot standard)
		character_model.rotation_degrees.y = 180.0
		add_child(character_model)
		anim_player = character_model.get_node("AnimationPlayer")
		if anim_player:
			# Get standard AnimationPlayer playback
			anim_player.play("Idle")
			
		# Equip Weapon
		if weapon_path != "":
			var skeleton = _find_skeleton(character_model)
			if skeleton:
				var bone_attach = BoneAttachment3D.new()
				bone_attach.bone_name = "Fist.R"
				skeleton.add_child(bone_attach)
				
				var weapon_mesh = load(weapon_path) as ArrayMesh
				if weapon_mesh:
					var weapon_inst = MeshInstance3D.new()
					weapon_inst.mesh = weapon_mesh
					weapon_inst.scale = Vector3(0.15, 0.15, 0.15)
					# If the prop is exported correctly for hand holding, it shouldn't need rotation.
					weapon_inst.rotation_degrees = Vector3(0, 0, 0) 
					bone_attach.add_child(weapon_inst)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var result = _find_skeleton(child)
		if result:
			return result
	return null

func apply_stats() -> void:
	# Translate RPG Stats to Physics (GDD 2.3.2)
	mass = base_mass * (1.0 + (rpg_strength * 0.1))
	
	var phys_mat = PhysicsMaterial.new()
	phys_mat.friction = base_friction * (1.0 + (rpg_endurance * 0.2))
	physics_material_override = phys_mat
	
	linear_damp = 2.0 / (1.0 + (rpg_agility * 0.05)) # Less damp = more slippery/agile

func set_color(color: Color) -> void:
	pass # Deprecated for 3D models

func take_damage(amount: float) -> void:
	if is_dead: return
	health -= amount
	
	# Visual Feedback (Flash red via animation)
	if anim_player and anim_player.has_animation("RecieveHit"):
		anim_player.play("RecieveHit", 0.1) # Blend hit animation
		
	if health <= 0.0:
		die()

func die() -> void:
	is_dead = true
	if anim_player and anim_player.has_animation("Death"):
		anim_player.play("Death")
	# "Ragdoll" death for a capsule is just unlocking the axes so it falls over
	axis_lock_angular_x = false
	axis_lock_angular_z = false
	set_color(Color(0.2, 0.2, 0.2)) # Turn grey

func move_towards(direction: Vector3) -> void:
	if is_dead: return
	direction.y = 0
	if direction.length_squared() > 0:
		direction = direction.normalized()
		# Use force instead of velocity
		var force = direction * base_move_force * (1.0 + (rpg_agility * 0.1))
		apply_central_force(force)
		
		# Rotate visual towards movement (we lock physics rotation, so we just rotate the mesh visually? 
		# No, we can rotate the RigidBody on Y axis using torque or setting rotation)
		var target_angle = atan2(-direction.x, -direction.z)
		# Simple manual Y rotation for responsiveness
		var current_rot = rotation.y
		rotation.y = lerp_angle(current_rot, target_angle, 0.1)

func sword_swing(combo_step: int = 0) -> void:
	if is_dead: return

	if anim_player and anim_player.has_animation("SwordSlash"):
		anim_player.play("SwordSlash", 0.1) # 0.1s blend time
		anim_player.speed_scale = 1.3 + (rpg_agility * 0.1)
		
		# Wait for windup (approx 0.15s)
		await get_tree().create_timer(0.15).timeout
		
		# ── ACTIVATING HITBOX ──
		if not is_dead:
			weapon_hitbox.start_attack()
	
			# Active frames (approx 0.15s)
			await get_tree().create_timer(0.15).timeout
	
			# ── DEACTIVATING HITBOX ──
			weapon_hitbox.end_attack()
			
			# Reset animation speed
			if anim_player:
				anim_player.speed_scale = 1.0

func _on_hurtbox_hit(hit_point: Vector3) -> void:
	_spawn_hit_particles(hit_point)
	
	# Flash red logic handled in take_damage now



func _spawn_hit_particles(pos: Vector3) -> void:
	var particles = GPUParticles3D.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.2) # Golden spark
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.6, 0.1)
	mat.emission_energy_multiplier = 4.0
	
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.1, 0.1, 0.1)
	mesh.material = mat
	particles.draw_pass_1 = mesh
	
	var process_mat = ParticleProcessMaterial.new()
	process_mat.direction = Vector3(0, 1, 0)
	process_mat.spread = 180.0
	process_mat.initial_velocity_min = 4.0
	process_mat.initial_velocity_max = 8.0
	process_mat.scale_curve = load("res://default_env.tres") # placeholder, we just let it shrink or die
	
	particles.process_material = process_mat
	particles.explosiveness = 1.0
	particles.one_shot = true
	particles.amount = 12
	particles.lifetime = 0.4
	
	get_tree().current_scene.add_child(particles)
	particles.global_position = pos
	particles.emitting = true
	
	var timer = get_tree().create_timer(0.5, true, false, true)
	timer.timeout.connect(func(): if is_instance_valid(particles): particles.queue_free())


func punch(dir: Vector3 = Vector3.ZERO) -> void:
	if is_dead: return
	
	var forward = dir
	if forward == Vector3.ZERO:
		forward = -global_transform.basis.z.normalized()
	
	var start = global_position + Vector3(0, 0.5, 0)
	var end = start + (forward * 1.5)
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(start, end)
	query.exclude = [self.get_rid()]
	
	var result = space_state.intersect_ray(query)
	if result:
		var collider = result.collider
		if collider is RigidBody3D:
			# Apply Physics Impulse based on RPG Strength
			var impulse = forward * base_punch_impulse * (1.0 + (rpg_strength * 0.2))
			collider.apply_impulse(impulse, result.position - collider.global_position)
			
			if collider.has_method("take_damage"):
				# Simple damage calc
				var dmg = 10.0 * (1.0 + (rpg_strength * 0.1))
				collider.take_damage(dmg)

func grab(dir: Vector3 = Vector3.ZERO) -> void:
	if is_dead or is_instance_valid(grabbed_object): return
	
	var forward = dir if dir != Vector3.ZERO else -global_transform.basis.z.normalized()
		
	var hit_range = 2.5
	var cone_angle = 0.7 # Tighter cone for grabbing

	for node in get_tree().get_nodes_in_group("hittable"):
		if node == self or not node is RigidBody3D:
			continue
			
		var to_target = node.global_position - global_position
		to_target.y = 0
		if to_target.length() <= hit_range:
			if forward.dot(to_target.normalized()) >= cone_angle:
				grabbed_object = node
				
				grab_joint = Generic6DOFJoint3D.new()
				add_child(grab_joint)
				grab_joint.global_position = global_position + Vector3(0, 1.0, 0) + forward * 1.5
				
				grab_joint.node_a = self.get_path()
				grab_joint.node_b = node.get_path()
				
				for i in range(6):
					grab_joint.set_flag_x(i, true)
					grab_joint.set_flag_y(i, true)
					grab_joint.set_flag_z(i, true)
				break

func throw(dir: Vector3 = Vector3.ZERO) -> void:
	if not is_instance_valid(grabbed_object): return
	
	var forward = dir
	if forward == Vector3.ZERO:
		forward = -global_transform.basis.z.normalized()
	
	if is_instance_valid(grab_joint):
		grab_joint.queue_free()
		grab_joint = null
	
	if grabbed_object is RigidBody3D:
		# Massive throw impulse based on strength
		var impulse = forward * base_punch_impulse * 2.0 * (1.0 + (rpg_strength * 0.3))
		# Add a bit of upward arc
		impulse.y += base_punch_impulse * 0.5
		grabbed_object.apply_central_impulse(impulse)
		
	grabbed_object = null
