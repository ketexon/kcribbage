class_name PlayerCards
extends Node2D

@export var rotated: bool = false
@export var shown: bool = true

# var cards: Array[Card] = []
# var tweens: Array[Tween] = []
# var done: bool:
# 	get: return cards.size() == 2

# func deal():
# 	for i in range(2):
# 		var card: Card = deck.pop()
# 		card.shown = true
# 		add_child(card)
# 		card.global_position = deck.global_position
# 		card.shown = shown

# 		cards.append(card)

# 		var tween := Constants.create_default_tween(self)
# 		tweens.append(tween)

# 		tween.tween_interval(i * Constants.DURATION_SHORT / 2)
# 		var target_transform = Transform2D.IDENTITY \
# 			.translated(get_card_target_position(i)) \
# 			.rotated(PI if rotated else 0.0)
# 		tween.tween_property(
# 			card,
# 			"transform",
# 			target_transform,
# 			Constants.DURATION_SHORT
# 		)

# func get_card_target_position(index: int) -> Vector2:
# 	var x_position := (index - 0.5) * deck.CARD_STRIDE
# 	return Vector2(x_position, 0)
