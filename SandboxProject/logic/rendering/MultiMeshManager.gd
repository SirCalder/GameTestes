extends Node
class_name MultiMeshManager

# Central manager that holds all InstanceGroups.

var groups: Dictionary = {} # Maps Mesh resource path to InstanceGroup

# Global ID counter for purely headless entities
var _next_headless_id: int = 0

func get_or_create_group(mesh_resource: Mesh) -> InstanceGroup:
	if not mesh_resource:
		push_error("Cannot create InstanceGroup with null Mesh!")
		return null
		
	# Use the resource path or resource ID as key
	var key = mesh_resource.resource_path
	if key == "":
		key = str(mesh_resource.get_instance_id())
		
	if groups.has(key):
		return groups[key]
		
	var new_group = InstanceGroup.new(mesh_resource)
	add_child(new_group)
	groups[key] = new_group
	return new_group

func register_visual_entity(mesh: Mesh, transform: Transform3D) -> int:
	var group = get_or_create_group(mesh)
	if not group:
		return -1
		
	_next_headless_id += 1
	var entity_id = _next_headless_id
	
	group.add_entity(entity_id, transform)
	return entity_id

func update_visual_entity(mesh_key: String, entity_id: int, transform: Transform3D) -> void:
	if groups.has(mesh_key):
		groups[mesh_key].update_entity_transform(entity_id, transform)

func remove_visual_entity(mesh_key: String, entity_id: int) -> void:
	if groups.has(mesh_key):
		groups[mesh_key].remove_entity(entity_id)
