extends Node

const WorldChunk = preload("res://shared/world_chunk.gd")

var loaded_chunks: Dictionary = {}

func _ready():
	print("ChunkManager initialized")
	load_chunk(0, 0)
	
func load_chunk(chunk_x: int, chunk_y: int):
	var key = "%s_%s" % [chunk_x, chunk_y]
	if loaded_chunks.has(key):
		return
	var chunk = WorldChunk.new(chunk_x, chunk_y)
	loaded_chunks[key] = chunk
	print("Loaded chunk: ", key)
