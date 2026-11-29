extends CharacterBody2D

@export var move_speed: float = 30.0
@export var attack_range: float = 100
@export var detection_range: float = 200
@export var is_disabled: bool = false
@export var shoot_cd: float = 1
@export var on_shoot_cd: bool = false
const BULLET = preload("res://scenes/bullet.tscn")

var dead = false
var bullet_counter = 0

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
	var dis_to_player = global_position.distance_to(player.global_position)
	
	if dis_to_player <= attack_range:
		print("player in attack range")
		if not on_shoot_cd:		
			global_rotation = dir_to_player.angle() + PI / 2
			if multiplayer.is_server():
				spawn_bullet(global_position, dir_to_player.angle())
			else:
				request_shoot.rpc_id(1, global_position, dir_to_player.angle())
			velocity.x = 0
			velocity.y = 0
			move_and_slide()
			on_shoot_cd = true
			await get_tree().create_timer(shoot_cd).timeout
			on_shoot_cd = false
			return
	
	if dis_to_player <= detection_range:
		print("player in detection range")
		global_rotation = dir_to_player.angle() + PI / 2
		velocity = dir_to_player * move_speed
		move_and_slide()
		return
	
	return


func kill():
	if dead:
		return
	queue_free()

@rpc("any_peer", "call_remote", "reliable")
func request_shoot(pos: Vector2, angle: float):
	if not multiplayer.is_server():
		return
	spawn_bullet(pos, angle)
	
func spawn_bullet(pos: Vector2, angle: float):
	bullet_counter += 1
	var bullet = BULLET.instantiate()
	bullet.name = "Bullet_" + str(multiplayer.get_unique_id()) + "_" + str(Time.get_ticks_usec())
	bullet.position = pos
	bullet.rotation = angle
	get_tree().current_scene.get_node("BulletSpawner").add_child(bullet)
