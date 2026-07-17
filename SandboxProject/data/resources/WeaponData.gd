extends Resource
class_name WeaponData

@export var weapon_id: StringName = &"cannon"
@export var weapon_name: String = "Iron Cannon"

# Combat stats
@export var damage: float = 35.0
@export var range: float = 80.0
@export var projectile_speed: float = 60.0
@export var fire_rate: float = 2.5
@export var spread: float = 0.05
@export var projectile_radius: float = 0.5

# Ammo
@export var max_ammo: int = 30

# Damage type — affects armor penetration in DamageSystem
# Options: &"piercing", &"explosive", &"fire", &"blunt"
@export var damage_type: StringName = &"piercing"

# Splash / area damage (for bombs, grenades, cannonball)
@export var is_splash: bool = false
@export var splash_radius: float = 5.0

# Melee stats (used by BoardingSystem if weapon_type == &"melee")
@export var weapon_type: StringName = &"ranged"  # &"ranged" or &"melee"
@export var melee_damage: float = 15.0
@export var melee_speed: float = 1.2  # Attacks per second
