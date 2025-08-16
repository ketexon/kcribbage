class_name CardType
extends Resource

enum Suit {
	UNKNOWN = -1,
	HEARTS = 0,
	DIAMONDS,
	CLUBS,
	SPADES
}

enum Rank {
	UNKNOWN = 0,
	ACE,
	TWO,
	THREE,
	FOUR,
	FIVE,
	SIX,
	SEVEN,
	EIGHT,
	NINE,
	TEN,
	JACK,
	QUEEN,
	KING,
	SPECIAL
}

static var hidden: CardType = CardType.new()

var is_hidden: bool:
	get: return rank == Rank.UNKNOWN or suit == Suit.UNKNOWN

@export var suit: Suit
@export var rank: Rank

static func from_match_state(card: Dictionary) -> CardType:
	@warning_ignore("SHADOWED_VARIABLE")
	var suit: CardType.Suit = int(card["suit"] as float) as CardType.Suit
	@warning_ignore("SHADOWED_VARIABLE")
	var rank: CardType.Rank = int(card["rank"] as float) as CardType.Rank

	var card_type: CardType = CardType.new()
	card_type.suit = suit
	card_type.rank = rank
	return card_type


func _to_string():
	return (
		"<CardType Hidden>"
		if rank == Rank.UNKNOWN or suit == Suit.UNKNOWN
		else "<CardType %s%s>" % [rank_to_char(rank), suit_to_char(suit)]
	)

static var card_re: RegEx = RegEx.new()

static func _static_init():
	hidden.suit = Suit.SPADES
	hidden.rank = Rank.SPECIAL
	card_re.compile("(A|[2-9]|10|J|Q|K)([HDSC])")

static func from_string(card_str: String) -> CardType:
	var match := card_re.search(card_str)
	if not match:
		push_error("Invalid card string: %s" % card_str)
		return null

	var rank_str := match.get_string(1)
	var suit_str := match.get_string(2)

	var card_type := CardType.new()
	card_type.rank = rank_from_string(rank_str)
	card_type.suit = suit_from_string(suit_str)

	return card_type

@warning_ignore("SHADOWED_VARIABLE")
static func prev_rank(rank: Rank) -> Rank:
	match rank:
		Rank.ACE: return Rank.UNKNOWN
		Rank.TWO: return Rank.ACE
		_: return rank - 1 as Rank

@warning_ignore("SHADOWED_VARIABLE")
static func next_rank(rank: Rank) -> Rank:
	match rank:
		Rank.KING: return Rank.UNKNOWN
		_: return rank + 1 as Rank

enum HandType {
	HIGH_CARD,
	ONE_PAIR,
	TWO_PAIR,
	THREE_OF_A_KIND,
	STRAIGHT,
	FLUSH,
	FULL_HOUSE,
	FOUR_OF_A_KIND,
	STRAIGHT_FLUSH,
	ROYAL_FLUSH,
}

@warning_ignore("SHADOWED_VARIABLE")
static func rank_to_char(rank: Rank) -> String:
	match rank:
		Rank.ACE: return "A"
		Rank.TWO: return "2"
		Rank.THREE: return "3"
		Rank.FOUR: return "4"
		Rank.FIVE: return "5"
		Rank.SIX: return "6"
		Rank.SEVEN: return "7"
		Rank.EIGHT: return "8"
		Rank.NINE: return "9"
		Rank.TEN: return "10"
		Rank.JACK: return "J"
		Rank.QUEEN: return "Q"
		Rank.KING: return "K"
		_:
			push_error("Invalid rank for conversion to char.")
			return ""

@warning_ignore("SHADOWED_VARIABLE")
static func suit_to_char(suit: Suit) -> String:
	match suit:
		Suit.HEARTS: return "H"
		Suit.DIAMONDS: return "D"
		Suit.CLUBS: return "C"
		Suit.SPADES: return "S"
		_:
			push_error("Invalid suit for conversion to char: %s" % suit)
			return ""

static var standard_suits: Array[Suit] = [
	Suit.HEARTS, Suit.DIAMONDS, Suit.CLUBS, Suit.SPADES
]

static var standard_ranks: Array[Rank] = [
	Rank.ACE, Rank.TWO, Rank.THREE, Rank.FOUR, Rank.FIVE,
	Rank.SIX, Rank.SEVEN, Rank.EIGHT, Rank.NINE, Rank.TEN,
	Rank.JACK, Rank.QUEEN, Rank.KING
]

static func suit_from_string(suit_str: String) -> Suit:
	match suit_str.to_upper():
		"H": return Suit.HEARTS
		"D": return Suit.DIAMONDS
		"C": return Suit.CLUBS
		"S": return Suit.SPADES
		_:
			push_error("Invalid suit string: %s" % suit_str)
			return Suit.HEARTS  # Default fallback

static func rank_from_string(rank_str: String) -> Rank:
	match rank_str.to_upper():
		"A": return Rank.ACE
		"2": return Rank.TWO
		"3": return Rank.THREE
		"4": return Rank.FOUR
		"5": return Rank.FIVE
		"6": return Rank.SIX
		"7": return Rank.SEVEN
		"8": return Rank.EIGHT
		"9": return Rank.NINE
		"10": return Rank.TEN
		"J": return Rank.JACK
		"Q": return Rank.QUEEN
		"K": return Rank.KING
		_:
			push_error("Invalid rank string: %s" % rank_str)
			return Rank.ACE
