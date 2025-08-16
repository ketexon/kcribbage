class_name Hand
extends Node

@export var crib: Crib
@export var card_scene: PackedScene
@export var is_player: bool = true
@export var deck: Node2D
@export var stride := 100.0

var hand_state: HandState
var cards: Array = []
var selected_cards: Array[HandCard] = []

func _ready():
	hand_state = CribbageState.player_hand_state if is_player else CribbageState.other_hand_state
	if len(hand_state.cards_types) == 0:
		hand_state.initialized.connect(_on_hand_initialized)
	else:
		_spawn_cards()
	hand_state.initialized.connect(_on_hand_initialized)
	hand_state.order_changed.connect(_on_order_changed)
	hand_state.selected_changed.connect(_on_selected_changed)
	hand_state.card_added_to_crib.connect(_on_card_added_to_crib)

func _on_hand_initialized():
	_spawn_cards()

func _on_order_changed(from_idx: int, to_idx: int):
	print("Order changed from %d to %d" % [from_idx, to_idx])

func _on_card_added_to_crib(card_idx: int):
	_add_card_idx_to_crib(card_idx)
	_update_card_positions()

func _on_selected_changed():
	selected_cards.clear()
	for i in len(cards):
		var card_opt = cards[i]
		if card_opt == null:
			continue

		var card := card_opt as HandCard
		card.is_selected = i in hand_state.selected
		if card.is_selected:
			selected_cards.append(card)

func _spawn_cards():
	for i in range(hand_state.cards_types.size()):
		var card_type := hand_state.cards_types[i] as CardType
		var card := card_scene.instantiate() as HandCard
		card.shown = not card_type.is_hidden
		card.card_type = card_type
		card.can_interact = is_player
		card.id = i

		if is_player:
			card.clicked.connect(_select_card.bind(card))

		cards.append(card)
		add_child(card)
		card.global_position = deck.global_position
	_update_card_positions()

func _get_card_position(id: int) -> Vector2:
	var idx := hand_state.card_final_idx_map[id]
	return Vector2.RIGHT * stride * idx + Vector2.LEFT * stride * (hand_state.n_cards - 1) / 2

func _update_card_positions():
	for i in range(cards.size()):
		var card_opt = cards[i]
		if card_opt == null:
			continue

		var card := card_opt as HandCard
		card.target_position = _get_card_position(i)

func _select_card(card: HandCard):
	card.is_selected = not card.is_selected
	if card.is_selected:
		selected_cards.append(card)
	else:
		selected_cards.erase(card)

	CribbageServer.select_card(card.id, card.is_selected)

func _add_card_idx_to_crib(card_idx: int):
	var card_opt = cards[card_idx]
	if card_opt == null:
		return
	var card := card_opt as HandCard
	_add_card_to_crib(card)

func _add_card_to_crib(card: HandCard):
	card.is_in_hand = false
	card.shown = false
	cards[card.id] = null
	crib.add_to_crib(card)
