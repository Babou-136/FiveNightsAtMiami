
extends Node2D

@onready var ray_cast_2d: RayCast2D = $RayCast2D

@export var SPEED: float = 1000.0

func _physics_process(delta: float) -> void:
	var movement = transform.x * SPEED * delta

	ray_cast_2d.target_position = to_local(global_position + movement)
	ray_cast_2d.force_raycast_update()

	if ray_cast_2d.is_colliding():
		var collider = ray_cast_2d.get_collider()

		if collider.has_method("kill"):
			collider.kill()

		queue_free()
		return

	global_position += movement
