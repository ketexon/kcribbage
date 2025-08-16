package server

import "encoding/json"

type ClientMessageType string

const (
	// Messages received from the client
	clientMsgTypeCreateLobby ClientMessageType = "create_lobby"
	clientMsgTypeJoinLobby   ClientMessageType = "join_lobby"
	clientMsgTypeStartMatch  ClientMessageType = "start_match"
	clientMsgTypeSelectCard  ClientMessageType = "select_card"
	clientMsgTypeAddToCrib   ClientMessageType = "add_to_crib"
)

type ClientMsg struct {
	Type ClientMessageType `json:"type"`
	Data *json.RawMessage  `json:"data,omitempty"`
}

type ClientMessageLobby struct {
	LobbyId string `json:"lobbyId"`
}

type ClientMessageSelectCard struct {
	CardId   int  `json:"cardId"`
	Selected bool `json:"selected"`
}
