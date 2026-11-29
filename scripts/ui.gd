extends CanvasLayer

@onready var body_labels_container = $InfoContainer/VBoxContainer

@onready var spin_box = $SliderContainer/HBoxContainer/SpinBox
@onready var h_slider = $SliderContainer/HSlider

@onready var body_labels_preload = preload("res://scenes/body_labels.tscn")
@onready var body_creator_preload = preload("res://scenes/body_creator.tscn")

@onready var camera : Camera2D = get_parent().get_node("Camera2D")

@onready var count : int = 1
var body_creator : Control
var targeted_body : Node2D


func _ready():
	Global.time_scale_changed.connect(_on_h_slider_value_changed)
	Global.remove_body_from_menu.connect(remove_body_from_menu)
	Global.update_mass.connect(update_mass)
	Global.change_camera_pos.connect(reposition_camera)


func _input(event : InputEvent):
	if event.is_action_pressed("create_body"):
		instantiate_body_creator(event.position)
	if event.is_action_pressed("pause"):
		if h_slider.value == 0:
			_on_h_slider_value_changed(1)
		else:
			_on_h_slider_value_changed(0)
	if body_creator == null:
		if event.is_action_pressed("left_click"):
			for body : Node2D in get_tree().get_nodes_in_group("Bodies"):
				var pos = camera.get_global_mouse_position()
				if (pos.x > body.position.x - body.radius && pos.x < body.position.x + body.radius && 
					pos.y > body.position.y - body.radius && pos.y < body.position.y + body.radius):
					remove_body_from_menu(body.index)
					body.queue_free()
		return
	
	if event.is_action_pressed("enter"):
		body_creator._on_submit_button_pressed()
	if event.is_action_pressed("esc"):
		Global.is_targeting = false
		Global.time_scale = 1
		body_creator.queue_free()
	if event.is_action_pressed("left_click"):
		if (event.position.x < body_creator.position.x || event.position.x > body_creator.position.x + body_creator.size.x || 
			event.position.y < body_creator.position.y || event.position.y > body_creator.position.y + body_creator.size.y):
			Global.time_scale = 1
			body_creator.queue_free()


func _process(_delta):	
	# this just works because the group stores nodes the same order as the container
	for i in get_tree().get_nodes_in_group("Bodies").size():
		var body_label = body_labels_container.get_child(i)
		var body = get_tree().get_nodes_in_group("Bodies").get(i)
		
		body_label.velocity = body.velocity
		body_label.acceleration = body.acceleration
		body_label.set_texts()


func _physics_process(_delta):
	if Global.is_targeting && targeted_body != null:
		camera.position = targeted_body.position


func reposition_camera(index : int):
	for body in get_tree().get_nodes_in_group("Bodies"):
		if body.index == index:
			targeted_body = body
			Global.is_targeting = true


func add_body_to_menu(body : Node2D):
	var new_body_label = body_labels_preload.instantiate()
	new_body_label.index = count
	new_body_label.velocity = body.velocity
	new_body_label.acceleration = body.acceleration
	new_body_label.mass_value = body.raw_mass_value
	new_body_label.mass_exponent = body.raw_mass_exponent
	
	body_labels_container.add_child(new_body_label)
	count += 1
	# DEBUG 
	# CHECKING IF NODE GROUP STILL KEEPS THE SAME ORDER AS THE CONTAINER:
	#print(" --- ")
	#print(" - Body: ")
	#for bodyy in body_labels_container.get_children():
	#	print(bodyy.index)
	#print(" - \n - Labels")
	#for label in get_tree().get_nodes_in_group("Bodies"):
	#	print(label.index)
	#print("")
	#print("")


func remove_body_from_menu(index : int):
	for label in body_labels_container.get_children():
		if label.index == index:
			label.queue_free()


func update_mass(body : Node2D):
	for label in body_labels_container.get_children():
		if label.index == body.index:
			label.mass_value = body.raw_mass_value
			label.mass_exponent = body.raw_mass_exponent


func instantiate_body_creator(mouse_position : Vector2):
	if body_creator != null:
		body_creator.queue_free()
	
	h_slider.value = 0
	
	
	body_creator = body_creator_preload.instantiate()
	add_child(body_creator)
	
	body_creator.position = mouse_position
	if get_window().size.y - body_creator.position.y <= body_creator.get_size().y:
		body_creator.position.y -= body_creator.get_size().y
	if get_window().size.x - body_creator.position.x < body_creator.get_size().x:
		body_creator.position.x -= body_creator.get_size().x
	
	body_creator.set_body_position(camera.get_global_mouse_position())


func _on_spin_box_value_changed(value):
	h_slider.value = value
	
	Global.time_scale = value


func _on_h_slider_value_changed(value):
	spin_box.value = value


func _on_pause_button_pressed():
	Global.time_scale = 0.0
	_on_h_slider_value_changed(0.0)


func _on_play_button_pressed():
	if Global.time_scale == 0.0:
		Global.time_scale = 1.0
		_on_h_slider_value_changed(1.0)
