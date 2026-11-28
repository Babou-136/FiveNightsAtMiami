extends Node2D

const PORT = 7777

@export var player_scene: PackedScene = preload("res://scenes/player.tscn")
@onready var players = $Players

func _on_host_button_pressed():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, 4)
	multiplayer.multiplayer_peer = peer

	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)

	add_player(1)
	$UI.hide()

func _on_join_button_pressed():
	var peer = ENetMultiplayerPeer.new()
	peer.create_client($UI/IP.text, PORT)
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
