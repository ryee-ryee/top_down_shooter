extends CanvasLayer


func _ready():
	pass

func _on_yes_pressed():
	get_tree().reload_current_scene()

func _on_quit_pressed():
	get_tree().quit()
