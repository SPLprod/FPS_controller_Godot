extends Node

@export_category("Mode toggle")
@export var Noclip : bool = false
@export var Location : bool = false

func execute(player, aim, position_label) :
	# Scene reload if clipping or falling beyond bounds / Recharge la scène en cas de chute à travers le monde
	if player.position.y < -50 : 
		get_tree().reload_current_scene()
	# Location tracker / Traqueur de localisation
	var stuck_location : Array = [roundf(player.position.x) , roundf(player.position.y), roundf(player.position.z)]
	# Enable player location display / Active la localisation du joueur
	if Input.is_action_just_pressed("debug_player_location") :
		Location = !Location
	if Location :
		position_label.text = "Player location X: " + str(stuck_location[0]) + " Y: " + str(stuck_location[1]) + " Z : " + str(stuck_location[2])
	else :
		position_label.text = ""
	# Toggle noclip mode / Active ou désactive le mode noclip
	if Input.is_action_just_pressed("debug_noclip_mode") :
		Noclip = !Noclip
		if Noclip : 
			print("Noclip mode : enabled")
		if !Noclip :
			print("Noclip mode : disabled")
	# Object identifier / Identificateur d'objet
	if Input.is_action_just_pressed("debug_object_identifier") && aim.is_colliding() :
		var obj = aim.get_collider()
		print("===============================")
		print("Object type : ", obj.get_class())
		print("Object name : ", obj.name)
		print("Object position : ",obj.global_position)
		print("Object scale : ",obj.scale)
		if obj.is_class("RigidBody3D") : 
			print("Object mass : ",obj.mass)
			print("Object deactivation : ",obj.sleeping)
			print("Object velocity : ",obj.linear_velocity)
		elif obj.is_class("CSGbox3d") : 
			print("Object size : ",obj.size)
			if obj.gi_mode == 1 :
				print("Object global illumination : Static")
			elif obj.gi_mode == 2 :
				print("Object global illumination : Dynamic")
			else :
				print("Object global illumination : Disabled")
			print("Object collision : ",obj.use_collision)
		print("Object collision layer : ",obj.collision_layer)
		print("Object collision mask : ",obj.collision_mask)
		print("===============================")
