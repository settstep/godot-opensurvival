extends Node

const WorldChunk = preload("res://shared/world_chunk.gd")
const WorldCoordinates = preload("res://shared/world_coordinates.gd")
const OSMCache = preload("res://shared/osm_cache.gd")

var loaded_chunks: Dictionary = {}
var current_chunk := Vector2i(-999999, -999999)
var chunk_nodes: Dictionary = {}
var current_download_chunk_key := ""

@onready var player = get_tree().get_first_node_in_group("player")
@onready var http_request = get_node("/root/World/HTTPRequest")



func create_chunk_visual(
	chunk_x: int,
	chunk_y: int
):
	var chunk_node = Node3D.new()

	chunk_node.name = "%s_%s" % [
		chunk_x,
		chunk_y
	]

	var mesh_instance = MeshInstance3D.new()

	var box_mesh = BoxMesh.new()

	box_mesh.size = Vector3(
		WorldCoordinates.CHUNK_SIZE_METERS,
		0.1,
		WorldCoordinates.CHUNK_SIZE_METERS
	)

	mesh_instance.mesh = box_mesh

	chunk_node.add_child(mesh_instance)

	add_child(chunk_node)

	chunk_node.position = Vector3(
		chunk_x * WorldCoordinates.CHUNK_SIZE_METERS,
		-0.05,
		chunk_y * WorldCoordinates.CHUNK_SIZE_METERS
	)

	chunk_nodes[chunk_node.name] = chunk_node


func _ready():
	print("ChunkManager initialized")
	player = get_tree().get_first_node_in_group("player")
	print("Player found: ", player)
	var coordinates = WorldCoordinates.get_chunk_coordinates(
		48.1234,
		10.5678
	)
	print("Chunk coordinates: ", coordinates)
	
	var bounds = WorldCoordinates.get_chunk_bounds(
		coordinates.x,
		coordinates.y
	)
	print(bounds)
	
	load_chunk(
		coordinates.x,
		coordinates.y
	)
	
	OSMCache.ensure_cache_directory()

	OSMCache.save_chunk(
		"test",
		"Hello OpenSurvival"
	)

	print(
		OSMCache.load_chunk("test")
	)
	
	var query = OSMProvider.build_query(
		bounds
	)
	print(query)
	
	var url = OSMProvider.get_request_url(
		query
	)
	print(url)
	
	http_request.request_completed.connect(_on_request_completed)
	current_download_chunk_key = "%s_%s" % [
		coordinates.x,
		coordinates.y
	]
	var error = http_request.request(url)
	print("Request error: ", error)
	
func _process(_delta):

	if player == null:
		return


	var new_chunk = WorldCoordinates.world_to_chunk(
		player.global_position
	)


	if new_chunk != current_chunk:
		print("Player position: ", player.global_position)

		current_chunk = new_chunk

		print("Entered chunk: ", current_chunk)

		load_chunk(
			current_chunk.x,
			current_chunk.y
		)
	
func load_chunk(chunk_x: int, chunk_y: int):
	var key = "%s_%s" % [chunk_x, chunk_y]
	if loaded_chunks.has(key):
		return
	var chunk = WorldChunk.new(chunk_x, chunk_y)
	loaded_chunks[key] = chunk
	OSMCache.ensure_chunk(key)
	create_chunk_visual(
		chunk_x,
		chunk_y
	)
	print("Loaded chunk: ", key)
	
	
func _on_request_completed(
	result,
	response_code,
	headers,
	body
):
	print("HTTP Result: ", result)
	print("HTTP Code: ", response_code)
	var response_text = body.get_string_from_utf8()
	print(response_text.substr(0, 500))
	OSMCache.save_chunk(
		current_download_chunk_key,
		response_text
	)

	print("OSM data saved")
