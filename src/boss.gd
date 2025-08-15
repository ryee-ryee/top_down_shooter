extends KinematicBody2D
export(PackedScene) var BossBullet = preload("res://src/boss_bullet.tscn")
export var fire_rate = 10.0
var fire_timer = 0.0
var target = null
func _process(delta):
	if target:
		var angle_to_player = (target.global_position - global_position).angle()
		rotation = lerp_angle(rotation, angle_to_player, 0.1)
		fire_timer += delta
	if fire_timer >= 1.0 / fire_rate:
		shoot()
		fire_timer = 0.0

func shoot():
	var dir = (target.global_position - global_position).normalized()
	
	for muzzle in [$Muzzle, $Muzzle2]:
		var bullet = BossBullet.instance()
		bullet.global_position = muzzle.global_position
		bullet.direction = dir
		bullet.rotation = dir.angle()
		get_parent().add_child(bullet)


func _on_Area2D_body_entered(body):
	if ("Player") in body.name:
		target = body
		print("player")
	
func _on_Area2D_area_exited(area):
	target = null
