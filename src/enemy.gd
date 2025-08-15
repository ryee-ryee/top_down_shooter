extends KinematicBody2D

var motion = Vector2()
var is_dead = false
onready var blood = $blood

func _ready():
	blood.visible = false

func _physics_process(delta):
	if is_dead:
		return

	var player = get_parent().get_node("Player")
	position += (player.position - position) / 50
	look_at(player.position)

	move_and_collide(motion)

func _on_Area2D_body_entered(body):
	if "Bullet" in body.name and not is_dead:
		is_dead = true
		blood.visible = true
		blood.play("bloods")

		var parent = get_parent()
		remove_child(blood)
		parent.add_child(blood)
		blood.global_position = global_position
		queue_free()
