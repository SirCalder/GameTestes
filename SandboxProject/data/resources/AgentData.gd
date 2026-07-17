extends Resource
class_name AgentData

@export var agent_name: String = "Unknown Agent"
@export var max_health: float = 100.0
@export var move_speed: float = 4.0
@export var faction: StringName = &"Neutral"
@export var base_mesh: Mesh

# Blackboard default traits for Behavior Tree logic
@export var personality_traits: Dictionary = {
	"bravery": 0.5,
	"greed": 0.5
}
