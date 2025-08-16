class_name TweenMoverClass
extends Node

var _tween_map: Dictionary[Node, Tween] = {}

func tween_property(node: Node, property: String, to_value: Variant, duration: float = -1.0, delay: float = -1.0) -> Tween:
	if not node:
		return null

	duration = duration if duration >= 0.0 else Constants.DURATION_SHORT

	var existing := _tween_map.get(node) as Tween
	if existing:
		existing.kill()

	var tween := Constants.create_default_tween(self)
	if delay > 0.0:
		tween.set_delay(delay)
	tween.tween_property(node, property, to_value, duration)
	_tween_map[node] = tween
	return tween