class_name CribbageServerClass
extends Node

# Messages sent to the server
const CLIENT_MSG_TYPE_CREATE_LOBBY := "create_lobby"
const CLIENT_MSG_TYPE_JOIN_LOBBY := "join_lobby"
const CLIENT_MSG_TYPE_START_MATCH := "start_match"
const CLIENT_MSG_TYPE_SELECT_CARD := "select_card"
const CLIENT_MSG_TYPE_ADD_TO_CRIB := "add_to_crib"

# Messages received from the server
const SERVER_MSG_TYPE_ERROR := "error"
const SERVER_MSG_TYPE_LOBBY_CREATED := "lobby_created"
const SERVER_MSG_TYPE_LOBBY_JOINED := "lobby_joined"
const SERVER_MSG_TYPE_PLAYER_JOINED := "player_joined"
const SERVER_MSG_TYPE_MATCH_STARTED := "match_started"
const SERVER_MSG_TYPE_MATCH_STATE_CHANGED := "match_state_changed"
const SERVER_MSG_TYPE_ADDED_TO_CRIB := "added_to_crib"

var tcp_client: StreamPeerTCP = null
var _connecting: bool = false
var _is_connecting: bool:
	get:
		return tcp_client != null and tcp_client.get_status() == StreamPeerTCP.STATUS_CONNECTING
var _is_connected: bool:
	get:
		return tcp_client != null and tcp_client.get_status() == StreamPeerTCP.STATUS_CONNECTED

var _lobby_regex: RegEx = RegEx.new()

func _ready():
	set_process(false)

	_lobby_regex.compile("^[A-Z]{6}$")

func connect_to_server() -> void:
	if _is_connecting or _is_connected:
		print("Already connected to server.")
		return

	tcp_client = StreamPeerTCP.new()
	var err = tcp_client.connect_to_host(Constants.SERVER, Constants.PORT)
	if err == OK:
		_connecting = true
		print("Connecting to server...")
		set_process(true)
	else:
		print("Failed to connect to server: ", err)

#region Messages

func create_lobby() -> void:
	assert(_is_connected, "Not connected to server.")
	send_message(CLIENT_MSG_TYPE_CREATE_LOBBY)

func join_lobby(lobby_id: String) -> int:
	assert(_is_connected, "Not connected to server.")

	lobby_id = normalize_lobby_id(lobby_id)
	if not is_lobby_id_valid(lobby_id):
		print("Invalid lobby ID format.")
		return ERR_INVALID_PARAMETER

	send_message(CLIENT_MSG_TYPE_JOIN_LOBBY, { "lobbyId": lobby_id })
	return OK

func start_match():
	assert(_is_connected, "Not connected to server.")
	assert(CribbageState.is_host, "Only the host can start the game.")

	send_message(CLIENT_MSG_TYPE_START_MATCH)

func select_card(card_id: int, selected: bool) -> void:
	assert(_is_connected, "Not connected to server.")
	assert(CribbageState.match_started, "Match has not started yet.")
	assert(card_id >= 0 and card_id < CribbageState.player_hand_state.cards_types.size(), "Invalid card ID.")
	send_message(CLIENT_MSG_TYPE_SELECT_CARD, {
		"cardId": card_id,
		"selected": selected
	})

func add_selected_to_crib() -> void:
	assert(_is_connected, "Not connected to server.")
	assert(CribbageState.match_started, "Match has not started yet.")
	assert(CribbageState.player_hand_state.selected.size() > 0, "No cards selected.")

	var n_cards := CribbageState.player_hand_state.n_cards
	var n_selected := CribbageState.player_hand_state.selected.size()
	assert(n_cards - n_selected >= 4, "Too many cards selected.")

	send_message(CLIENT_MSG_TYPE_ADD_TO_CRIB)

	CribbageState.player_hand_state.add_selected_to_crib()

#endregion

func normalize_lobby_id(lobby_id: String) -> String:
	return lobby_id.strip_edges().to_upper()


