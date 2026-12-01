extends CharacterBody2D

const SPEED = 250.0
var speed_multiplier := 1.0
const FIRE_COOLDOWN := 0.5
var shoot_timer := 0.0

const BULLET = preload("res://scenes/entities/projectiles/bullet.tscn")
var dead = false
var freeze = false
var bullet_counter = 0
var fire_rate_multiplier := 1.0
var vision_buffs := 0
var base_fov := 90.0
var base_rays := 48

@onready var player_death = $player_death

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
func _ready():
	base_fov = $VisionCone.fov_degrees
	base_rays = $VisionCone.ray_count
	add_to_group("player")

func _physics_process(_delta):
	if dead or freeze:
		return
	if not is_multiplayer_authority():
		return
	shoot_timer -= _delta
	$VisionCone.look_at(get_global_mouse_position())
	var hovered = get_viewport().gui_get_hovered_control()
	var direction = global_position.direction_to(get_global_mouse_position())
	if Input.is_action_just_pressed("shoot") and hovered == null and shoot_timer <= 0.0:
		shoot_timer = FIRE_COOLDOWN / fire_rate_multiplier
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
	if dead or freeze:
		return
	dead = true
	hide()
	velocity = Vector2.ZERO
	player_death.play()
	await player_death.finished
	queue_free()

func freezed():
	freeze = true
	hide()
	velocity = Vector2.ZERO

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
		"fire_rate":
			fire_rate_multiplier += amount
			await get_tree().create_timer(duration).timeout
			fire_rate_multiplier -= amount
		"vision":
			vision_buffs += 1
			set_vision_360.rpc(true)
			await get_tree().create_timer(duration).timeout
			vision_buffs -= 1
			if vision_buffs == 0:
				set_vision_360.rpc(false)

@rpc("authority", "call_local", "reliable")
func set_vision_360(enabled: bool):
	var cone: VisionCone = $VisionCone
	cone.fov_degrees = 360.0 if enabled else base_fov
	cone.ray_count = 144 if enabled else base_rays
