extends Resource
class_name FactionData

@export var faction_id: StringName = &"Neutral"
@export var faction_name: String = "Neutral Faction"
@export var treasury: float = 10000.0

# Dictionary of relations: { StringName : float (-1.0 to 1.0) }
# -1.0 is War, 1.0 is Alliance
@export var relations: Dictionary = {}

func get_relation_with(other_faction: StringName) -> float:
	return relations.get(other_faction, 0.0)

func change_relation(other_faction: StringName, amount: float) -> void:
	var current = get_relation_with(other_faction)
	relations[other_faction] = clamp(current + amount, -1.0, 1.0)
