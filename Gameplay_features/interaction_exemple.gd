extends Node3D

# Get necessary node / Récuppère les nodes nécessaire
@export_category("Connectics")
@export var output : Node3D
@export var mesh : VisualInstance3D

# Node's children data are stocked here / Les données des enfant de la node sont stocké içi
var output_children : Array = []
# Use on variable as toggle option / Utilisez la variable on en option d'activation
var on : bool = true

func _ready() -> void:
	# Fetch every children nodes / Récuppère toutes les nodes enfant
	output_children = output.get_children()

func interact() :
	if on :
		output.material.emission_enabled = false
		output_children[0].hide()
		on = !on
		print("Off")
	else : 
		output.material.emission_enabled = true
		output_children[0].show()
		on = !on
		print("On")
	# option
	if mesh :
		mesh.material_overlay.albedo_color = Color("#ff4040")
		await get_tree().create_timer(0.1).timeout
		mesh.material_overlay.albedo_color = Color("#808080")
