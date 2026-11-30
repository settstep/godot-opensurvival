class_name WorldChunk

var chunk_x: int
var chunk_y: int

var latitude_min: float
var latitude_max: float

var longitude_min: float
var longitude_max: float

var terrain_loaded: bool = false
var osm_loaded: bool = false

var chunk_key: String

func _init(x: int, y: int):
	chunk_x = x
	chunk_y = y
	chunk_key = "%s_%s" % [x, y]
