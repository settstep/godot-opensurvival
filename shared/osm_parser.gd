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
