extends CharacterBody2D

@export var move_speed: float = 30.0
@export var is_disabled: bool = false
@export var shoot_cd: float = 1
@export var on_shoot_cd: bool = false
@onready var attack_range: Area2D = $AttackRange
@onready var detection_range: Area2D = $VisionRange
@onready var enemy_death = $enemy_death
@onready var cévré = $cévré
signal death
const BULLET = preload("res://scenes/entities/projectiles/bullet.tscn")

var player_in_sight := false
var dead = false
var bullet_counter = 0

func _on_vision_range_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_sight = false

func _ready():
	add_to_group("enemies")
	detection_range.body_exited.connect(_on_vision_range_body_exited)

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

func _physics_process(_delta: float):
	if dead:
		return

	if is_disabled:
		velocity = Vector2.ZERO
		move_and_slide()

func kill():
	if dead:
		return
	dead = true
	remove_from_group("enemies")
	hide()
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	enemy_death.play()
	death.emit()
	await enemy_death.finished
	queue_free()

func _on_attack_range_player_detected(body: Node2D) -> void:
	if dead or is_disabled or on_shoot_cd:
		return

	var dir_to_player = global_position.direction_to(body.global_position)

	global_rotation = dir_to_player.angle() + PI / 2
	velocity = Vector2.ZERO
	move_and_slide()

	if multiplayer.is_server():
		spawn_bullet(global_position, dir_to_player.angle())
	else:
		request_shoot.rpc_id(1, global_position, dir_to_player.angle())

	on_shoot_cd = true
	await get_tree().create_timer(shoot_cd).timeout
	on_shoot_cd = false


func _on_vision_range_player_detected(body: Node2D) -> void:
	if dead or is_disabled:
		return

	if not player_in_sight:
		player_in_sight = true
		cévré.play()

	if attack_range.overlaps_body(body):
		return

	var dir_to_player = global_position.direction_to(body.global_position)

	global_rotation = dir_to_player.angle() + PI / 2
	velocity = dir_to_player * move_speed
	move_and_slide()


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
