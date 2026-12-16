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

#endregion Member Variables and Dependencies ------------------------------------------------------


#region Built in Engine Methods -------------------------------------------------------------------

func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)


func _enter_tree() -> void:
	var plugin_settings := eh_MousePointerHandler.get_project_settings_data()
	for key: String in plugin_settings:
		var setting: Dictionary = plugin_settings[key]
		var setting_name: String = setting.property_info.name
		if not ProjectSettings.has_setting(setting_name):
			ProjectSettings.set_setting(setting_name, setting.default_value)
			ProjectSettings.set_initial_value(setting_name, setting.default_value)
			ProjectSettings.add_property_info(setting.property_info)
			ProjectSettings.set_as_basic(setting_name, setting.is_basic)
			ProjectSettings.set_restart_if_changed(setting_name, setting.needs_restart)


func _exit_tree() -> void:
	var plugin_settings := eh_MousePointerHandler.get_project_settings_data()
	for key: String in plugin_settings:
		var setting: Dictionary = plugin_settings[key]
		var setting_name: String = setting.property_info.name
		if ProjectSettings.has_setting(setting_name):
			ProjectSettings.set_setting(setting_name, null)


#endregion Built in Engine Methods ----------------------------------------------------------------


#region Public Methods ----------------------------------------------------------------------------

#endregion Public Methods -------------------------------------------------------------------------


#region Private Methods ---------------------------------------------------------------------------

#endregion Private Methods ------------------------------------------------------------------------
