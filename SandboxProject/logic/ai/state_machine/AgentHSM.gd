extends RefCounted
class_name AgentHSM

# Factory to build the LimboHSM for a single headless agent

static func build_hsm(blackboard: Blackboard) -> LimboHSM:
	var hsm = LimboHSM.new()
	
	# Pass the agent's blackboard into the state machine
	hsm.blackboard = blackboard
	
	# Instantiate States
	var state_routine = StateDailyRoutine.new()
	var state_combat = StateTacticalCombat.new()
	var state_flee = StateFlee.new()
	
	# Add states to the machine
	hsm.add_child(state_routine)
	hsm.add_child(state_combat)
	hsm.add_child(state_flee)
	
	# Define global transitions
	# If any state dispatches "event_health_critical", jump to Flee
	hsm.add_transition(hsm.ANYSTATE, state_flee, "event_health_critical")
	
	# If routine is interrupted by an attack, go to combat
	hsm.add_transition(state_routine, state_combat, "event_combat_started")
	
	# If enemies are dead/gone, return to routine
	hsm.add_transition(state_combat, state_routine, "event_combat_ended")
	
	# Set initial state
	hsm.initial_state = state_routine
	
	# Initialize the machine (it's completely headless/RefCounted!)
	hsm.initialize(null) # We pass null for 'agent' since our AI is data-driven
	
	return hsm
