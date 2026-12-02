extends Node2D

var PORT = multi_setup.port

@export var player_scene: PackedScene = preload("res://scenes/entities/characters/player.tscn")
var connected_cam: Area2D = null
@onready var players = $Players
@onready var camera = $Camera2D
@onready var fog: VisionFog = $VisionFog
@onready var hacker_controller = $HackerController
@onready var audio_entry = $audio_entry
@export var respawn_delay := 0.05


func _on_player_exiting(node: Node):
	if not multiplayer.is_server() or node.name != "1":
		return
	if not is_inside_tree():
		return
	await get_tree().create_timer(respawn_delay).timeout
	if is_inside_tree() and players.get_node_or_null("1") == null:
		add_player(1)

func _ready():

	
	
	
	players.child_entered_tree.connect(_on_player_added)
	players.child_exiting_tree.connect(_on_player_exiting)
	
	if multi_setup.is_host == true:
		setup_host()
	else :
		setup_join()
	audio_entry.play()
	$BulletSpawner.set_multiplayer_authority(1)
	for cam in get_tree().get_nodes_in_group("surveillance_cameras"):
		cam.camera_clicked.connect(_on_surveillance_clicked)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.death.connect(_on_enemy_death)

func _on_enemy_death() -> void:
	if get_tree().get_nodes_in_group("enemies").is_empty():
		victory.rpc()

@rpc("authority", "call_local", "reliable")
func victory() -> void:
	for p in players.get_children():
		p.freezed()
	get_tree().change_scene_to_file("res://scenes/win.tscn")
	pass


func setup_host():
	# var peer = ENetMultiplayerPeer.new()
	# var error = peer.create_server(PORT, 4)

	# if error != OK:
	# 	print("Erreur server : ", error)
	# 	return
	
	# multiplayer.multiplayer_peer = peer
	hacker_controller.set_hacker_mode(false)

	camera.free_mode = false
	add_player(1)
	

func setup_join():
	# var peer = ENetMultiplayerPeer.new()
	# var error = peer.create_client(multi_setup.ip, PORT)
	# if error != OK:
	# 	print("Erreur client : ", error)
	# 	return

	# multiplayer.multiplayer_peer = peer
	hacker_controller.set_hacker_mode(true)
	camera.free_mode = true
	for n in get_tree().get_nodes_in_group("chairman_visible"):
		n.z_index = 200

# func _on_host_button_pressed():
# 	print("HOST CLIQUÉ")
# 	audio_entry.play()
# 	var peer = ENetMultiplayerPeer.new()
# 	var error = peer.create_server(PORT, 4)

# 	if error != OK:
# 		print("Erreur serveur : ", error)
# 		return

# 	multiplayer.multiplayer_peer = peer
# 	hacker_controller.set_hacker_mode(false)

# 	camera.free_mode = false
# 	add_player(1)
# 	$UILayer.hide()

func _on_player_added(node: Node):
	if node.name == "1":
		fog.reset()
		camera.target = node
		if camera.free_mode:
			camera.global_position = node.global_position

# func _on_join_button_pressed():
# 	print("JOIN CLIQUÉ")
# 	audio_entry.play()

# 	var peer = ENetMultiplayerPeer.new()
# 	var error = peer.create_client($UILayer/UI/IP.text, PORT)
  
# 	if error != OK:
# 		print("Erreur client : ", error)
# 		return

# 	multiplayer.multiplayer_peer = peer
# 	hacker_controller.set_hacker_mode(true)
# 	camera.free_mode = true
# 	for n in get_tree().get_nodes_in_group("chairman_visible"):
# 		n.z_index = 200
# 	$UILayer.hide()

func add_player(id: int):
	var p = player_scene.instantiate()
	p.name = str(id)
	p.position = Vector2(0, 0)
	players.add_child(p)

func _physics_process(_delta):
	var live := []
	var p = players.get_node_or_null("1")
	if p:
		var pc: VisionCone = p.get_node("VisionCone")
		fog.explore(pc)
		live.append(pc)
	if connected_cam:
		var cc: VisionCone = connected_cam.get_node("VisionCone")
		fog.explore(cc)
		live.append(cc)
	fog.show_live(live)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.visible = _seen_by_any(e.global_position, live)

func _seen_by_any(point: Vector2, cones: Array) -> bool:
	for c in cones:
		if c.can_see(point):
			return true
	return false

func remove_player(id: int):
	var p = players.get_node_or_null(str(id))
	if p:
		p.queue_free()

func _on_surveillance_clicked(cam: Area2D):
	if not camera.free_mode:
		return
	if connected_cam:
		connected_cam.set_active.rpc(false)
	if cam == connected_cam:
		connected_cam = null
	else:
		connected_cam = cam
		cam.set_active.rpc(true)