func is_lobby_id_valid(lobby_id: String) -> bool:
	return _lobby_regex.search(lobby_id) != null

func _process(_delta: float) -> void:
	tcp_client.poll()
	if _is_connecting:
		return

	if not _is_connected:
		if _connecting:
			print("Connection failed or timed out.")
			_connecting = false
			EventBus.connection_failed.emit()
		else:
			EventBus.disconnected.emit()
		set_process(false)
		return

	if _connecting:
		print("Connected to server.")
		_connecting = false
		EventBus.connected.emit()

	if is_connected and tcp_client.get_available_bytes() > 0:
		_read_message()

func send_message(type: String, data: Variant = null) -> void:
	if not is_connected:
		print("Not connected to server.")
		return

	var msg := {
		"type": type
	}
	if data != null:
		msg["data"] = data
	var json := JSON.stringify(msg).to_utf8_buffer()
	var length = json.size()
	if length > 0xFFFF:
		print("Message too long to send. :(")
		return
	var length_prefix = PackedByteArray()
	length_prefix.append(length >> 8)
	length_prefix.append(length & 0xFF)

	tcp_client.put_data(length_prefix)
	tcp_client.put_data(json)

func _read_message() -> void:
	# Read the 2-byte length prefix
	var res := tcp_client.get_data(2)
	var length_prefix: PackedByteArray = res[1]
	if length_prefix.size() < 2:
		print("Incomplete length prefix received.")
		return

	var length = (length_prefix[0] << 8) | length_prefix[1]

	# Read the JSON message
	res = tcp_client.get_data(length)
	var message_data: PackedByteArray = res[1]
	if message_data.size() < length:
		print("Incomplete message received.")
		return

	var json := JSON.new()
	var error := json.parse(message_data.get_string_from_utf8())
	if error != OK:
		print("Failed to parse JSON message.")
		return

	_parse_message(json.data)

func _parse_message(json: Variant) -> void:
	if json is not Dictionary:
		print("Received message is not a dictionary.")
		return

	var dict: Dictionary = json

	print("Received message: ", dict)
	if not dict.has("type"):
		print("Message does not contain 'type' field.")
		return

	var msg_type: String = dict["type"]
	var msg_data: Dictionary = {}
	if dict.has("data"):
		msg_data = dict["data"]

	match msg_type:
		SERVER_MSG_TYPE_ERROR:
			var err_msg: String = msg_data.get("message")
			var err_code: String = msg_data.get("message")
			print_debug("Error message: ", err_code, " ", err_msg)
			EventBus.error.emit(err_code, err_msg)

		SERVER_MSG_TYPE_LOBBY_CREATED:
			var lobby_id: String = msg_data.get("lobbyId")
			var player_idx: int = int(msg_data.get("playerIdx"))
			EventBus.lobby_created.emit(lobby_id, player_idx)

		SERVER_MSG_TYPE_LOBBY_JOINED:
			var lobby_id: String = msg_data.get("lobbyId")
			var player_idx: int = int(msg_data.get("playerIdx"))
			EventBus.lobby_joined.emit(lobby_id, player_idx)

		SERVER_MSG_TYPE_PLAYER_JOINED:
			EventBus.player_joined.emit()

		SERVER_MSG_TYPE_MATCH_STARTED:
			var match_state: Dictionary = msg_data["matchState"]
			EventBus.match_started.emit(match_state)

		SERVER_MSG_TYPE_MATCH_STATE_CHANGED:
			var match_state: Dictionary = msg_data["matchState"]
			EventBus.match_state_changed.emit(match_state)

		SERVER_MSG_TYPE_ADDED_TO_CRIB:
			var card_id_floats: Array = msg_data["cardIds"]
			var card_id_ints: Array[int] = []
			for card_id_float in card_id_floats:
				card_id_ints.append(int(card_id_float))
			CribbageState.other_hand_state.add_to_crib(card_id_ints)

		_:
			print_debug("Unknown message type: ", msg_type)
