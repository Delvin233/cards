# extends Resource
# class_name Cards_Data

const CARDS = {
	# 			 attack, health, card_type, magic_description, magic_script
	"joker_red" = [3, 6, "legend", null, null],
	"joker_black" = [2, 4, "legend", null, null],
	"spades_A" = [4, 8, "legend", null, null],
	"hearts_A" = [5, 10, "legend", null, null],

	"clubs_A" = [null, null,
		"magic",
		"Deal 6 damge to all opponent cards",
		"res://scripts/cards/magic_cards/clubs_A_spell.gd"
		],
	# "clubs_A" = [5, 10],
	}

# imagine we start adding ritual cards, sacrificing, combo potential cards... oh my days
# hopefully we dont make it as bad as yu gi oh master duels lol...
# we gotta balance that shih mannn

# TODO: try to use a Resource later
# @export var card_name: String = ""
# @export var attack: int = 0
# @export var health: int = 0
# @export var texture: Texture2D
