@tool
extends EditorPlugin

#region Member Variables and Dependencies ---------------------------------------------------------
#--- signals --------------------------------------------------------------------------------------

#--- enums ----------------------------------------------------------------------------------------

#--- constants ------------------------------------------------------------------------------------

const AUTOLOAD_PATH := "res://addons/eh_mouse_pointer_handler/mouse_pointer_handler.gd"
const AUTOLOAD_NAME := "MousePointerHandler"

#--- public variables - order: export > normal var > onready --------------------------------------

#--- private variables - order: export > normal var > onready -------------------------------------

var _plugin_settings := {
	"active_mouse_mode" :{
		"default_value": eh_MousePointerHandler.VisibleMouseModes.VISIBLE,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": "eh_jogos/mouse_pointer_handler/active_mouse_mode",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": _get_enum_hint_from(eh_MousePointerHandler.VisibleMouseModes.keys())
		}
	},
	"inactive_mouse_mode" :{
		"default_value": eh_MousePointerHandler.HiddenMouseModes.HIDDEN,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": "eh_jogos/mouse_pointer_handler/inactive_mouse_mode",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": _get_enum_hint_from(eh_MousePointerHandler.HiddenMouseModes.keys())
		}
	},
	"inactive_timeout" :{
		"default_value": 1.5,
		"is_basic": true,
		"needs_restart": false,
		"property_info":{
			"name": "eh_jogos/mouse_pointer_handler/inactive_timeout",
			"type": TYPE_FLOAT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "0.1,10.0,0.05,or_greater"
		}
	},
	
} 

#endregion Member Variables and Dependencies ------------------------------------------------------


#region Built in Engine Methods -------------------------------------------------------------------

func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)


func _enter_tree() -> void:
	for key: String in _plugin_settings:
		var setting: Dictionary = _plugin_settings[key]
		var setting_name: String = setting.property_info.name
		if not ProjectSettings.has_setting(setting_name):
			ProjectSettings.set_setting(setting_name, setting.default_value)
			ProjectSettings.set_initial_value(setting_name, setting.default_value)
			ProjectSettings.add_property_info(setting.property_info)
			ProjectSettings.set_as_basic(setting_name, setting.is_basic)
			ProjectSettings.set_restart_if_changed(setting_name, setting.needs_restart)


func _exit_tree() -> void:
	for key: String in _plugin_settings:
		var setting: Dictionary = _plugin_settings[key]
		var setting_name: String = setting.property_info.name
		if ProjectSettings.has_setting(setting_name):
			ProjectSettings.set_setting(setting_name, null)


#endregion Built in Engine Methods ----------------------------------------------------------------


#region Public Methods ----------------------------------------------------------------------------

#endregion Public Methods -------------------------------------------------------------------------


#region Private Methods ---------------------------------------------------------------------------

static func _get_enum_hint_from(p_array: Array) -> String:
	var capitalized_array = p_array.map(_capitalize_array)
	var value := ",".join(capitalized_array)
	return value


static func _capitalize_array(p_element: String) -> String:
	return p_element.capitalize()

#endregion Private Methods ------------------------------------------------------------------------
