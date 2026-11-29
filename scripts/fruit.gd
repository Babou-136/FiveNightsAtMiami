extends Area2D

@export_enum("random", "speed", "fire_rate", "vision") var buff_type := "random"

# Valeurs de chaque buff : à ajuster à ton goût
const BUFFS := {
	"speed":     {"amount": 0.5, "duration": 5.0},   # +50 % de vitesse
	"fire_rate": {"amount": 1.0, "duration": 6.0},   # +100 % de cadence de tir
	"vision":    {"amount": 0.0, "duration": 4.0},   # vision à 360°
}

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not multiplayer.is_server():    # seul l'hôte décide
		return
	if not body.has_method("apply_buff"):    # ignore les ennemis
		return
	var type: String = buff_type
	if type == "random":
		type = BUFFS.keys().pick_random()
	body.apply_buff(type, BUFFS[type]["amount"], BUFFS[type]["duration"])
	collected.rpc()

@rpc("authority", "call_local", "reliable")
func collected():
	queue_free()
