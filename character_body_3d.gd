extends CharacterBody3D
class_name FirstPersonPlayerController

@export_category("Control settings")
@export var SPEED : float = 3.0
@export var JUMP_VELOCITY : float = 5.75
@export var SENSITIVITY : float = 0.003

# On récupère les nodes nécessaires pour le joueur
@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var aim = $Head/Camera3D/RayCast3D

var Dash_charge = true
var Is_crouched = false
var Holding_object = null

func player_movement(time) :
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * time
		
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") && is_on_floor() && !Is_crouched :
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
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
	
	if direction && Input.is_action_just_pressed("sprint") && !Is_crouched && is_on_floor() :
		SPEED = SPEED * 3
		await get_tree().create_timer(0.2).timeout
		SPEED = SPEED / 3
		print("dash")

	if is_on_floor() :
		Dash_charge = true

	#Crouch
	if Input.is_action_pressed("crouch") :
		scale.y = 0.5
		Is_crouched = true
	else :
		scale.y = 1
		Is_crouched = false
func camera_movement(movement, limit) :
	# le rotate sert de poteau pour la rotation de la caméra
	if movement is InputEventMouseMotion :
		head.rotate_y(-movement.relative.x * SENSITIVITY)
		camera.rotate_x(-movement.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-limit), deg_to_rad(limit))
	#Aim
	var Grab = aim.get_collider()
	if aim.is_colliding() && Grab.is_in_group("grabable") :
		print("Can grab")
	elif aim.is_colliding() :
		print("Can't grab")
func exit_window() :
	# Exit mode
	if Input.is_action_just_pressed("exit") : 
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
func debug() :
	# Scene reload if clipping
	if position.y < -50 : 
		get_tree().reload_current_scene()
	# Location tracker
	if Input.is_action_just_pressed("location") :
		var stuck_location : Array = [roundf(position.x) , roundf(position.y), roundf(position.z)]
		print_debug("Player got stuck at X: ", stuck_location[0], " Y: ", stuck_location[1], " Z : ", stuck_location[2])

# Fonction native de lancement de la scène
func _ready() :
	print("initialized")
	#Capture la souris dans le jeu
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
# Unhandled_input est une fonction native de Godot qui gère les évènements joueur non pris en charge
func _unhandled_input(event) :
		camera_movement(event, 90)
# Physics_process est une fonction native qui execute le code à chaque frames généré
func _physics_process(delta: float) -> void:
	player_movement(delta)
	move_and_slide()
	debug()
	exit_window()
