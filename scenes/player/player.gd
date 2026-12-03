extends CharacterBody3D

@export var move_speed := DebugConfig.PLAYER_SPEED
@onready var navigation_agent = $NavigationAgent3D

var target_position: Vector3

func _ready():
	target_position = global_position
	var shape = $CollisionShape3D.shape
	print("Player capsule height: ", shape.height)
	print("Player capsule radius: ", shape.radius)

func set_target_position(target: Vector3):
	target_position = target
	navigation_agent.target_position = target
	
func _physics_process(delta):
	var next_position = navigation_agent.get_next_path_position()
	var direction = next_position - global_position
	direction = target_position - global_position # for debugging without navigation!
	direction.y = 0
	

	if !navigation_agent.is_navigation_finished() and direction.length() > DebugConfig.TARGET_RADIUS:
		velocity = direction.normalized() * move_speed
		look_at(
			global_position + direction,
			Vector3.UP
		)
	else:
		velocity = Vector3.ZERO

	move_and_slide()
