package cards

import (
	"errors"
	"math/rand"
)

type Deck struct {
	cards []*Card
}

func NewDeck() *Deck {
	var cards []*Card
	for suit := SuitHearts; suit <= SuitSpades; suit++ {
		for rank := RankAce; rank <= RankKing; rank++ {
			cards = append(cards, &Card{Suit: suit, Rank: rank})
		}
	}

	return &Deck{
		cards: cards,
	}
}

func (d *Deck) Shuffle(r rand.Rand) {
	r.Shuffle(len(d.cards), func(i, j int) {
		d.cards[i], d.cards[j] = d.cards[j], d.cards[i]
	})
}

func (d *Deck) Draw() (*Card, error) {
	if len(d.cards) == 0 {
		return nil, errors.New("deck is empty")
	}
	lastIdx := len(d.cards) - 1
	card := d.cards[lastIdx]
	d.cards = d.cards[:lastIdx]
	return card, nil
}

func (d *Deck) DrawN(n int) ([]*Card, error) {
	if n > len(d.cards) {
		return nil, errors.New("not enough cards in deck")
	}
	lastIdx := len(d.cards) - n
	cards := d.cards[lastIdx:]
	d.cards = d.cards[:lastIdx]
	return cards, nil
}
