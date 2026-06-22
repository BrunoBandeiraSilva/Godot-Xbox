class_name DebugOverlayClass
extends PanelContainer

##Um plugin que adiciona um Overlay que pode receber informações de Debug.
##
##Exemplo de uso:
##[codeblock]
##
##var debug_example : int = 10
##
##func _process(delta: float) -> void:
##    DebugOverlay.debug_print("example", debug_example, "Título Personalizado")
##[/codeblock]

##O código da ação que será usada para ativar/desativar o Overlay. O botão de aspas é o botão padrão.
@export var toggle_input : String = "toggle_debug_overlay"
##Exibe ou não o FPS da aplicação. Ativo por padrão

const _debug_cell_scene = preload("res://addons/xbox_manager/Overlay/debug_cell.tscn")

var _scroll_up : bool = false
var _scroll_down : bool = false

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed(toggle_input):
		self.visible = !self.visible
	if event is InputEventJoypadButton and self.visible:
		if event.button_index == JOY_BUTTON_DPAD_DOWN:
			if event.pressed:
				_scroll_down = true
			else:
				_scroll_down = false
		if event.button_index == JOY_BUTTON_DPAD_UP:
			if event.pressed:
				_scroll_up = true
			else:
				_scroll_up = false

##Substitui o valor passado na chave [param key] pelo valor passado na chave [param value].[br]
##Um título personalizado para aquela variável pode ser passado no parâmetro [param title].
func debug_print(key : String, value : Variant, title : String = "") -> void:
	for child in $ScrollContainer/VBoxContainer.get_children():
		if child.get_debug_target() == key:
			child.set_text(key, value, title)
			return

	var new_debug_cell = _debug_cell_scene.instantiate()
	$ScrollContainer/VBoxContainer.add_child(new_debug_cell)
	new_debug_cell.set_debug_target(key)

func _process(delta: float) -> void:
	if _scroll_down:
		$ScrollContainer.scroll_vertical += 1
	elif _scroll_up:
		$ScrollContainer.scroll_vertical -= 1
