extends CanvasLayer

func _ready():
	$CenterContainer/PanelContainer/VBoxContainer/Button.pressed.connect(queue_free)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		queue_free()
