extends KinematicBody2D

var movespeed = 500
var bullet_speed = 3000
var bullet = preload("res://src/Bullet.tscn")
var bullet_count = 10
var max_health = 100
var current_health = 100

onready var shield_sprite = $Shield
var shield_duration = 5.0
var shield_active = false
var shield_timer = 0.0
var shield_charge = 0
var shield_max_charge = 100
var shield_charging = true
var flash_duration = 0.1
var flash_timer = 0.0
var is_modulated = false
var modulation_duration = 0.5
var modulation_timer = 0.0
var blood_alpha = 0.0
var blood_fade_speed = 1.5
var taking_damage = false
var damage_timer = 0.0
var damage_interval = 1.0
var heal_anim_timer = 0.0
var heal_anim_playing = false

onready var gameover = get_node("death/AnimationPlayer")
onready var health_bar = $Camera2D/CanvasLayer/TextureRect/hpBar
onready var shield_bar = $Camera2D/CanvasLayer/TextureRect3/skills/TextureProgress
onready var shield_button = $Camera2D/CanvasLayer/TextureRect3/skills2

func _ready():
	set_process_unhandled_input(true)
	set_pause_mode(PAUSE_MODE_PROCESS)
	update_light_status()

	shield_bar.value = 0
	shield_button.disabled = true
	shield_sprite.visible = false
	shield_button.modulate = Color(1, 1, 1, 0.5)
	$Camera2D/CanvasLayer/menu.visible = false
	get_tree().paused = false
	
	shield_button.connect("pressed", self, "_on_skill2_pressed")

func _physics_process(delta):
	if get_tree().paused:
		return
	
	var motion = Vector2()
	if Input.is_action_pressed("up"):
		motion.y -= 1
	if Input.is_action_pressed("down"):
		motion.y += 1
	if Input.is_action_pressed("right"):
		motion.x += 1
	if Input.is_action_pressed("left"):
		motion.x -= 1

	motion = motion.normalized()
	move_and_slide(motion * movespeed)
	look_at(get_global_mouse_position())

	if Input.is_action_just_pressed("LMB"):
		fire()

	if Input.is_action_just_pressed("shield_key") and not shield_active and shield_charge >= 100:
		activate_shield()
	
	toggle_light()

	if flash_timer > 0:
		flash_timer -= delta
		if flash_timer <= 0:
			get_node("gun_flash").visible = false

	
	if shield_charging and not shield_active:
		shield_charge += 5 * delta
		shield_charge = min(shield_charge, shield_max_charge)
		shield_bar.value = shield_charge
		if shield_charge >= shield_max_charge:
			shield_button.disabled = false
			shield_button.modulate = Color(1, 1, 1, 1)

	if shield_active:
		shield_timer -= delta
		if shield_timer <= 0:
			deactivate_shield()
	
	if is_modulated:
		modulation_timer -= delta
		if modulation_timer <= 0:
			$Sprite.modulate = Color(1, 1, 1, 1)
			is_modulated = false
	
	if blood_alpha > 0:
		blood_alpha -= delta * blood_fade_speed
		blood_alpha = max(blood_alpha, 0)
		$Camera2D/CanvasLayer/blood_splatter.modulate.a = blood_alpha

		if blood_alpha == 0:
			$Camera2D/CanvasLayer/blood_splatter.visible = false
	if taking_damage:
		damage_timer -= delta
		if damage_timer <= 0:
			take_damage(10)
			damage_timer = damage_interval
	if heal_anim_playing:
		heal_anim_timer -= delta
		if heal_anim_timer <= 0:
			$healing_anim.stop()
			$healing_anim.visible = false
			heal_anim_playing = false

func fire():
	if bullet_count <= 0:
		print("Out of ammo!")
		get_node("Camera2D/CanvasLayer/no ammo").visible = true
		get_node("gun_flash").visible = false
		if $dry_sound.playing:
			$dry_sound.stop()
		$dry_sound.play()
		return

	bullet_count -= 1
	get_node("Camera2D/CanvasLayer/ammo").text = "%d" % bullet_count
	
	var bullet_instance = bullet.instance()
	var forward_offset = Vector2(40, 0).rotated(rotation)
	bullet_instance.position = global_position + forward_offset
	bullet_instance.rotation_degrees = rotation_degrees
	bullet_instance.apply_impulse(Vector2(), Vector2(bullet_speed, 0).rotated(rotation))
	get_tree().get_root().call_deferred("add_child", bullet_instance)

	var flash = get_node("gun_flash")
	flash.visible = true
	flash_timer = flash_duration

	$fire.visible = true
	$fire.play("firing")

	$gun_sound.stop()
	$gun_sound.play()
	$gun_sound_timer.start()


func kill():
	#get_tree().reload_current_scene()
	get_node("death").visible = true
	gameover.play("death")
	get_tree().paused = true

func _on_Area2D_body_entered(body):
	if "enemy" in body.name:
		taking_damage = true
		damage_timer = 0.0
	else:
		taking_damage = false

func take_damage(amount, from_bullet = false):
	if shield_active:
		print("Shield absorbed damage!")
		return

	current_health -= amount
	current_health = max(current_health, 0)
	health_bar.value = current_health
	
	if not from_bullet:
		var blood = $Camera2D/CanvasLayer/blood_splatter
		blood.visible = true
		blood_alpha = 1.0
		blood.modulate.a = blood_alpha
		
		$Sprite.modulate = Color(1, 0, 0)
		is_modulated = true
		modulation_timer = modulation_duration

	if current_health <= 0:
		kill()

func _on_fire_animation_finished():
	$fire.visible = false

func add_bullets(amount):
	bullet_count += amount
	print("Picked up bullets! Total:", bullet_count)
	get_node("Camera2D/CanvasLayer/no ammo").visible = false
	get_node("Camera2D/CanvasLayer/ammo").text = "%d" % bullet_count
	$dry_sound.stop()

func add_life(amount):
	current_health = min(current_health + amount, max_health)
	health_bar.value = current_health

	$healing_anim.visible = true
	$healing_anim.play("healing")
	heal_anim_timer = 0.5
	heal_anim_playing = true


func toggle_light():
	if Input.is_action_just_pressed("toggle_light"):
		var light_node = get_node("Light2D")
		light_node.visible = not light_node.visible
		update_light_status()

func toggle_gun_flash():
	var flash = get_node("gun_flash")
	flash.visible = true
	flash_timer = flash_duration

func update_light_status():
	var status_label = get_node("Camera2D/CanvasLayer/TextureRect/light_status")
	if get_node("Light2D").visible:
		status_label.text = "ON"
	else:
		status_label.text = "OFF"

func _on_gun_sound_timer_timeout():
	$gun_sound.stop()
	$dry_sound.stop()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		$Camera2D/CanvasLayer/menu.visible = true
		toggle_pause()
		
func toggle_pause():
	var paused = !get_tree().paused
	get_tree().paused = paused
	if not paused:
		$Camera2D/CanvasLayer/menu.visible = false

func activate_shield():
	shield_sprite.visible = true
	shield_active = true
	shield_timer = shield_duration
	shield_button.disabled = true
	shield_button.modulate = Color(1, 1, 1, 0.5)
	shield_charge = 0
	shield_bar.value = 0

func deactivate_shield():
	shield_sprite.visible = false
	shield_active = false

func _on_skills2_pressed():
	if shield_charge >= shield_max_charge:
		activate_shield()
