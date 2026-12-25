extends Node2D

var screen_size:Vector2
var ran_x:float
var ran_y:float
var speed:float=20
var target_pos:Vector2
var margin:float=0
var ideal_time:float=0
var t1:float=0
var t2:float=0
var next_ideal_check:float=randf_range(60, 150)
var pt_count:int=0
var is_in_anim:bool=false
var pick_new_spd:bool=false
var is_on_screen:bool=false
var click:bool=false
var dragging:bool=false
var drag_offset:Vector2
var mouse_pos:Vector2
var time_str=Time.get_time_string_from_system().left(5)
var is_petting:bool=false
var mouse_hover:bool=false
@onready var win_size: Vector2 = Vector2(get_viewport_rect().size/2)
@onready var win_pos:Vector2=Vector2(get_window().position)


func pick_target() -> void:
	if pt_count%7!=0 and randf()<0.2:
		return
	screen_size = Vector2(DisplayServer.screen_get_size())-Vector2(get_window().size)
	ran_x = randf_range(margin,screen_size.x-margin)
	ran_y = randf_range(margin,screen_size.y-margin)
	target_pos = Vector2(ran_x, ran_y)
	pt_count+=1


func ideal(ct:float) -> void:
	if t1 >= next_ideal_check:
		t1 = 0
		next_ideal_check=randf_range(60, 150)
		if randf() < 0.25 and ideal_time <= 0:
			ideal_time=randf_range(30,150)
			speed=randf_range(0,5)
	if ideal_time>0:
		$AnimatedSprite2D.play("sleeping")
		is_on_screen=true
		ideal_time-=ct
	elif ideal_time<=0:
		if pick_new_spd==true:
			speed=randf_range(15,30)
			pick_new_spd=false
		$AnimatedSprite2D.play("awake")
		is_on_screen=true
		ideal_time=0


func appear() -> void:
	is_in_anim = true
	$Anim.show()
	$Anim.play("appear")
	await get_tree().process_frame
	$AnimatedSprite2D.show()
	$AnimatedSprite2D.play("awake")
	is_on_screen = true
	await $Anim.animation_finished
	$Anim.hide()
	is_in_anim = false
	pick_new_spd = true


func disappear(instant:bool=false) -> void:
	if not is_on_screen:
		return
	if (is_on_screen and t2 > 150 and randf() < 0.35) or instant==true:
		t2 = 0
		is_in_anim = true
		$Anim.show()
		$Anim.play("disappear")
		await get_tree().process_frame
		$AnimatedSprite2D.hide()
		is_on_screen = false
		await $Anim.animation_finished
		$Anim.hide()
		is_in_anim = false


func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
			click=true
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			dragging=true
			mouse_pos=Vector2(DisplayServer.mouse_get_position())
			drag_offset=mouse_pos-win_pos
		else:
			dragging=false
		if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_DOWN or  event.button_index == MOUSE_BUTTON_WHEEL_UP):
			$AnimatedSprite2D/CPUParticles2D.emitting=true
			is_petting=true
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			OS.shell_open("https://github.com/Safal027")
			OS.shell_open("https://www.google.com/search?q=cute+ghost")
		

func pet()->void:
	if is_petting and mouse_hover==true:
		$AnimatedSprite2D.play("petting")
		speed=randf_range(1,5)
	elif is_petting and mouse_hover==false:
		is_petting=false
		pick_new_spd = true


func _ready() -> void:
	$AnimatedSprite2D/Label.visible=false
	
	$AnimatedSprite2D/CPUParticles2D.direction=Vector2.UP
	$AnimatedSprite2D/CPUParticles2D.scale_amount_min = 0.5
	$AnimatedSprite2D/CPUParticles2D.scale_amount_max = 0.5
	
	$AnimatedSprite2D.position = Vector2((win_size/2))
	$Area2D.position = Vector2((win_size/2))
	
	appear()
	pick_target()
	$Area2D.input_event.connect(_on_area_input)
	
	$Area2D.mouse_entered.connect(func():
		$AnimatedSprite2D.scale = Vector2(1.1, 1.1)
		if is_on_screen:
			$AnimatedSprite2D/Label.text = "Scaryy!\n" + time_str + "\n"
			$AnimatedSprite2D/Label.visible = true
			mouse_hover=true)
			

	$Area2D.mouse_exited.connect(func():
		$AnimatedSprite2D.scale = Vector2(1, 1)
		$AnimatedSprite2D/Label.visible = false
		mouse_hover=false)


func _process(ct: float) -> void:
	if mouse_hover:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array ([Vector2(20, 0), Vector2(190, 0), Vector2(190, 185), Vector2(20, 185)]))
	else:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array ([Vector2(20, 30), Vector2(110, 30), Vector2(110, 120), Vector2(20, 120)]))
		
	time_str = Time.get_time_string_from_system().left(5)
	
	$AnimatedSprite2D/CPUParticles2D.gravity = Vector2(randf_range(-1000,1000),-250)
	
	if is_in_anim:
		return
		
	if dragging:
		mouse_pos = Vector2(DisplayServer.mouse_get_position())
		win_pos = mouse_pos - drag_offset
		DisplayServer.window_set_position(Vector2i(win_pos))
		return
	
	t1+=ct
	t2+=ct
	win_pos = win_pos.move_toward(target_pos, speed * ct)
	get_window().position = Vector2i(win_pos.round())
	if win_pos.distance_to(target_pos) < 1:
		pick_new_spd=true
		pick_target()
		
	if is_on_screen:
		ideal(ct)
		disappear(click)
		click=false
		pet()
	elif t2 > 15:
		t2 = 0
		if randf() < 0.8:
			appear()
			
	if not is_on_screen:
		speed=0
		
