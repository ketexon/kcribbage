extends Node

@export var add_to_crib_button: Button

var player_hand_state: HandState

func _ready():
	add_to_crib_button.pressed.connect(_on_add_to_crib_pressed)
	player_hand_state = CribbageState.player_hand_state
	player_hand_state.selected_changed.connect(_on_selected_changed)

	if player_hand_state.is_initialized:
		_initialize()
	else:
		player_hand_state.initialized.connect(_initialize, CONNECT_ONE_SHOT)


func _initialize():
	_on_selected_changed()

func _on_selected_changed():
	var n_selected := player_hand_state.selected.size()
	if n_selected > 0 and player_hand_state.n_cards - n_selected >= 4:
		add_to_crib_button.disabled = false
	else:
		add_to_crib_button.disabled = true

func _on_add_to_crib_pressed():
	CribbageServer.add_selected_to_crib()
