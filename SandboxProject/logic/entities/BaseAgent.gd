extends CharacterBody3D
class_name BaseAgent

# This is the physical/visual representation in the scene tree.
# Note: For massive scale (10,000+), this will be replaced by Server APIs.
# This script is for the Builder Pattern and LimboAI integration scale.

var agent_data: AgentData # Extends Resource

# In Godot 4, _init() cannot take arguments when instantiated from PackedScene.
# We use this builder pattern instead.
func with_data(data: AgentData) -> BaseAgent:
	self.agent_data = data
	return self

func _ready() -> void:
	if not agent_data:
		push_warning("BaseAgent spawned without AgentData!")
		return
	
	# Here we would initialize LimboAI blackboard variables,
	# set up max health, swap meshes, etc., based on agent_data.
	# Example:
	# $HealthComponent.max_health = agent_data.max_health
	pass
