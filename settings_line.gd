extends HBoxContainer


@export_enum(
		MousePointerHandler.SETTING_ACTIVE_MODE, 
		MousePointerHandler.SETTING_INACTIVE_MODE, 
		MousePointerHandler.SETTING_INACTIVE_TIMEOUT, 
		MousePointerHandler.SETTING_AUTOSTART, 
		MousePointerHandler.SETTING_SHOULD_LOG, 
) 
var setting_to_update: String = ""

var _setting_name: String = ""

func _ready() -> void:
	_setting_name = MousePointerHandler.SETTINGS_BASE.path_join(setting_to_update)
	


func _on_setting_updated(value: Variant) -> void:
	ProjectSettings.set_setting(_setting_name, value)
