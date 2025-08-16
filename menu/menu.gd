extends Node

@export var create_lobby_button: Button
@export var lobby_id: LineEdit
@export var paste_button: Button
@export var join_lobby_button: Button
@export var quit_button: Button

@export var lobby_scene: PackedScene

func _set_input_disabled(disabled: bool) -> void:
	create_lobby_button.disabled = disabled
	join_lobby_button.disabled = disabled || not _can_join_game()

func _can_join_game() -> bool:
	return CribbageServer.is_lobby_id_valid(lobby_id.text)

func _ready():
	EventBus.connection_failed.connect(_on_connection_failed)
	EventBus.disconnected.connect(_on_disconnected)
	EventBus.connected.connect(_on_connected)
	EventBus.lobby_created.connect(_on_lobby_joined)
	EventBus.lobby_joined.connect(_on_lobby_joined)

	EventBus.error.connect(_on_error)

	lobby_id.text_changed.connect(_on_game_id_changed)
	lobby_id.text_submitted.connect(_on_game_id_submitted)
	paste_button.pressed.connect(_on_paste)
	quit_button.pressed.connect(func(): get_tree().quit())

	_set_input_disabled(true)

	_try_connect()

func _try_connect():
	Modal.open(tr("Connecting to server..."), false)
	CribbageServer.connect_to_server()

func _on_connected():
	Modal.close()

	create_lobby_button.pressed.connect(_on_create_lobby)
	join_lobby_button.pressed.connect(_on_join_game)
	_set_input_disabled(false)

func _on_connection_failed():
	var retry_button: Button = Button.new()
	retry_button.text = tr("Retry")
	retry_button.pressed.connect(_try_connect)

	@warning_ignore("SHADOWED_VARIABLE")
	var quit_button: Button = Button.new()
	quit_button.text = tr("Quit")
	quit_button.pressed.connect(func(): get_tree().quit())

	Modal.open(tr("Failed to connect to server."), true, [retry_button, quit_button])
	_set_input_disabled(true)

func _on_disconnected():
	var reconnect_button: Button = Button.new()
	reconnect_button.text = tr("Reconnect")
	reconnect_button.pressed.connect(_try_connect)

	@warning_ignore("SHADOWED_VARIABLE")
	var quit_button: Button = Button.new()
	quit_button.text = tr("Quit")
	quit_button.pressed.connect(func(): get_tree().quit())

	Modal.open(tr("Disconnected from server."), true, [reconnect_button, quit_button])
	_set_input_disabled(true)

func _on_create_lobby():
	CribbageServer.create_lobby()
	Modal.open(tr("Creating game..."))
	_set_input_disabled(true)

func _on_join_game():
	CribbageServer.join_lobby(lobby_id.text)
	Modal.open(tr("Joining game..."))
	_set_input_disabled(true)

func _on_game_id_changed(new_text: String) -> void:
	var new_text_normalized := CribbageServer.normalize_lobby_id(new_text)
	if new_text_normalized != lobby_id.text:
		var old_caret_column := lobby_id.caret_column
		lobby_id.text = new_text_normalized
		lobby_id.caret_column = old_caret_column
	lobby_id.keep_editing_on_text_submit = not _can_join_game()
	join_lobby_button.disabled = not _can_join_game()

func _on_game_id_submitted(_new_text: String) -> void:
	if _can_join_game():
		_on_join_game()

func _on_lobby_joined(lobby_id: String, player_idx: int):
	Modal.close()
	get_tree().change_scene_to_packed(lobby_scene)

func _on_error(error: String):
	var ok_button: Button = Button.new()
	ok_button.text = tr("Ok")
	ok_button.pressed.connect(func():
		Modal.close()
		_set_input_disabled(false)
	)

	Modal.open(tr("Error: %s") % error, true, [ok_button])

func _on_paste():
	if DisplayServer.clipboard_has():
		var clipboard_text := DisplayServer.clipboard_get()
		lobby_id.text = CribbageServer.normalize_lobby_id(clipboard_text)
		_on_game_id_changed(lobby_id.text)
