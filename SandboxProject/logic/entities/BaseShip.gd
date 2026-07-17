extends CharacterBody3D
class_name BaseShip

var ship_data: ShipData # Extends Resource

func with_data(data: ShipData) -> BaseShip:
	self.ship_data = data
	return self

func _ready() -> void:
	if not ship_data:
		push_warning("BaseShip spawned without ShipData!")
		return
		
	# Setup ship physics, cannons, etc.
	pass
