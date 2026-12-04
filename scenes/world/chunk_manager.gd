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
var building_lookup := {}


# for distance measuring in debug mode (ENABLE_DEBUG is TRUE)
var measure_start : Vector3
var measure_end : Vector3
var waiting_for_second_point := false

@onready var player = get_tree().get_first_node_in_group("player")
@onready var http_request = get_node("/root/World/HTTPRequest")



##
# Adds simple debug windows and doors
# to a generated building.
#
func add_building_details(
	building_node: Node3D,
	building_geometry: Dictionary,
	height: float
):
	var points = building_geometry["points"]
	if points.size() < 2:
		return
	# get first wall
	var wall_start = WorldCoordinates.latlon_to_world(points[0].y, points[0].x)
	var wall_end = WorldCoordinates.latlon_to_world(points[1].y, points[1].x)
	# get wall center
	var wall_center = (wall_start + wall_end) * 0.5
	# doors
	# create door
	var door = MeshInstance3D.new()
	var door_mesh = BoxMesh.new()
	door_mesh.size = Vector3(1.0, 2.1, 0.1)
	door.mesh = door_mesh
	# set door color
	var door_material = StandardMaterial3D.new()
	door_material.albedo_color = Color.RED
	door.set_surface_override_material(0, door_material)
	# set door position
	door.global_position  = wall_center + Vector3(0, 1.05, 0)
	building_node.add_child(door)
	print("Door size: ", door_mesh.size)
	# windows
	for i in range(1):
		var window = MeshInstance3D.new()
		var window_mesh = BoxMesh.new()
		window_mesh.size = Vector3(1.2, 1.2, 0.05)
		window.mesh = window_mesh
		# window color
		var window_material = StandardMaterial3D.new()
		window_material.albedo_color = Color.GREEN
		# window position
		window.global_position  = wall_start.lerp(wall_end, 0.25) + Vector3(0, 3, 0)
		building_node.add_child(window)
		print("Window size: ", window_mesh.size)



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



##
# Creates a visual debug measurement.
#
func create_measurement():
	var distance = measure_start.distance_to(measure_end)
	print("Distance: ", distance, " meters")
	var mesh_instance = MeshInstance3D.new()
	var mesh = ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_add_vertex(measure_start)
	mesh.surface_add_vertex(measure_end)
	mesh.surface_end()
	mesh_instance.mesh = mesh
	add_child(mesh_instance)
	var midpoint = (measure_start + measure_end) * 0.5
	print("Measurement midpoint: ", midpoint)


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
	
	var building_stats = OSMParser.analyze_building_heights(
			buildings
		)
	print("Building height stats:")
	print(building_stats)
	
	var building_types = OSMParser.analyze_building_types(buildings)
	print("Building types:")
	print(building_types)
	
	if !buildings.is_empty():
		#var building1 = buildings[0]
		#var geometry1 = OSMParser.get_building_geometry(
			#building1,
			#node_index
		#)
		#var height = OSMParser.get_building_height(
			#building1
		#)
		#visualize_building_volume(
			#geometry1,
			#height
		#)
		for building in buildings:
			var geometry = OSMParser.get_building_geometry(
				building,
				node_index
			)
			visualize_building(geometry)
			var height = OSMParser.get_building_height(
				building
			)
			if DebugConfig.SHOW_BUILDING_MESHES:
				visualize_building_mesh(
					geometry,
					height
				)
				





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



##
# Creates a simple extruded building mesh
# from the building footprint.
#
func visualize_building_mesh(
	building_geometry: Dictionary,
	height: float
):
	var points = building_geometry["points"]
	if points.size() < 3:
		return
	var mesh_instance = MeshInstance3D.new()
	# save building informations (building ID) for editor selection
	mesh_instance.set_meta("building_id", building_geometry["id"])
	mesh_instance.set_meta("building_geometry", building_geometry)
	building_lookup[building_geometry["id"]] = mesh_instance
	
	var surface_tool = SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Debug Ausgabe
	#print("Building points: ", points.size())
	#print("First point: ", points[0])
	#print("Last point: ",points[points.size()-1])
	# Wände erzeugen
	for i in range(points.size() - 1):
		var p1 = WorldCoordinates.latlon_to_world(
			points[i].y,
			points[i].x
		)
		var p2 = WorldCoordinates.latlon_to_world(
			points[i + 1].y,
			points[i + 1].x
		)
		var p1_top = p1 + Vector3.UP * height
		var p2_top = p2 + Vector3.UP * height
		# Erstes Dreieck
		surface_tool.add_vertex(p1)
		surface_tool.add_vertex(p2)
		surface_tool.add_vertex(p1_top)
		# Zweites Dreieck
		surface_tool.add_vertex(p1_top)
		surface_tool.add_vertex(p2)
		surface_tool.add_vertex(p2_top)
		
	# Polygon schließen
	var first = WorldCoordinates.latlon_to_world(
		points[0].y,
		points[0].x
	)
	var last = WorldCoordinates.latlon_to_world(
		points[points.size() - 1].y,
		points[points.size() - 1].x
	)
	var first_top = first + Vector3.UP * height
	var last_top = last + Vector3.UP * height
	surface_tool.add_vertex(last)
	surface_tool.add_vertex(first)
	surface_tool.add_vertex(last_top)
	surface_tool.add_vertex(last_top)
	surface_tool.add_vertex(first)
	surface_tool.add_vertex(first_top)
	surface_tool.generate_normals()
	mesh_instance.mesh = surface_tool.commit()
	# add collision mesh
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = mesh_instance.mesh.create_trimesh_shape()
	collision.shape = shape
	static_body.add_child(collision)
	static_body.add_child(mesh_instance)
	add_child(static_body)
	static_body.set_meta("building_id", building_geometry["id"])
	# add building
	add_child(mesh_instance)
	#add_building_details(mesh_instance, building_geometry, height)




##
# Creates a simple debug building.
#
func visualize_building_volume(
	building_geometry: Dictionary,
	height: float
):
	var center = OSMParser.get_building_center(
			building_geometry
		)
	var world_pos = WorldCoordinates.latlon_to_world(
			center.y,
			center.x
		)
	var mesh_instance = MeshInstance3D.new()
	var box_mesh = BoxMesh.new()
	var bounds = OSMParser.get_building_bounds(
		building_geometry
	)
	var width = (bounds["max_x"] - bounds["min_x"]) * 100000.0
	var depth = (bounds["max_y"] - bounds["min_y"]) * 100000.0
	box_mesh.size = Vector3(
		width,
		height,
		depth
	)
	mesh_instance.mesh = box_mesh
	mesh_instance.position = world_pos + Vector3(
			0,
			height * 0.5,
			0
		)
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
