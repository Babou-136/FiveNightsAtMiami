extends Area2D

signal camera_clicked(cam: Area2D)

@export var camera_name := "Caméra"
@export var texture_off: Texture2D = preload("res://assets/camera_red.png")
@export var texture_on: Texture2D = preload("res://assets/camera_green.png")

var active := false

@onready var sprite = $Sprite2D
@onready var cone: VisionCone = $VisionCone

func _ready():
	add_to_group("surveillance_cameras")
	add_to_group("chairman_visible")
	input_pickable = true
	input_event.connect(_on_input_event)
	sprite.texture = texture_off
	cone.compute_polygon = false    # calculé seulement quand le chairman est connecté

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		camera_clicked.emit(self)

@rpc("any_peer", "call_local", "reliable")
func set_active(value: bool):
	active = value
	sprite.texture = texture_on if active else texture_off
	cone.compute_polygon = value
