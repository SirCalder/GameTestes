extends Node
class_name EntityFactory

# The central factory for instantiating dynamic entities with data.

@export var base_agent_scene: PackedScene
@export var base_ship_scene: PackedScene

# Reference to the manager for headless massive rendering
var multimesh_manager: MultiMeshManager

func _ready() -> void:
	# Try to find the MultiMeshManager in the scene
	multimesh_manager = get_tree().get_first_node_in_group("multimesh_manager")

func spawn_agent(data: AgentData, position: Vector3, use_multimesh: bool = false) -> Variant:
	if use_multimesh and multimesh_manager and data.base_mesh:
		# Massive scale mode: Don't spawn a Node, just register in MultiMesh
		var transform = Transform3D(Basis(), position)
		var entity_id = multimesh_manager.register_visual_entity(data.base_mesh, transform)
		return entity_id
		
	if not base_agent_scene:
		push_error("BaseAgent scene not assigned to EntityFactory!")
		return null
		
	# Standard mode: Spawn a CharacterBody3D node
	var unique_data = data.duplicate(true) as AgentData
	var agent_instance = base_agent_scene.instantiate().with_data(unique_data)
	agent_instance.global_position = position
	
	return agent_instance

func spawn_ship(data: ShipData, position: Vector3, use_multimesh: bool = false) -> Variant:
	if use_multimesh and multimesh_manager and data.base_mesh:
		var transform = Transform3D(Basis(), position)
		var entity_id = multimesh_manager.register_visual_entity(data.base_mesh, transform)
		return entity_id
		
	if not base_ship_scene:
		return null
		
	var unique_data = data.duplicate(true) as ShipData
	var ship_instance = base_ship_scene.instantiate().with_data(unique_data)
	ship_instance.global_position = position
	
	return ship_instance
