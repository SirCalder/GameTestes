@tool
extends BTAction
class_name BTActionSeekResupply

func _generate_name() -> String:
	return "Seek Ammo Resupply at Nearest Allied Port"

func _tick(_delta: float) -> int:
	var bb = blackboard
	var faction: StringName = bb.get_var(&"faction", &"Neutral")
	var my_pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)

	# Find nearest allied city
	var nearest_city_pos = _find_nearest_allied_city(faction, my_pos)
	if nearest_city_pos == null:
		return FAILURE  # No allied port exists

	# Set destination
	bb.set_var(&"movement_target", nearest_city_pos)
	bb.set_var(&"current_activity", &"resupplying")

	# Check if we arrived (within 10 units of port)
	if my_pos.distance_to(nearest_city_pos) < 10.0:
		_resupply(bb)
		return SUCCESS

	return RUNNING

func _find_nearest_allied_city(faction: StringName, my_pos: Vector3):
	var nearest_dist = INF
	var nearest_pos = null

	for city_id in EconomyManager.active_cities.keys():
		var city: CityData = EconomyManager.active_cities[city_id]
		if city.controlling_faction != faction:
			continue
		# CityData doesn't store position yet — placeholder
		# In production: city.world_position (add this to CityData)
		var city_pos = Vector3.ZERO  # Placeholder
		var d = my_pos.distance_to(city_pos)
		if d < nearest_dist:
			nearest_dist = d
			nearest_pos = city_pos

	return nearest_pos

func _resupply(bb: Blackboard) -> void:
	var weapon: WeaponData = bb.get_var(&"equipped_weapon", null)
	if weapon:
		bb.set_var(&"ammo_count", weapon.max_ammo)
	bb.set_var(&"current_activity", &"idle")
	print("BTActionSeekResupply: Entity resupplied!")
