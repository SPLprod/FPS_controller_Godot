extends CharacterBody3D
class_name FirstPersonPlayerController
	
	# ==== Required Input Map ====
	# - player_move_left
	# - player_move_right
	# - player_move_front
	# - player_move_back
	# - exit
	
	# ==== Optional Input Map ====
	# - sprint
	# - crouch
	# - interact
	# - rotate_obj
	
	# ==== Debug Input Map ====
	# - debug_object_identifier
	# - debug_noclip_mode
	# - debug_player_location

# == Export setting into Godot's UI / Paramètres exporté sur l'interface Godot ==
@export_category("Control settings")
@export var SPEED : float = 3.0
@export var JUMP_VELOCITY : float = 5.75
@export var SENSITIVITY : float = 0.003
@export var Crouch_speed_multiplier : float = 0.66

# == Gathering of necessary nodes / On récupère les nodes nécessaires pour le joueur ==
@export_category("HUD")
@export var hud : CanvasLayer
@onready var auto_hud : CanvasLayer = hud if hud else get_node("Head/Camera3D/HUD")
@export var pause_menu : CanvasLayer
@onready var auto_pause_menu : CanvasLayer = pause_menu if pause_menu else get_node("Head/Camera3D/Pause_menu")
@export var player_position_label : Label
@onready var auto_player_position_label : Label = player_position_label if player_position_label else get_node("Head/Camera3D/HUD/debug_info")

@export_category("Scripts")
@export var debug_script : Node
@onready var Debug = debug_script if debug_script else $Scripts/Debug
@export var menu_script : Node
@onready var Menu = menu_script if menu_script else $Scripts/Menu
@export var fps_camera_script : Node
@onready var FPSCamera = fps_camera_script if fps_camera_script else $Scripts/FPSCamera

@onready var hitbox : CollisionShape3D = $CollisionShape3D
@onready var head : Node3D = $Head
@onready var aim : RayCast3D = $Head/Camera3D/RayCast3D
@onready var ceiling_detect : RayCast3D = $Head/Ceiling_detect

# == Global variables / Variables globales ==
var Dash_charge : bool = true
var Is_crouched : bool = false
var Crouch_speed : float = SPEED * 0.66

# == Primary Controller features / Caractéristiques principales du controlleur ==
func player_movement(time) :
	# Check if noclip mode is enabled / Vérifie si le mode noclip est activé
	if !Debug.Noclip :
		# Collision
		hitbox.disabled = false
		# Add the gravity / Ajoute la gravité
		if !is_on_floor() :
			velocity += get_gravity() * time
			
		# Handle jump / S'occupe du saut
		if Input.is_action_just_pressed("ui_accept") && is_on_floor() && !Is_crouched:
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
			# print("dash")
		elif direction && Input.is_action_just_pressed("sprint") && !Is_crouched && is_on_floor() :
			SPEED = SPEED * 3
			await get_tree().create_timer(0.2).timeout
			SPEED = SPEED / 3
			# print("dash")

		if is_on_floor() :
			Dash_charge = true

		#Crouch / S'accroupir
		if Is_crouched && direction && is_on_floor():
					velocity.x = direction.x * Crouch_speed
					velocity.z = direction.z * Crouch_speed
					
		if Input.is_action_pressed("crouch") :
			Is_crouched = true
			hitbox.scale.y = 0.5
		elif !ceiling_detect.is_colliding() :
			hitbox.scale.y = 1
			Is_crouched = false
	elif Debug.Noclip :
		# Disable all velocity / Désactive toute vélocité
		velocity.y = 0
		
		# No collision / Pas de collisions
		hitbox.disabled = true
		# Fly up / S'envole en haut
		if Input.is_action_pressed("ui_accept") :
			velocity.y = 15
		if Input.is_action_pressed("crouch") :
			velocity.y = -15
			
		var input_dir := Input.get_vector("player_move_left", "player_move_right", "player_move_front", "player_move_back")
		var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * 15
			velocity.z = direction.z * 15
		else:
			velocity.x = move_toward(velocity.x, 0, 15)
			velocity.z = move_toward(velocity.z, 0, 15)
	move_and_slide()

# == Native functions / Fonctions native ==
func _ready() :
	print("initialized")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
func _input(event: InputEvent) -> void:
	Menu.pause(pause_menu, hud)
	# Check if game is paused / Vérifie si le jeu est en pause
	if get_tree().paused : return
	FPSCamera.control(SENSITIVITY, head, event, 90)
func _physics_process(delta: float) -> void:
	if get_tree().paused : return
	player_movement(delta)
	FPSCamera.aim_interaction(aim, self)
	Debug.execute(self, aim, auto_player_position_label)
