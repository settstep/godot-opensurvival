extends Node3D

@export var target: Node3D

func _process(_delta):
	return	# just for debugging with debug_camera.gd!!!
	if target:
		global_position = target.global_position
