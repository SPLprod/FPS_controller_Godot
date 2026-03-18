extends Node

func pause(pause_menu, hud) :
	# Pause menu / Menu pause
	if Input.is_action_just_pressed("exit") : 
		get_tree().paused = !get_tree().paused
		
		if get_tree().paused:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			pause_menu.show()
			hud.hide()
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			pause_menu.hide()
			hud.show()
