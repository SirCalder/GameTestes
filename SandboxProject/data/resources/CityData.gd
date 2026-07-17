extends Resource
class_name CityData

@export var city_id: StringName = &"PortRoyale"
@export var city_name: String = "Port Royale"
@export var controlling_faction: StringName = &"BritishEmpire"

@export var population: int = 5000
@export var treasury: float = 50000.0

# Goods the city produces per macro-tick
# e.g., { "rum": 10.0, "wood": 50.0 }
@export var production_focus: Dictionary = {}

# Market Inventory and Prices
# e.g., { "rum": {"amount": 100.0, "base_price": 5.0, "current_price": 5.0} }
@export var market_inventory: Dictionary = {}

func get_item_price(item_id: StringName) -> float:
	if market_inventory.has(item_id):
		return market_inventory[item_id]["current_price"]
	return -1.0 # Does not trade this item
