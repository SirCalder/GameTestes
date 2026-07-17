extends LimboState
class_name StateTacticalCombat

func _enter() -> void:
	blackboard.set_var(&"current_activity", &"fighting")
	# Initialize combat behavior tree here

func _update(_delta: float) -> void:
	var bb = blackboard
	
	# Always check if we need to flee first
	var current_health = bb.get_var(&"current_health", 100.0)
	var flee_threshold = bb.get_var(&"flee_threshold", 0.0)
	
	if current_health <= flee_threshold:
		dispatch("event_health_critical")
		return
		
	# Check if combat is over
	var target_id = bb.get_var(&"current_target_id", -1)
	if target_id == -1:
		dispatch("event_combat_ended")
