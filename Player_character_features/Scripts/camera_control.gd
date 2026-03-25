extends Node

# Get necessary node / Récuppère les nodes nécessaire
@onready var camera : Camera3D = $"../../Head/Camera3D"
@onready var floor_detect : RayCast3D = $"../../Floor_detect"
@onready var aim_marker : Marker3D = $"../../Head/Camera3D/Marker3D"
@onready var crosshair_info : Label = $"../../Head/Camera3D/HUD/Crosshair/Crosshair_info"
@onready var door_drag : TextureRect = $"../../Head/Camera3D/HUD/door_drag"

var mouse_motion := Vector2.ZERO
var Camera_lock : bool = false
var Holding_object = null
var Pushing_door = null
var Left_door : bool = false
var Right_door : bool = false

func control(sensitivity, head, uInput, limit) :
	# Detect mouse input and translate it to camera rotation / Détecte le mouvement de la souris et le traduit en rotation de la caméra
	# Rotate acts like an anchor for the movement / le rotate sert de poteau pour la rotation de la caméra
	if uInput is InputEventMouseMotion :
		mouse_motion = uInput.relative
		if !Camera_lock :
			head.rotate_y(-uInput.relative.x * sensitivity)
			camera.rotate_x(-uInput.relative.y * sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-limit), deg_to_rad(limit))

func aim_interaction(aim, player) : 
	# Aim / Visée
	if aim.is_colliding() :
		var collider = aim.get_collider()
		# Show interaction info / Montre l'info d'interaction
		if collider.is_in_group("interactable") :
			crosshair_info.text = "Press [LMB]"

		# Holding click / Click maintenu
		if Input.is_action_pressed("interact") :
			if Holding_object == null :
				if collider.is_in_group("grabable") && floor_detect.get_collider() != collider :
					Holding_object = collider
			if Pushing_door == null :
				if collider.is_in_group("left_hinge_door") && floor_detect.get_collider() != collider :
					print("push left")
					Left_door = true
					Pushing_door = collider
				elif collider.is_in_group("right_hinge_door") && floor_detect.get_collider() != collider :
					print("push right")
					Right_door = true
					Pushing_door = collider

		# Click once / Click unique
		if Input.is_action_just_pressed("interact") :
			if collider.is_in_group("interactable") :
				if collider.has_method("interact") :
					collider.interact()
				else :
					printerr("Object ", collider.name, " has no interactions")
	else : 
		crosshair_info.text = ""
	
	# Keeping object in hand / Maintien de l'objet en main
	if Holding_object && !Pushing_door :
		var target = aim_marker.global_position
		var dir = target - Holding_object.global_position
		Holding_object.linear_velocity = dir * 10
		# Rotating object in hand / Tourner l'objet en main
		if  Input.is_action_pressed("rotate_obj"):
			Camera_lock = true
			Holding_object.rotate_y(mouse_motion.x * 0.01)
			Holding_object.rotate_x(mouse_motion.y * 0.01)
		else : 
			Camera_lock = false
		# Release the interact input release the held object / Relacher le click relache l'objet
		if Input.is_action_just_released("interact") :
			Holding_object.linear_velocity = dir * 4
			Holding_object = null
	
	elif Pushing_door && !Holding_object :
		door_drag.show()
		Camera_lock = true
		# Pulls & push door rotation to the player position - Needs to be reworked -
		var player_side = (player.global_transform.origin - Pushing_door.global_transform.origin).normalized()
		var door_forward = Pushing_door.global_transform.basis.z
		var side = sign(player_side.dot(door_forward))
		if Left_door :
			if side == 1 :
				var torque = -mouse_motion.y * 1.5
				Pushing_door.apply_torque(Pushing_door.global_transform.basis.y * torque)
			if side == -1 :
				var torque = mouse_motion.y * 1.5
				Pushing_door.apply_torque(Pushing_door.global_transform.basis.y * torque)
		if Right_door :
			if side == 1 :
				var torque = mouse_motion.y * 1.5
				Pushing_door.apply_torque(Pushing_door.global_transform.basis.y * torque)
			if side == -1 :
				var torque = -mouse_motion.y * 1.5
				Pushing_door.apply_torque(Pushing_door.global_transform.basis.y * torque)
		if Input.is_action_just_released("interact") : 
			print("release")
			door_drag.hide()
			Left_door = false
			Right_door = false
			Camera_lock = false
			Pushing_door = null
	
	else :
		door_drag.hide()
		Left_door = false
		Right_door = false
		Camera_lock = false
		Pushing_door = null
		Holding_object = null
