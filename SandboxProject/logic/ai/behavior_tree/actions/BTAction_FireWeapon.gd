@tool
extends BTAction
class_name BTActionFireWeapon

func _generate_name() -> String:
	return "Fire Weapon at Target"

func _tick(delta: float) -> int:
	var bb = blackboard

	# Ammo check
	var ammo: int = bb.get_var(&"ammo_count", 0)
	if ammo <= 0:
		return FAILURE  # BTCondition_HasAmmo should catch this first

	# Cooldown check — stored per-entity in the Blackboard
	var fire_cooldown: float = bb.get_var(&"fire_cooldown", 0.0)
	if fire_cooldown > 0.0:
		bb.set_var(&"fire_cooldown", fire_cooldown - delta)
		return RUNNING  # Still waiting to fire again

	# Need a valid target
	var target_id: int = bb.get_var(&"current_target_id", -1)
	if target_id == -1:
		return FAILURE

	# Need a weapon resource attached via Blackboard
	var weapon: WeaponData = bb.get_var(&"equipped_weapon", null)
	if not weapon:
		return FAILURE

	# Get positions from Blackboard
	var my_pos: Vector3    = bb.get_var(&"position", Vector3.ZERO)
	var target_pos: Vector3 = _get_target_position(target_id)

	# Range check — don't fire if too far
	if my_pos.distance_to(target_pos) > weapon.range:
		return FAILURE

	# Compute direction and fire!
	var direction = (target_pos - my_pos).normalized()
	var owner_id: int = bb.get_var(&"entity_id", -1)

	CombatManager.fire_projectile(owner_id, my_pos, direction, weapon)

	# Decrement ammo and reset cooldown
	bb.set_var(&"ammo_count", ammo - 1)
	bb.set_var(&"fire_cooldown", weapon.fire_rate)

	return SUCCESS

func _get_target_position(target_id: int) -> Vector3:
	# Look up target position from the CombatManager's blackboard registry
	if CombatManager.blackboard_registry.has(target_id):
		return CombatManager.blackboard_registry[target_id].get_var(&"position", Vector3.ZERO)
	return Vector3.ZERO
