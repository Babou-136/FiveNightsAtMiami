extends Resource
class_name QuickhackData

@export var id: String
@export var display_name: String
@export_multiline var description: String
@export var cost: int = 10
@export var cooldown: float = 0.0
@export var startup: float = 5.0
@export var duration : float = 3.0

func execute(target : Node2D) -> void:
	pass
