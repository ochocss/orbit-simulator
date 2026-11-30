extends Panel

@export var index : int = 0
@export var velocity : Vector2 = Vector2(0, 0)
@export var acceleration : Vector2 = Vector2(0, 0)
@export var mass_value : float = 1.0
@export var mass_exponent : int = 10

@onready var velocity_label = $MarginContainer/HContainer/TextVContainer/VelocityLabel
@onready var acceleration_label = $MarginContainer/HContainer/TextVContainer/AccelerationLabel
@onready var mass_label = $MarginContainer/HContainer/TextVContainer/MassLabel
@onready var index_label = $MarginContainer/HContainer/IndexLabel


func _ready():
	index_label.text = str(index)
	set_texts()
	mass_label.text = "Mass: " + str(mass_value) + "e" + str(mass_exponent)


func set_texts():
	velocity_label.text = "Velocity: (" + str(snappedf(velocity.x, 0.001)) + ", " + str(snappedf(velocity.y, 0.001)) + ")"
	acceleration_label.text = "Acceleration: (" + str(snappedf(acceleration.x, 0.001)) + ", " + str(snappedf(acceleration.y, 0.001)) + ")"


func set_mass(text : String):
	mass_label.text = text


func _on_add_button_pressed():
	pass # Replace with function body.


func _on_find_button_pressed():
	Global.change_camera_pos.emit(index)


func _on_delete_button_pressed():
	for body in get_tree().get_nodes_in_group("Bodies"):
		if body.index == index:
			body.queue_free()
			queue_free()
