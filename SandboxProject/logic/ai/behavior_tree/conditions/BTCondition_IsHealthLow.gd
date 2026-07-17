@tool
extends BTCondition
class_name BTConditionIsHealthLow

# LimboAI will display this description in the editor
func _generate_name() -> String:
	return "Is Health Low?"

func _tick(_delta: float) -> int:
	var bb = blackboard
	
	# Fast retrieval using StringName caching
	var current_health = bb.get_var(&"current_health", 100.0)
	var flee_threshold = bb.get_var(&"flee_threshold", 20.0)
	
	if current_health <= flee_threshold:
		return SUCCESS
	
	return FAILURE
