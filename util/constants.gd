class_name Constants
extends Resource

const DURATION_SHORT := 0.25
const SERVER := "127.0.0.1"
const PORT := 59924

static func create_default_tween(node: Node) -> Tween:
	var tween := node.create_tween()
	tween.set_trans(Tween.TransitionType.TRANS_QUINT)
	return tween