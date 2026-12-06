extends Area2D

func _on_body_entered(body: Node2D) -> void:
	
	if body.is_in_group("Player"):
		CheckpointManager.save_checkpoint(body.global_position)
