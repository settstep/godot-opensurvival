extends Node3D

@onready var terrain_mesh = $TerrainMesh

func _ready():
	create_terrain()


func create_terrain():

	var mesh := PlaneMesh.new()

	mesh.size = Vector2(100, 100)

	terrain_mesh.mesh = mesh
