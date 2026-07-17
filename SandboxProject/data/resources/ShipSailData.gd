extends Resource
class_name ShipSailData

@export var sail_name: String = "Cotton Sails"

# Speed modifiers (applied multiplicatively on hull's max_speed)
@export var max_speed_modifier: float = 1.0  # 1.0 = no change, 1.3 = +30%

# Acceleration
@export var acceleration: float = 4.0  # Units per second squared
@export var deceleration: float = 6.0  # Braking force

# Wind interaction
@export var wind_speed_bonus: float = 0.1  # Extra speed when sailing with the wind
@export var against_wind_penalty: float = 0.3  # Speed penalty when sailing against wind
