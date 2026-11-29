extends Node2D

@onready var ray_cast_2d = $RayCast2D

@export var SPEED: int = 1000

func _process(delta: float) -> void:
	position += transform.x * SPEED * delta
	if ray_cast_2d.is_colliding():
		if ray_cast_2d.get_collider().has_method("kill"):
			ray_cast_2d.get_collider().kill()
		queue_free()	
