extends RefCounted
class_name HullZoneSystem

# Calculates which hull zone an attacker hits based on relative angle.
# Returns a damage multiplier and zone name.

enum Zone { BOW, STERN, PORT, STARBOARD, TOP }

const ZONE_MULTIPLIERS: Dictionary = {
	Zone.BOW:       { "multiplier": 0.7,  "name": "Bow",       "ricochet_chance": 0.25 },
	Zone.STERN:     { "multiplier": 1.25, "name": "Stern",     "ricochet_chance": 0.0  },
	Zone.PORT:      { "multiplier": 1.5,  "name": "Broadside", "ricochet_chance": 0.0  },
	Zone.STARBOARD: { "multiplier": 1.5,  "name": "Broadside", "ricochet_chance": 0.0  },
	Zone.TOP:       { "multiplier": 1.0,  "name": "Deck",      "ricochet_chance": 0.0  },
}

static func get_hit_zone(
	attacker_pos: Vector3,
	victim_pos: Vector3,
	victim_forward: Vector3  # The direction the victim ship is facing
) -> Dictionary:
	# Vector from victim to attacker
	var to_attacker = (attacker_pos - victim_pos).normalized()
	to_attacker.y = 0.0  # Flatten to XZ

	var forward = victim_forward.normalized()
	forward.y = 0.0

	# Dot and cross products to determine angle
	var dot = forward.dot(to_attacker)
	var cross_y = forward.cross(to_attacker).y

	# Bow: dot > 0.7 (attacker is in front)
	if dot > 0.7:
		return ZONE_MULTIPLIERS[Zone.BOW]
	# Stern: dot < -0.7 (attacker is behind)
	elif dot < -0.7:
		return ZONE_MULTIPLIERS[Zone.STERN]
	# Port (left): cross_y < 0
	elif cross_y < 0:
		return ZONE_MULTIPLIERS[Zone.PORT]
	# Starboard (right): cross_y > 0
	else:
		return ZONE_MULTIPLIERS[Zone.STARBOARD]

static func apply_zone_to_damage(base_damage: float, zone_data: Dictionary) -> float:
	# Check for ricochet
	if zone_data["ricochet_chance"] > 0.0 and randf() < zone_data["ricochet_chance"]:
		print("HullZoneSystem: RICOCHET! Bow deflected the shot.")
		return 0.0
	return base_damage * zone_data["multiplier"]
