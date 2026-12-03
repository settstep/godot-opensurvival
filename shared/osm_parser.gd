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
# Collects building height statistics.
#
static func analyze_building_heights(
	buildings: Array
) -> Dictionary:
	var explicit_height := 0
	var explicit_levels := 0
	var default_height := 0
	for building in buildings:
		var tags = building.get(
			"tags",
			{}
		)
		if tags.has("height"):
			explicit_height += 1
		elif tags.has("building:levels"):
			explicit_levels += 1
		else:
			default_height += 1
	return {
		"height": explicit_height,
		"levels": explicit_levels,
		"default": default_height
	}




##
# Counts building types found in OSM data.
#
static func analyze_building_types(
	buildings: Array
) -> Dictionary:
	var result := {}
	for building in buildings:
		var tags = building.get("tags", {})
		var building_type = tags.get("building", "unknown")
		if !result.has(building_type):
			result[building_type] = 0
		result[building_type] += 1
	return result




##
# Calculates the footprint bounds
# of a building.
#
static func get_building_bounds(
	building_geometry: Dictionary
) -> Dictionary:
	var min_x = INF
	var max_x = -INF
	var min_y = INF
	var max_y = -INF
	for point in building_geometry["points"]:
		min_x = min(min_x, point.x)
		max_x = max(max_x, point.x)
		min_y = min(min_y, point.y)
		max_y = max(max_y, point.y)
	return {
		"min_x": min_x,
		"max_x": max_x,
		"min_y": min_y,
		"max_y": max_y
	}

##
# Calculates the center point
# of a building footprint.
#
static func get_building_center(
	building_geometry: Dictionary
) -> Vector2:
	var points = building_geometry["points"]
	var center = Vector2.ZERO
	for point in points:
		center += point
	return center / points.size()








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
# Returns a building height in meters.
#
# Uses OSM tags when available.
# Falls back to a default value.
#
static func get_building_height(
	building: Dictionary
) -> float:
	var tags = building.get("tags", {})
	if tags.has("height"):
		return float(tags["height"])
	if tags.has("building:levels"):
		return float(tags["building:levels"]) * 3.0
	var building_type = tags.get("building", "yes")
	match building_type:
		"garage": return 3.0
		"garages": return 3.0
		"roof": return 2.5
		"barn": return 8.0
		"apartments": return 12.0
		_: return 8.0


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
