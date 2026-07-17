@tool
extends BTCondition
class_name BTConditionHasAmmo

func _generate_name() -> String:
	return "Has Ammo?"

func _tick(_delta: float) -> int:
	var ammo: int = blackboard.get_var(&"ammo_count", 0)
	if ammo > 0:
		return SUCCESS
	return FAILURE
