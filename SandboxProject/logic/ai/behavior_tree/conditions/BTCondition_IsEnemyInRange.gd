@tool
extends BTCondition
class_name BTConditionIsEnemyInRange

func _generate_name() -> String:
	return "Is Enemy In Weapon Range?"

func _tick(_delta: float) -> int:
	var bb = blackboard
	var target_id: int = bb.get_var(&"current_target_id", -1)
	if target_id == -1:
		return FAILURE

	var weapon: WeaponData = bb.get_var(&"equipped_weapon", null)
	if not weapon:
		return FAILURE

	var my_pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)
	var target_pos: Vector3 = Vector3.ZERO

	if CombatManager.blackboard_registry.has(target_id):
		target_pos = CombatManager.blackboard_registry[target_id].get_var(&"position", Vector3.ZERO)

	if my_pos.distance_to(target_pos) <= weapon.range:
		return SUCCESS
	return FAILURE
