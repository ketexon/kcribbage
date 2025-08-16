class_name EventBusClass
extends Node

signal error(code: int, message: String)

signal connected()
signal connection_failed()
signal disconnected()

signal lobby_created(lobby_id: String, player_idx: int)
signal lobby_joined(lobby_id: String, player_idx: int)
signal player_joined()

signal match_started(match_state: Dictionary)
signal match_state_changed(match_state: Dictionary)

func _ready():
	error.connect(_on_error)

func _on_error(message: String):
	print("Error: ", message)