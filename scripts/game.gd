extends Node2D

const PORT = 7777

@export var player_scene: PackedScene = preload("res://scenes/player.tscn")
@onready var players = $Players
@onready var camera = $Camera2D
@onready var hacker_controller = $HackerController

func _ready():
	players.child_entered_tree.connect(_on_player_added)
	$BulletSpawner.set_multiplayer_authority(1)
	for cam in get_tree().get_nodes_in_group("surveillance_cameras"):
		cam.camera_clicked.connect(_on_surveillance_clicked)

func _on_host_button_pressed():
	print("HOST CLIQUÉ")

	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, 4)

	if error != OK:
		print("Erreur serveur : ", error)
		return

	multiplayer.multiplayer_peer = peer
	hacker_controller.set_hacker_mode(false)

	camera.free_mode = false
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
	hacker_controller.set_hacker_mode(true)
	camera.free_mode = true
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

func _on_surveillance_clicked(cam: Area2D):
	if not camera.free_mode:
		return
	cam.set_active(not cam.active)
