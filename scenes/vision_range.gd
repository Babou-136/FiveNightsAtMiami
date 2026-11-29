extends Area2D

signal player_detected(body: Node2D)

@onready var special_collision: CollisionPolygon2D = $CollisionPolygon2D
@onready var raycasts = [$RayCast2D, $RayCast2D2, $RayCast2D3]

var player: Node2D

func _physics_process(delta: float) -> void:
	if not player: return
	print("joueur mémorisé, on lance les raycasts")
	
	if _is_detected(player):
		player_detected.emit(player)
		print("player détécté dans la vision")

func _is_detected(player):
	raycasts[0].look_at(player.global_position - 16 * transform.y)
	raycasts[1].look_at(player.global_position)
	raycasts[2].look_at(player.global_position + 16 * transform.y)
	
	for raycast: RayCast2D in raycasts:
		print(raycast.name, " colliding : ", raycast.is_colliding())
		if raycast.is_colliding():
			print("  touche : ", raycast.get_collider().name)
			if raycast.get_collider().is_in_group("player"):
				return true
	
	return false

func _on_body_entered(body: Node2D):
	print("body entré : ", body.name, " | groupes : ", body.get_groups())
	if body.is_in_group("player"):
		player = body

func _on_body_exited(body:Node2D):
	if body.is_in_group("player"):
		player = null
