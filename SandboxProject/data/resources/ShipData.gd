extends Resource
class_name ShipData

# ShipData — Container of modular slots.
# Changing any slot recalculates the ship's effective stats.

@export var ship_class_name: String = "Sloop"

# ─── Modular Slots ────────────────────────────────────────

@export var hull: ShipHullData
@export var sail: ShipSailData
@export var weapon_port: WeaponData       # Left-side cannons
@export var weapon_starboard: WeaponData  # Right-side cannons
@export var special: ShipSpecialData

# ─── Visual ───────────────────────────────────────────────

@export var base_mesh: Mesh

# ─── Computed Stats (read-only, call recalculate()) ───────

var effective_max_speed: float = 12.0
var effective_max_health: float = 500.0
var effective_turn_rate: float = 1.2
var effective_acceleration: float = 4.0

func recalculate() -> void:
	if hull:
		effective_max_health = hull.max_health
		effective_max_speed = hull.max_speed
		effective_turn_rate = hull.turn_rate
	if sail:
		effective_max_speed *= sail.max_speed_modifier
		effective_acceleration = sail.acceleration
