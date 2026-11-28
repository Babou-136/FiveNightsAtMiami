extends Control

signal quickhack_selected(hack: QuickhackData)

@onready var target_name = $PanelContainer/VBoxContainer/TargetName
@onready var quickhack_list = $PanelContainer/VBoxContainer/QuickhackList

func _ready():
	visible = false

func open(target: Node2D, hacks: Array[QuickhackData]) -> void:
	visible = true

	target_name.text = target.name

	# Supprimer les anciens boutons
	for child in quickhack_list.get_children():
		child.queue_free()

	# Créer les boutons
	for hack in hacks:
		var button = Button.new()
		button.text = "%s  |  %d RAM" % [hack.display_name, hack.cost]

		button.pressed.connect(
			func():
				quickhack_selected.emit(hack)
		)

		quickhack_list.add_child(button)


func close() -> void:
	visible = false
