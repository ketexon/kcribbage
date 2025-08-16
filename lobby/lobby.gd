extends Node

@export var game_scene: PackedScene

@export var code_container: Control
@export var game_id: Label
@export var copy_button: Button

@export var player1_status: Label
@export var player2_status: Label

@export var start_match_button: Button
@export var waiting_for_host_label: Label

func _ready():
	_on_lobby_updated()
	copy_button.pressed.connect(_on_copy_game_id)
	start_match_button.pressed.connect(_on_start_match)

	EventBus.player_joined.connect(_on_lobby_updated)
	EventBus.match_started.connect(_on_game_started)

func _on_lobby_updated():
	game_id.text = CribbageState.lobby_id

	var player_format: String = "Player %d\n%s"
	var cur_player_status: Label = player1_status if CribbageState.player_idx == 0 else player2_status
	var other_player_status: Label = player2_status if CribbageState.player_idx == 0 else player1_status

	cur_player_status.text = player_format % [CribbageState.player_idx + 1, "Joined"]
	other_player_status.text = player_format % [(1 - CribbageState.player_idx) + 1, "Joined" if CribbageState.lobby_ready else "Waiting"]

	var is_host: Variant = CribbageState.is_host

	code_container.visible = is_host
	start_match_button.visible = is_host
	waiting_for_host_label.visible = not is_host

	if CribbageState.lobby_ready:
		start_match_button.disabled = false
	else:
		start_match_button.disabled = true

func _on_copy_game_id():
	DisplayServer.clipboard_set(CribbageState.lobby_id)

func _on_start_match():
	CribbageServer.start_match()
	Modal.open(tr("Starting game..."))

func _on_game_started(_game_state: Variant):
	Modal.close()
	get_tree().change_scene_to_packed(game_scene)
