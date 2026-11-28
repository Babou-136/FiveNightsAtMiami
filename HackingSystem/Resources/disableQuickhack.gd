extends QuickhackData
class_name DisableQuickhack

func execute(target: Node2D) -> void:
	if target.has_method("request_disable"):
		target.request_disable.rpc_id(
			target.get_multiplayer_authority(),
			duration
		)
