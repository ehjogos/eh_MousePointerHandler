class_name eh_MousePointerHandler
extends Node

## Class to handle mouse pointer primarily for games that do not use mouse pointer in gameplay
## but want to make it available to interact with menus and UI in general.
##
## The default behavior is to Hide the mouse when it's not being moved and show it when it is.
## You can use export vars to configure which mouse modes do you want for the active mouse and for
## the inactive mouse, and can set the delay to hide the mouse once it becomes inactive by setting
## the wait time on the timer.

#region Member Variables and Dependencies ---------------------------------------------------------
#--- signals --------------------------------------------------------------------------------------

#--- enums ----------------------------------------------------------------------------------------

enum VisibleMouseModes {
	VISIBLE = Input.MOUSE_MODE_VISIBLE,
	CONFINED = Input.MOUSE_MODE_CONFINED,
}

enum HiddenMouseModes {
	HIDDEN = Input.MOUSE_MODE_HIDDEN,
	CONFINED_HIDDEN = Input.MOUSE_MODE_CONFINED_HIDDEN,
}

#--- constants ------------------------------------------------------------------------------------

#--- public variables - order: export > normal var > onready --------------------------------------

@export var enabled: bool = true: set = _set_enabled

#--- private variables - order: export > normal var > onready -------------------------------------

@export var _active_mouse_mode := VisibleMouseModes.VISIBLE : set = _set_active_mouse_mode
@export var _inactive_mouse_mode := HiddenMouseModes.HIDDEN : set = _set_inactive_mouse_mode

@export var _should_log: = false

var _is_out_of_window := false

var _timer: Timer

#endregion Member Variables and Dependencies ------------------------------------------------------


#region Built in Engine Methods -------------------------------------------------------------------

func _ready() -> void:
	
	pass

func _notification(what: int) -> void:
	match what: 
		NOTIFICATION_WM_MOUSE_EXIT:
			if _should_log:
				print("Mouse OUT!")
			
			_is_out_of_window = true
			enabled = false
			if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		NOTIFICATION_WM_MOUSE_ENTER:
			if _should_log:
				print("Mouse IN!")
			
			set_mouse_pointer_to_active()
			
			_is_out_of_window = false
			enabled = true


func _process(_delta: float) -> void:
	if _is_mouse_active():
		if _should_log:
			print("Mouse Motion")
		
		set_mouse_pointer_to_active()
		_timer.start()
	else:
		if _should_log:
			print("Not Mouse Motion")
		
		if Input.get_mouse_mode() != _inactive_mouse_mode and _timer.is_stopped():
			_timer.start()

#endregion Built in Engine Methods ----------------------------------------------------------------


#region Public Methods ----------------------------------------------------------------------------

func set_mouse_pointer_to_active() -> void:
	if not Input.mouse_mode == _active_mouse_mode:
		Input.mouse_mode = _active_mouse_mode as Input.MouseMode


func set_mouse_pointer_to_inactive() -> void:
	if not Input.mouse_mode == _inactive_mouse_mode:
		Input.mouse_mode = _inactive_mouse_mode as Input.MouseMode

#endregion Public Methods -------------------------------------------------------------------------


#region Private Methods ---------------------------------------------------------------------------

func _create_and_add_mouse_pointer_timer() -> void:
	_timer = Timer.new()
	_timer.name = "MousePointerTimer"
	_timer.wait_time = 1.5
	_timer.one_shot = true
	_timer.autostart = true
	_timer.ignore_time_scale = true
	add_child(_timer, true)
	_timer.timeout.connect(_on_timer_timeout)


func _on_timer_timeout():
	if _should_log:
		print("Mouse Pointer Time Out!")
	set_mouse_pointer_to_inactive()


func _set_enabled(p_value: bool) -> void:
	if _is_out_of_window:
		p_value = false
	
	enabled = p_value
	set_process(enabled)
	
	if not is_inside_tree():
		await ready
	
	if not enabled:
		if not _timer.is_stopped():
			_timer.stop()


func _is_mouse_active() -> bool:
	var hovered_control: Control = get_viewport().gui_get_hovered_control()
	var mouse_velocity := Input.get_last_mouse_screen_velocity()
	var is_mouse_moving := not mouse_velocity.is_zero_approx()
	var is_in_capture_mode := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var value := (
			(Input.mouse_mode == _active_mouse_mode and hovered_control != null) 
			or is_mouse_moving and not is_in_capture_mode
	)
	return value


func _set_active_mouse_mode(value: VisibleMouseModes) -> void:
	if VisibleMouseModes.values().has(value):
		_active_mouse_mode = value
	else:
		_push_invalid_mouse_mode_error(value, VisibleMouseModes.keys())


func _set_inactive_mouse_mode(value: HiddenMouseModes) -> void:
	if HiddenMouseModes.values().has(value):
		_inactive_mouse_mode = value
	else:
		_push_invalid_mouse_mode_error(value, HiddenMouseModes.keys())


func _push_invalid_mouse_mode_error(value: int, possible_values: Array) -> void:
	push_error("Invalid mouse mode: %s | It must be one of: %s"%[
				value, possible_values
		])
	assert(false)

#endregion Private Methods ------------------------------------------------------------------------
