@tool
extends BTCondition
class_name BTConditionIsMoraleLow

func _generate_name() -> String:
	return "Is Morale Low? (Flee Threshold)"

func _tick(_delta: float) -> int:
	var bb = blackboard
	var morale: float = bb.get_var(&"morale", 1.0)
	var morale_threshold: float = bb.get_var(&"flee_morale_threshold", 0.25)

	if morale <= morale_threshold:
		return SUCCESS
	return FAILURE
