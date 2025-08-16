package server

import (
	"errors"
	"slices"

	"ketexon.xyz/cribbage_server/v2/cards"
)

type PlayerCard struct {
	Card      cards.Card `json:"card"`
	PlayerIdx int        `json:"playerIdx"`
}

type Play struct {
	Cards []PlayerCard `json:"cards"`
	Score int          `json:"score"`
}

type GameState struct {
	deck      *cards.Deck
	dealerIdx int
	Hands     [2]*cards.Hand
	crib      []cards.Card
	starter   *cards.Card
	plays     []Play
}

func (g *MatchState) SetCardSelected(playerIdx int, cardIdx int, selected bool) bool {
	handState := g.Game.Hands[playerIdx]
	if cardIdx < 0 || cardIdx >= len(handState.Cards) || handState.Cards[cardIdx] == nil {
		return false
	}

	// Toggle selection
	selectedIndex := slices.Index(handState.Selected, cardIdx)
	if selected && selectedIndex == -1 {
		handState.Selected = append(handState.Selected, cardIdx)
	} else if !selected && selectedIndex != -1 {
		handState.Selected = slices.Delete(handState.Selected, selectedIndex, selectedIndex+1)
	} else {
		return false
	}
	return true
}

func (g *GameState) AddSelectedToCrib(playerIdx int) error {
	handState := g.Hands[playerIdx]
	nCards := handState.CountNonNilCards()
	nSelected := len(handState.Selected)
	if nCards-nSelected < 4 || nSelected <= 0 {
		return errors.New("invalid selection")
	}

	for _, cardIdx := range handState.Selected {
		card := handState.Cards[cardIdx]
		if card == nil {
			return errors.New("selected card no longer in hand")
		}
		g.crib = append(g.crib, *card)
		handState.Cards[cardIdx] = nil
	}
	handState.Selected = []int{}
	return nil
}

func (g *GameState) CribIsFull() bool {
	return len(g.crib) == 4
}

func (g *GameState) dealStarter() *ScoreEntry {
	starter, err := g.deck.Draw()
	if err != nil {
		panic("failed to draw starter card: " + err.Error())
	}
	g.starter = starter

	if g.starter.Rank == cards.RankJack {
		// If the starter is a jack, the dealer scores 2 points
		dealerIdx := g.dealerIdx
		return &ScoreEntry{
			PlayerIdx: dealerIdx,
			Amount:    2,
			Reason:    "starter is a jack",
		}
	}
	return nil
}
