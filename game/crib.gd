class_name Crib
extends Node

var stride: float = 10.0
var cards: Array[HandCard] = []

func add_to_crib(card: HandCard):
	card.reparent(self)
	card.target_position = _get_card_position(cards.size())
	cards.append(card)

func _get_card_position(index: int) -> Vector2:
	return Vector2.RIGHT * stride * index
