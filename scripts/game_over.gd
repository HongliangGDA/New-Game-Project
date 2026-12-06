extends CanvasLayer

func _ready():
	hide()

func show_game_over():
	show()
	get_tree().paused = true

func _on_restart_button_pressed():
	get_tree().paused = false
	killzone.restart_level()
