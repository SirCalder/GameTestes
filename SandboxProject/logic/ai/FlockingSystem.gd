extends RefCounted
class_name FlockingSystem

# Pure math system designed to run on a background thread.
# Avoids calling Node functions. Works purely with Dictionaries and Vectors.

# Represents the simulation state passed from the main thread
# Format: { entity_id: { "position": Vector3, "velocity": Vector3, "target": Vector3 } }
var agents_state: Dictionary = {}

var perception_radius: float = 5.0
var separation_weight: float = 1.5
var alignment_weight: float = 1.0
var cohesion_weight: float = 1.0
var max_speed: float = 5.0
var max_force: float = 0.5

# Calculate flocking forces for one tick
func process_flocking(delta: float) -> Dictionary:
	var new_state = {}
	
	# In a real C++ implementation, this would be a spatial grid to avoid O(N^2) complexity.
	# For GDScript prototyping, we iterate, but it runs on a background thread.
	for id in agents_state:
		var agent = agents_state[id]
		var position: Vector3 = agent["position"]
		var velocity: Vector3 = agent["velocity"]
		
		var separation = Vector3.ZERO
		var alignment = Vector3.ZERO
		var cohesion = Vector3.ZERO
		var neighbors = 0
		
		# Inner loop for neighbors
		for other_id in agents_state:
			if id == other_id:
				continue
				
			var other_agent = agents_state[other_id]
			var other_pos: Vector3 = other_agent["position"]
			var distance = position.distance_to(other_pos)
			
			if distance > 0 and distance < perception_radius:
				# Separation force
				var diff = (position - other_pos).normalized() / distance
				separation += diff
				
				# Alignment force
				alignment += other_agent["velocity"]
				
				# Cohesion force
				cohesion += other_pos
				neighbors += 1
				
		if neighbors > 0:
			separation = (separation / neighbors).normalized() * max_speed - velocity
			alignment = (alignment / neighbors).normalized() * max_speed - velocity
			cohesion = ((cohesion / neighbors) - position).normalized() * max_speed - velocity
			
			separation = separation.limit_length(max_force)
			alignment = alignment.limit_length(max_force)
			cohesion = cohesion.limit_length(max_force)
			
		var total_force = (separation * separation_weight) + (alignment * alignment_weight) + (cohesion * cohesion_weight)
		
		# Add a slight pull towards their ultimate target (Flow Field leader logic placeholder)
		if agent.has("target"):
			var target_pull = (agent["target"] - position).normalized() * max_speed - velocity
			total_force += target_pull.limit_length(max_force * 0.5)
			
		var new_velocity = (velocity + total_force).limit_length(max_speed)
		var new_position = position + (new_velocity * delta)
		
		# Ensure they stay on the ground roughly
		new_position.y = 0.0
		
		new_state[id] = {
			"position": new_position,
			"velocity": new_velocity,
			"target": agent.get("target", Vector3.ZERO)
		}
		
	return new_state
