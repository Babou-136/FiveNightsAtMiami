extends Camera2D

@export var free_speed := 600.0

var target: Node2D
var free_mode := false

func _process(delta):
	if free_mode:
		var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		global_position += dir * free_speed * delta
	elif is_instance_valid(target):
		global_position = target.global_position
