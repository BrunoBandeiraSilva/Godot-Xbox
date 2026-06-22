@tool
extends EditorPlugin

func _enable_plugin() -> void:
	add_autoload_singleton("DebugOverlay", "res://addons/xbox_manager/Overlay/debug_overlay.tscn")
	add_autoload_singleton("Xbox", "res://addons/xbox_manager/xbox_class.gd")

	var key_event = InputEventJoypadButton.new()
	key_event.button_index = JOY_BUTTON_BACK

	var action_data = {
		"deadzone": 0.5,
		"events": [key_event]
	}

	ProjectSettings.set_setting("input/toggle_debug_overlay", action_data)
	ProjectSettings.save()

func _disable_plugin() -> void:
	remove_autoload_singleton("DebugOverlay")
	remove_autoload_singleton("Xbox")

	if ProjectSettings.has_setting("input/toggle_debug_overlay"):
		ProjectSettings.set_setting("input/toggle_debug_overlay", null)
		ProjectSettings.save()
