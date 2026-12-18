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

#--- constants ------------------------------------------------------------------------------------

#--- public variables - order: export > normal var > onready --------------------------------------

var enabled: bool = false: set = _set_enabled

#--- private variables - order: export > normal var > onready -------------------------------------

var _active_mouse_mode := VisibleMouseModes.VISIBLE:
	get():
		var value: int = _get_custom_setting_with_override(
				SETTINGS_BASE.path_join(SETTING_ACTIVE_MODE), 
				VisibleMouseModes.VISIBLE
		)
		return value
var _inactive_mouse_mode := HiddenMouseModes.HIDDEN:
	get():
		var value: int = _get_custom_setting_with_override(
				SETTINGS_BASE.path_join(SETTING_INACTIVE_MODE), 
				HiddenMouseModes.HIDDEN
		)
		return value

var _should_log: = false:
	get():
		var value: bool = _get_custom_setting_with_override(
				SETTINGS_BASE.path_join(SETTING_SHOULD_LOG),
				false
		)
		return value

var _should_enable_on_ready: = true:
	get():
		var value: bool = _get_custom_setting_with_override(
				SETTINGS_BASE.path_join(SETTING_AUTOSTART),
				true
		)
		return value

var _inactivity_timeout: float:
	get():
		var value: float = _get_custom_setting_with_override(
				SETTINGS_BASE.path_join(SETTING_INACTIVE_TIMEOUT),
				1.5
		)
		return value



var _is_out_of_window := false

var _timer: Timer

#endregion Member Variables and Dependencies ------------------------------------------------------


#region Built in Engine Methods -------------------------------------------------------------------

func _ready() -> void:
	_create_and_add_mouse_pointer_timer()
	enabled = _should_enable_on_ready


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
		_timer.start(_inactivity_timeout)
	else:
		if _should_log:
			print("Not Mouse Motion")
		
		if Input.get_mouse_mode() != _inactive_mouse_mode and _timer.is_stopped():
			_timer.start(_inactivity_timeout)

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
	var default_wait_time: float = \
			get_project_settings_data()[SETTING_INACTIVE_TIMEOUT]["default_value"]
	_timer = Timer.new()
	_timer.name = "MousePointerTimer"
	_timer.wait_time = _get_custom_setting_with_override(
			SETTINGS_BASE.path_join(SETTING_INACTIVE_TIMEOUT),
			default_wait_time
	)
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

#endregion Private Methods ------------------------------------------------------------------------


#region ehMousePointerHandlerData or ehPluginData -------------------------------------------------
 
# TODO - Probably separate this and all its dependencies into a `eh_MousePointerHandlerData` class?


enum VisibleMouseModes {
	VISIBLE = Input.MOUSE_MODE_VISIBLE,
	CONFINED = Input.MOUSE_MODE_CONFINED,
}

enum HiddenMouseModes {
	HIDDEN = Input.MOUSE_MODE_HIDDEN,
	CONFINED_HIDDEN = Input.MOUSE_MODE_CONFINED_HIDDEN,
}

const SETTINGS_BASE := "eh_jogos/mouse_pointer_handler"
const SETTING_ACTIVE_MODE := "active_mouse_mode"
const SETTING_INACTIVE_MODE := "inactive_mouse_mode"
const SETTING_INACTIVE_TIMEOUT := "inactive_timeout"
const SETTING_AUTOSTART := "enabled_on_ready"
const SETTING_SHOULD_LOG := "should_log"


static func _get_enum_hint_from(p_enum: Dictionary) -> String:
	var keys := p_enum.keys()
	var enum_hints_array = keys.map(_format_to_enum_hint.bind(p_enum))
	var capitalized_array = enum_hints_array.map(_capitalize_array)
	var value := ",".join(capitalized_array)
	return value


static func _capitalize_array(p_element: String) -> String:
	return p_element.capitalize()


static func _format_to_enum_hint(p_element: String, p_dict: Dictionary) -> String:
	var value := "%s:%s"%[p_element, p_dict[p_element]]
	return value


static func get_project_settings_data() -> Dictionary:
	var value := {
	SETTING_ACTIVE_MODE:{
		"default_value": VisibleMouseModes.VISIBLE,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": SETTINGS_BASE.path_join(SETTING_ACTIVE_MODE),
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": _get_enum_hint_from(VisibleMouseModes)
		},
	},
	SETTING_INACTIVE_MODE :{
		"default_value": HiddenMouseModes.HIDDEN,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": SETTINGS_BASE.path_join(SETTING_INACTIVE_MODE),
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": _get_enum_hint_from(HiddenMouseModes)
		},
	},
	SETTING_INACTIVE_TIMEOUT :{
		"default_value": 1.5,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": SETTINGS_BASE.path_join(SETTING_INACTIVE_TIMEOUT),
			"type": TYPE_FLOAT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "0.1,10.0,0.05,or_greater",
		}
	},
	SETTING_AUTOSTART :{
		"default_value": true,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": SETTINGS_BASE.path_join(SETTING_AUTOSTART),
			"type": TYPE_BOOL,
			"hint": PROPERTY_HINT_NONE,
			"hint_string": "",
		}
	},
	SETTING_SHOULD_LOG :{
		"default_value": false,
		"is_basic": false,
		"needs_restart": false,
		"property_info":{
			"name": SETTINGS_BASE.path_join(SETTING_SHOULD_LOG),
			"type": TYPE_BOOL,
			"hint": PROPERTY_HINT_NONE,
			"hint_string": "",
		}
	},
	
} 
	return value


static func _get_custom_setting_with_override(p_setting: String, default_value: Variant) -> Variant:
	var value := default_value
	if ProjectSettings.has_setting(p_setting):
		value = ProjectSettings.get_setting_with_override(p_setting)
	return value

#endregion ehMousePointerHandlerData or ehPluginData ----------------------------------------------
