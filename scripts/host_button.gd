extends Button

@onready var ip: LineEdit = $"../IP"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_button_pressed)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _button_pressed():
	print ("HOST CLIQUE")
	multi_setup.is_host = true
	multi_setup.ip = ip.text
	get_tree().change_scene_to_file("res://scenes/Waiting_for_player.tscn")
