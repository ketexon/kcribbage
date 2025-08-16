package server

import (
	crand "crypto/rand"
	"encoding/binary"
	"math/rand"
	"sync"

	"ketexon.xyz/cribbage_server/v2/cards"
)

type ScoreReason string

const (
	SCORE_REASON_HIS_HEELS ScoreReason = "his_heels"
)

type ScoreEntry struct {
	PlayerIdx int    `json:"playerIdx"`
	Amount    int    `json:"points"`
	Reason    string `json:"reason"`
}

type CommandSelectCard struct {
	PlayerIdx int
	CardId    int
	Selected  bool
}

type MatchState struct {
	AddToCrib  chan int
	SelectCard chan CommandSelectCard

	lobby        *Lobby
	RWMu         sync.RWMutex
	rand         *rand.Rand
	Game         *GameState
	scores       [2]int
	scoreEntries []ScoreEntry
}

func NewMatch(lobby *Lobby) *MatchState {
	var v int64
	err := binary.Read(crand.Reader, binary.BigEndian, &v)
	if err != nil {
		panic("failed to read random number: " + err.Error())
	}
	randSource := rand.NewSource(v)
	r := rand.New(randSource)

	match := &MatchState{
		lobby:  lobby,
		RWMu:   sync.RWMutex{},
		rand:   r,
		Game:   nil,
		scores: [2]int{0, 0},
	}
	match.newGame()
	return match
}

func (m *MatchState) newGame() {
	deck := cards.NewDeck()
	deck.Shuffle(*m.rand)

	var dealerIdx int
	if m.Game != nil {
		dealerIdx = (m.Game.dealerIdx + 1) % 2
	} else {
		dealerIdx = m.rand.Intn(2)
	}

	// deal cards
	playerCards, err := deck.DrawN(12)
	if err != nil {
		panic("failed to draw cards for player 1: " + err.Error())
	}

	playerHands := [2]*cards.Hand{
		cards.NewHand(playerCards[0:6]),
		cards.NewHand(playerCards[6:]),
	}

	m.Game = &GameState{
		deck:      deck,
		dealerIdx: dealerIdx,
		Hands:     playerHands,
		crib:      []cards.Card{},
		starter:   nil,
		plays:     []Play{},
	}
}

// PublicMatchState is the message sent to clients containing
// game information
type PublicMatchState struct {
	IsDealer   bool           `json:"isDealer"`
	HandStates [2]*cards.Hand `json:"handStates"`
	CribCards  int            `json:"cribCards"`
	Starter    *cards.Card    `json:"starter,omitempty"`
	Plays      []Play         `json:"plays"`
}

func (g *MatchState) GetPublicMatchState(playerIdx int) *PublicMatchState {
	publicHandStates := [2]*cards.Hand{nil, nil}
	for i := range 2 {
		if i == playerIdx {
			publicHandStates[i] = g.Game.Hands[i]
		} else {
			publicHandStates[i] = g.Game.Hands[i].HideCards()
		}
	}

	return &PublicMatchState{
		IsDealer:   playerIdx == g.Game.dealerIdx,
		HandStates: publicHandStates,
		CribCards:  len(g.Game.crib),
		Starter:    g.Game.starter,
		Plays:      g.Game.plays,
	}
}

func (m *MatchState) DealStarter() {
	m.Game.dealStarter()
}

func (g *MatchState) addScoreEntry(entry ScoreEntry) {

}

func (m *MatchState) Run() {

}

func (m *MatchState) cardSelectionRoutine() {
	// for cmd := range m.SelectCard {
	// 	playerIdx := cmd.PlayerIdx
	// 	cardId := cmd.CardId

	// 	m.RWMu.Lock()
	// 	defer m.RWMu.Unlock()

	// 	m.Game.Hands[playerIdx].SelectCard(cardId)
	// }
}
