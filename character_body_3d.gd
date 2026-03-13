extends CharacterBody3D
class_name FirstPersonPlayerController

# == Export setting into Godot's UI / Paramètres exporté sur l'interface Godot ==
@export_category("Control settings")
@export var SPEED : float = 3.0
@export var JUMP_VELOCITY : float = 5.75
@export var SENSITIVITY : float = 0.003

# == Gathering of necessary nodes / On récupère les nodes nécessaires pour le joueur ==
@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var aim = $Head/Camera3D/RayCast3D
@onready var aim_marker = $Head/Camera3D/Marker3D
@onready var debug_info = $Head/Camera3D/CanvasLayer/debug_info

# == Global variables / Variables globales ==
var mouse_motion := Vector2.ZERO
var Camera_lock : bool = false

# == Primary Controller features / Caractéristiques principales du controlleur ==
func player_movement(time) :
	
	# default limits parameters / paramètres de limitation par défaut
	var Dash_charge : bool = true
	var Is_crouched : bool = false
	
	# Add the gravity / Ajoute la gravité
	if not is_on_floor():
		velocity += get_gravity() * time
		
	# Handle jump / S'occupe du saut
	if Input.is_action_just_pressed("ui_accept") && is_on_floor() && !Is_crouched :
		velocity.y = JUMP_VELOCITY

	# Feel free to edit the inputs / Libre à vous de modifier les intéractions
	var input_dir := Input.get_vector("player_move_left", "player_move_right", "player_move_front", "player_move_back")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	# Dash
	if direction && Input.is_action_just_pressed("sprint") && Dash_charge && !Is_crouched && !is_on_floor():
		Dash_charge = false
		SPEED = SPEED * 3
		axis_lock_linear_y = true
		await get_tree().create_timer(0.2).timeout
		axis_lock_linear_y = false
		SPEED = SPEED / 3
		print("dash")
	elif direction && Input.is_action_just_pressed("sprint") && !Is_crouched && is_on_floor() :
		SPEED = SPEED * 3
		await get_tree().create_timer(0.2).timeout
		SPEED = SPEED / 3
		print("dash")

	if is_on_floor() :
		Dash_charge = true

	#Crouch / S'accroupir
	if Input.is_action_pressed("crouch") :
		scale.y = 0.5
		Is_crouched = true
	else :
		scale.y = 1
		Is_crouched = false
func camera_control(uInput, limit) :
	# Detect mouse input and translate it to camera rotation / Détecte le mouvement de la souris et le traduit en rotation de la caméra
	# Rotate acts like an anchor for the movement / le rotate sert de poteau pour la rotation de la caméra
	if uInput is InputEventMouseMotion :
		mouse_motion = uInput.relative
		if !Camera_lock :
			head.rotate_y(-uInput.relative.x * SENSITIVITY)
			camera.rotate_x(-uInput.relative.y * SENSITIVITY)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-limit), deg_to_rad(limit))
func aim_interaction() : 
	
	# default limits parameters / paramètres de limitation par défaut
	var Holding_object = null
	
	# Aim / Visée
	var grab_obj = aim.get_collider()
	if Input.is_action_pressed("interact") :
		if Holding_object == null && aim.is_colliding() :
			if grab_obj.is_in_group("grabable") :
				Holding_object = grab_obj
	
	if Holding_object :
		var target = aim_marker.global_position
		var dir = target - Holding_object.global_position
		Holding_object.linear_velocity = dir * 10
	
	if Holding_object && Input.is_action_pressed("rotate_obj"):
		Camera_lock = true
		Holding_object.rotate_y(-mouse_motion.x * 0.01)
		Holding_object.rotate_x(-mouse_motion.y * 0.01)
	else : 
		Camera_lock = false
	
	# Release the interact input release the held object / Relacher le click relache l'objet
	if Input.is_action_just_released("interact") && Holding_object :
		var target = aim_marker.global_position
		var dir = target - Holding_object.global_position
		Holding_object.linear_velocity = dir * 4
		Holding_object = null
func exit_window() :
	# Exit mode / Mode echap
	if Input.is_action_just_pressed("exit") : 
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
func debug() :
	# Scene reload if clipping or falling beyond bounds / Recharge la scène en cas de chute à travers le monde
	if position.y < -50 : 
		get_tree().reload_current_scene()
	# Location tracker / Traqueur de localisation
	var stuck_location : Array = [roundf(position.x) , roundf(position.y), roundf(position.z)]
	debug_info.text = "Player location X: " + str(stuck_location[0]) + " Y: " + str(stuck_location[1]) + " Z : " + str(stuck_location[2])

# == Native functions / Fonctions native ==
func _ready() :
	print("initialized")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
func _unhandled_input(event: InputEvent) -> void:
	camera_control(event, 90)
func _physics_process(delta: float) -> void:
	player_movement(delta)
	aim_interaction()
	move_and_slide()
	debug()
	exit_window()
