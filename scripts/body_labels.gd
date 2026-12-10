extends Panel

@export var body : Node2D

@onready var velocity_label = $MarginContainer/HContainer/TextVContainer/VelocityLabel
@onready var acceleration_label = $MarginContainer/HContainer/TextVContainer/AccelerationLabel
@onready var mass_label = $MarginContainer/HContainer/TextVContainer/MassLabel
@onready var index_label = $MarginContainer/HContainer/IndexLabel


func _ready():
	body.label = self
	index_label.text = str(body.index)
	mass_label.text = "Mass: " + str(body.raw_mass_value) + "e" + str(body.raw_mass_exponent)
	_process(0)


func _process(_delta: float) -> void:
	velocity_label.text = "Velocity: (" + str(snappedf(body.velocity.x, 0.001)) + ", " + str(snappedf(body.velocity.y, 0.001)) + ")"
	acceleration_label.text = "Acceleration: (" + str(snappedf(body.acceleration.x, 0.001)) + ", " + str(snappedf(body.acceleration.y, 0.001)) + ")"


func set_mass(text : String):
	mass_label.text = text


func _on_add_button_pressed():
	Global.create_orbiter.emit(body)


func _on_find_button_pressed():
	Global.change_camera_pos.emit(body)


func _on_delete_button_pressed():
	body.queue_free()
	queue_free()
