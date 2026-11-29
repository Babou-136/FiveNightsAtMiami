extends QuickhackData
class_name ExplodeQuickhack

func execute(target: Node2D) -> void:
	if target.has_method("request_explode"):
		target.request_explode.rpc_id(
			target.get_multiplayer_authority()
		)
