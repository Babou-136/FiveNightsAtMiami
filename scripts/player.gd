extends CharacterBody2D

const SPEED = 300.0

func _physics_process(delta: float) -> void:
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	look_at(get_global_mouse_position())
	rotation += deg_to_rad(90)
	move_and_slide()
