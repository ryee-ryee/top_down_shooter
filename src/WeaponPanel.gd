extends Control

var weapons = ["pistol", "rifle", "grenade"]
var current_index = 0

func _ready():
	
	update_selection()
	
	

func _input(event):
	if event.is_action_pressed("ui_left"):
		switch_weapon(-1)  # Move left
	elif event.is_action_pressed("ui_right"):
		switch_weapon(1)   # Move right

func switch_weapon(direction):
	
	current_index = (current_index + direction) % weapons.size()
	if current_index < 0:
		current_index = weapons.size() - 1
	
	update_selection()
	print("Switched to: ", weapons[current_index])

func update_selection():
	for i in range(weapons.size()):
		var button = $ColorRect/HBoxContainer.get_node(weapons[i])
		
		if i == current_index:
			
			button.modulate = Color(1, 1, 1)
			button.rect_scale = Vector2(1.1, 1.1)
		else:
			# Reset other buttons
			button.modulate = Color(0.7, 0.7, 0.7)
			button.rect_scale = Vector2(1.0, 1.0)


func get_selected_style():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.6, 1.0, 0.7) 
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_color = Color(1, 1, 1, 0.8)  # White border
	return style
