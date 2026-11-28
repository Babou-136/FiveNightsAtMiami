extends CharacterBody2D

const SPEED = 250.0

const BULLET = preload("res://scenes/bullet.tscn")

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
func _ready():
	add_to_group("player")

func _physics_process(_delta):
	if not is_multiplayer_authority():
		return
	var hovered = get_viewport().gui_get_hovered_control()
	var direction = global_position.direction_to(get_global_mouse_position())

	if Input.is_action_just_pressed("shoot") and hovered == null:
		var bullet_instance = BULLET.instantiate()
		get_tree().current_scene.add_child(bullet_instance)
		bullet_instance.global_position = global_position
		bullet_instance.global_rotation = direction.angle()
	
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	look_at(get_global_mouse_position())
	rotation += deg_to_rad(90)
	move_and_slide()
