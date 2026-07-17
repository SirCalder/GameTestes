@tool
extends BTAction
class_name BTActionInitiateBoarding

func _generate_name() -> String:
	return "Initiate Boarding (Melee)"

func _tick(_delta: float) -> int:
	var bb = blackboard
	var target_id: int = bb.get_var(&"current_target_id", -1)
	if target_id == -1:
		return FAILURE

	# Don't board if already boarding
	if bb.get_var(&"is_boarding", false):
		return RUNNING

	var my_pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)
	var target_pos: Vector3 = _get_target_pos(target_id)

	if my_pos.distance_to(target_pos) <= 5.0: # BoardingSystem.BOARDING_RANGE
		# Close enough — BoardingSystem will detect and start engagement automatically
		bb.set_var(&"movement_target", target_pos)
		return SUCCESS

	# Not in range yet — move closer
	bb.set_var(&"movement_target", target_pos)
	return RUNNING

func _get_target_pos(target_id: int) -> Vector3:
	if CombatManager.blackboard_registry.has(target_id):
		return CombatManager.blackboard_registry[target_id].get_var(&"position", Vector3.ZERO)
	return Vector3.ZERO
