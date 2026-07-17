@tool
extends BTAction
class_name BTActionSetMovementTarget

func _generate_name() -> String:
	return "Set Flocking Target to Enemy"

func _tick(_delta: float) -> int:
	var bb = blackboard
	
	var target_id = bb.get_var(&"current_target_id", -1)
	if target_id == -1:
		return FAILURE
		
	# Assume MacroSimulationManager has a global dictionary of positions
	var target_pos: Vector3 = _get_headless_position(target_id)
	
	# Instead of calling move_and_slide(), we just write to the blackboard.
	# The FlockingSystem background thread will read this and apply the forces.
	bb.set_var(&"movement_target", target_pos)
	
	return SUCCESS

func _get_headless_position(entity_id: int) -> Vector3:
	# Placeholder: query the global simulation dictionary for the raw Vector3.
	return Vector3(10.0, 0.0, 10.0)
