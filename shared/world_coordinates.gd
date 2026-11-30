class_name WorldCoordinates

static var CHUNK_SIZE_DEGREES := 0.01
static var CHUNK_SIZE_METERS := 5.0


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
