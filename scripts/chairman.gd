extends CanvasLayer

signal freeze_pressed

func _on_freeze_button_pressed():
	freeze_pressed.emit()
