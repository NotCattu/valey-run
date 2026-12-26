extends Node2D

var speed = 300
var direction = Vector2(1,0)
var screen_size = Vector2()
var window_size = Vector2(200, 200)
var idle_timer = 0.0
var is_idling = false
@onready var animated_sprite = $AnimatedSprite2D
@onready var area = $Area2D
var is_dragging = false
var drag_offset = Vector2()
var clicks = 0
var dead = false
var press_pos = Vector2i.ZERO
var last_mouse_x := 0



func _ready():
	screen_size = Vector2(DisplayServer.screen_get_size())
	animated_sprite.play("run")
	area.input_event.connect(_on_area_input)
	$Label.hide()
	
	
func _physics_process(delta: float) -> void:
	if dead or hurt:
		return
	if is_dragging:
		var mouse_x = DisplayServer.mouse_get_position().x
		if mouse_x > last_mouse_x:
			animated_sprite.flip_h = false
		elif mouse_x < last_mouse_x:
			animated_sprite.flip_h = true
		last_mouse_x = mouse_x
		
		var mouse_y = DisplayServer.mouse_get_position().y
		if mouse_y < last_mouse_y:
			animated_sprite.play("fly")
		elif mouse_y > last_mouse_y:
			animated_sprite.play("fall")
		last_mouse_y = mouse_y
		
	elif is_idling:
		animated_sprite.play("Idle")
	else:
		animated_sprite.play("run")
	if is_dragging:
		var mouse_pos = Vector2(DisplayServer.mouse_get_position())
		var new_win_pos = mouse_pos - drag_offset
		DisplayServer.window_set_position(Vector2i(new_win_pos))
		return DisplayServer.window_set_position(Vector2i(new_win_pos))
	
		
	if is_idling:
		idle_timer -= delta
		if idle_timer <= 0:
			is_idling = false
			speed = 300
			animated_sprite.play("run")
		return
		
	var window_position = Vector2(DisplayServer.window_get_position())
	window_position += direction * speed * delta
	print(window_position)
	window_position.x = clamp(window_position.x, 0, screen_size.x - get_window().size.x)
	window_position.y = clamp(window_position.y, 0, screen_size.y - get_window().size.y)

	DisplayServer.window_set_position(Vector2i(window_position))
	if window_position.x >= screen_size.x - get_window().size.x: direction.x = -1
	if window_position.x <= 0: direction.x = 1
	#print(window_position.x, " / ", screen_size.x - get_window().size.x, " / ", direction.x)
	if window_position.x <= 0:
		direction.x = 1
		if window_position.x >= screen_size.x - get_window().size.x:
			direction.y = -1
			
	animated_sprite.flip_h = !animated_sprite.flip_h
	#maybe_idle()
	$AnimatedSprite2D.flip_h = direction.x < 0
	if window_position.y <= 0:
		direction.y= 1
	if window_position.y >= screen_size.y - get_window().size.y:
		direction.y = -1
		#maybe_idle()
	
func maybe_idle():if randf() < 0.3:
	is_idling = true
	idle_timer = randf_range(1.0, 3.0)
	var r = randi() % 3
	if r == 0:
			animated_sprite.play("Idle")
			#speed = 0
	
func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			animated_sprite.scale = (animated_sprite.scale * 1.1).clamp(Vector2(0.5, 0.5), Vector2(1.5, 1.5))
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			animated_sprite.scale = (animated_sprite.scale / 1.1).clamp(Vector2(0.5, 0.5), Vector2(1.5, 1.5))
			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			
			$Label.text = "Xodna yarr.."
			$Label.visible = true
			if event.pressed:
				is_dragging = true
				press_pos = DisplayServer.mouse_get_position()
				$Label.show()
				var mouse_pos = Vector2(DisplayServer.mouse_get_position())
				var win_pos = Vector2(DisplayServer.window_get_position())
				drag_offset = mouse_pos - win_pos
			else:
				is_dragging = false
				$Label.hide()
				if Vector2(DisplayServer.mouse_get_position() - press_pos).length() < 5:
					pet_clicked()
							
						
				
func die_and_recover():
	dead = true
	animated_sprite.play("death")
	await get_tree().create_timer(3.0).timeout
	is_idling = false
	animated_sprite.play("run")
	clicks = 0
	dead = false
var taps = 0
var hurt = false
var last_click = 0
var last_mouse_y = 0

func pet_clicked():
	if dead:
		return
	var now = Time.get_ticks_msec()
	var is_double = now - last_click < 300
	last_click = now
	
	if is_double:
		last_click = 0
		clicks = max(clicks - 1,0)
		attack()
	else:
		clicks += 1
		if clicks > 5:
			die_and_recover()
		else:
			take_hit()
	
func take_hit():
	hurt = true
	animated_sprite.play("take hit")
	await animated_sprite.animation_finished
	hurt = false
	
func attack():
	hurt = true
	animated_sprite.play(["attack 1", "attack 2"].pick_random())
	await animated_sprite.animation_finished
	hurt = false
	
	
	
		
		
		
	
	
	
				
