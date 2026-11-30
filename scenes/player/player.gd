extends CharacterBody3D

@export var move_speed: float = 5.0
@onready var navigation_agent = $NavigationAgent3D

var target_position: Vector3

func _ready():
	target_position = global_position

func set_target_position(target: Vector3):
	target_position = target
	navigation_agent.target_position = target
	
	print("Target: ", target)
	print("Reachable: ", navigation_agent.is_target_reachable())
	print("Finished: ", navigation_agent.is_navigation_finished())

func _physics_process(delta):
	var next_position = navigation_agent.get_next_path_position()
	print("Player: ", global_position)
	print("Next:   ", next_position)
	var direction = next_position - global_position
	direction.y = 0

	if !navigation_agent.is_navigation_finished() and direction.length() > 0.1:
		velocity = direction.normalized() * move_speed
		look_at(
			global_position + direction,
			Vector3.UP
		)
	else:
		velocity = Vector3.ZERO

	move_and_slide()
