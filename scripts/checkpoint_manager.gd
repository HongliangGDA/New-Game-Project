extends Node

var last_checkpoint: Vector2
var has_checkpoint = false

func save_checkpoint(position: Vector2):
	last_checkpoint = position
	has_checkpoint = true
