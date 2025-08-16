package server

import (
	"encoding/json"
	"fmt"
)

func (s *Server) removeFromLobby(connection *Connection) {
	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	if connection.Lobby != nil {
		lobby := connection.Lobby
		lobby.RWMu.Lock()
		defer lobby.RWMu.Unlock()

		if lobby.Connections[0] == connection {
			lobby.Connections[0] = nil
		} else if lobby.Connections[1] == connection {
			lobby.Connections[1] = nil
		} else {
			fmt.Println("Connection not found in lobby:", lobby.Id)
		}

		s.mu.Lock()
		defer s.mu.Unlock()
		if lobby.Connections[0] == nil && lobby.Connections[1] == nil {
			delete(s.lobbies, lobby.Id)
			fmt.Println("Deleting empty lobby:", lobby.Id)
		} else {
			fmt.Println("Connection removed from lobby:", lobby.Id)
		}
	}
}

func (s *Server) createLobby(connection *Connection, _ ClientMsg) {
	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	// check if already in a lobby
	if connection.Lobby != nil {
		connection.SendError(1, "Already in a lobby")
		return
	}

	s.mu.Lock()
	defer s.mu.Unlock()

	// create a new lobby
	lobby, err := NewLobby(connection)
	if err != nil {
		connection.SendError(1, "Failed to create lobby")
		return
	}

	connection.Lobby = lobby
	s.lobbies[lobby.Id] = lobby

	// send lobby created message
	playerIdx := 0
	connection.SendNewMsg(serverMsgTypeLobbyCreated, ServerMessageLobby{LobbyId: lobby.Id, PlayerIdx: playerIdx})
	fmt.Println("Lobby created:", lobby.Id)
}

func (s *Server) joinLobby(connection *Connection, msg ClientMsg) {
	if msg.Data == nil {
		connection.SendError(serverErrBadRequest, "400")
		return
	}

	var lobbyMsg ClientMessageLobby
	err := json.Unmarshal(*msg.Data, &lobbyMsg)

	if err != nil {
		connection.SendError(serverErrParseError, "400")
		return
	}

	lobbyId := lobbyMsg.LobbyId
	if !validateLobbyId(lobbyId) {
		connection.SendError(serverErrBadRequest, "Invalid lobby ID")
		return
	}

	s.mu.RLock()
	defer s.mu.RUnlock()

	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	// check if the lobby exists
	lobby, exists := s.lobbies[lobbyId]
	if !exists {
		connection.SendError(serverErrNotFound, "Lobby does not exist")
		return
	}

	lobby.RWMu.Lock()
	defer lobby.RWMu.Unlock()

	var playerIdx int
	var otherConnection *Connection
	if lobby.Connections[0] == nil {
		playerIdx = 0
		otherConnection = lobby.Connections[1]
	} else if lobby.Connections[1] == nil {
		playerIdx = 1
		otherConnection = lobby.Connections[0]
	} else {
		connection.SendError(serverErrLobbyFull, "Lobby is full")
		return
	}

	lobby.Connections[playerIdx] = connection
	connection.Lobby = lobby
	connection.SendNewMsg(
		serverMsgTypeLobbyJoined,
		ServerMessageLobby{LobbyId: lobby.Id, PlayerIdx: playerIdx},
	)

	// send message to other player in the lobby
	otherConnection.SendNewMsg(serverMsgTypePlayerJoined, nil)

	fmt.Println("Connection joined lobby:", lobby.Id)
}

func (s *Server) startMatch(connection *Connection, _ ClientMsg) {
	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	if connection.Lobby == nil {
		connection.SendError(serverErrInvalidState, "Not in a lobby")
		return
	}

	lobby := connection.Lobby
	lobby.RWMu.Lock()
	defer lobby.RWMu.Unlock()

	if !lobby.IsFull() {
		connection.SendError(serverErrInvalidState, "Lobby is not full")
		return
	}

	// initialize the match
	match := NewMatch(lobby)
	lobby.Match = match

	// Notify both players that the game is starting
	lobby.BroadcastMessagePerConnection(func(conn *Connection) ServerMsg {
		playerIdx := lobby.GetPlayerIndex(conn)
		return ServerMsg{
			Type: serverMsgTypeMatchStarted,
			Data: ServerMessageMatchState{
				MatchState: match.GetPublicMatchState(playerIdx),
			},
		}
	})

	fmt.Println("Game started in lobby:", lobby.Id)
}
