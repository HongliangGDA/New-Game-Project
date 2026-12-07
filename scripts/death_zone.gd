extends Area2D

func _on_body_entered(body: Node2D) -> void:
	print("DeathZone detected: ", body.name)

	if body.name == "Player":
		body.die()
