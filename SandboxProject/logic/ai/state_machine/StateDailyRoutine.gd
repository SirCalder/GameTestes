extends LimboState
class_name StateDailyRoutine

# High-level state representing economic/daily behaviors
# In a real game, this state would host a sub-BehaviorTree.

func _enter() -> void:
	# Called when entering the routine
	var bb = blackboard
	bb.set_var(&"current_activity", &"working")

func _update(_delta: float) -> void:
	# Called every tick by the HSM
	var bb = blackboard
	
	# Example condition checking if we were attacked
	var under_attack = bb.get_var(&"is_under_attack", false)
	
	if under_attack:
		# Tell the HSM to switch states
		dispatch("event_combat_started")
