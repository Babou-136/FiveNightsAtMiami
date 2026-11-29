extends CharacterBody2D

const SPEED = 250.0
var speed_multiplier := 1.0

const BULLET = preload("res://scenes/bullet.tscn")
var dead = false
var bullet_counter = 0

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
func _ready():
	add_to_group("player")

func _physics_process(_delta):
	if dead:
		return
	if not is_multiplayer_authority():
		return
	$VisionCone.look_at(get_global_mouse_position())
	var hovered = get_viewport().gui_get_hovered_control()
	var direction = global_position.direction_to(get_global_mouse_position())
	if Input.is_action_just_pressed("shoot") and hovered == null:
		if multiplayer.is_server():
			spawn_bullet(global_position, direction.angle())
		else:
			request_shoot.rpc_id(1, global_position, direction.angle())
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED * speed_multiplier	
	look_at(get_global_mouse_position())
	rotation += deg_to_rad(90)
	move_and_slide()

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

func apply_buff(type: String, amount: float, duration: float):
	match type:
		"speed":
			speed_multiplier += amount
			await get_tree().create_timer(duration).timeout
			speed_multiplier -= amount
