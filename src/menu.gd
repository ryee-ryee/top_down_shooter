extends TextureRect

func _ready():
	pass


	

func restart_game():
	get_tree().change_scene("res://src/Player.tscn")

func _on_Button_pressed():
	restart_game()
	print("Restarting game...")

func _on_Button2_pressed():
	get_tree().paused = false
	get_tree().change_scene("res://src/home.tscn")

func _on_Button3_pressed():
	get_tree().paused = false
	get_tree().quit()
