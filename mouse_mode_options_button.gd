extends OptionButton

signal mouse_mode_selected(value: int)

@export var is_active_mode: bool = true

func _ready() -> void:
	var current_value: int = MousePointerHandler._active_mouse_mode
	if not is_active_mode:
		current_value = MousePointerHandler._inactive_mouse_mode
	
	for index: int in item_count:
		var id_value: int = get_item_id(index)
		if current_value == id_value:
			select(index)
			break
	
	if not item_selected.is_connected(_on_item_selected):
		item_selected.connect(_on_item_selected)
	
	var popup := get_popup()
	if not popup.about_to_popup.is_connected(_on_popup_about_to_popup):
		popup.about_to_popup.connect(_on_popup_about_to_popup)
	
	if not popup.popup_hide.is_connected(_on_popup_hide):
		popup.popup_hide.connect(_on_popup_hide)


func _on_item_selected(p_index: int) -> void:
	var value: int = get_item_id(p_index)
	mouse_mode_selected.emit(value)


func _on_popup_about_to_popup() -> void:
	MousePointerHandler.enabled = false


func _on_popup_hide() -> void:
	MousePointerHandler.enabled = true
