extends Node2D

@export var radius: float = 50

const EXPLOSION = preload("res://scenes/explosion.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

@rpc("any_peer", "call_remote", "reliable")
func request_explode() -> void:
	if not multiplayer.is_server():
		return

	explode()
	
@rpc("authority", "call_local", "reliable")
func spawn_explosion() -> void:
	var explosion = EXPLOSION.instantiate()
	
	explosion.radius = radius
	
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position

@rpc("authority", "call_local", "reliable")
func remove_gastank() -> void:
	queue_free()

func explode() -> void:
	spawn_explosion.rpc()
	remove_gastank.rpc()
	
	
