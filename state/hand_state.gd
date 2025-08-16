class_name HandState
extends Resource

signal initialized
signal order_changed(from_idx: int, to_idx: int)
signal selected_changed()
signal card_added_to_crib(card_idx: int)

var is_initialized: bool = false

# this is either and array of CardTypes or null
var cards_types: Array = []
var order: Array[int] = []
var selected: Array[int] = []

# computed properties
var n_cards: int = 0
var cards_ordered: Array[CardType] = []
# maps the index of the card in the original array to
# the actual card
var card_final_idx_map: Dictionary[int, int] = {}

func update_from_hand_state(hand_state: Dictionary):
	var new_cards = hand_state["cards"] as Array
	var new_card_types: Array = []
	for card in new_cards:
		if card == null:
			new_card_types.append(null)
		else:
			new_card_types.append(CardType.from_match_state(card))

	var new_order_floats := hand_state["order"] as Array
	var new_order: Array[int] = []
	for order_float in new_order_floats:
		new_order.append(int(order_float))

	var new_selected_floats := hand_state["selected"] as Array
	var new_selected: Array[int] = []
	for selected_float in new_selected_floats:
		new_selected.append(int(selected_float))

	if len(cards_types) == 0:
		cards_types = new_card_types
		order = new_order
		selected = new_selected
		is_initialized = true
		initialized.emit()
	else:
		var old_order := order.duplicate()
		order = new_order
		for i in range(len(old_order)):
			if old_order[i] != new_order[i]:
				order_changed.emit(old_order[i], new_order[i])

		if selected != new_selected:
			selected = new_selected
			selected_changed.emit()

	_update_computed_properties()

func _update_computed_properties():
	var card_ids_ordered: Array = []
	card_ids_ordered.resize(len(order))

	n_cards = 0
	for i in range(len(cards_types)):
		var card = cards_types[i]
		var idx := order[i]
		if card == null:
			card_ids_ordered[idx] = null
		else:
			n_cards += 1
			card_ids_ordered[idx] = i

	# filter out nulls
	card_final_idx_map.clear()
	var i := 0
	cards_ordered.clear()
	for id in card_ids_ordered:
		if id != null:
			card_final_idx_map[id] = i
			cards_ordered.append(cards_types[id])
			i += 1

func remove_card(card_idx: int):
	if cards_types[card_idx] == null:
		return

	cards_types[card_idx] = null
	_update_computed_properties()

func add_selected_to_crib():
	for card_id in selected:
		_add_to_crib(card_id)

	selected.clear()
	_update_computed_properties()
	selected_changed.emit()

func add_to_crib(card_ids: Array[int]):
	for card_id in card_ids:
		_add_to_crib(card_id)

	selected_changed.emit()


func _add_to_crib(card_idx: int):
	assert(card_idx >= 0 and card_idx < len(cards_types), "Invalid card index.")
	assert(cards_types[card_idx] != null, "Card not in hand.")

	cards_types[card_idx] = null
	_update_computed_properties()
	card_added_to_crib.emit(card_idx)

func _to_string() -> String:
	return "<HandState cards_types: %s, order: %s, selected: %s>" % [
		cards_types,
		order,
		selected
	]
