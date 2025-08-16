extends Node

var lobby_id: String = ""
var player_idx: int = -1
var lobby_ready: bool = false

var is_host: bool:
	get:
		return player_idx == 0

var match_started: bool = false

var is_dealer: bool = false

var player_hand_state: HandState = HandState.new()
var other_hand_state: HandState = HandState.new()

var starter: CardType = null
var plays: Array = []

var can_add_to_crib: bool:
	get:
		return player_hand_state.n_cards - len(player_hand_state.selected) >= 4

class PlayedCard:
	var card_type: CardType
	var player_idx: int

func _ready():
	EventBus.lobby_created.connect(_on_lobby_created)
	EventBus.lobby_joined.connect(_on_lobby_joined)
	EventBus.player_joined.connect(_on_player_joined)

	EventBus.match_started.connect(_on_match_started)
	EventBus.match_state_changed.connect(_sync_match_state)

@warning_ignore("shadowed_variable")
func _on_lobby_created(lobby_id: String, player_idx: int):
	lobby_ready = false
	self.lobby_id = lobby_id
	self.player_idx = player_idx

@warning_ignore("shadowed_variable")
func _on_lobby_joined(lobby_id: String, player_idx: int):
	lobby_ready = true
	self.lobby_id = lobby_id
	self.player_idx = player_idx

func _on_player_joined():
	lobby_ready = true

func _on_match_started(match_state: Variant):
	match_started = true
	_sync_match_state(match_state as Dictionary)
	_print_match_state()

func _sync_match_state(match_state: Dictionary):
	is_dealer = match_state.get("isDealer")

	if match_state.has("starter"):
		var card := match_state.get("starter") as Dictionary
		starter = CardType.from_match_state(card)
	else:
		starter = null

	var plays_state := match_state["plays"] as Array
	plays = plays_state.map(func(play): play.map(CardType.from_match_state))

	var handStates = match_state["handStates"] as Array
	for i in range(handStates.size()):
		var handState = handStates[i] as Dictionary
		if i == player_idx:
			player_hand_state.update_from_hand_state(handState)
		else:
			other_hand_state.update_from_hand_state(handState)

func _print_match_state():
	print(
		"Match State:\n",
		"\tlobby_id: ", lobby_id, "\n",
		"\tplayer_idx: ", player_idx, "\n",
		"\tis_dealer: ", is_dealer, "\n",
		"\tplayer_hand: ", player_hand_state, "\n",
		"\tother_hand: ", other_hand_state, "\n",
		"\tstarter: ", starter, "\n",
		"\tplays: ", plays, "\n",
	)
