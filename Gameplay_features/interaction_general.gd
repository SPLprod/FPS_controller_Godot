extends Node3D

@export_category("Connectics")
@export var output : Node3D
@onready var auto_output = output if output else self
@export var mesh : VisualInstance3D

var output_children : Array = []
var on : bool = true

func _ready() -> void:
	output_children = auto_output.get_children()

func interact() :
	if on :
		on = !on
		print("Off")
	else : 
		on = !on
		print("On")

	if mesh :
		print(mesh)
