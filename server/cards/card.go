package cards

type Suit int

const (
	SuitUnknown  Suit = -1
	SuitHearts   Suit = 0
	SuitDiamonds Suit = 1
	SuitClubs    Suit = 2
	SuitSpades   Suit = 3
)

type Rank int

const (
	RankUnkown Rank = -1
	RankAce    Rank = 1
	RankJack   Rank = 11
	RankQueen  Rank = 12
	RankKing   Rank = 13
)

type Card struct {
	Suit Suit `json:"suit"`
	Rank Rank `json:"rank"`
}
