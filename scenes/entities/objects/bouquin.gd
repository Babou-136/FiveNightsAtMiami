extends Area2D

@export var ui_scene: PackedScene

func _ready():
	add_to_group("chairman_visible")
	input_pickable = true
	input_event.connect(_on_input_event)

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		open_book()

func open_book():
	if ui_scene == null:
		return
	if get_tree().current_scene.camera.free_mode:
		return
	if not get_tree().get_nodes_in_group("book_ui").is_empty():
		return
	var ui = ui_scene.instantiate()
	ui.add_to_group("book_ui")
	get_tree().current_scene.add_child(ui)
