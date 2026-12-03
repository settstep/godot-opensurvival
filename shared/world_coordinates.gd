class_name WorldCoordinates

static var CHUNK_SIZE_DEGREES := 0.01
static var CHUNK_SIZE_METERS := 5.0

const DEBUG_LATITUDE = 47.774857
const DEBUG_LONGITUDE = 10.603496


static func get_chunk_coordinates(
	latitude: float,
	longitude: float
) -> Vector2i:

	var chunk_x = floor(longitude / CHUNK_SIZE_DEGREES)
	var chunk_y = floor(latitude / CHUNK_SIZE_DEGREES)

	return Vector2i(chunk_x, chunk_y)


static func get_chunk_key(
	latitude: float,
	longitude: float
) -> String:

	var chunk = get_chunk_coordinates(
		latitude,
		longitude
	)

	return "%s_%s" % [
		chunk.x,
		chunk.y
	]
	
	
static func world_to_chunk(
	world_position: Vector3
) -> Vector2i:

	var chunk_x = floor(
		world_position.x / CHUNK_SIZE_METERS
	)

	var chunk_y = floor(
		world_position.z / CHUNK_SIZE_METERS
	)

	return Vector2i(
		chunk_x,
		chunk_y
	)
	
	
static func get_chunk_bounds(
	chunk_x: int,
	chunk_y: int
) -> Dictionary:

	var min_lon = chunk_x * CHUNK_SIZE_DEGREES
	var min_lat = chunk_y * CHUNK_SIZE_DEGREES

	return {
		"min_lat": min_lat,
		"max_lat": min_lat + CHUNK_SIZE_DEGREES,
		"min_lon": min_lon,
		"max_lon": min_lon + CHUNK_SIZE_DEGREES
	}



##
# Converts geographic coordinates into
# local world coordinates relative to
# the current world origin.
#
static func latlon_to_world(
	lat: float,
	lon: float
) -> Vector3:
	var meters_per_lat = 111000.0
	var meters_per_lon = 111000.0 * cos(deg_to_rad(WorldOrigin.latitude))
	var x = (lon - WorldOrigin.longitude) * meters_per_lon
	var z = -(lat - WorldOrigin.latitude) * meters_per_lat
	return Vector3(
		x,
		0.1,
		z
	)





##
# Converts a world position back into
# geographic coordinates.
#
static func world_to_latlon(
	position: Vector3
) -> Vector2:
	var lon = position.x / 100000.0 + WorldOrigin.longitude
	var lat = -position.z / 100000.0 + WorldOrigin.latitude
	return Vector2(
		lon,
		lat
	)
