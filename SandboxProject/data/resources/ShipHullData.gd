extends Resource
class_name ShipHullData

@export var hull_name: String = "Oak Hull"

# Durability
@export var max_health: float = 500.0
@export var armor: float = 10.0
@export var armor_type: StringName = &"wood"  # &"wood", &"iron", &"steel"

# Movement
@export var max_speed: float = 12.0
@export var turn_rate: float = 1.2  # Radians per second

# Capacity
@export var cargo_capacity: int = 50
@export var crew_capacity: int = 30

# Hull zone modifiers (override defaults in HullZoneSystem)
@export var bow_armor_bonus: float = 0.0  # Extra flat armor on bow hits
@export var stern_vulnerability: float = 0.0  # Extra % damage on stern hits
