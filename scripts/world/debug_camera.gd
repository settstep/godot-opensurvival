extends Camera3D

@export var move_speed := 10.0
@export var rotate_speed := 2.0

var yaw := 0.0
var pitch := -30.0


func _ready():

	rotation_degrees.x = pitch


func _process(delta):

	var movement = Vector3.ZERO

	if Input.is_key_pressed(KEY_W):
		movement.z -= 1

	if Input.is_key_pressed(KEY_S):
		movement.z += 1

	if Input.is_key_pressed(KEY_A):
		movement.x -= 1

	if Input.is_key_pressed(KEY_D):
		movement.x += 1

	if Input.is_key_pressed(KEY_Q):
		movement.y += 1

	if Input.is_key_pressed(KEY_E):
		movement.y -= 1

	if movement != Vector3.ZERO:

		global_position += (
			transform.basis
			* movement.normalized()
			* move_speed
			* delta
		)


func _input(event):

	if event is InputEventMouseMotion:

		if Input.is_mouse_button_pressed(
			MOUSE_BUTTON_RIGHT
		):

			yaw -= event.relative.x * 0.005
			pitch -= event.relative.y * 0.005

			pitch = clamp(
				pitch,
				-1.5,
				1.5
			)

			rotation = Vector3(
				pitch,
				yaw,
				0
			)
