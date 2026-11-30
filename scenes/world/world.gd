extends Node3D

@onready var player = $Player

func _unhandled_input(event):

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			var camera = get_viewport().get_camera_3d()

			var mouse_position = get_viewport().get_mouse_position()

			var ray_origin = camera.project_ray_origin(mouse_position)
			var ray_direction = camera.project_ray_normal(mouse_position)

			var ray_end = ray_origin + ray_direction * 1000

			var query = PhysicsRayQueryParameters3D.create(
				ray_origin,
				ray_end
			)

			var result = get_world_3d().direct_space_state.intersect_ray(query)

			if result:
				player.set_target_position(result.position)
