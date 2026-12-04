extends Node3D

@onready var player = $Player

@onready var camera_debug = $CameraDebug
@onready var camera_ego = $CameraEgo

var measure_start : Vector3
var measure_end : Vector3
var waiting_for_second_point := false
var selected_buildings := []
var editor_buildings := []
var next_editor_building_id := 1
var active_editor_building : EditorBuilding


func _ready() -> void:
	camera_debug.current = false
	camera_ego.current = false
	if DebugConfig.USE_EGO_CAMERA:
		camera_ego.current = true
	else:
		camera_debug.current = true

func _unhandled_input(event):
	if event is InputEventKey:
		if event.pressed:
			if event.keycode == KEY_F1:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				camera_debug.global_position = camera_ego.global_position
				camera_debug.global_rotation = camera_ego.global_rotation
				camera_debug.current = true
				camera_ego.current = false
				print("Debug camera enabled")
			elif event.keycode == KEY_F2:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				camera_ego.global_position = camera_debug.global_position
				camera_ego.global_rotation = camera_debug.global_rotation
				camera_debug.current = false
				camera_ego.current = true
				print("Ego camera enabled")
			if event.keycode == KEY_M:
				merge_selected_buildings()
			if event.keycode == KEY_F5:
				if active_editor_building:
					active_editor_building.floors += 1
					print("Floors: ", active_editor_building.floors)
			if event.keycode == KEY_F6:
				if active_editor_building:
					active_editor_building.floors = max(1, active_editor_building.floors - 1)
					print("Floors: ", active_editor_building.floors)
			if event.keycode == KEY_B:
				if active_editor_building:
					active_editor_building.basement = !active_editor_building.basement
					print("Basement: ", active_editor_building.basement)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var camera = get_viewport().get_camera_3d()
			var mouse_position = get_viewport().get_mouse_position()
			var ray_origin = camera.project_ray_origin(mouse_position)
			var ray_direction = camera.project_ray_normal(mouse_position)
			var ray_end = ray_origin + ray_direction * 1000
			var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
			var result = get_world_3d().direct_space_state.intersect_ray(query)
			if result.is_empty():
				return
			#
			# SHIFT + Click
			# → Measure
			#
			if Input.is_key_pressed(KEY_SHIFT):
				if !waiting_for_second_point:
					measure_start = result.position
					waiting_for_second_point = true
					print("Measurement start: ", measure_start)
				else:
					measure_end = result.position
					waiting_for_second_point = false
					create_measurement()
				return
			#
			# CTRL + Click
			# → Select Building
			#
			if Input.is_key_pressed(KEY_CTRL):
				select_building(result)
				return
			#
			# Normal click
			# → Move player
			#
			player.set_target_position(result.position)


##
# Creates a distance measurement line.
#
func create_measurement():
	var distance = measure_start.distance_to(measure_end)
	print("Distance: ", round(distance * 100) / 100.0, " m")
	var mesh_instance = MeshInstance3D.new()
	var mesh = ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_add_vertex(measure_start + Vector3.UP * 0.2)
	mesh.surface_add_vertex(measure_end + Vector3.UP * 0.2)
	mesh.surface_end()
	mesh_instance.mesh = mesh
	add_child(mesh_instance)



##
# Creates an editor building group
# from the currently selected buildings.
#
func merge_selected_buildings():
	if selected_buildings.size() < 2:
		print("Select at least two buildings.")
		return
	var editor_building = EditorBuilding.new()
	editor_building.id = str(next_editor_building_id)
	next_editor_building_id += 1
	editor_building.source_buildings = selected_buildings.duplicate()
	editor_building.floors = 1
	editor_building.basement = false
	editor_buildings.append(editor_building)
	print("Created editor building ", editor_building.id)
	print(editor_building.source_buildings)
	select_editor_building(editor_building)
	selected_buildings.clear()




##
# Selects a building under the mouse cursor.
#
func select_building(
	result: Dictionary
):
	if !result.has("collider"):
		return
	var collider = result.collider
	if collider == null:
		return
	if !collider.has_meta("building_id"):
		return
	var building_id = collider.get_meta("building_id")
	if selected_buildings.has(building_id):
		return
	selected_buildings.append(building_id)
	print("Selected building: ", building_id)
	print("Total selected: ", selected_buildings.size())




##
# Selects an editor building.
#
func select_editor_building(
	editor_building: EditorBuilding
):
	active_editor_building = editor_building
	print("Active editor building: ", editor_building.id)
	print("Floors: ", editor_building.floors)
