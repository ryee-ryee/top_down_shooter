extends Area2D

export var load_speed := 30  # % per second
onready var progress_bar = $TextureProgress


var player_ref = null  # Will hold the player node

func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")
	progress_bar.value = 0
	progress_bar.visible = false

func _process(delta):
	if player_ref != null:
		progress_bar.visible = true
		progress_bar.value += load_speed * delta
		
		if progress_bar.value >= 100:
			progress_bar.value = 100
			if player_ref.has_method("add_bullets"):
				player_ref.add_bullets(5)
			queue_free()
	else:
		if progress_bar.value > 0:
			progress_bar.value = max(0, progress_bar.value - load_speed * delta)
		else:
			progress_bar.visible = false

func _on_body_entered(body):
	if body.name == "Player":
		player_ref = body
		$Reload.play()
func _on_body_exited(body):
	if body == player_ref:
		player_ref = null
