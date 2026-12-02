extends Camera3D

@export var move_speed := 500.0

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

	position += movement.normalized() * move_speed * delta
