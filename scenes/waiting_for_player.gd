extends Control
@onready var ip: LineEdit = $"UILayer/UI/IP"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ip.text = multi_setup.ip

	if multi_setup.is_host == true:
		setup_host()
	else:
		setup_join()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	print(multiplayer.get_peers().size())

	if multiplayer.get_peers().size():
		get_tree().change_scene_to_file("res://scenes/game_flo.tscn")


func setup_host() -> void:
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(multi_setup.port, 4)

	if error != OK:
		print ("erreur serveur : ", error)
		return
	
	multiplayer.multiplayer_peer = peer


func setup_join() -> void:
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(multi_setup.ip, multi_setup.port)

	if error != OK:
		print("Erreur client :", error)
		return
	
	multiplayer.multiplayer_peer = peer
