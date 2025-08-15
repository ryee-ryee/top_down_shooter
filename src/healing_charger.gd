extends Area2D

func _ready():
	connect("body_entered", self, "_on_body_entered")

func _on_body_entered(body):
	if body.name == "Player":
		if body.has_method("add_life") and body.current_health < body.max_health:
			body.add_life(10)
			queue_free()
