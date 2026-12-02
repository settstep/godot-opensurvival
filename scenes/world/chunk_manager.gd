extends Node

const WorldChunk = preload("res://shared/world_chunk.gd")
const WorldCoordinates = preload("res://shared/world_coordinates.gd")
const OSMCache = preload("res://shared/osm_cache.gd")
const OSMParser = preload("res://shared/osm_parser.gd")
const WorldOrigin = preload("res://shared/world_origin.gd")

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
	http_request.request_completed.connect(
		_on_request_completed
	)
	print("ChunkManager initialized")
	player = get_tree().get_first_node_in_group("player")
	#print("Player found: ", player)
	
	OSMCache.ensure_cache_directory()
	
	var chunk = WorldCoordinates.get_chunk_coordinates(
		WorldCoordinates.DEBUG_LATITUDE,
		WorldCoordinates.DEBUG_LONGITUDE
	)
	
	WorldOrigin.latitude = WorldCoordinates.DEBUG_LATITUDE
	WorldOrigin.longitude = WorldCoordinates.DEBUG_LONGITUDE

	print(
		"World Origin: ",
		WorldOrigin.latitude,
		", ",
		WorldOrigin.longitude
	)
	load_chunk(
		chunk.x,
		chunk.y
	)
	
	
func _process(_delta):
	return
	if player == null:
		return
	var new_chunk = WorldCoordinates.world_to_chunk(
		player.global_position
	)
	if new_chunk != current_chunk:
		#print("Player position: ", player.global_position)
		current_chunk = new_chunk
		print("Entered chunk: ", current_chunk)
		load_chunk(
			current_chunk.x,
			current_chunk.y
		)
	









func process_osm_data(
	osm_text: String
):
	var parsed = OSMParser.parse_json(
		osm_text
	)
	var analysis = OSMParser.analyze(
		parsed
	)
	print("OSM Analysis:")
	print(analysis)
	var highways = OSMParser.get_highways(
		parsed
	)
	print(
		"Highways found: ",
		highways.size()
	)

	var node_index = OSMParser.build_node_index(
		parsed
	)
	for highway in highways:
		var geometry = OSMParser.get_road_geometry(
			highway,
			node_index
		)
		visualize_road(geometry)
		
	var buildings = OSMParser.get_buildings(
		parsed
	)
	print(
		"Buildings found: ",
		buildings.size()
	)
	if !buildings.is_empty():
		for building in buildings:
			var geometry = OSMParser.get_building_geometry(
				building,
				node_index
			)
			visualize_building(geometry)





func request_chunk_data(
	chunk_key: String,
	bounds: Dictionary
):
	if OSMCache.chunk_exists(chunk_key):
		print("Using cached OSM data")
		var data = OSMCache.load_chunk(chunk_key)
		#print(data.substr(0, 200))
		print(
			"Loaded cached OSM data: ",
			chunk_key
		)
		process_osm_data(data)
		return
	else:
		print("Downloading OSM data")
		var query = OSMProvider.build_query(bounds)
		var url = OSMProvider.get_request_url(query)
		current_download_chunk_key = chunk_key
		http_request.request(url)
	
	
	
	
func load_chunk(chunk_x: int, chunk_y: int):
	var key = "%s_%s" % [chunk_x, chunk_y]
	if loaded_chunks.has(key):
		return
	var chunk = WorldChunk.new(
		chunk_x,
		chunk_y
	)
	loaded_chunks[key] = chunk
	create_chunk_visual(
		chunk_x,
		chunk_y
	)
	var bounds = WorldCoordinates.get_chunk_bounds(
		chunk_x,
		chunk_y
	)
	request_chunk_data(
		key,
		bounds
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
	#print(response_text.substr(0, 500))
	print(
		"Downloaded OSM bytes: ",
		response_text.length()
	)
	OSMCache.save_chunk(
		current_download_chunk_key,
		response_text
	)
	print("Downloaded and cached OSM data: ", current_download_chunk_key)
	process_osm_data(
		response_text
	)




##
# Draws a building outline for debugging.
#
func visualize_building(
	building_geometry: Dictionary
):
	var points = building_geometry["points"]
	if points.size() < 2:
		return
	var mesh_instance = MeshInstance3D.new()
	var immediate_mesh = ImmediateMesh.new()
	mesh_instance.mesh = immediate_mesh
	immediate_mesh.surface_begin(
		Mesh.PRIMITIVE_LINE_STRIP
	)
	for point in points:
		var world_pos = WorldCoordinates.latlon_to_world(
			point.y,
			point.x
		)
		immediate_mesh.surface_add_vertex(
			world_pos
		)
	immediate_mesh.surface_end()
	add_child(mesh_instance)



func visualize_road(
	road_geometry: Dictionary
):
	var points = road_geometry["points"]
	if points.size() < 2:
		return
	var mesh_instance = MeshInstance3D.new()
	var immediate_mesh = ImmediateMesh.new()
	mesh_instance.mesh = immediate_mesh
	immediate_mesh.surface_begin(
		Mesh.PRIMITIVE_LINE_STRIP
	)
	for point in points:
		var world_pos = WorldCoordinates.latlon_to_world(
			point.y,
			point.x
		)
		immediate_mesh.surface_add_vertex(
			world_pos
		)
	immediate_mesh.surface_end()
	add_child(mesh_instance)
