extends Node

@onready var camera : Camera3D = $"../../Head/Camera3D"
@onready var floor_detect : RayCast3D = $"../../Floor_detect"
@onready var aim_marker : Marker3D = $"../../Head/Camera3D/Marker3D"

var mouse_motion := Vector2.ZERO
var Camera_lock : bool = false
var Holding_object = null

func control(sensitivity, head, uInput, limit) :
	# Detect mouse input and translate it to camera rotation / Détecte le mouvement de la souris et le traduit en rotation de la caméra
	# Rotate acts like an anchor for the movement / le rotate sert de poteau pour la rotation de la caméra
	if uInput is InputEventMouseMotion :
		mouse_motion = uInput.relative
		if !Camera_lock :
			head.rotate_y(-uInput.relative.x * sensitivity)
			camera.rotate_x(-uInput.relative.y * sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-limit), deg_to_rad(limit))

func aim_interaction(aim) : 
	# Aim / Visée
	if Input.is_action_pressed("interact") :
		# Object holding check / Verification d'objet tenable
		if Holding_object == null && aim.is_colliding() :
			var grab_obj = aim.get_collider()
			if grab_obj.is_in_group("grabable") && floor_detect.get_collider() != grab_obj :
				Holding_object = grab_obj
	if Input.is_action_just_pressed("interact") && aim.is_colliding() :
			var interact = aim.get_collider()
			if interact.is_in_group("interactable") :
				print("click")
	
	# Keeping object in hand / Maintien de l'objet en main
	if Holding_object :
		var target = aim_marker.global_position
		var dir = target - Holding_object.global_position
		Holding_object.linear_velocity = dir * 10
	
	# Rotating object in hand / Tourner l'objet en main
	if Holding_object && Input.is_action_pressed("rotate_obj"):
		Camera_lock = true
		Holding_object.rotate_y(mouse_motion.x * 0.01)
		Holding_object.rotate_x(mouse_motion.y * 0.01)
	else : 
		Camera_lock = false
	
	# Release the interact input release the held object / Relacher le click relache l'objet
	if Input.is_action_just_released("interact") && Holding_object :
		var target = aim_marker.global_position
		var dir = target - Holding_object.global_position
		Holding_object.linear_velocity = dir * 4
		Holding_object = null
