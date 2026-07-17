extends MultiMeshInstance3D
class_name InstanceGroup

# This class manages a single MultiMesh for a specific Mesh type.

var max_instances: int = 10000
var current_instance_count: int = 0
var active_entities: Dictionary = {} # Maps Entity ID to MultiMesh Instance Index

func _init(mesh_resource: Mesh, max_count: int = 10000) -> void:
	self.max_instances = max_count
	
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true # Needed for shader animation states
	multimesh.instance_count = max_instances
	multimesh.visible_instance_count = 0
	multimesh.mesh = mesh_resource

func add_entity(entity_id: int, initial_transform: Transform3D, color: Color = Color.WHITE) -> bool:
	if current_instance_count >= max_instances:
		push_error("InstanceGroup reached max capacity!")
		return false
		
	var idx = current_instance_count
	active_entities[entity_id] = idx
	
	multimesh.set_instance_transform(idx, initial_transform)
	multimesh.set_instance_color(idx, color)
	
	# Default custom data (e.g. random seed for the shader)
	multimesh.set_instance_custom_data(idx, Color(randf(), 0.0, 0.0, 0.0))
	
	current_instance_count += 1
	multimesh.visible_instance_count = current_instance_count
	return true

func update_entity_transform(entity_id: int, new_transform: Transform3D) -> void:
	if active_entities.has(entity_id):
		var idx = active_entities[entity_id]
		multimesh.set_instance_transform(idx, new_transform)

func remove_entity(entity_id: int) -> void:
	if not active_entities.has(entity_id):
		return
		
	var idx_to_remove = active_entities[entity_id]
	current_instance_count -= 1
	
	if idx_to_remove < current_instance_count:
		# Swap with the last active instance to keep the array packed
		var last_entity_id = active_entities.find_key(current_instance_count)
		
		var last_transform = multimesh.get_instance_transform(current_instance_count)
		var last_color = multimesh.get_instance_color(current_instance_count)
		var last_custom = multimesh.get_instance_custom_data(current_instance_count)
		
		multimesh.set_instance_transform(idx_to_remove, last_transform)
		multimesh.set_instance_color(idx_to_remove, last_color)
		multimesh.set_instance_custom_data(idx_to_remove, last_custom)
		
		active_entities[last_entity_id] = idx_to_remove
	
	active_entities.erase(entity_id)
	multimesh.visible_instance_count = current_instance_count
