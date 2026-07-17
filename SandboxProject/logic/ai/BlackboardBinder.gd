extends RefCounted
class_name BlackboardBinder

# Utility to inject data from Godot Resources (AgentData) into LimboAI Blackboards.
# Designed for headless AI instances where the Blackboard is stored in a Dictionary.

static func create_and_bind_for_agent(agent_data: AgentData, entity_id: int) -> Blackboard:
	var bb = Blackboard.new()
	
	# Core statistics
	bb.set_var(&"entity_id", entity_id)
	bb.set_var(&"agent_name", agent_data.agent_name)
	bb.set_var(&"max_health", agent_data.max_health)
	bb.set_var(&"current_health", agent_data.max_health)
	bb.set_var(&"move_speed", agent_data.move_speed)
	bb.set_var(&"faction", agent_data.faction)
	
	# Dynamic runtime variables used by actions
	bb.set_var(&"current_target_id", -1)
	bb.set_var(&"movement_target", Vector3.ZERO)
	
	# Inject personality traits from the resource's Dictionary
	var traits = agent_data.personality_traits
	for trait_key in traits.keys():
		# e.g., "bravery": 0.5 becomes &"trait_bravery" in the blackboard
		var safe_key = StringName("trait_" + str(trait_key))
		bb.set_var(safe_key, traits[trait_key])
		
	# Setup a specific derived variable, e.g., flee_threshold based on bravery
	var bravery = traits.get("bravery", 0.5)
	# Braver agents flee at lower health (e.g., bravery 0.9 = flee at 10% health)
	var flee_threshold = agent_data.max_health * (1.0 - bravery) 
	bb.set_var(&"flee_threshold", flee_threshold)
	
	return bb
