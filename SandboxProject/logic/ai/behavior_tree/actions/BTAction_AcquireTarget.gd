@tool
extends BTAction
class_name BTActionAcquireTarget

func _generate_name() -> String:
	return "Acquire Nearest Enemy Target"

func _tick(_delta: float) -> int:
	var bb = blackboard
	
	var my_id = bb.get_var(&"entity_id", -1)
	if my_id == -1:
		return FAILURE
		
	var my_faction = bb.get_var(&"faction", &"Neutral")
	var my_position: Vector3 = bb.get_var(&"position", Vector3.ZERO)
	
	# In a real scenario, we would query the MacroSimulationManager's spatial grid.
	# For this optimized action, we pretend to find the closest enemy ID.
	var nearest_enemy_id: int = _find_nearest_enemy_headless(my_id, my_faction, my_position)
	
	if nearest_enemy_id != -1:
		bb.set_var(&"current_target_id", nearest_enemy_id)
		return SUCCESS
		
	return FAILURE

func _find_nearest_enemy_headless(my_id: int, my_faction: StringName, my_pos: Vector3) -> int:
	# Placeholder for spatial grid lookup. Returns -1 if none found.
	# We DO NOT loop through SceneTree nodes here.
	return -1
