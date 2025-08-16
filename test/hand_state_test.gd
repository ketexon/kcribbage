extends Node

func _ready():
	run()

func run():
	var hand_state: HandState = HandState.new()

	hand_state.cards_types = [
		CardType.from_string("AH"),
		CardType.from_string("2H"),
		null,
		CardType.from_string("3H"),
		null,
		CardType.from_string("4H"),
	]
	hand_state.order = [2, 1, 0, 3, 4, 5]

	hand_state._update_computed_properties()