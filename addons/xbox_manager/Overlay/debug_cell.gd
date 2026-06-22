extends HBoxContainer

var debug_target : String

func set_text(key : String, value : Variant, custom_title : String = "") -> void:
	$Value.text = str(value)
	$Title.text = key + ":"
	if custom_title != "":
		$Title.text = custom_title + ":"

func set_debug_target(new_target : String) -> void:
	debug_target = new_target

func get_debug_target() -> String:
	return debug_target
