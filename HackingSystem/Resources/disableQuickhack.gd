extends QuickhackData
class_name DisableQuickhack


func execute(target: Node2D) -> void:
	if not target.has_method("request_disable"):
		return

	var timer := Timer.new()
	timer.wait_time = startup
	timer.one_shot = true

	target.get_tree().root.add_child(timer)
	timer.start()

	await timer.timeout

	if is_instance_valid(target):
		target.request_disable.rpc_id(
			target.get_multiplayer_authority(),
			duration
		)

	timer.queue_free()
