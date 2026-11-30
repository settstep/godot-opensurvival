extends CharacterBody3D

@export var move_speed: float = 5.0

var target_position: Vector3

func _ready():
	target_position = global_position

func set_target_position(target: Vector3):
	target_position = target

func _physics_process(delta):
	var direction = target_position - global_position
	direction.y = 0

	if direction.length() > 0.1:
		velocity = direction.normalized() * move_speed
		look_at(
			global_position + direction,
			Vector3.UP
		)
	else:
		velocity = Vector3.ZERO

	move_and_slide()
