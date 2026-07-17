extends RefCounted
class_name ShipConfigurator

# Applies a ShipData (with all modular slots) to a Blackboard.
# Call this at game start AND whenever the player swaps parts at a port.

static func apply_config(bb: Blackboard, ship: ShipData) -> void:
	ship.recalculate()

	# ─── Hull ─────────────────────────────────────────
	if ship.hull:
		bb.set_var(&"max_health", ship.hull.max_health)
		bb.set_var(&"current_health", ship.hull.max_health)
		bb.set_var(&"armor", ship.hull.armor)
		bb.set_var(&"armor_type", ship.hull.armor_type)
		bb.set_var(&"max_speed", ship.effective_max_speed)
		bb.set_var(&"turn_rate", ship.hull.turn_rate)
		bb.set_var(&"cargo_capacity", ship.hull.cargo_capacity)
		bb.set_var(&"crew_capacity", ship.hull.crew_capacity)

	# ─── Sail ─────────────────────────────────────────
	if ship.sail:
		bb.set_var(&"acceleration", ship.effective_acceleration)
		bb.set_var(&"deceleration", ship.sail.deceleration)
		bb.set_var(&"wind_speed_bonus", ship.sail.wind_speed_bonus)

	# ─── Weapons ──────────────────────────────────────
	if ship.weapon_port:
		bb.set_var(&"equipped_weapon_port", ship.weapon_port)
		bb.set_var(&"ammo_count_port", ship.weapon_port.max_ammo)
	if ship.weapon_starboard:
		bb.set_var(&"equipped_weapon_starboard", ship.weapon_starboard)
		bb.set_var(&"ammo_count_starboard", ship.weapon_starboard.max_ammo)

	# Legacy: some systems still read "equipped_weapon" — default to port
	if ship.weapon_port:
		bb.set_var(&"equipped_weapon", ship.weapon_port)
		bb.set_var(&"ammo_count", ship.weapon_port.max_ammo)

	# ─── Special ──────────────────────────────────────
	if ship.special:
		bb.set_var(&"special_type", ship.special.special_type)
		bb.set_var(&"special_cooldown_max", ship.special.cooldown)
		bb.set_var(&"special_cooldown_current", 0.0)
		bb.set_var(&"special_effect_value", ship.special.effect_value)
		bb.set_var(&"special_duration", ship.special.duration)

	# ─── Metadata ─────────────────────────────────────
	bb.set_var(&"ship_class", ship.ship_class_name)

	print("ShipConfigurator: Applied '", ship.ship_class_name,
		  "' config — HP:", ship.effective_max_health,
		  " Speed:", ship.effective_max_speed)

static func create_default_sloop() -> ShipData:
	var ship = ShipData.new()
	ship.ship_class_name = "Sloop"

	ship.hull = ShipHullData.new()
	ship.hull.hull_name = "Oak Hull"
	ship.hull.max_health = 500.0
	ship.hull.armor = 5.0
	ship.hull.armor_type = &"wood"
	ship.hull.max_speed = 14.0
	ship.hull.turn_rate = 1.5
	ship.hull.cargo_capacity = 40
	ship.hull.crew_capacity = 20

	ship.sail = ShipSailData.new()
	ship.sail.sail_name = "Cotton Sails"
	ship.sail.max_speed_modifier = 1.0
	ship.sail.acceleration = 5.0
	ship.sail.deceleration = 7.0

	ship.weapon_port = WeaponData.new()
	ship.weapon_port.weapon_name = "Iron Cannon (Port)"
	ship.weapon_port.damage = 35.0
	ship.weapon_port.range = 80.0
	ship.weapon_port.max_ammo = 25

	ship.weapon_starboard = WeaponData.new()
	ship.weapon_starboard.weapon_name = "Iron Cannon (Starboard)"
	ship.weapon_starboard.damage = 35.0
	ship.weapon_starboard.range = 80.0
	ship.weapon_starboard.max_ammo = 25

	ship.special = ShipSpecialData.new()
	ship.special.special_name = "Emergency Repair"
	ship.special.special_type = &"repair"
	ship.special.cooldown = 45.0
	ship.special.duration = 8.0
	ship.special.effect_value = 10.0  # 10 HP/sec for 8 seconds

	ship.recalculate()
	return ship
