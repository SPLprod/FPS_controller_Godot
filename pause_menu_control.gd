extends Control

@onready var pause_menu = $".."
@onready var hud = $"../../HUD"

func _on_resume_button_pressed() -> void:
	print("resume")
	get_tree().paused = !get_tree().paused
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pause_menu.hide()
	hud.show()


func _on_quit_button_pressed() -> void:
	print("quit")
	get_tree().quit()
