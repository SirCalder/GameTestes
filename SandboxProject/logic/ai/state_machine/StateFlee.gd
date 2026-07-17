extends LimboState
class_name StateFlee

func _enter() -> void:
	blackboard.set_var(&"current_activity", &"fleeing")
	# Wipe combat targets
	blackboard.set_var(&"current_target_id", -1)

func _update(_delta: float) -> void:
	# Logic for running away, calculating safe zones
	pass
