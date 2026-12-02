class_name OSMParser


static func parse_json(
	json_text: String
) -> Dictionary:
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		push_error("Failed to parse OSM JSON")
		return {}
	var data = json.data
	if !data.has("elements"):
		push_error("OSM response contains no elements array")
		return {}
	return data


static func analyze(
	osm_data: Dictionary
) -> Dictionary:
	if osm_data.is_empty():
		return {
			"nodes": 0,
			"ways": 0,
			"relations": 0
		}
		
	var nodes := 0
	var ways := 0
	var relations := 0

	var elements = osm_data.get("elements", [])

	for element in elements:

		match element.get("type", ""):

			"node":
				nodes += 1

			"way":
				ways += 1

			"relation":
				relations += 1

	return {
		"nodes": nodes,
		"ways": ways,
		"relations": relations
	}




##
# Builds building geometry from an OSM building way.
#
# Resolves node references into geographic coordinates.
#
static func get_building_geometry(
	building: Dictionary,
	node_index: Dictionary
) -> Dictionary:
	var geometry := []
	var node_ids = building.get(
		"nodes",
		[]
	)
	for node_id in node_ids:
		if !node_index.has(node_id):
			continue
		var node = node_index[node_id]
		geometry.append(
			Vector2(
				node["lon"],
				node["lat"]
			)
		)
	return {
		"id": building.get("id"),
		"points": geometry
	}





##
# Returns all OSM ways tagged as buildings.
#
# Used for building extraction and visualization.
#
static func get_buildings(
	osm_data: Dictionary
) -> Array:
	var buildings := []
	var elements = osm_data.get(
		"elements",
		[]
	)
	for element in elements:
		if element.get("type") != "way":
			continue
		var tags = element.get(
			"tags",
			{}
		)
		if tags.has("building"):
			buildings.append(element)
	return buildings




static func get_highways(
	osm_data: Dictionary
) -> Array:
	var highways := []
	var elements = osm_data.get(
		"elements",
		[]
	)
	for element in elements:
		if element.get("type") != "way":
			continue
		var tags = element.get(
			"tags",
			{}
		)
		if tags.has("highway"):
			highways.append(element)
	return highways


static func analyze_highways(
	osm_data: Dictionary
) -> Dictionary:
	var result := {}
	var highways = get_highways(
		osm_data
	)
	for highway in highways:
		var tags = highway.get(
			"tags",
			{}
		)
		var road_type = tags.get(
			"highway",
			"unknown"
		)
		if !result.has(road_type):
			result[road_type] = 0
		result[road_type] += 1
	return result


##
# Builds a lookup table for all OSM nodes.
#
# Key:
#   Node ID
#
# Value:
#   Complete OSM node dictionary
#
# Example:
#   node_index[12345]
#
static func build_node_index(
	osm_data: Dictionary
) -> Dictionary:
	var index := {}
	var elements = osm_data.get(
		"elements",
		[]
	)
	for element in elements:
		if element.get("type") != "node":
			continue
		index[element["id"]] = element
	return index
	
	
static func get_first_highway(
	osm_data: Dictionary
) -> Dictionary:
	var highways = get_highways(
		osm_data
	)
	if highways.is_empty():
		return {}
	return highways[0]




##
# Returns the highway that contains the node
# closest to the specified latitude/longitude.
#
# Used for road visualization debugging.
#
static func get_nearest_highway(
	osm_data: Dictionary,
	node_index: Dictionary,
	latitude: float,
	longitude: float
) -> Dictionary:
	var closest_highway := {}
	var closest_distance := INF
	for highway in get_highways(osm_data):
		var node_ids = highway.get("nodes", [])
		for node_id in node_ids:
			if !node_index.has(node_id):
				continue
			var node = node_index[node_id]
			var lat = node["lat"]
			var lon = node["lon"]
			var distance = Vector2(
				longitude,
				latitude
			).distance_to(
				Vector2(
					lon,
					lat
				)
			)
			if distance < closest_distance:
				closest_distance = distance
				closest_highway = highway
	return closest_highway




static func get_road_geometry(
	highway: Dictionary,
	node_index: Dictionary
) -> Dictionary:
	var geometry := []
	var node_ids = highway.get(
		"nodes",
		[]
	)
	for node_id in node_ids:
		if !node_index.has(node_id):
			continue
		var node = node_index[node_id]
		geometry.append(
			Vector2(
				node["lon"],
				node["lat"]
			)
		)
	return {
		"id": highway.get("id"),
		"road_type": highway.get(
			"tags",
			{}
		).get(
			"highway",
			"unknown"
		),
		"points": geometry
	}
