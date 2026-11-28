extends CharacterBody2D

const SPEED = 250.0

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
func _ready():
	add_to_group("player")

func _physics_process(_delta):
	if not is_multiplayer_authority():
		return
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	look_at(get_global_mouse_position())
	rotation += deg_to_rad(90)
	move_and_slide()
