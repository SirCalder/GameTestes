extends Node
# CombatManager.gd — Autoload (REVISED with Spatial Hash Grid)

const GRID_CELL_SIZE = 10.0

var _active_projectiles: Array[Dictionary] = []
var _damage_system: DamageSystem
var _spatial_grid: SpatialHashGrid

# Set by MacroSimulationManager each tick with {entity_id: Blackboard}
var blackboard_registry: Dictionary = {}

func _ready() -> void:
	_damage_system = DamageSystem.new()
	add_child(_damage_system)
	_spatial_grid = SpatialHashGrid.new(GRID_CELL_SIZE)
	print("CombatManager: Initialized with Spatial Hash Grid (cell=", GRID_CELL_SIZE, "m).")

func _process(delta: float) -> void:
	_rebuild_spatial_grid()
	_tick_projectiles(delta)

# ─── Spatial Grid ─────────────────────────────────────────

func _rebuild_spatial_grid() -> void:
	# Rebuild every frame — fast because it's just hashing Vector3 positions
	_spatial_grid.clear()
	for entity_id in blackboard_registry.keys():
		var bb = blackboard_registry[entity_id]
		if bb.get_var(&"is_dead", false):
			continue
		var pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)
		_spatial_grid.insert(entity_id, pos)

# ─── Public API ───────────────────────────────────────────

func fire_projectile(owner_id: int, origin: Vector3, direction: Vector3, weapon: WeaponData) -> void:
	var spread_vec = Vector3(
		randf_range(-weapon.spread, weapon.spread),
		randf_range(-weapon.spread * 0.3, weapon.spread * 0.3),
		randf_range(-weapon.spread, weapon.spread)
	)
	_active_projectiles.append({
		"position":          origin,
		"direction":         (direction + spread_vec).normalized(),
		"speed":             weapon.projectile_speed,
		"damage":            weapon.damage,
		"damage_type":       weapon.damage_type,
		"owner_id":          owner_id,
		"radius":            weapon.projectile_radius,
		"max_range":         weapon.range,
		"distance_traveled": 0.0,
		"is_splash":         weapon.is_splash,
		"splash_radius":     weapon.splash_radius,
	})

# ─── Simulation ───────────────────────────────────────────

func _tick_projectiles(delta: float) -> void:
	var i = _active_projectiles.size() - 1
	while i >= 0:
		var proj: Dictionary = _active_projectiles[i]
		var step = proj["direction"] * proj["speed"] * delta
		proj["position"] += step
		proj["distance_traveled"] += step.length()

		if proj["distance_traveled"] >= proj["max_range"]:
			# Miss - hits the water
			EventBus.combat_impact.emit(proj["position"], 0.2)
			_active_projectiles.remove_at(i)
			i -= 1
			continue

		# Use spatial grid — only check nearby entities
		var candidates = _spatial_grid.query_radius(proj["position"], proj["radius"])
		var hit_id = _find_hit(proj, candidates)

		if hit_id != -1:
			_on_projectile_hit(proj, hit_id)
			_active_projectiles.remove_at(i)
		i -= 1

func _find_hit(proj: Dictionary, candidates: Array[int]) -> int:
	var pos: Vector3 = proj["position"]
	var radius_sq: float = proj["radius"] * proj["radius"]
	var owner: int = proj["owner_id"]

	for entity_id in candidates:
		if entity_id == owner:
			continue
		var bb = blackboard_registry.get(entity_id)
		if bb == null or bb.get_var(&"is_dead", false):
			continue
		var entity_pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)
		if pos.distance_squared_to(entity_pos) <= radius_sq:
			return entity_id
	return -1

func _on_projectile_hit(proj: Dictionary, victim_id: int) -> void:
	var impact_pos: Vector3 = proj["position"]
	
	if proj.get("is_splash", false):
		# Splash — damage all entities in splash_radius
		var splash_targets = _spatial_grid.query_radius(impact_pos, proj.get("splash_radius", 5.0))
		for tid in splash_targets:
			if tid == proj["owner_id"]:
				continue
			# Falloff: more damage at center
			var bb = blackboard_registry.get(tid)
			if bb == null:
				continue
			var dist = impact_pos.distance_to(bb.get_var(&"position", Vector3.ZERO))
			var falloff = 1.0 - clamp(dist / proj.get("splash_radius", 5.0), 0.0, 1.0)
			_damage_system.apply_damage(tid, proj["damage"] * falloff, proj["owner_id"],
				proj["damage_type"], blackboard_registry)
	else:
		_damage_system.apply_damage(victim_id, proj["damage"], proj["owner_id"],
			proj["damage_type"], blackboard_registry)

	EventBus.combat_impact.emit(impact_pos, proj["damage"] / 50.0)
