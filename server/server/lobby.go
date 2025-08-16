package server

import (
	"crypto/rand"
	"fmt"
	"math/big"
	"sync"
)

type Lobby struct {
	Id          string
	Connections [2]*Connection
	RWMu        sync.RWMutex
	Match       *MatchState
}

func NewLobby(host *Connection) (*Lobby, error) {
	lobbyId, err := generateLobbyId()
	if err != nil {
		return nil, err
	}

	lobby := &Lobby{
		Id:          lobbyId,
		Connections: [2]*Connection{host, nil},
		RWMu:        sync.RWMutex{},
		Match:       nil,
	}

	return lobby, nil
}

func generateLobbyId() (string, error) {
	max := big.Int{}
	const lobbyIdLength = 6
	max.Exp(big.NewInt(26), big.NewInt(6), nil)
	lobbyIdInt, err := rand.Int(rand.Reader, &max)

	if err != nil {
		return "", fmt.Errorf("failed to generate lobby ID: %w", err)
	}

	lobbyIdBuffer := make([]byte, 6)
	for i := range lobbyIdLength {
		charIndex := int(lobbyIdInt.Int64() % 26)
		lobbyIdBuffer[i] = byte('A' + charIndex)
		lobbyIdInt.Div(lobbyIdInt, big.NewInt(26))
	}

	return string(lobbyIdBuffer), nil
}

func validateLobbyId(lobbyId string) bool {
	if len(lobbyId) != 6 {
		return false
	}
	for _, char := range lobbyId {
		if char < 'A' || char > 'Z' {
			return false
		}
	}
	return true
}

func (l *Lobby) IsFull() bool {
	return l.Connections[0] != nil && l.Connections[1] != nil
}

func (l *Lobby) GetPlayerIndex(conn *Connection) int {
	for i, c := range l.Connections {
		if c == conn {
			return i
		}
	}
	return -1
}

func (l *Lobby) BroadcastMessage(msg ServerMsg) {
	for _, conn := range l.Connections {
		if conn != nil {
			conn.SendMsg(msg)
		}
	}
}

func (l *Lobby) BroadcastMessagePerConnection(createMsg func(*Connection) ServerMsg) {
	for _, conn := range l.Connections {
		if conn != nil {
			conn.SendMsg(createMsg(conn))
		}
	}
}
