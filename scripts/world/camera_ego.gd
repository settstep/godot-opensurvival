extends Camera3D

const EYE_HEIGHT := 1.8

@export var move_speed := 6.0
@export var mouse_sensitivity := 0.002

var yaw := 0.0
var pitch := 0.0


func _ready():
	global_position.y = EYE_HEIGHT
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("FOV: ", fov)


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, -1.5, 1.5)
		rotation = Vector3(pitch, yaw, 0)
	if event is InputEventKey:
		if event.pressed:
			if event.keycode == KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta):
	global_position.y = EYE_HEIGHT # make sure camera stays at same height
	var movement = Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		movement.z -= 1
	if Input.is_key_pressed(KEY_S):
		movement.z += 1
	if Input.is_key_pressed(KEY_A):
		movement.x -= 1
	if Input.is_key_pressed(KEY_D):
		movement.x += 1
	if movement == Vector3.ZERO:
		return
	var direction = transform.basis * movement
	direction.y = 0
	global_position += direction.normalized() * move_speed * delta
