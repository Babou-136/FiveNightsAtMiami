extends Node
class_name HackComponent

@export var available_hacks: Array[QuickhackData] = []

func get_available_hacks() -> Array[QuickhackData]:
	return available_hacks

func execute_hack(hack_id: String):
	print("Hack exécuté : ", hack_id)
