extends CharacterBody2D

@export var move_speed: float = 30.0

var dead = false

func _physics_process(delta: float):
	if dead:
		return 
	var player = get_tree().get_first_node_in_group("player")

	if not is_instance_valid(player):
		return

	var dir_to_player = global_position.direction_to(player.global_position)

	velocity = dir_to_player * move_speed
	move_and_slide()

	global_rotation = dir_to_player.angle() + PI / 2

func kill():
	if dead:
		return
	queue_free()
