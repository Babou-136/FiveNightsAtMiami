
extends CanvasLayer

@onready var quickhack_menu = $QuickhackMenu
@onready var ram_display = $RAMDisplay

var tracked_target: Node2D = null

func _ready() -> void:
	visible = false

func open_quickhack_menu(target: Node2D, hacks: Array) -> void:
	tracked_target = target
	quickhack_menu.open(target, hacks)

func close_quickhack_menu() -> void:
	tracked_target = null
	quickhack_menu.close()

func update_ram(current_ram: int, max_ram: int) -> void:
	ram_display.update_ram(current_ram, max_ram)

func _process(_delta: float) -> void:
	if not is_instance_valid(tracked_target):
		return

	var screen_position = get_viewport().get_canvas_transform() * tracked_target.global_position
	quickhack_menu.global_position = screen_position + Vector2(-60, -100)
