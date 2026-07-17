extends Resource
class_name ShipSpecialData

@export var special_name: String = "None"

# Type: &"ram", &"repair", &"smoke_screen", &"grape_shot", &"none"
@export var special_type: StringName = &"none"

# Shared stats
@export var cooldown: float = 30.0  # Seconds between uses
@export var duration: float = 0.0   # How long the effect lasts (0 = instant)

# Type-specific values
@export var effect_value: float = 0.0
# ram:          effect_value = ram damage dealt on collision
# repair:       effect_value = HP restored per second during duration
# smoke_screen: effect_value = radius of smoke (blocks targeting)
# grape_shot:   effect_value = crew damage multiplier
