extends Node

# EventBus.gd
# Autoload (Singleton) for decoupled communication between headless simulation and UI/Visuals

# Signals related to the macro simulation
signal macro_tick_processed(tick_number: int)

# Factions and Economy
signal faction_war_declared(faction_a: StringName, faction_b: StringName)
signal faction_peace_signed(faction_a: StringName, faction_b: StringName)
signal market_price_changed(city_name: StringName, item_name: StringName, new_price: float)
signal faction_relation_changed(faction_a: StringName, faction_b: StringName, new_relation: float)
signal market_economy_updated(port_id: StringName, economy_data: Dictionary)

# Signals related to local entities
signal entity_spawned(entity_id: int, type: StringName, global_transform: Transform3D)
signal entity_destroyed(entity_id: int)

# Combat signals
signal entity_damaged(entity_id: int, amount: float, new_health: float)
signal entity_died(entity_id: int, killer_id: int)
signal combat_impact(position: Vector3, intensity: float)

# Save/Load signals
signal save_started()
signal save_completed()
signal world_loaded(tick: int)

# Player signals
signal player_fired_weapon(side: StringName, weapon: WeaponData)
signal player_special_activated(special_type: StringName)
