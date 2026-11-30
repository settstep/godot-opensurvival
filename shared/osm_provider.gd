class_name OSMProvider

const OVERPASS_URL := "https://overpass-api.de/api/interpreter"

static func get_request_url(
	query: String
) -> String:
	return OVERPASS_URL + "?data=" + query.uri_encode()

static func build_query(
	bounds: Dictionary
) -> String:

	return """
	[out:json];
	(
	  way
	    (%s,%s,%s,%s);
	);
	out body;
	>;
	out skel qt;
	""" % [
		bounds.min_lat,
		bounds.min_lon,
		bounds.max_lat,
		bounds.max_lon
	]
