extends Node

@export var _backdrop: Control
@export var _label: Label

@export var _button_container: Control

var is_open: bool = false

var _tween: Tween

func _ready():
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

func open(message: String, transition: bool = true, buttons: Array[Button] = []) -> void:
	if is_open:
		_backdrop.modulate.a = 0

	if _tween:
		_tween.kill()

	_backdrop.visible = true
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP

	_label.text = message

	for button in _button_container.get_children():
		button.queue_free()
	if buttons.size() == 0:
		_button_container.visible = false
	else:
		_button_container.visible = true
		for button in buttons:
			_button_container.add_child(button)

	if transition:
		_tween = Constants.create_default_tween(self)
		_tween.tween_property(_backdrop, "modulate:a", 1.0, Constants.DURATION_SHORT)
	else:
		_backdrop.modulate.a = 1.0

	is_open = true

func close(transition: bool = true):
	if not is_open:
		return

	if _tween:
		_tween.kill()

	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	if transition:
		_tween = Constants.create_default_tween(self)
		_tween.tween_property(_backdrop, "modulate:a", 0.0, Constants.DURATION_SHORT)
		_tween.finished.connect(func(): _backdrop.visible = false)
	else:
		_backdrop.visible = false
		_backdrop.modulate.a = 0.0
		_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

	is_open = false
