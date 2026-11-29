extends Area2D

signal player_detected(body: Node2D)

@export var side_offset: float = 8.0
@export var overshoot: float = 16.0

@onready var raycasts: Array[RayCast2D] = [$RayCast2D, $RayCast2D2, $RayCast2D3]

var player: Node2D


func _ready() -> void:
	var enemy := get_parent() as CollisionObject2D
	for ray in raycasts:
		ray.enabled = true
		if enemy:
			ray.add_exception(enemy)


func _physics_process(_delta: float) -> void:
	if not multiplayer.is_server():
		return

	if not is_instance_valid(player):
		return

	if _can_see(player):
		player_detected.emit(player)


func _can_see(target: Node2D) -> bool:
	var dir_to_target := global_position.direction_to(target.global_position)
	var side := dir_to_target.orthogonal() * side_offset

	var points: Array[Vector2] = [
		target.global_position - side,
		target.global_position,
		target.global_position + side,
	]

	for i in raycasts.size():
		var ray := raycasts[i]
		var from := ray.global_position
		var dir := from.direction_to(points[i])
		var length := from.distance_to(points[i]) + overshoot

		ray.target_position = ray.to_local(from + dir * length)
		ray.force_raycast_update()

		if ray.is_colliding():
			var collider := ray.get_collider()
			if collider and collider.is_in_group("player"):
				return true

	return false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
