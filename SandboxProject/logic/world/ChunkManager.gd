extends Node
# ChunkManager.gd
# Gerencia quais blocos do mundo infinito estão carregados na memória de vídeo

var active_chunks: Dictionary = {}
var view_distance: int = 3 # 3 chunks em todas as direções (Grade de 7x7)
var player_camera: Camera3D

func _process(_delta: float) -> void:
	if not player_camera:
		# Pega a câmera ativa da cena
		player_camera = get_viewport().get_camera_3d()
		if not player_camera:
			return
		
	var cam_pos = player_camera.global_position
	var current_chunk_x = floor(cam_pos.x / VisualChunk.CHUNK_SIZE)
	var current_chunk_z = floor(cam_pos.z / VisualChunk.CHUNK_SIZE)
	
	_update_chunks(Vector2(current_chunk_x, current_chunk_z))

func _update_chunks(center_chunk: Vector2) -> void:
	var chunks_in_range = {}
	
	# Descobrir quais chunks DEVERIAM estar carregados baseados na visão da câmera
	for x in range(-view_distance, view_distance + 1):
		for z in range(-view_distance, view_distance + 1):
			var chunk_coord = center_chunk + Vector2(x, z)
			chunks_in_range[chunk_coord] = true
			
			# Se o chunk não existe, carrega ele
			if not active_chunks.has(chunk_coord):
				_load_chunk(chunk_coord)
				
	# Descarregar chunks que ficaram pra trás
	var chunks_to_remove = []
	for chunk_coord in active_chunks.keys():
		if not chunks_in_range.has(chunk_coord):
			chunks_to_remove.append(chunk_coord)
			
	for chunk_coord in chunks_to_remove:
		_unload_chunk(chunk_coord)

func _load_chunk(coord: Vector2) -> void:
	var chunk = VisualChunk.new(coord)
	add_child(chunk)
	# Em produção, chamaríamos isso usando o WorkerThreadPool para não dar engasgo (stutter) no frame!
	chunk.generate() 
	active_chunks[coord] = chunk

func _unload_chunk(coord: Vector2) -> void:
	if active_chunks.has(coord):
		active_chunks[coord].queue_free()
		active_chunks.erase(coord)
