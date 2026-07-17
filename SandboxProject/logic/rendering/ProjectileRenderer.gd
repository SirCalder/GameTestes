extends Node3D
class_name ProjectileRenderer

# ProjectileRenderer.gd
# Reads active projectiles from CombatManager and renders them efficiently using a MultiMesh.
# Also spawns impact particles on combat_impact events.

var _multimesh: MultiMesh
var _mmi: MultiMeshInstance3D
var _max_projectiles: int = 1000

func _ready() -> void:
	# Create MultiMesh for projectiles (cannonballs)
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.instance_count = _max_projectiles
	
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 0.2
	sphere_mesh.height = 0.4
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.1, 0.1) # Dark grey/black cannonballs
	mat.roughness = 0.8
	sphere_mesh.material = mat
	
	_multimesh.mesh = sphere_mesh
	
	_mmi = MultiMeshInstance3D.new()
	_mmi.multimesh = _multimesh
	add_child(_mmi)
	
	# Connect to impacts
	EventBus.combat_impact.connect(_on_combat_impact)

func _process(_delta: float) -> void:
	var active_count = CombatManager._active_projectiles.size()
	
	# Only render what's active
	_multimesh.visible_instance_count = mini(active_count, _max_projectiles)
	
	for i in range(_multimesh.visible_instance_count):
		var proj = CombatManager._active_projectiles[i]
		var pos = proj["position"]
		var transform = Transform3D(Basis(), pos)
		_multimesh.set_instance_transform(i, transform)

func _on_combat_impact(position: Vector3, intensity: float) -> void:
	# Spawn a simple particle system for the splash/explosion
	var splash = CPUParticles3D.new()
	splash.emitting = false
	splash.one_shot = true
	splash.explosiveness = 0.9
	splash.lifetime = 0.8
	
	# Basic white/grey splash
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.3, 0.3, 0.3)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.8, 0.9) if intensity <= 0.3 else Color(0.9, 0.5, 0.1) # Water vs Explosion
	mesh.material = mat
	
	splash.mesh = mesh
	splash.direction = Vector3.UP
	splash.spread = 45.0
	splash.initial_velocity_min = 4.0 * (1.0 + intensity)
	splash.initial_velocity_max = 8.0 * (1.0 + intensity)
	splash.scale_amount_min = 0.5
	splash.scale_amount_max = 1.5
	splash.amount = 12 if intensity > 0.3 else 8
	
	add_child(splash)
	splash.global_position = position
	splash.emitting = true
	
	# Auto-destroy after lifetime
	get_tree().create_timer(1.0).timeout.connect(splash.queue_free)
