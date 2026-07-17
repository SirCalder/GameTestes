extends Node3D
class_name VisualChunk

var chunk_coord: Vector2
const CHUNK_SIZE = 64
const VERTEX_RESOLUTION = 2.0 # Um vértice a cada 2 metros

var mesh_instance: MeshInstance3D

func _init(c_coord: Vector2) -> void:
	chunk_coord = c_coord

func generate() -> void:
	mesh_instance = MeshInstance3D.new()
	add_child(mesh_instance)
	
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var verts_per_row = int(CHUNK_SIZE / VERTEX_RESOLUTION) + 1
	var offset_x = chunk_coord.x * CHUNK_SIZE
	var offset_z = chunk_coord.y * CHUNK_SIZE
	
	# Gerar Vértices
	for z in range(verts_per_row):
		for x in range(verts_per_row):
			var world_x = offset_x + (x * VERTEX_RESOLUTION)
			var world_z = offset_z + (z * VERTEX_RESOLUTION)
			
			var elevation = WorldGenerator.get_elevation(world_x, world_z)
			# Altura achatada se for água, ou sobe montanha
			var height = max(elevation * 50.0, 0.0) 
			
			# Pintura por vértices (Vertex Color) para economizar texturas pesadas
			if elevation <= WorldGenerator.WATER_LEVEL:
				st.set_color(Color(0.1, 0.3, 0.8)) # Azul (Oceano)
			elif elevation <= 0.2:
				st.set_color(Color(0.8, 0.8, 0.5)) # Areia (Praia)
			elif elevation <= 0.6:
				st.set_color(Color(0.2, 0.6, 0.2)) # Verde (Planície)
			else:
				st.set_color(Color(0.5, 0.5, 0.5)) # Cinza (Montanha)
				
			st.set_uv(Vector2(float(x) / verts_per_row, float(z) / verts_per_row))
			st.add_vertex(Vector3(world_x, height, world_z))
			
	# Gerar Triângulos (Índices)
	for z in range(verts_per_row - 1):
		for x in range(verts_per_row - 1):
			var i = x + z * verts_per_row
			st.add_index(i)
			st.add_index(i + 1)
			st.add_index(i + verts_per_row)
			
			st.add_index(i + 1)
			st.add_index(i + verts_per_row + 1)
			st.add_index(i + verts_per_row)
			
	st.generate_normals()
	
	# Passar pro material (Precisa suportar vertex colors)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mesh_instance.material_override = mat
	
	mesh_instance.mesh = st.commit()
	
	# Se precisarmos que a câmera ou itens físicos batam no chão, geramos a colisão:
	# mesh_instance.create_trimesh_collision()
