@tool

class_name Card
extends Node2D

@export var shown: bool = true
@export var sprite: Sprite2D
@export var card_type: CardType
@export var blank_card_type: CardType

func update_sprite_frame_coords():
	if not sprite or not card_type or not blank_card_type: return

	var resolved_card_type: CardType = self.card_type if shown else blank_card_type

	sprite.frame_coords = Vector2(
		resolved_card_type.rank - 1,
		resolved_card_type.suit
	)

func _process(_delta):
	update_sprite_frame_coords()
