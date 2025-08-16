package cards

import "slices"

type Hand struct {
	Cards    []*Card `json:"cards,omitempty"`
	Order    []int   `json:"order"`
	Selected []int   `json:"selected"`
}

func NewHand(cards []*Card) *Hand {
	return &Hand{
		Cards:    cards,
		Order:    []int{0, 1, 2, 3, 4, 5},
		Selected: []int{},
	}
}

func (h *Hand) HideCards() *Hand {
	cards := []*Card{}
	for _, card := range h.Cards {
		if card != nil {
			cards = append(cards, &Card{Suit: SuitUnknown, Rank: RankUnkown})
		} else {
			cards = append(cards, nil)
		}
	}
	return &Hand{
		Cards:    cards,
		Order:    h.Order,
		Selected: h.Selected,
	}
}

func (h *Hand) CountNonNilCards() int {
	count := 0
	for _, card := range h.Cards {
		if card != nil {
			count++
		}
	}
	return count
}

func (h *Hand) SelectCard(cardId int, newSelected bool) bool {
	curSelectedIndex := slices.Index(h.Selected, cardId)
	curSelected := curSelectedIndex != -1
	if newSelected && !curSelected {
		h.Selected = slices.Delete(h.Selected, curSelectedIndex, curSelectedIndex+1)
		return true
	} else if !newSelected && curSelected {
		h.Selected = append(h.Selected, cardId)
		slices.Sort(h.Selected)
		return true
	}
	return false
}
