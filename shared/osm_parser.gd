class_name OSMParser


static func parse_json(
	json_text: String
) -> Dictionary:
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		push_error("Failed to parse OSM JSON")
		return {}
	return json.data


static func analyze(
	osm_data: Dictionary
) -> Dictionary:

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
