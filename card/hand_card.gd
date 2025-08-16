@tool
class_name HandCard
extends Card

signal mouse_entered
signal mouse_exited
signal clicked

@export var area_2d: Area2D
@export var can_interact: bool = true
@export var hover_displacement: Vector2 = Vector2.UP * 5.0
@export var selected_displacement: Vector2 = Vector2.UP * 10.0

var id: int = -1
var is_selected: bool = false
var is_in_hand: bool = true

var _is_hovered: bool = false

var target_position: Vector2 = Vector2.ZERO

var _resolved_target_position: Vector2:
	get:
		return (
			target_position
			+ (hover_displacement if _is_hovered else Vector2.ZERO)
			+ (selected_displacement if is_selected else Vector2.ZERO)
		) if is_in_hand else target_position

func _ready():
	area_2d.mouse_entered.connect(_on_mouse_entered)
	area_2d.mouse_exited.connect(_on_mouse_exited)
	area_2d.input_event.connect(_on_input)

func _process(delta):
	super._process(delta)
	position = position.lerp(_resolved_target_position, delta * 10.0)

func _on_mouse_entered():
	if not can_interact or not is_in_hand:
		return
	_is_hovered = true
	mouse_entered.emit()

func _on_mouse_exited():
	if not can_interact or not is_in_hand:
		return

	_is_hovered = false
	mouse_exited.emit()

func _on_input(_viewport: Node, event: InputEvent, _shape_idx: int):
	if not can_interact or not is_in_hand:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit()