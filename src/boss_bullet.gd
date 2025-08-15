extends RigidBody2D

export var speed = 3200
export var damage = 0.5
var direction = Vector2()

func _ready():
	connect("body_entered", self, "_on_bullet_body_entered")
	apply_central_impulse(direction.normalized() * speed)


func _on_bullet_body_entered(body):
	if "Player" in body.name and body.has_method("take_damage"):
		body.take_damage(damage, true)
		print("hit with",body.name)
	queue_free()

func _on_VisibilityNotifier2D_screen_exited():
	queue_free()
