extends Node
class_name DamageSystem
# DamageSystem.gd (REVISED — armor types, damage type multipliers)

# Damage type multipliers against each armor type
# { damage_type: { armor_type: multiplier } }
const DAMAGE_TABLE: Dictionary = {
	&"piercing":  { &"none": 1.0, &"wood": 0.8, &"iron": 0.5, &"steel": 0.3 },
	&"explosive": { &"none": 1.2, &"wood": 1.5, &"iron": 1.0, &"steel": 0.8 },
	&"fire":      { &"none": 1.0, &"wood": 1.8, &"iron": 0.4, &"steel": 0.3 },
	&"blunt":     { &"none": 1.0, &"wood": 1.0, &"iron": 0.7, &"steel": 0.6 },
}

func apply_damage(
	entity_id: int,
	raw_damage: float,
	killer_id: int,
	damage_type: StringName,
	blackboard_registry: Dictionary
) -> void:
	if not blackboard_registry.has(entity_id):
		return

	var bb = blackboard_registry[entity_id]

	# Read armor values
	var armor: float = bb.get_var(&"armor", 0.0)
	var armor_type: StringName = bb.get_var(&"armor_type", &"none")

	# Look up damage multiplier from table
	var multiplier = 1.0
	if DAMAGE_TABLE.has(damage_type) and DAMAGE_TABLE[damage_type].has(armor_type):
		multiplier = DAMAGE_TABLE[damage_type][armor_type]

	# Final damage = (raw - flat_armor) * type_multiplier, minimum 1
	var effective_damage = maxf((raw_damage - armor) * multiplier, 1.0)

	var current_health: float = bb.get_var(&"current_health", 0.0)
	var new_health: float = maxf(current_health - effective_damage, 0.0)
	bb.set_var(&"current_health", new_health)

	# Apply burning DoT if fire damage
	if damage_type == &"fire":
		bb.set_var(&"burning_ticks", bb.get_var(&"burning_ticks", 0) + 3)

	EventBus.entity_damaged.emit(entity_id, effective_damage, new_health)

	if new_health <= 0.0:
		_handle_death(entity_id, killer_id, bb)

func tick_burning(entity_id: int, blackboard_registry: Dictionary) -> void:
	# Called every macro-tick for entities with burning_ticks > 0
	var bb = blackboard_registry.get(entity_id)
	if bb == null:
		return
	var ticks = bb.get_var(&"burning_ticks", 0)
	if ticks <= 0:
		return
	apply_damage(entity_id, 5.0, -1, &"fire", blackboard_registry)
	bb.set_var(&"burning_ticks", ticks - 1)

func _handle_death(entity_id: int, killer_id: int, bb: Blackboard) -> void:
	bb.set_var(&"is_dead", true)
	bb.set_var(&"current_activity", &"dead")

	var victim_faction: StringName = bb.get_var(&"faction", &"Neutral")
	if FactionManager.active_factions.has(victim_faction):
		var victim_f: FactionData = FactionManager.active_factions[victim_faction]
		victim_f.change_relation(&"Neutral", -0.05)

	EventBus.entity_died.emit(entity_id, killer_id)
	print("DamageSystem: Entity ", entity_id, " killed by ", killer_id)
