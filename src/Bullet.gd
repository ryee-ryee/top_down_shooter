extends RigidBody2D

var explosion = preload("res://src/explosion.tscn")

func _ready():
	
	contact_monitor = true
	contacts_reported = 1
	print("Bullet ready - Layers: ", collision_layer, " Masks: ", collision_mask)

func _on_Bullet_body_entered(body):
	if !body:
		return  
		
	print("Collided with: ", body.name, " | Groups: ", body.get_groups())
	
	if body.is_in_group("Player"):
		print("Ignoring collision with player/enemy")
		return

	var explosion_instance = explosion.instance()
	explosion_instance.position = global_position
	var scene_root = get_tree().current_scene
	if scene_root:
		scene_root.call_deferred("add_child", explosion_instance)
	else:
		get_parent().call_deferred("add_child", explosion_instance)
	
	queue_free()
