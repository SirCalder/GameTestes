extends Area3D
class_name Hurtbox

# Reference to the root character/entity that owns this hurtbox
var owner_entity: Node = null

func _init() -> void:
	# Layer 3 (Hurtboxes), Mask 0 (Doesn't scan for anything)
	# 1 << 2 = 4 (Layer 3)
	collision_layer = 4
	collision_mask = 0

func setup(entity: Node, radius: float = 0.6, height: float = 2.0) -> void:
	owner_entity = entity
	
	var shape = CollisionShape3D.new()
	var cap = CapsuleShape3D.new()
	cap.radius = radius
	cap.height = height
	shape.shape = cap
	add_child(shape)

# Called by the WeaponHitbox when struck
func take_hit(damage: float, impulse: Vector3, hit_point: Vector3) -> void:
	if not is_instance_valid(owner_entity): return
	
	# I-Frames check
	if owner_entity.get("is_invincible") == true:
		return
	
	# Apply physics impulse if applicable
	if owner_entity is RigidBody3D:
		owner_entity.apply_central_impulse(impulse)
		
	# Apply damage
	if owner_entity.has_method("take_damage"):
		owner_entity.take_damage(damage)
		
	# Optional visual feedback callback
	if owner_entity.has_method("_on_hurtbox_hit"):
		owner_entity._on_hurtbox_hit(hit_point)
