extends Control

@onready var ram_label: Label = $VBoxContainer/Label
@onready var ram_bar: ProgressBar = $VBoxContainer/ProgressBar

func update_ram(current_ram: int, max_ram: int) -> void:
	ram_bar.max_value = max_ram
	ram_bar.value = current_ram
	ram_label.text = "RAM : %d / %d" % [current_ram, max_ram]
	ram_bar.show_percentage = false
