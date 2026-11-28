extends CharacterBody2D

@export var move_speed: float = 30.0
@export var is_disabled: bool = false

var dead = false

@rpc("any_peer", "call_remote", "reliable")
func request_disable(duration: float) -> void:
	if not multiplayer.is_server():
		return

	apply_disable(duration)

func apply_disable(duration: float) -> void:
	print("Disable demandé par peer : ", multiplayer.get_unique_id())
	print("Autorité de l'ennemi : ", get_multiplayer_authority())

	if is_disabled:
		return

	is_disabled = true
	velocity = Vector2.ZERO

	print("Ennemi désactivé")

	await get_tree().create_timer(duration).timeout

	is_disabled = false
	print("Ennemi réactivé")

func _physics_process(delta: float):
	if dead:
		return 
		
	if is_disabled:
		velocity = Vector2.ZERO
		move_and_slide()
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
