extends RefCounted
class_name Blackboard

# Sandbox Stub for LimboAI's Blackboard
# This allows the project to compile and run without needing the GDExtension installed.

var _data: Dictionary = {}

func set_var(key: StringName, value: Variant) -> void:
	_data[key] = value

func get_var(key: StringName, default_value: Variant = null) -> Variant:
	return _data.get(key, default_value)

func has_var(key: StringName) -> bool:
	return _data.has(key)

func erase_var(key: StringName) -> void:
	_data.erase(key)
