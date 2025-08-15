extends CanvasLayer

var load_progress := 0
var is_loading := false

func _ready():
	$TextureRect/LoadingBar.visible = false

func _on_play_pressed():
	$TextureRect/play.visible = false
	$TextureRect/LoadingBar.visible = true
	is_loading = true
	load_progress = 0
	$TextureRect/LoadingBar.value = 0

func _process(delta):
	if is_loading:
		load_progress += delta * 90
		$TextureRect/LoadingBar.value = load_progress
		
		if load_progress >= 100:
			is_loading = false
			get_tree().change_scene("res://src/Player.tscn")
