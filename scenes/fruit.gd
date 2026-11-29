# buff_pickup.gd
extends Area2D

@export var buff_type := "speed"
@export var amount := 0.5        # +50 % de vitesse
@export var duration := 5.0      # secondes

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not multiplayer.is_server():     # seul l'hôte décide
		return
	if not body.has_method("apply_buff"):    # ignore les ennemis
		return
	body.apply_buff(buff_type, amount, duration)
	collected.rpc()

@rpc("authority", "call_local", "reliable")
func collected():
	queue_free()
