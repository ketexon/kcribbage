@tool

extends Node

@export var camera: Camera2D
@export var target: Node2D
@export var anchor: Vector2 = Vector2.ONE * 0.5
@export var offset = Vector2.ZERO

func _process(_delta):
	if not camera or not target:
		return

	var inverse_canvas_transform := target.get_canvas_transform().affine_inverse()
	var viewport_size: Vector2
	if Engine.is_editor_hint():
		var width = ProjectSettings.get_setting_with_override("display/window/size/viewport_width")
		var height = ProjectSettings.get_setting_with_override("display/window/size/viewport_height")
		viewport_size = Vector2(width, height)
		viewport_size /= camera.zoom
	else:
		viewport_size = camera.get_viewport_rect().size
	var size := inverse_canvas_transform.basis_xform(viewport_size)
	var anchor_px := size * anchor
	target.global_position = camera.global_position - size / 2 + anchor_px + offset