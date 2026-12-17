extends Label


func _process(_delta: float) -> void:
	var msg := ""
	if MousePointerHandler.enabled:
		if MousePointerHandler._is_mouse_active():
			var mouse_velocity := Input.get_last_mouse_screen_velocity()
			var is_mouse_moving := not mouse_velocity.is_zero_approx()
			var is_in_capture_mode := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			var hovered_control: Control = get_viewport().gui_get_hovered_control()
			if hovered_control:
				msg = "Mouse is active and hovering control (%s)."%[hovered_control.name]
			elif is_mouse_moving and not is_in_capture_mode:
				msg = "Mouse is active and moving."
			else:
				msg = "Mouse is active but idle."
		else:
			if not MousePointerHandler._timer.is_stopped():
				msg = "Mouse is active but idle."
			else:
				msg = "Mouse is inactive (hidden)"
	else:
		msg = "MousePointerHandler disabled."
	text = msg
