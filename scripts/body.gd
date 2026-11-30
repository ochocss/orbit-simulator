extends Node2D

@onready var sprite_2d = $Sprite2D
@onready var collision_shape_2d = $Area2D/CollisionShape2D
@onready var mass_label = $Control/MassLabel

@export var index : int = 0
@export var color : Color = Color(1.0, 1.0, 1.0, 1.0)
@export var mass : float = 5 * pow(10, 10)
@export var raw_mass_value : float = 5
@export var raw_mass_exponent : int = 10
@export var radius : int = 5
@export var velocity := Vector2(0.0, 0.0)
@export var acceleration := Vector2(0.0, 0.0)


func _ready():
	sprite_2d.material.set_shader_parameter("my_color", color)
	sprite_2d.scale = Vector2((radius*2)/300.0, (radius*2)/300.0)
	collision_shape_2d.set("shape.radius", radius)
	
	mass_label.text = str(raw_mass_value) + "e" + str(raw_mass_exponent)
	Global.scientific_num_display(mass)


func _physics_process(delta):
	if velocity.x > 400:
		velocity.x = 400
	if velocity.y > 400:
		velocity.y = 400
	
	position.x += velocity.x * Global.time_scale * delta
	position.y += velocity.y * Global.time_scale * delta
	
	velocity.x += acceleration.x * Global.time_scale
	velocity.y += acceleration.y * Global.time_scale
	
	var resultant_force : Vector2
	
	var nodes : = get_tree().get_nodes_in_group("Bodies")
	for node in nodes:
		if node == self:
			continue
		
		var distance = position.distance_to(node.position)
		var angle = position.direction_to(node.position)
		var fg = (Global.GRAVITATIONAL_CONST * mass * node.mass) / (distance * distance)
		
		resultant_force.x += fg * angle.x
		resultant_force.y += fg * angle.y
	
	acceleration.x = resultant_force.x / mass
	acceleration.y = resultant_force.y / mass


func _on_area_2d_area_entered(area):
	var body : Node2D = area.get_parent()
	
	if body.mass > mass:
		return
	
	collide(body)


func collide(body : Node2D):
	var new_mass = mass + body.mass
	
	# linear momentum
	velocity.x = (body.velocity.x * body.mass + velocity.x * mass)/new_mass
	velocity.y = (body.velocity.y * body.mass + velocity.y * mass)/new_mass
	
	mass = new_mass
	mass_label.text = Global.scientific_num_display(mass)
	
	Global.is_targeting = false
	Global.remove_body_from_menu.emit(body.index)
	Global.update_mass.emit(index, mass)
	body.queue_free()
