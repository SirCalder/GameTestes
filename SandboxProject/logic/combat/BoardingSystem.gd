extends Node
# BoardingSystem.gd
# Handles melee combat when two ships close within boarding range.
# Entirely headless — no Nodes, pure math per tick.

const BOARDING_RANGE: float = 5.0
const MORALE_HIT_PER_KILL: float = 0.08

# Active boarding engagements: { engagement_id: { attacker_id, defender_id, tick_timer } }
var _active_engagements: Dictionary = {}
var _next_engagement_id: int = 0

func _ready() -> void:
	EventBus.entity_died.connect(_on_entity_died)

func process_boarding_turn(blackboard_registry: Dictionary) -> void:
	# Called from MacroSimulationManager each tick
	_check_for_new_boardings(blackboard_registry)
	_resolve_melee_ticks(blackboard_registry)

func _check_for_new_boardings(blackboard_registry: Dictionary) -> void:
	# Find pairs of enemies within boarding range (uses spatial proximity)
	var entity_ids = blackboard_registry.keys()
	for i in range(entity_ids.size()):
		var id_a = entity_ids[i]
		var bb_a = blackboard_registry[id_a]
		if bb_a.get_var(&"is_dead", false) or bb_a.get_var(&"is_boarding", false):
			continue

		for j in range(i + 1, entity_ids.size()):
			var id_b = entity_ids[j]
			var bb_b = blackboard_registry[id_b]
			if bb_b.get_var(&"is_dead", false) or bb_b.get_var(&"is_boarding", false):
				continue

			# Only enemies board each other
			var faction_a: StringName = bb_a.get_var(&"faction", &"Neutral")
			var faction_b: StringName = bb_b.get_var(&"faction", &"Neutral")
			if faction_a == faction_b:
				continue

			var pos_a: Vector3 = bb_a.get_var(&"position", Vector3.ZERO)
			var pos_b: Vector3 = bb_b.get_var(&"position", Vector3.ZERO)

			if pos_a.distance_to(pos_b) <= BOARDING_RANGE:
				_start_boarding(id_a, id_b, bb_a, bb_b)

func _start_boarding(id_a: int, id_b: int, bb_a: Blackboard, bb_b: Blackboard) -> void:
	# Lock both entities in boarding state
	bb_a.set_var(&"is_boarding", true)
	bb_b.set_var(&"is_boarding", true)
	bb_a.set_var(&"current_activity", &"boarding")
	bb_b.set_var(&"current_activity", &"boarding")

	_active_engagements[_next_engagement_id] = {
		"attacker_id": id_a,
		"defender_id": id_b,
		"tick_timer":  0.0,
	}
	_next_engagement_id += 1
	print("BoardingSystem: BOARDING INITIATED between ", id_a, " and ", id_b)

func _resolve_melee_ticks(blackboard_registry: Dictionary) -> void:
	var to_remove: Array[int] = []

	for eng_id in _active_engagements.keys():
		var eng: Dictionary = _active_engagements[eng_id]
		var bb_a = blackboard_registry.get(eng["attacker_id"])
		var bb_b = blackboard_registry.get(eng["defender_id"])

		if bb_a == null or bb_b == null:
			to_remove.append(eng_id)
			continue

		# End boarding if either is dead
		if bb_a.get_var(&"is_dead", false) or bb_b.get_var(&"is_dead", false):
			_end_boarding(eng_id, eng, blackboard_registry)
			to_remove.append(eng_id)
			continue

		# Melee combat: crew size × bravery determines DPS
		var crew_a = bb_a.get_var(&"crew_size", 10)
		var bravery_a = bb_a.get_var(&"trait_bravery", 0.5)
		var crew_b = bb_b.get_var(&"crew_size", 10)
		var bravery_b = bb_b.get_var(&"trait_bravery", 0.5)

		# Each side deals damage proportional to (crew × bravery)
		var dps_a = crew_a * bravery_a * 0.5
		var dps_b = crew_b * bravery_b * 0.5

		# Apply damage directly to health (melee bypass armour partially)
		var hp_a = bb_a.get_var(&"current_health", 100.0)
		var hp_b = bb_b.get_var(&"current_health", 100.0)
		bb_a.set_var(&"current_health", maxf(hp_a - dps_b, 0.0))
		bb_b.set_var(&"current_health", maxf(hp_b - dps_a, 0.0))

		# Morale impact for both sides each tick
		var morale_a = bb_a.get_var(&"morale", 1.0)
		var morale_b = bb_b.get_var(&"morale", 1.0)
		bb_a.set_var(&"morale", clampf(morale_a - MORALE_HIT_PER_KILL * 0.1, 0.0, 1.0))
		bb_b.set_var(&"morale", clampf(morale_b - MORALE_HIT_PER_KILL * 0.1, 0.0, 1.0))

	for id in to_remove:
		_active_engagements.erase(id)

func _end_boarding(eng_id: int, eng: Dictionary, blackboard_registry: Dictionary) -> void:
	for entity_id in [eng["attacker_id"], eng["defender_id"]]:
		var bb = blackboard_registry.get(entity_id)
		if bb:
			bb.set_var(&"is_boarding", false)

func _on_entity_died(entity_id: int, _killer_id: int) -> void:
	# End any boarding engagement this entity was in
	for eng_id in _active_engagements.keys():
		var eng = _active_engagements[eng_id]
		if eng["attacker_id"] == entity_id or eng["defender_id"] == entity_id:
			_active_engagements.erase(eng_id)
			break
