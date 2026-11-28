extends Node2D

const PORT = 7777

@export var player_scene: PackedScene = preload("res://scenes/player.tscn")
@onready var players = $Players
@onready var camera = $Camera2D

func _ready():
	$BulletSpawner.set_multiplayer_authority(1)

func _on_host_button_pressed():
	print("HOST CLIQUÉ")

	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, 4)

	if error != OK:
		print("Erreur serveur : ", error)
		return

	multiplayer.multiplayer_peer = peer

	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)

	add_player(1)
	$UI.hide()
	
func _on_player_added(node: Node):
	if node.name == "1":
		camera.target = node
	if camera.free_mode:
		camera.global_position = node.global_position

func _on_join_button_pressed():
	print("JOIN CLIQUÉ")

	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client($UI/IP.text, PORT)

	if error != OK:
		print("Erreur client : ", error)
		return

	multiplayer.multiplayer_peer = peer
	$UI.hide()

func add_player(id: int):
	var p = player_scene.instantiate()
	p.name = str(id)
	p.position = Vector2(0, 0)
	players.add_child(p)

func remove_player(id: int):
	var p = players.get_node_or_null(str(id))
	if p:
		p.queue_free()
