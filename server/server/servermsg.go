package server

type ServerMsgType string
type ServerErrCode int

const (
	// Messages sent to the client
	serverMsgTypeLobbyCreated ServerMsgType = "lobby_created"
	serverMsgTypeLobbyJoined  ServerMsgType = "lobby_joined"
	serverMsgTypePlayerJoined ServerMsgType = "player_joined"
	serverMsgTypeMatchStarted ServerMsgType = "match_started"
	serverMsgTypeStateChanged ServerMsgType = "match_state_changed"
	serverMsgTypeAddedToCrib  ServerMsgType = "added_to_crib"

	serverMsgTypeError ServerMsgType = "error"

	// errors
	serverErrUnknownMessage ServerErrCode = 1
	serverErrParseError     ServerErrCode = 2
	serverErrBadRequest     ServerErrCode = 400
	serverErrNotFound       ServerErrCode = 404
	serverErrUnauthorized   ServerErrCode = 403
	serverErrLobbyFull      ServerErrCode = 3
	serverErrInvalidState   ServerErrCode = 4
)

type ServerMsg struct {
	Type ServerMsgType `json:"type"`
	Data any           `json:"data,omitempty"`
}

func NewServerMessage(ty ServerMsgType, data any) ServerMsg {
	return ServerMsg{
		Type: ty,
		Data: data,
	}
}

type ServerMessageError struct {
	Code    ServerErrCode `json:"code"`
	Message string        `json:"message"`
}

type ServerMessageLobby struct {
	LobbyId   string `json:"lobbyId"`
	PlayerIdx int    `json:"playerIdx"`
}

type ServerMessageMatchState struct {
	MatchState *PublicMatchState `json:"matchState"`
}

type ServerMessageAddedToCrib struct {
	CardIds []int `json:"cardIds"`
}
