extends Node

signal ram_changed(current_ram: int, max_ram: int)

@export var max_ram: int = 32
@export var regen_amount: int = 2
@export var regen_interval: float = 1.0

var current_ram: int

func _ready() -> void:
	current_ram = max_ram
	ram_changed.emit(current_ram, max_ram)

	var timer = Timer.new()
	timer.wait_time = regen_interval
	timer.timeout.connect(_on_regen_timer_timeout)
	timer.autostart = true
	add_child(timer)

func _on_regen_timer_timeout() -> void:
	restore_ram(regen_amount)

func can_afford(cost: int) -> bool:
	return current_ram >= cost

func consume_ram(cost: int) -> bool:
	if not can_afford(cost):
		return false

	current_ram -= cost
	ram_changed.emit(current_ram, max_ram)
	return true

func restore_ram(amount: int) -> void:
	var previous_ram = current_ram
	current_ram = min(current_ram + amount, max_ram)

	if current_ram != previous_ram:
		ram_changed.emit(current_ram, max_ram)
