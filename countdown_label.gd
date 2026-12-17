extends Label

const MSG_TEMPLATE = "Countdown to Hide Mouse: %0.02f"


func _process(_delta: float) -> void:
	text = MSG_TEMPLATE%[MousePointerHandler._timer.time_left]
