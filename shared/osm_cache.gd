class_name OSMCache


static func get_cache_directory() -> String:
	return "user://cache/osm/"


static func ensure_cache_directory():

	DirAccess.make_dir_recursive_absolute(
		get_cache_directory()
	)


static func get_chunk_filename(
	chunk_key: String
) -> String:

	return get_cache_directory() + chunk_key + ".osm"
	
	
static func chunk_exists(
	chunk_key: String
) -> bool:

	return FileAccess.file_exists(
		get_chunk_filename(chunk_key)
	)


static func save_chunk(
	chunk_key: String,
	data: String
):

	var file = FileAccess.open(
		get_chunk_filename(chunk_key),
		FileAccess.WRITE
	)

	file.store_string(data)
	
static func load_chunk(
	chunk_key: String
) -> String:

	if !chunk_exists(chunk_key):
		return ""

	var file = FileAccess.open(
		get_chunk_filename(chunk_key),
		FileAccess.READ
	)

	return file.get_as_text()
	
	
static func ensure_chunk(
	chunk_key: String
):

	if chunk_exists(chunk_key):

		print("Cache hit: ", chunk_key)

		return


	print("Cache miss: ", chunk_key)

	var data = {
		"chunk_key": chunk_key,
		"generated": Time.get_datetime_string_from_system(),
		"status": "placeholder"
	}

	save_chunk(
		chunk_key,
		JSON.stringify(data, "\t")
	)
	
	
