extends Node
class_name PhysicsServerManager

# Headless Physics System: Creates RIDs directly in the PhysicsServer3D
# avoiding the massive overhead of CharacterBody3D nodes.

var active_bodies: Dictionary = {} # Maps entity_id to body RID
var active_shapes: Dictionary = {} # Maps entity_id to shape RID

func _exit_tree() -> void:
	# Cleanup memory when destroyed
	for entity_id in active_bodies:
		_cleanup_entity(entity_id)

func create_headless_agent(entity_id: int, transform: Transform3D, radius: float = 0.5, height: float = 2.0) -> void:
	# 1. Create the shape (Capsule for Agents)
	var shape_rid = PhysicsServer3D.capsule_shape_create()
	PhysicsServer3D.shape_set_data(shape_rid, {"radius": radius, "height": height})
	
	# 2. Create the physical body (Kinematic for character-like movement)
	var body_rid = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body_rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
	PhysicsServer3D.body_add_shape(body_rid, shape_rid)
	
	# 3. Add to the default physics space
	var space = get_tree().root.get_world_3d().space
	PhysicsServer3D.body_set_space(body_rid, space)
	
	# 4. Set initial position
	PhysicsServer3D.body_set_state(body_rid, PhysicsServer3D.BODY_STATE_TRANSFORM, transform)
	
	active_bodies[entity_id] = body_rid
	active_shapes[entity_id] = shape_rid

func update_agent_transform(entity_id: int, new_transform: Transform3D) -> void:
	if active_bodies.has(entity_id):
		PhysicsServer3D.body_set_state(active_bodies[entity_id], PhysicsServer3D.BODY_STATE_TRANSFORM, new_transform)

func _cleanup_entity(entity_id: int) -> void:
	if active_bodies.has(entity_id):
		var body_rid = active_bodies[entity_id]
		PhysicsServer3D.free_rid(body_rid)
		active_bodies.erase(entity_id)
		
	if active_shapes.has(entity_id):
		var shape_rid = active_shapes[entity_id]
		PhysicsServer3D.free_rid(shape_rid)
		active_shapes.erase(entity_id)

func remove_headless_agent(entity_id: int) -> void:
	_cleanup_entity(entity_id)
