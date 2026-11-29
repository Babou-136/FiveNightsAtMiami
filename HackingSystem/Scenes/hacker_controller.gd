
extends Node

@onready var camera = $"../Camera2D"
@onready var hacker_stats = $HackerStats
@onready var hacker_ui = $HackerUI
@onready var open_sound = $OpenSound

var current_target: Node2D = null

func _ready() -> void:
	hacker_ui.quickhack_menu.quickhack_selected.connect(
		_on_quickhack_selected
	)

	hacker_stats.ram_changed.connect(hacker_ui.update_ram)

	hacker_ui.update_ram(
		hacker_stats.current_ram,
		hacker_stats.max_ram
	)

	set_hacker_mode(false)

func _unhandled_input(event: InputEvent) -> void:
	if not camera.free_mode:
		return

	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			select_target()

func select_target() -> void:
	var space_state = camera.get_viewport().world_2d.direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = camera.get_global_mouse_position()
	query.collide_with_bodies = true
	query.collide_with_areas = false

	var results = space_state.intersect_point(query)

	if results.is_empty():
		print("pas de target")
		deselect_target()
		return

	var target = results[0].collider
	var hack_component = null

	var current = target

	while current != null:
		hack_component = current.get_node_or_null("HackComponent")

		if hack_component != null:
			target = current
			break

		current = current.get_parent()

	if hack_component == null:
		print("pas de hack component")
		deselect_target()
		return

	current_target = target
	print("target trouvée", target)
	open_sound.play()
	hacker_ui.open_quickhack_menu(
		target,
		hack_component.get_available_hacks()
	)

func deselect_target() -> void:
	current_target = null
	hacker_ui.close_quickhack_menu()

func _on_quickhack_selected(hack: QuickhackData) -> void:
	if not is_instance_valid(current_target):
		return

	if not hacker_stats.consume_ram(hack.cost):
		print("RAM insuffisante")
		return

	hack.execute(current_target)

	deselect_target()
	
func set_hacker_mode(enabled: bool) -> void:
	hacker_ui.visible = enabled
	set_process_unhandled_input(enabled)
