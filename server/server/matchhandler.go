package server

import (
	"encoding/json"
	"fmt"
	"slices"
)

func (s *Server) handleMatchMessage(connection *Connection, msg ClientMsg) {
	if connection.Lobby == nil || connection.Lobby.Match == nil {
		connection.SendError(serverErrInvalidState, "Not in match")
		return
	}
	match := connection.Lobby.Match
	match.handleMessage(connection, msg)
}

func (m *MatchState) handleMessage(connection *Connection, msg ClientMsg) {
	handlers := map[ClientMessageType]func(*MatchState, *Connection, ClientMsg){
		clientMsgTypeSelectCard: (*MatchState).selectCard,
		clientMsgTypeAddToCrib:  (*MatchState).addSelectedToCrib,
	}
	handler, exists := handlers[msg.Type]
	if !exists {
		connection.SendError(serverErrBadRequest, "Unknown message type: "+string(msg.Type))
		return
	}

	handler(m, connection, msg)
}

func (m *MatchState) selectCard(connection *Connection, msg ClientMsg) {
	fmt.Println("Received select card message:", msg)
	if msg.Data == nil {
		connection.SendError(serverErrBadRequest, "400")
		return
	}
	var selectCardMsg ClientMessageSelectCard
	err := json.Unmarshal(*msg.Data, &selectCardMsg)
	if err != nil {
		connection.SendError(serverErrParseError, "400")
		return
	}

	cardId := selectCardMsg.CardId
	selected := selectCardMsg.Selected

	validCardIndex := cardId >= 0 && cardId < 6
	if !validCardIndex {
		connection.SendError(serverErrBadRequest, "Invalid card index")
		return
	}

	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	if connection.Lobby == nil || connection.Lobby.Match == nil {
		connection.SendError(serverErrInvalidState, "Not in match")
		return
	}

	lobby := connection.Lobby
	lobby.RWMu.RLock()
	defer lobby.RWMu.RUnlock()

	match := lobby.Match
	match.RWMu.Lock()
	defer match.RWMu.Unlock()

	playerIdx := lobby.GetPlayerIndex(connection)
	if playerIdx == -1 {
		connection.SendError(serverErrInvalidState, "Not in match")
		return
	}
	handState := match.Game.Hands[playerIdx]

	if handState.Cards[cardId] == nil {
		connection.SendError(serverErrBadRequest, "Card no longer in hand")
		return
	}

	// add to selected cards if not already selected
	alreadySelectedIdx := slices.Index(handState.Selected, cardId)
	alreadySelected := alreadySelectedIdx != -1
	if selected && !alreadySelected {
		handState.Selected = append(handState.Selected, cardId)
		slices.Sort(handState.Selected)
	} else if !selected && alreadySelected {
		handState.Selected = slices.Delete(handState.Selected, alreadySelectedIdx, alreadySelectedIdx+1)
	} else {
		// nothing changed
		return
	}

	// send updated match state to both players
	lobby.BroadcastMessagePerConnection(func(conn *Connection) ServerMsg {
		playerIdx := lobby.GetPlayerIndex(conn)
		return ServerMsg{
			Type: serverMsgTypeStateChanged,
			Data: ServerMessageMatchState{
				MatchState: match.GetPublicMatchState(playerIdx),
			},
		}
	})
}

func (m *MatchState) addSelectedToCrib(connection *Connection, _ ClientMsg) {
	connection.Mu.Lock()
	defer connection.Mu.Unlock()

	if connection.Lobby == nil || connection.Lobby.Match == nil {
		connection.SendError(serverErrInvalidState, "Not in match")
		return
	}

	lobby := connection.Lobby
	lobby.RWMu.RLock()
	defer lobby.RWMu.RUnlock()

	match := lobby.Match
	match.RWMu.Lock()
	defer match.RWMu.Unlock()

	playerIdx := lobby.GetPlayerIndex(connection)
	if playerIdx == -1 {
		connection.SendError(serverErrInvalidState, "Not in match")
		return
	}

	oldSelected := match.Game.Hands[playerIdx].Selected
	err := match.Game.AddSelectedToCrib(playerIdx)

	if err != nil {
		connection.SendError(serverErrBadRequest, err.Error())
		return
	}

	otherPlayerIdx := 1 - playerIdx
	lobby.Connections[otherPlayerIdx].SendNewMsg(
		serverMsgTypeAddedToCrib,
		ServerMessageAddedToCrib{
			CardIds: oldSelected,
		},
	)

	// if crib is full, deal starter
	if match.Game.CribIsFull() {
		match.DealStarter()

		// notify both players about the starter card
		lobby.BroadcastMessagePerConnection(func(conn *Connection) ServerMsg {
			playerIdx := lobby.GetPlayerIndex(conn)
			return ServerMsg{
				Type: serverMsgTypeStateChanged,
				Data: ServerMessageMatchState{
					MatchState: match.GetPublicMatchState(playerIdx),
				},
			}
		})
	}
}
