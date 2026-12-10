extends Node

@warning_ignore("unused_signal") signal body_created(body : Node2D)
@warning_ignore("unused_signal") signal remove_body_from_menu(index : int)
@warning_ignore("unused_signal") signal update_mass(index : float, mass : float)

@warning_ignore("unused_signal") signal time_scale_changed(value : float)

# signals from bodylabels
@warning_ignore("unused_signal") signal create_orbiter(body : Node2D)
@warning_ignore("unused_signal") signal change_camera_pos(body : Node2D)

const GRAVITATIONAL_CONST : float = 6.6743 * pow(10, -11)
var time_scale : float = 1.0
var old_time_scale : float = 1.0
var body_count : int = 1
var is_targeting : bool = false


func scientific_num_display(num : float) -> String:
	var main : float = log(num)/log(10)
	var exponent : int = floori(main)
	
	main -= exponent
	main = pow(10, main)
	
	main = round(main*100)
	main /= 100
	
	return str(main) + "e" + str(exponent)
