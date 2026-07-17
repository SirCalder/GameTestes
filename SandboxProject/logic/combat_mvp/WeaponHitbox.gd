extends ShapeCast3D
class_name WeaponHitbox

# Configuration
var damage: float = 15.0
var base_knockback: float = 800.0
var hitstop_duration: float = 0.05
var active: bool = false
var owner_entity: Node = null
var rpg_strength: float = 1.0

# Keep track of who we hit during a single swing
var _targets_hit: Array[Area3D] = []

func _init() -> void:
	# Scan for Hurtboxes (Layer 3)
	collision_mask = 4 
	enabled = false
	collide_with_areas = true
	collide_with_bodies = false
	max_results = 8

func setup(owner: Node, radius: float = 1.2) -> void:
	owner_entity = owner
	
	var sphere = SphereShape3D.new()
	sphere.radius = radius
	shape = sphere
	# Sweep slightly forward over the frame to prevent ghosts
	target_position = Vector3(0, 0, -1.0) 

func start_attack() -> void:
	_targets_hit.clear()
	enabled = true
	active = true

func end_attack() -> void:
	enabled = false
	active = false
	_targets_hit.clear()

func _physics_process(_delta: float) -> void:
	if not active: return
	
	# Force an immediate check right now
	force_shapecast_update()
	
	if is_colliding():
		var hit_something = false
		for i in range(get_collision_count()):
			var area = get_collider(i)
			if area is Hurtbox and not _targets_hit.has(area):
				# Don't hit ourselves
				if area.owner_entity == owner_entity: continue
				
				_targets_hit.append(area)
				
				# Calculate impulse direction (forward + slightly up)
				var forward = -global_transform.basis.z.normalized()
				var impulse = (forward + Vector3.UP * 0.4).normalized() * base_knockback * (1.0 + rpg_strength * 0.2)
				var final_damage = damage * (1.0 + rpg_strength * 0.12)
				
				# Deliver hit
				var hit_point = get_collision_point(i)
				area.take_hit(final_damage, impulse, hit_point)
				hit_something = true
				
		if hit_something:
			_apply_hitstop()

func _apply_hitstop() -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(hitstop_duration, true, false, true).timeout
	Engine.time_scale = 1.0
